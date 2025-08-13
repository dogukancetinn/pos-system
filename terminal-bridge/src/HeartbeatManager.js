class HeartbeatManager {
  constructor(bridge, config) {
    this.bridge = bridge
    this.config = config
    this.interval = null
    this.heartbeatFrequency = config.heartbeat_frequency || 30000 // 30 seconds
    this.missedHeartbeats = 0
    this.maxMissedHeartbeats = config.max_missed_heartbeats || 3
  }

  start() {
    this.interval = setInterval(() => {
      this.sendHeartbeat()
    }, this.heartbeatFrequency)

    console.log(`Heartbeat started (${this.heartbeatFrequency}ms interval)`)
  }

  stop() {
    if (this.interval) {
      clearInterval(this.interval)
      this.interval = null
      console.log("Heartbeat stopped")
    }
  }

  async sendHeartbeat() {
    try {
      const status = await this.bridge.getTerminalStatus()

      const heartbeatData = {
        terminal_id: this.config.terminal_id || 1,
        status: status,
        bridge_uptime: process.uptime(),
        pending_payments: this.bridge.getPendingPaymentsCount(),
        timestamp: new Date().toISOString(),
      }

      await this.bridge.apiClient.sendHeartbeat(heartbeatData)

      this.missedHeartbeats = 0
      console.log("Heartbeat sent successfully")
    } catch (error) {
      this.missedHeartbeats++
      console.error(`Heartbeat failed (${this.missedHeartbeats}/${this.maxMissedHeartbeats}):`, error.message)

      if (this.missedHeartbeats >= this.maxMissedHeartbeats) {
        this.handleConnectionLoss()
      }
    }
  }

  handleConnectionLoss() {
    console.error("Connection lost - too many missed heartbeats")

    // Emit connection loss event
    this.bridge.emit("connection_lost")

    // Try to reconnect terminal
    this.reconnectTerminal()

    // Cancel pending payments
    this.bridge.cancelAllPendingPayments()
  }

  async reconnectTerminal() {
    console.log("Attempting to reconnect terminal...")

    try {
      await this.bridge.adapter.disconnect()
      await new Promise((resolve) => setTimeout(resolve, 5000)) // Wait 5 seconds
      await this.bridge.adapter.connect()

      this.missedHeartbeats = 0
      console.log("Terminal reconnected successfully")
    } catch (error) {
      console.error("Terminal reconnection failed:", error)

      // Try again in 30 seconds
      setTimeout(() => {
        this.reconnectTerminal()
      }, 30000)
    }
  }
}

module.exports = HeartbeatManager
