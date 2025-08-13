#!/bin/bash

echo "POS Terminal Bridge Installation"
echo "================================"

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo "Node.js bulunamadı. Lütfen Node.js kurun:"
    echo "https://nodejs.org/"
    exit 1
fi

echo "Node.js bulundu, kurulum başlıyor..."

# Install npm dependencies
echo "NPM paketleri yükleniyor..."
npm install
if [ $? -ne 0 ]; then
    echo "NPM paket yükleme hatası!"
    exit 1
fi

# Create logs directory
mkdir -p logs

# Copy config file if it doesn't exist
if [ ! -f "config/bridge-config.json" ]; then
    echo "Konfigürasyon dosyası oluşturuluyor..."
    cp "config/bridge-config.example.json" "config/bridge-config.json"
    echo "UYARI: config/bridge-config.json dosyasını düzenleyin!"
fi

# Create systemd service file (Linux)
if command -v systemctl &> /dev/null; then
    echo "Systemd servisi oluşturuluyor..."
    
    cat > /tmp/pos-terminal-bridge.service << EOF
[Unit]
Description=POS Terminal Bridge Service
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=$(pwd)
ExecStart=/usr/bin/node index.js
Restart=always
RestartSec=10
Environment=NODE_ENV=production

[Install]
WantedBy=multi-user.target
EOF

    sudo mv /tmp/pos-terminal-bridge.service /etc/systemd/system/
    sudo systemctl daemon-reload
    sudo systemctl enable pos-terminal-bridge
    sudo systemctl start pos-terminal-bridge
    
    echo "Systemd servisi kuruldu ve başlatıldı"
else
    echo "Systemd bulunamadı. Manuel başlatma gerekli."
fi

echo
echo "================================"
echo "Kurulum tamamlandı!"
echo "================================"
echo
echo "Terminal Bridge servisi hazır."
echo
echo "Servis yönetimi (Linux):"
echo "- Başlat: sudo systemctl start pos-terminal-bridge"
echo "- Durdur: sudo systemctl stop pos-terminal-bridge"
echo "- Durum: sudo systemctl status pos-terminal-bridge"
echo
echo "Manuel başlatma:"
echo "- Başlat: npm start"
echo "- Geliştirme: npm run dev"
echo
echo "Konfigürasyon: config/bridge-config.json"
echo "Loglar: journalctl -u pos-terminal-bridge -f"
echo
