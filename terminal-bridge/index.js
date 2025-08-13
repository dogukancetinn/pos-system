const express = require("express")
const cors = require("cors")
const crypto = require("crypto")
const fs = require("fs")
const path = require("path")

const TerminalBridge = require("./src/TerminalBridge")
const config = require("./config/bridge-config.json")

// Initialize bridge
const bridge = new TerminalBridge(config)

// Express app for bridge API
const app = express()
app.use(cors())
app.use(express.json())

// Health check endpoint
app.get("/health", (req, res) => {
  res.json({
    status: "ok",
    uptime: process.uptime(),
    bridge_status: bridge.getStatus(),
    timestamp: new Date().toISOString(),
  })
})

// Payment initiation endpoint
app.post("/payment/initiate", async (req, res) => {
  try {
    const { transaction_id, amount, timeout = 120 } = req.body

    if (!transaction_id || !amount) {
      return res.status(400).json({
        success: false,
        error: "transaction_id and amount are required",
      })
    }

    const result = await bridge.initiatePayment(transaction_id, amount, timeout)

    res.json({
      success: true,
      data: result,
    })
  } catch (error) {
    console.error("Payment initiation error:", error)
    res.status(500).json({
      success: false,
      error: error.message,
    })
  }
})

// Payment cancellation endpoint
app.post("/payment/cancel", async (req, res) => {
  try {
    const { transaction_id } = req.body

    if (!transaction_id) {
      return res.status(400).json({
        success: false,
        error: "transaction_id is required",
      })
    }

    const result = await bridge.cancelPayment(transaction_id)

    res.json({
      success: true,
      data: result,
    })
  } catch (error) {
    console.error("Payment cancellation error:", error)
    res.status(500).json({
      success: false,
      error: error.message,
    })
  }
})

// Terminal status endpoint
app.get("/status", async (req, res) => {
  try {
    const status = await bridge.getTerminalStatus()

    res.json({
      success: true,
      data: {
        terminal_status: status,
        bridge_uptime: process.uptime(),
        pending_payments: bridge.getPendingPaymentsCount(),
      },
    })
  } catch (error) {
    console.error("Status check error:", error)
    res.status(500).json({
      success: false,
      error: error.message,
    })
  }
})

// Start the bridge service
async function startService() {
  try {
    console.log("Starting Terminal Bridge Service...")

    // Initialize bridge
    await bridge.start()

    // Start HTTP server
    const port = config.bridge.port || 3001
    app.listen(port, () => {
      console.log(`Terminal Bridge API listening on port ${port}`)
    })

    console.log("Terminal Bridge Service started successfully")
  } catch (error) {
    console.error("Failed to start Terminal Bridge Service:", error)
    process.exit(1)
  }
}

// Graceful shutdown
process.on("SIGINT", async () => {
  console.log("Shutting down Terminal Bridge Service...")
  await bridge.stop()
  process.exit(0)
})

process.on("SIGTERM", async () => {
  console.log("Shutting down Terminal Bridge Service...")
  await bridge.stop()
  process.exit(0)
})

// Start the service
startService()
