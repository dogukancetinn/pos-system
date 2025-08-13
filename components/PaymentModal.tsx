"use client"

import { useState, useEffect } from "react"
import { useCart } from "@/contexts/CartContext"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { formatCurrency } from "@/lib/utils"

interface PaymentModalProps {
  type: "cash" | "card" | "credit_card"
  total: number
  onComplete: () => void
  onCancel: () => void
}

export default function PaymentModal({ type, total, onComplete, onCancel }: PaymentModalProps) {
  const [cashReceived, setCashReceived] = useState("")
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState("")
  const [cardStatus, setCardStatus] = useState<"waiting" | "processing" | "success" | "failed">("waiting")

  const { items } = useCart()

  useEffect(() => {
    if (type !== "cash") {
      // Simulate card payment process
      setCardStatus("waiting")
      setTimeout(() => {
        setCardStatus("processing")
        setTimeout(() => {
          setCardStatus("success")
          setTimeout(() => {
            handlePaymentComplete()
          }, 1000)
        }, 3000)
      }, 2000)
    }
  }, [type])

  const handlePaymentComplete = async () => {
    setLoading(true)
    setError("")

    try {
      const paymentData = {
        idempotency_key: `payment_${Date.now()}_${Math.random()}`,
        sale_id: null, // Will be created in the process
        payment_type: type,
        amount: total,
        items: items.map((item) => ({
          product_id: item.product_id,
          quantity: item.quantity,
          unit_price: item.price,
          unit_cost: item.cost,
          tax_rate: item.tax_rate,
          discount_amount: item.discount_amount,
        })),
        terminal_id: 1,
        ...(type === "cash" && {
          cash_received: Number.parseFloat(cashReceived) || total,
        }),
      }

      // First create the sale
      const saleResponse = await fetch("/api/sales/create", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${localStorage.getItem("pos_token")}`,
        },
        body: JSON.stringify({
          idempotency_key: paymentData.idempotency_key,
          items: paymentData.items,
          terminal_id: paymentData.terminal_id,
          discount_amount: 0,
        }),
      })

      const saleData = await saleResponse.json()

      if (!saleData.success) {
        throw new Error(saleData.error?.message || "Satış oluşturulamadı")
      }

      // Then complete the payment
      const paymentResponse = await fetch("/api/payments/complete", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${localStorage.getItem("pos_token")}`,
        },
        body: JSON.stringify({
          idempotency_key: `payment_complete_${Date.now()}`,
          sale_id: saleData.data.sale_id,
          payment_type: type,
          amount: total,
          ...(type === "cash" && {
            cash_received: Number.parseFloat(cashReceived) || total,
          }),
        }),
      })

      const paymentResult = await paymentResponse.json()

      if (paymentResult.success) {
        onComplete()
      } else {
        throw new Error(paymentResult.error?.message || "Ödeme tamamlanamadı")
      }
    } catch (err: any) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  const change = Number.parseFloat(cashReceived) - total
  const isValidCash = Number.parseFloat(cashReceived) >= total

  if (type === "cash") {
    return (
      <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
        <Card className="w-full max-w-md">
          <CardHeader>
            <CardTitle>Nakit Ödeme</CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="text-center">
              <p className="text-2xl font-bold">{formatCurrency(total)}</p>
              <p className="text-sm text-gray-600">Ödenecek Tutar</p>
            </div>

            <div>
              <label className="block text-sm font-medium mb-2">Alınan Tutar:</label>
              <Input
                type="number"
                step="0.01"
                value={cashReceived}
                onChange={(e) => setCashReceived(e.target.value)}
                placeholder="0.00"
                autoFocus
              />
            </div>

            <div className="grid grid-cols-2 gap-2">
              {[Math.ceil(total / 10) * 10, Math.ceil(total / 50) * 50, Math.ceil(total / 100) * 100, total + 20].map(
                (amount) => (
                  <Button key={amount} variant="outline" size="sm" onClick={() => setCashReceived(amount.toString())}>
                    {formatCurrency(amount)}
                  </Button>
                ),
              )}
            </div>

            {cashReceived && (
              <div className="text-center p-3 bg-gray-50 rounded">
                <p className="text-lg font-medium">Para Üstü: {formatCurrency(Math.max(0, change))}</p>
              </div>
            )}

            {error && <div className="text-red-600 text-sm bg-red-50 p-2 rounded">{error}</div>}

            <div className="flex space-x-2">
              <Button variant="outline" onClick={onCancel} className="flex-1 bg-transparent">
                İptal (ESC)
              </Button>
              <Button onClick={handlePaymentComplete} disabled={!isValidCash || loading} className="flex-1">
                {loading ? "İşleniyor..." : "Tamamla (Enter)"}
              </Button>
            </div>
          </CardContent>
        </Card>
      </div>
    )
  }

  // Card payment modal
  const statusMessages = {
    waiting: "Kartı terminale takın veya yaklaştırın",
    processing: "Ödeme işleniyor...",
    success: "Ödeme başarılı!",
    failed: "Ödeme başarısız",
  }

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <Card className="w-full max-w-md">
        <CardHeader>
          <CardTitle>{type === "card" ? "POS Kart Ödeme" : "Kredi Kartı Ödeme"}</CardTitle>
        </CardHeader>
        <CardContent className="space-y-6">
          <div className="text-center">
            <p className="text-3xl font-bold">{formatCurrency(total)}</p>
          </div>

          <div className="text-center space-y-4">
            <div
              className={`w-16 h-16 mx-auto rounded-full flex items-center justify-center ${
                cardStatus === "success" ? "bg-green-100" : cardStatus === "failed" ? "bg-red-100" : "bg-blue-100"
              }`}
            >
              {cardStatus === "waiting" && <div className="animate-pulse text-2xl">💳</div>}
              {cardStatus === "processing" && <div className="animate-spin text-2xl">⟳</div>}
              {cardStatus === "success" && <div className="text-2xl text-green-600">✓</div>}
              {cardStatus === "failed" && <div className="text-2xl text-red-600">✗</div>}
            </div>

            <p className="text-lg">{statusMessages[cardStatus]}</p>

            {cardStatus === "waiting" && <div className="text-sm text-gray-500">Kalan süre: 2:00</div>}
          </div>

          {error && <div className="text-red-600 text-sm bg-red-50 p-2 rounded">{error}</div>}

          <div className="flex space-x-2">
            <Button
              variant="outline"
              onClick={onCancel}
              className="flex-1 bg-transparent"
              disabled={cardStatus === "processing"}
            >
              İptal
            </Button>
            {cardStatus === "failed" && (
              <Button onClick={() => setCardStatus("waiting")} className="flex-1">
                Tekrar Dene
              </Button>
            )}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
