"use client"

import { useState, useEffect } from "react"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { formatCurrency } from "@/lib/utils"

interface SalesHistoryProps {
  onClose: () => void
}

export default function SalesHistory({ onClose }: SalesHistoryProps) {
  const [sales, setSales] = useState([])
  const [loading, setLoading] = useState(true)
  const [dateFrom, setDateFrom] = useState(new Date().toISOString().split("T")[0])
  const [dateTo, setDateTo] = useState(new Date().toISOString().split("T")[0])

  useEffect(() => {
    fetchSales()
  }, [dateFrom, dateTo])

  const fetchSales = async () => {
    setLoading(true)
    try {
      const response = await fetch(`/api/sales?date_from=${dateFrom}&date_to=${dateTo}`, {
        headers: {
          Authorization: `Bearer ${localStorage.getItem("pos_token")}`,
        },
      })
      const data = await response.json()
      if (data.success) {
        setSales(data.data.sales || [])
      }
    } catch (error) {
      console.error("Error fetching sales:", error)
    } finally {
      setLoading(false)
    }
  }

  return (
    <Card className="h-full">
      <CardHeader className="flex flex-row items-center justify-between">
        <CardTitle>Satış Geçmişi</CardTitle>
        <Button variant="outline" onClick={onClose}>
          Kapat
        </Button>
      </CardHeader>
      <CardContent className="space-y-4">
        <div className="flex space-x-4">
          <div>
            <label className="block text-sm font-medium mb-1">Başlangıç:</label>
            <Input type="date" value={dateFrom} onChange={(e) => setDateFrom(e.target.value)} />
          </div>
          <div>
            <label className="block text-sm font-medium mb-1">Bitiş:</label>
            <Input type="date" value={dateTo} onChange={(e) => setDateTo(e.target.value)} />
          </div>
        </div>

        {loading ? (
          <div className="text-center py-8">Yükleniyor...</div>
        ) : (
          <div className="space-y-2">
            {sales.length === 0 ? (
              <div className="text-center py-8 text-gray-500">Seçilen tarih aralığında satış bulunamadı</div>
            ) : (
              sales.map((sale: any) => (
                <div key={sale.id} className="p-3 bg-gray-50 rounded-lg">
                  <div className="flex justify-between items-start">
                    <div>
                      <p className="font-medium">{sale.sale_number}</p>
                      <p className="text-sm text-gray-600">{new Date(sale.created_at).toLocaleString("tr-TR")}</p>
                    </div>
                    <div className="text-right">
                      <p className="font-medium">{formatCurrency(sale.total_amount)}</p>
                      <p className="text-sm text-gray-600">{sale.payment_status}</p>
                    </div>
                  </div>
                </div>
              ))
            )}
          </div>
        )}
      </CardContent>
    </Card>
  )
}
