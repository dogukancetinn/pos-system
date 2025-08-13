"use client"

import { useState } from "react"
import { useAuth } from "@/contexts/AuthContext"
import { useCart } from "@/contexts/CartContext"
import { useOffline } from "@/contexts/OfflineContext"
import Header from "./Header"
import ProductSearch from "./ProductSearch"
import Cart from "./Cart"
import PaymentModal from "./PaymentModal"
import ShortcutsPanel from "./ShortcutsPanel"
import SalesHistory from "./SalesHistory"
import Reports from "./Reports"
import Settings from "./Settings"
import { useKeyboardShortcuts } from "@/hooks/useKeyboardShortcuts"

type ActiveView = "pos" | "history" | "reports" | "settings"

export default function POSMain() {
  const [activeView, setActiveView] = useState<ActiveView>("pos")
  const [paymentModal, setPaymentModal] = useState<{
    isOpen: boolean
    type: "cash" | "card" | "credit_card" | null
  }>({ isOpen: false, type: null })

  const { user, logout } = useAuth()
  const { items, total, clearCart } = useCart()
  const { isOnline } = useOffline()

  const handlePaymentSelect = (type: "cash" | "card" | "credit_card") => {
    if (items.length === 0) {
      alert("Sepette ürün bulunmuyor")
      return
    }

    if (!isOnline && type !== "cash") {
      alert("Çevrimdışı modda sadece nakit ödeme yapılabilir")
      return
    }

    setPaymentModal({ isOpen: true, type })
  }

  const handlePaymentComplete = () => {
    setPaymentModal({ isOpen: false, type: null })
    clearCart()
    // Show success message or print receipt
  }

  const shortcuts = {
    onCashPayment: () => handlePaymentSelect("cash"),
    onCardPayment: () => handlePaymentSelect("card"),
    onCreditPayment: () => handlePaymentSelect("credit_card"),
    onNewSale: () => {
      clearCart()
      setActiveView("pos")
    },
    onShowHistory: () => setActiveView("history"),
    onShowReports: () => setActiveView("reports"),
    onSettings: () => setActiveView("settings"),
    onCancel: () => {
      if (paymentModal.isOpen) {
        setPaymentModal({ isOpen: false, type: null })
      } else if (activeView !== "pos") {
        setActiveView("pos")
      }
    },
  }

  useKeyboardShortcuts(shortcuts)

  const renderActiveView = () => {
    switch (activeView) {
      case "history":
        return <SalesHistory onClose={() => setActiveView("pos")} />
      case "reports":
        return <Reports onClose={() => setActiveView("pos")} />
      case "settings":
        return <Settings onClose={() => setActiveView("pos")} />
      default:
        return (
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 h-full">
            <ProductSearch />
            <Cart onPaymentSelect={handlePaymentSelect} />
          </div>
        )
    }
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <Header user={user} onLogout={logout} isOnline={isOnline} activeView={activeView} onViewChange={setActiveView} />

      <main className="container mx-auto px-4 py-6 h-[calc(100vh-140px)]">{renderActiveView()}</main>

      {activeView === "pos" && (
        <ShortcutsPanel
          onNewSale={() => clearCart()}
          onHistory={() => setActiveView("history")}
          onReports={() => setActiveView("reports")}
          onSettings={() => setActiveView("settings")}
        />
      )}

      {paymentModal.isOpen && paymentModal.type && (
        <PaymentModal
          type={paymentModal.type}
          total={total}
          onComplete={handlePaymentComplete}
          onCancel={() => setPaymentModal({ isOpen: false, type: null })}
        />
      )}
    </div>
  )
}
