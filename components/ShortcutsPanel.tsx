"use client"

import { Button } from "@/components/ui/button"

interface ShortcutsPanelProps {
  onNewSale: () => void
  onHistory: () => void
  onReports: () => void
  onSettings: () => void
}

export default function ShortcutsPanel({ onNewSale, onHistory, onReports, onSettings }: ShortcutsPanelProps) {
  return (
    <div className="bg-white border-t shadow-sm">
      <div className="container mx-auto px-4 py-3">
        <div className="flex items-center justify-center space-x-4">
          <Button variant="outline" size="sm" onClick={onNewSale}>
            <span className="mr-2">F5</span>
            Yeni Satış
          </Button>
          <Button variant="outline" size="sm" onClick={onHistory}>
            <span className="mr-2">F7</span>
            Geçmiş
          </Button>
          <Button variant="outline" size="sm" onClick={onReports}>
            <span className="mr-2">F8</span>
            Raporlar
          </Button>
          <Button variant="outline" size="sm" onClick={onSettings}>
            <span className="mr-2">F12</span>
            Ayarlar
          </Button>
        </div>
      </div>
    </div>
  )
}
