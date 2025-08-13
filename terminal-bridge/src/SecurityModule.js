const crypto = require("crypto")

class SecurityModule {
  constructor(config) {
    this.secretKey = config.secret_key
    this.algorithm = config.algorithm || "sha256"
    this.timeWindow = config.time_window || 300 // 5 minutes
  }

  signMessage(payload) {
    const timestamp = Math.floor(Date.now() / 1000)
    const message = JSON.stringify(payload) + timestamp

    const signature = crypto.createHmac(this.algorithm, this.secretKey).update(message).digest("hex")

    return {
      payload,
      timestamp,
      signature,
    }
  }

  verifyMessage(signedMessage) {
    const { payload, timestamp, signature } = signedMessage
    const currentTime = Math.floor(Date.now() / 1000)

    // Check time window
    if (currentTime - timestamp > this.timeWindow) {
      return { valid: false, error: "Message expired" }
    }

    // Verify signature
    const message = JSON.stringify(payload) + timestamp
    const expectedSignature = crypto.createHmac(this.algorithm, this.secretKey).update(message).digest("hex")

    const isValid = crypto.timingSafeEqual(Buffer.from(signature, "hex"), Buffer.from(expectedSignature, "hex"))

    return { valid: isValid }
  }

  generateSecretKey() {
    return crypto.randomBytes(32).toString("hex")
  }
}

module.exports = SecurityModule
