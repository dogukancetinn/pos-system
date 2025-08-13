const axios = require("axios")

class APIClient {
  constructor(config) {
    this.config = config
    this.baseURL = config.base_url
    this.timeout = config.timeout || 30000

    this.client = axios.create({
      baseURL: this.baseURL,
      timeout: this.timeout,
      headers: {
        "Content-Type": "application/json",
        "User-Agent": "Terminal-Bridge/1.0",
      },
    })
  }

  async sendCallback(endpoint, data) {
    try {
      console.log(`Sending callback to ${endpoint}:`, data)

      const response = await this.client.post(endpoint, data)

      console.log("Callback sent successfully:", response.data)
      return response.data
    } catch (error) {
      console.error("Error sending callback:", error.message)

      if (error.response) {
        console.error("Response status:", error.response.status)
        console.error("Response data:", error.response.data)
      }

      throw error
    }
  }

  async sendHeartbeat(data) {
    try {
      const response = await this.client.post("/bridge/heartbeat", data)
      return response.data
    } catch (error) {
      console.error("Heartbeat error:", error.message)
      throw error
    }
  }

  async getTerminalConfig(terminalId) {
    try {
      const response = await this.client.get(`/terminals/${terminalId}`)
      return response.data
    } catch (error) {
      console.error("Error getting terminal config:", error.message)
      throw error
    }
  }
}

module.exports = APIClient
