const MockAdapter = require("../src/adapters/MockAdapter")
const { describe, beforeEach, afterEach, test, expect } = require("@jest/globals")

describe("MockAdapter", () => {
  let adapter

  beforeEach(() => {
    adapter = new MockAdapter({
      mock_responses: {
        default_success_rate: 1.0, // Always succeed for tests
      },
    })
  })

  afterEach(async () => {
    if (adapter.isConnected) {
      await adapter.disconnect()
    }
  })

  test("should connect successfully", async () => {
    const result = await adapter.connect()
    expect(result.success).toBe(true)
    expect(adapter.isConnected).toBe(true)
  })

  test("should initiate payment", async () => {
    await adapter.connect()

    const paymentPromise = new Promise((resolve) => {
      adapter.once("payment_result", resolve)
    })

    const result = await adapter.initiatePayment(100.5, "TEST_TXN_001")
    expect(result.success).toBe(true)

    const paymentResult = await paymentPromise
    expect(paymentResult.transaction_id).toBe("TEST_TXN_001")
    expect(paymentResult.status).toBe("success")
    expect(paymentResult.amount).toBe(100.5)
  })

  test("should cancel payment", async () => {
    await adapter.connect()

    // Start payment
    await adapter.initiatePayment(50.0, "TEST_TXN_002")

    // Cancel immediately
    const cancelResult = await adapter.cancelPayment("TEST_TXN_002")
    expect(cancelResult.success).toBe(true)
  })

  test("should get status", async () => {
    await adapter.connect()

    const status = await adapter.getStatus()
    expect(status.is_connected).toBe(true)
    expect(status.terminal_model).toBe("Mock Terminal v1.0")
  })
})
