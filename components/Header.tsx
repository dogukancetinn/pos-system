"use client"

import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"

interface HeaderProps {
  user: any
  onLogout: () => void
  isOnline: boolean
  activeView: string
  onViewChange: (view: any) => void
}

export default function Header({ user, onLogout, isOnline, activeView, onViewChange }: HeaderProps) {
  return (
    <header className="bg-white shadow-sm border-b">
      <div className="container mx-auto px-4 py-3">
        <div className="flex items-center justify-between">
          <div className="flex items-center space-x-4">
            <h1 className="text-xl font-bold text-gray-900">POS Sistemi</h1>
            <Badge variant={isOnline ? "default" : "destructive"}>{isOnline ? "Çevrimiçi" : "Çevrimdışı"}</Badge>
          </div>

          <nav className="flex items-center space-x-2">
            <Button variant={activeView === "pos" ? "default" : "ghost"} onClick={() => onViewChange("pos")}>
              Satış
            </Button>
            <Button variant={activeView === "history" ? "default" : "ghost"} onClick={() => onViewChange("history")}>
              Geçmiş
            </Button>
            <Button variant={activeView === "reports" ? "default" : "ghost"} onClick={() => onViewChange("reports")}>
              Raporlar
            </Button>
            {user?.role === "admin" && (
              <Button
                variant={activeView === "settings" ? "default" : "ghost"}
                onClick={() => onViewChange("settings")}
              >
                Ayarlar
              </Button>
            )}
          </nav>

          <div className="flex items-center space-x-4">
            <div className="text-sm text-gray-600">
              <span className="font-medium">{user?.full_name}</span>
              <span className="text-gray-400 ml-2">({user?.role})</span>
            </div>
            <Button variant="outline" onClick={onLogout}>
              Çıkış
            </Button>
          </div>
        </div>
      </div>
    </header>
  )
}
