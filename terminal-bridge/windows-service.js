const Service = require("node-windows").Service
const path = require("path")

// Create a new service object
const svc = new Service({
  name: "POS Terminal Bridge",
  description: "POS Terminal Bridge Service for payment processing",
  script: path.join(__dirname, "index.js"),
  nodeOptions: ["--harmony", "--max_old_space_size=4096"],
  env: [
    {
      name: "NODE_ENV",
      value: "production",
    },
    {
      name: "CONFIG_PATH",
      value: path.join(__dirname, "config", "bridge-config.json"),
    },
  ],
  workingDirectory: __dirname,
  allowServiceLogon: true,
})

// Listen for the "install" event, which indicates the process is available as a service
svc.on("install", () => {
  console.log("POS Terminal Bridge service installed successfully")
  console.log("Starting service...")
  svc.start()
})

svc.on("start", () => {
  console.log("POS Terminal Bridge service started")
})

svc.on("stop", () => {
  console.log("POS Terminal Bridge service stopped")
})

svc.on("uninstall", () => {
  console.log("POS Terminal Bridge service uninstalled")
})

svc.on("error", (err) => {
  console.error("Service error:", err)
})

// Handle command line arguments
const command = process.argv[2]

switch (command) {
  case "install":
    console.log("Installing POS Terminal Bridge service...")
    svc.install()
    break

  case "uninstall":
    console.log("Uninstalling POS Terminal Bridge service...")
    svc.uninstall()
    break

  case "start":
    console.log("Starting POS Terminal Bridge service...")
    svc.start()
    break

  case "stop":
    console.log("Stopping POS Terminal Bridge service...")
    svc.stop()
    break

  case "restart":
    console.log("Restarting POS Terminal Bridge service...")
    svc.restart()
    break

  default:
    console.log("Usage: node windows-service.js [install|uninstall|start|stop|restart]")
    console.log("")
    console.log("Commands:")
    console.log("  install    - Install the service")
    console.log("  uninstall  - Uninstall the service")
    console.log("  start      - Start the service")
    console.log("  stop       - Stop the service")
    console.log("  restart    - Restart the service")
    break
}
