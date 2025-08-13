const EventEmitter = require("events")
const APIClient = require("./APIClient")
const SecurityModule = require("./SecurityModule")
const HeartbeatManager = require("./HeartbeatManager")

class TerminalBridge extends EventEmitter {
  constructor(config) {
    super()
    this.config = config
    this.adapter = null
    this.apiClient = new APIClient(config.api)
    this.security = new SecurityModule(config.security)
    this.heartbeat = new HeartbeatManager(this, config.bridge)

    this.pendingPayments = new Map()
    this.isRunning = false

    this.createAdapter()
    this.setupEventHandlers()
  }

  createAdapter() {
    const AdapterClass = this.getAdapterClass(this.config.terminal.type)
    this.adapter = new AdapterClass(this.config.terminal)
  }

  getAdapterClass(terminalType) {
    switch (terminalType) {
      case "mock":
        return require("./adapters/MockAdapter")
      case "generic_serial":
        return require("./adapters/GenericSerialAdapter")
      case "ingenico":
        return require("./adapters/IngenicoAdapter")
      case "verifone":
        return require("./adapters/VerifoneAdapter")
      default:
        throw new Error(`Unsupported terminal type: ${terminalType}`)
    }
  }

  setupEventHandlers() {
    this.adapter.on("payment_result", (result) => {
      this.handlePaymentResult(result)
    })

    this.adapter.on("status_change", (status) => {
      this.handleStatusChange(status)
    })

    this.adapter.on("error", (error) => {
      console.error("Terminal adapter error:", error)
    })
  }

  async start() {
    try {
      console.log("Connecting to terminal...")
      await this.adapter.connect()

      console.log("Starting heartbeat...")
      this.heartbeat.start()

      this.isRunning = true
      console.log("Terminal Bridge started successfully")
    } catch (error) {
      console.error("Failed to start Terminal Bridge:", error)
      throw error
    }
  }

  async stop() {
    try {
      this.isRunning = false

      console.log("Stopping heartbeat...")
      this.heartbeat.stop()

      console.log("Cancelling pending payments...")
      await this.cancelAllPendingPayments()

      console.log("Disconnecting from terminal...")
      await this.adapter.disconnect()

      console.log("Terminal Bridge stopped")
    } catch (error) {
      console.error("Error stopping Terminal Bridge:", error)
    }
  }

  async initiatePayment(transactionId, amount, timeout = 120) {
    if (this.pendingPayments.has(transactionId)) {
      throw new Error(`Payment with transaction ID ${transactionId} already in progress`)
    }

    // Add to pending payments
    this.pendingPayments.set(transactionId, {
      transaction_id: transactionId,
      amount: amount,
      status: "pending",
      started_at: new Date(),
      timeout: timeout,
    })

    // Set timeout
    const timeoutId = setTimeout(() => {
      this.handlePaymentTimeout(transactionId)
    }, timeout * 1000)

    this.pendingPayments.get(transactionId).timeout_id = timeoutId

    try {
      // Initiate payment on terminal
      const result = await this.adapter.initiatePayment(amount, transactionId)

      return {
        transaction_id: transactionId,
        status: "initiated",
        message: "Payment initiated on terminal",
        timeout_seconds: timeout,
      }
    } catch (error) {
      // Remove from pending payments on error
      this.pendingPayments.delete(transactionId)
      clearTimeout(timeoutId)
      throw error
    }
  }

  async cancelPayment(transactionId) {
    const payment = this.pendingPayments.get(transactionId)

    if (!payment) {
      throw new Error(`No pending payment found for transaction ID ${transactionId}`)
    }

    try {
      // Cancel on terminal
      await this.adapter.cancelPayment(transactionId)

      // Clear timeout
      if (payment.timeout_id) {
        clearTimeout(payment.timeout_id)
      }

      // Remove from pending
      this.pendingPayments.delete(transactionId)

      // Send callback to API
      await this.sendPaymentCallback({
        transaction_id: transactionId,
        status: "cancelled",
        message: "Payment cancelled by user",
        timestamp: new Date().toISOString(),
      })

      return {
        transaction_id: transactionId,
        status: "cancelled",
        message: "Payment cancelled successfully",
      }
    } catch (error) {
      console.error("Error cancelling payment:", error)
      throw error
    }
  }

  async handlePaymentResult(result) {
    const { transaction_id } = result
    const payment = this.pendingPayments.get(transaction_id)

    if (!payment) {
      console.warn(`Received payment result for unknown transaction: ${transaction_id}`)
      return
    }

    // Clear timeout
    if (payment.timeout_id) {
      clearTimeout(payment.timeout_id)
    }

    // Remove from pending
    this.pendingPayments.delete(transaction_id)

    // Send callback to API
    await this.sendPaymentCallback({
      ...result,
      timestamp: new Date().toISOString(),
    })
  }

  async handlePaymentTimeout(transactionId) {
    console.log(`Payment timeout for transaction: ${transactionId}`)

    const payment = this.pendingPayments.get(transactionId)
    if (!payment) return

    try {
      // Try to cancel on terminal
      await this.adapter.cancelPayment(transactionId)
    } catch (error) {
      console.error("Error cancelling timed out payment:", error)
    }

    // Remove from pending
    this.pendingPayments.delete(transactionId)

    // Send timeout callback
    await this.sendPaymentCallback({
      transaction_id: transactionId,
      status: "timeout",
      error_message: "Payment timed out",
      timestamp: new Date().toISOString(),
    })
  }

  async cancelAllPendingPayments() {
    const pendingIds = Array.from(this.pendingPayments.keys())

    for (const transactionId of pendingIds) {
      try {
        await this.cancelPayment(transactionId)
      } catch (error) {
        console.error(`Error cancelling payment ${transactionId}:`, error)
      }
    }
  }

  async sendPaymentCallback(data) {
    try {
      // Sign the callback data
      const signedData = this.security.signMessage(data)

      // Send to API
      await this.apiClient.sendCallback("/bridge/callback", signedData)
    } catch (error) {
      console.error("Error sending payment callback:", error)
    }
  }

  handleStatusChange(status) {
    console.log("Terminal status changed:", status)
    this.emit("status_change", status)
  }

  async getTerminalStatus() {
    return await this.adapter.getStatus()
  }

  getStatus() {
    return {
      is_running: this.isRunning,
      terminal_type: this.config.terminal.type,
      pending_payments: this.pendingPayments.size,
      adapter_status: this.adapter ? this.adapter.isConnected : false,
    }
  }

  getPendingPaymentsCount() {
    return this.pendingPayments.size
  }
}

module.exports = TerminalBridge
