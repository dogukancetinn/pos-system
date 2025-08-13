const EventEmitter = require("events")

class BaseAdapter extends EventEmitter {
  constructor(config) {
    super()
    this.config = config
    this.isConnected = false
    this.lastHeartbeat = null
  }

  // Abstract methods - must be implemented by subclasses
  async connect() {
    throw new Error("connect() method must be implemented")
  }

  async disconnect() {
    throw new Error("disconnect() method must be implemented")
  }

  async initiatePayment(amount, transactionId) {
    throw new Error("initiatePayment() method must be implemented")
  }

  async cancelPayment(transactionId) {
    throw new Error("cancelPayment() method must be implemented")
  }

  async getStatus() {
    throw new Error("getStatus() method must be implemented")
  }

  // Common utility methods
  delay(ms) {
    return new Promise((resolve) => setTimeout(resolve, ms))
  }

  formatAmount(amount) {
    // Convert to cents for terminal
    return Math.round(amount * 100)
  }

  emitPaymentResult(result) {
    this.emit("payment_result", result)
  }

  emitStatusChange(status) {
    this.emit("status_change", status)
  }

  emitError(error) {
    this.emit("error", error)
  }
}

module.exports = BaseAdapter
