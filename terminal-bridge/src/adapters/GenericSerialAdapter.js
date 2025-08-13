const BaseAdapter = require("./BaseAdapter")
const { SerialPort } = require("serialport")
const { ReadlineParser } = require("@serialport/parser-readline")

class GenericSerialAdapter extends BaseAdapter {
  constructor(config) {
    super(config)
    this.port = null
    this.parser = null
    this.messageQueue = []
    this.waitingForResponse = false
  }

  async connect() {
    try {
      console.log(`Connecting to serial port: ${this.config.connection.port}`)

      this.port = new SerialPort({
        path: this.config.connection.port,
        baudRate: this.config.connection.baud_rate || 9600,
        dataBits: this.config.connection.data_bits || 8,
        parity: this.config.connection.parity || "none",
        stopBits: this.config.connection.stop_bits || 1,
      })

      this.parser = this.port.pipe(new ReadlineParser({ delimiter: "\r\n" }))

      this.setupEventHandlers()

      // Test connection
      await this.sendCommand("STATUS")

      this.isConnected = true
      this.lastHeartbeat = new Date()

      console.log("Serial terminal connected successfully")
      this.emitStatusChange({ status: "connected", timestamp: new Date() })

      return { success: true }
    } catch (error) {
      console.error("Serial connection error:", error)
      throw error
    }
  }

  async disconnect() {
    if (this.port && this.port.isOpen) {
      await new Promise((resolve) => {
        this.port.close(resolve)
      })
    }

    this.isConnected = false
    console.log("Serial terminal disconnected")
    this.emitStatusChange({ status: "disconnected", timestamp: new Date() })

    return { success: true }
  }

  setupEventHandlers() {
    this.parser.on("data", (data) => {
      this.handleSerialData(data.toString().trim())
    })

    this.port.on("error", (error) => {
      console.error("Serial port error:", error)
      this.emitError(error)
    })

    this.port.on("close", () => {
      console.log("Serial port closed")
      this.isConnected = false
      this.emitStatusChange({ status: "disconnected", timestamp: new Date() })
    })
  }

  async initiatePayment(amount, transactionId) {
    const command = this.buildPaymentCommand(amount, transactionId)
    return await this.sendCommand(command)
  }

  async cancelPayment(transactionId) {
    const command = this.buildCancelCommand(transactionId)
    return await this.sendCommand(command)
  }

  async getStatus() {
    try {
      await this.sendCommand("STATUS")
      return {
        is_connected: this.isConnected,
        last_heartbeat: this.lastHeartbeat,
        port: this.config.connection.port,
        baud_rate: this.config.connection.baud_rate,
      }
    } catch (error) {
      return {
        is_connected: false,
        error: error.message,
      }
    }
  }

  buildPaymentCommand(amount, transactionId) {
    const STX = "\x02"
    const ETX = "\x03"
    const amountCents = this.formatAmount(amount)

    return `${STX}PAY|${transactionId}|${amountCents}${ETX}`
  }

  buildCancelCommand(transactionId) {
    const STX = "\x02"
    const ETX = "\x03"

    return `${STX}CANCEL|${transactionId}${ETX}`
  }

  async sendCommand(command) {
    return new Promise((resolve, reject) => {
      if (!this.port || !this.port.isOpen) {
        reject(new Error("Serial port not open"))
        return
      }

      this.port.write(command, (error) => {
        if (error) {
          reject(error)
        } else {
          resolve({ success: true, command })
        }
      })
    })
  }

  handleSerialData(data) {
    console.log("Serial data received:", data)

    try {
      const parsed = this.parseTerminalMessage(data)

      if (parsed.type === "PAYMENT_RESULT") {
        this.emitPaymentResult({
          transaction_id: parsed.transaction_id,
          status: parsed.status,
          provider_payment_id: parsed.provider_payment_id,
          approval_code: parsed.approval_code,
          masked_card: parsed.masked_card,
          card_type: parsed.card_type,
          error_code: parsed.error_code,
          error_message: parsed.error_message,
        })
      } else if (parsed.type === "STATUS") {
        this.lastHeartbeat = new Date()
        this.emitStatusChange({
          status: parsed.status,
          timestamp: new Date(),
        })
      }
    } catch (error) {
      console.error("Error parsing serial data:", error)
    }
  }

  parseTerminalMessage(message) {
    // Remove STX and ETX characters
    const cleaned = message.replace(/[\x02\x03]/g, "")
    const parts = cleaned.split("|")

    if (parts[0] === "PAY_OK") {
      return {
        type: "PAYMENT_RESULT",
        status: "success",
        transaction_id: parts[1],
        provider_payment_id: parts[2],
        approval_code: parts[3],
        masked_card: parts[4],
        card_type: parts[5],
      }
    } else if (parts[0] === "PAY_FAIL") {
      return {
        type: "PAYMENT_RESULT",
        status: "failed",
        transaction_id: parts[1],
        error_code: parts[2],
        error_message: parts[3],
      }
    } else if (parts[0] === "STATUS_OK") {
      return {
        type: "STATUS",
        status: "ready",
        pending_transactions: Number.parseInt(parts[1]) || 0,
      }
    }

    return { type: "UNKNOWN", raw: message }
  }
}

module.exports = GenericSerialAdapter
