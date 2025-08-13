const BaseAdapter = require("./BaseAdapter")

class MockAdapter extends BaseAdapter {
  constructor(config) {
    super(config)
    this.mockResponses = config.mock_responses || {}
    this.pendingTransactions = new Map()
  }

  async connect() {
    console.log("Mock terminal: Simulating connection...")
    await this.delay(1000)

    this.isConnected = true
    this.lastHeartbeat = new Date()

    console.log("Mock terminal: Connected successfully")
    this.emitStatusChange({ status: "connected", timestamp: new Date() })

    return { success: true }
  }

  async disconnect() {
    console.log("Mock terminal: Disconnecting...")

    this.isConnected = false
    this.pendingTransactions.clear()

    console.log("Mock terminal: Disconnected")
    this.emitStatusChange({ status: "disconnected", timestamp: new Date() })

    return { success: true }
  }

  async initiatePayment(amount, transactionId) {
    console.log(`Mock terminal: Initiating payment - Amount: ${amount}, TXN: ${transactionId}`)

    if (!this.isConnected) {
      throw new Error("Terminal not connected")
    }

    // Store pending transaction
    this.pendingTransactions.set(transactionId, {
      amount,
      started_at: new Date(),
    })

    // Simulate payment process
    setTimeout(() => {
      this.simulatePaymentProcess(transactionId, amount)
    }, 2000) // 2 second delay before processing

    return {
      success: true,
      message: "Mock payment initiated",
    }
  }

  async cancelPayment(transactionId) {
    console.log(`Mock terminal: Cancelling payment - TXN: ${transactionId}`)

    if (this.pendingTransactions.has(transactionId)) {
      this.pendingTransactions.delete(transactionId)

      this.emitPaymentResult({
        transaction_id: transactionId,
        status: "cancelled",
        message: "Payment cancelled by user",
      })
    }

    return {
      success: true,
      message: "Mock payment cancelled",
    }
  }

  async getStatus() {
    return {
      is_connected: this.isConnected,
      last_heartbeat: this.lastHeartbeat,
      pending_transactions: this.pendingTransactions.size,
      terminal_model: "Mock Terminal v1.0",
      firmware_version: "1.0.0",
    }
  }

  simulatePaymentProcess(transactionId, amount) {
    if (!this.pendingTransactions.has(transactionId)) {
      return // Transaction was cancelled
    }

    // Get mock response or generate random result
    const mockResult = this.mockResponses[transactionId] || this.generateMockResult()

    // Remove from pending
    this.pendingTransactions.delete(transactionId)

    // Emit result
    this.emitPaymentResult({
      transaction_id: transactionId,
      status: mockResult.status,
      amount: amount,
      ...mockResult,
    })
  }

  generateMockResult() {
    const isSuccess = Math.random() > 0.1 // 90% success rate

    if (isSuccess) {
      return {
        status: "success",
        provider_payment_id: `MOCK${Date.now()}`,
        approval_code: `APPR${Math.floor(Math.random() * 999999)
          .toString()
          .padStart(6, "0")}`,
        masked_card: `****${Math.floor(Math.random() * 9999)
          .toString()
          .padStart(4, "0")}`,
        card_type: this.getRandomCardType(),
      }
    } else {
      return {
        status: "failed",
        error_code: this.getRandomErrorCode(),
        error_message: this.getRandomErrorMessage(),
      }
    }
  }

  getRandomCardType() {
    const types = ["Visa", "MasterCard", "Troy", "American Express"]
    return types[Math.floor(Math.random() * types.length)]
  }

  getRandomErrorCode() {
    const codes = ["05", "14", "51", "54", "61", "65"]
    return codes[Math.floor(Math.random() * codes.length)]
  }

  getRandomErrorMessage() {
    const messages = [
      "Kart reddedildi",
      "Yetersiz bakiye",
      "Geçersiz kart",
      "Kart süresi dolmuş",
      "İşlem limiti aşıldı",
      "Kart bloke",
    ]
    return messages[Math.floor(Math.random() * messages.length)]
  }
}

module.exports = MockAdapter
