"use client"

import { useCart } from "@/contexts/CartContext"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { formatCurrency } from "@/lib/utils"

interface CartProps {
  onPaymentSelect: (type: "cash" | "card" | "credit_card") => void
}

export default function Cart({ onPaymentSelect }: CartProps) {
  const { items, updateQuantity, removeItem, subtotal, taxAmount, discountAmount, total, itemCount } = useCart()

  if (items.length === 0) {
    return (
      <Card className="h-full">
        <CardHeader>
          <CardTitle>Sepet</CardTitle>
        </CardHeader>
        <CardContent className="flex items-center justify-center h-64">
          <div className="text-center text-gray-500">
            <p className="text-lg mb-2">Sepet boş</p>
            <p className="text-sm">Ürün eklemek için barkod okutun</p>
          </div>
        </CardContent>
      </Card>
    )
  }

  return (
    <Card className="h-full flex flex-col">
      <CardHeader>
        <CardTitle className="flex items-center justify-between">
          <span>Sepet ({itemCount} ürün)</span>
          <Button variant="outline" size="sm" onClick={() => window.location.reload()}>
            Temizle
          </Button>
        </CardTitle>
      </CardHeader>

      <CardContent className="flex-1 flex flex-col space-y-4">
        <div className="flex-1 overflow-y-auto space-y-2">
          {items.map((item) => (
            <div key={item.id} className="flex items-center space-x-3 p-3 bg-gray-50 rounded-lg">
              <div className="flex-1 min-w-0">
                <p className="font-medium text-sm truncate">{item.title}</p>
                <p className="text-xs text-gray-500">
                  {item.sku} • {formatCurrency(item.price)}
                </p>
              </div>

              <div className="flex items-center space-x-2">
                <Button
                  variant="outline"
                  size="sm"
                  onClick={() => updateQuantity(item.product_id, item.quantity - 1)}
                  className="w-8 h-8 p-0"
                >
                  -
                </Button>

                <Input
                  type="number"
                  value={item.quantity}
                  onChange={(e) => updateQuantity(item.product_id, Number.parseInt(e.target.value) || 1)}
                  className="w-16 text-center"
                  min="1"
                />

                <Button
                  variant="outline"
                  size="sm"
                  onClick={() => updateQuantity(item.product_id, item.quantity + 1)}
                  className="w-8 h-8 p-0"
                >
                  +
                </Button>

                <Button
                  variant="destructive"
                  size="sm"
                  onClick={() => removeItem(item.product_id)}
                  className="w-8 h-8 p-0"
                >
                  ×
                </Button>
              </div>

              <div className="text-right min-w-0">
                <p className="font-medium text-sm">{formatCurrency(item.price * item.quantity)}</p>
              </div>
            </div>
          ))}
        </div>

        <div className="border-t pt-4 space-y-2">
          <div className="flex justify-between text-sm">
            <span>Ara Toplam:</span>
            <span>{formatCurrency(subtotal)}</span>
          </div>
          {discountAmount > 0 && (
            <div className="flex justify-between text-sm text-green-600">
              <span>İndirim:</span>
              <span>-{formatCurrency(discountAmount)}</span>
            </div>
          )}
          <div className="flex justify-between text-sm">
            <span>KDV (%18):</span>
            <span>{formatCurrency(taxAmount)}</span>
          </div>
          <div className="flex justify-between text-lg font-bold border-t pt-2">
            <span>TOPLAM:</span>
            <span>{formatCurrency(total)}</span>
          </div>
        </div>

        <div className="space-y-2">
          <h3 className="font-medium text-gray-900">Ödeme Seçenekleri</h3>
          <div className="grid grid-cols-3 gap-2">
            <Button onClick={() => onPaymentSelect("cash")} className="flex flex-col items-center py-3 h-auto">
              <span className="text-lg mb-1">💵</span>
              <span className="text-xs">NAKİT</span>
              <span className="text-xs opacity-75">F1</span>
            </Button>

            <Button
              onClick={() => onPaymentSelect("card")}
              className="flex flex-col items-center py-3 h-auto"
              variant="outline"
            >
              <span className="text-lg mb-1">💳</span>
              <span className="text-xs">POS KART</span>
              <span className="text-xs opacity-75">F2</span>
            </Button>

            <Button
              onClick={() => onPaymentSelect("credit_card")}
              className="flex flex-col items-center py-3 h-auto"
              variant="outline"
            >
              <span className="text-lg mb-1">💳</span>
              <span className="text-xs">KREDİ KART</span>
              <span className="text-xs opacity-75">F3</span>
            </Button>
          </div>
        </div>
      </CardContent>
    </Card>
  )
}
