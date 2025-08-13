"use client"

import type React from "react"

import { useState, useRef, useEffect } from "react"
import { useCart } from "@/contexts/CartContext"
import { Input } from "@/components/ui/input"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"

export default function ProductSearch() {
  const [barcode, setBarcode] = useState("")
  const [searchResults, setSearchResults] = useState([])
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState("")
  const inputRef = useRef<HTMLInputElement>(null)

  const { addItem } = useCart()

  useEffect(() => {
    // Auto-focus on barcode input
    if (inputRef.current) {
      inputRef.current.focus()
    }
  }, [])

  const searchProduct = async (searchTerm: string) => {
    if (!searchTerm.trim()) return

    setLoading(true)
    setError("")

    try {
      const response = await fetch(`/api/products/search/${encodeURIComponent(searchTerm)}`, {
        headers: {
          Authorization: `Bearer ${localStorage.getItem("pos_token")}`,
        },
      })

      const data = await response.json()

      if (data.success) {
        // Add product directly to cart
        addItem(data.data, 1)
        setBarcode("")
        setError("")

        // Refocus input for next scan
        if (inputRef.current) {
          inputRef.current.focus()
        }
      } else {
        setError(data.error?.message || "Ürün bulunamadı")
      }
    } catch (err) {
      setError("Arama sırasında hata oluştu")
    } finally {
      setLoading(false)
    }
  }

  const handleKeyPress = (e: React.KeyboardEvent) => {
    if (e.key === "Enter") {
      searchProduct(barcode)
    }
  }

  const handleManualSearch = () => {
    searchProduct(barcode)
  }

  return (
    <Card className="h-full">
      <CardHeader>
        <CardTitle className="flex items-center space-x-2">
          <span>🔍</span>
          <span>Ürün Arama</span>
        </CardTitle>
      </CardHeader>
      <CardContent className="space-y-4">
        <div className="space-y-2">
          <label htmlFor="barcode-input" className="text-sm font-medium text-gray-700">
            Barkod veya Ürün Adı
          </label>
          <div className="flex space-x-2">
            <Input
              ref={inputRef}
              id="barcode-input"
              type="text"
              value={barcode}
              onChange={(e) => setBarcode(e.target.value)}
              onKeyPress={handleKeyPress}
              placeholder="Barkod okutun veya ürün adı yazın..."
              className="flex-1"
              disabled={loading}
            />
            <Button onClick={handleManualSearch} disabled={loading || !barcode.trim()}>
              {loading ? "Arıyor..." : "Ara"}
            </Button>
          </div>
          <p className="text-xs text-gray-500">Enter tuşu ile arama yapabilir veya barkod okutabilirsiniz</p>
        </div>

        {error && <div className="bg-red-50 border border-red-200 text-red-700 px-3 py-2 rounded text-sm">{error}</div>}

        <div className="space-y-3">
          <h3 className="font-medium text-gray-900">Hızlı Erişim</h3>
          <div className="grid grid-cols-2 gap-2">
            {["Çay", "Kahve", "Su", "Ekmek", "Süt", "Bisküvi"].map((item) => (
              <Button key={item} variant="outline" size="sm" onClick={() => setBarcode(item)} className="text-xs">
                {item}
              </Button>
            ))}
          </div>
        </div>

        <div className="space-y-2">
          <h3 className="font-medium text-gray-900">Son Ürünler</h3>
          <div className="space-y-2 max-h-40 overflow-y-auto">
            {/* This would be populated with recent products */}
            <div className="text-sm text-gray-500 text-center py-4">Son kullanılan ürünler burada görünecek</div>
          </div>
        </div>
      </CardContent>
    </Card>
  )
}
