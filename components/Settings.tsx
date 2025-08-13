"use client"

import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"

interface SettingsProps {
  onClose: () => void
}

export default function Settings({ onClose }: SettingsProps) {
  return (
    <Card className="h-full">
      <CardHeader className="flex flex-row items-center justify-between">
        <CardTitle>Ayarlar</CardTitle>
        <Button variant="outline" onClick={onClose}>
          Kapat
        </Button>
      </CardHeader>
      <CardContent>
        <div className="space-y-6">
          <div>
            <h3 className="text-lg font-medium mb-4">WooCommerce Ayarları</h3>
            <div className="space-y-2 text-sm">
              <p>
                <strong>Site URL:</strong> https://your-site.com
              </p>
              <p>
                <strong>Durum:</strong> <span className="text-green-600">Bağlı</span>
              </p>
              <p>
                <strong>Son Sync:</strong> 2 dakika önce
              </p>
            </div>
          </div>

          <div>
            <h3 className="text-lg font-medium mb-4">Terminal Ayarları</h3>
            <div className="space-y-2 text-sm">
              <p>
                <strong>Terminal:</strong> TERM001
              </p>
              <p>
                <strong>Durum:</strong> <span className="text-yellow-600">Çevrimdışı</span>
              </p>
              <p>
                <strong>Bağlantı:</strong> COM1 (9600 baud)
              </p>
            </div>
          </div>

          <div>
            <h3 className="text-lg font-medium mb-4">Sistem Bilgileri</h3>
            <div className="space-y-2 text-sm">
              <p>
                <strong>Versiyon:</strong> 1.0.0
              </p>
              <p>
                <strong>Veritabanı:</strong> MySQL 8.0
              </p>
              <p>
                <strong>Son Güncelleme:</strong> Bugün
              </p>
            </div>
          </div>
        </div>
      </CardContent>
    </Card>
  )
}
