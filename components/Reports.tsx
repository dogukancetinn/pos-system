"use client"

import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"

interface ReportsProps {
  onClose: () => void
}

export default function Reports({ onClose }: ReportsProps) {
  return (
    <Card className="h-full">
      <CardHeader className="flex flex-row items-center justify-between">
        <CardTitle>Raporlar</CardTitle>
        <Button variant="outline" onClick={onClose}>
          Kapat
        </Button>
      </CardHeader>
      <CardContent>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <Card>
            <CardHeader>
              <CardTitle className="text-lg">Günlük Satış</CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-2xl font-bold">₺1,250.00</p>
              <p className="text-sm text-gray-600">Bugün</p>
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle className="text-lg">Toplam İşlem</CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-2xl font-bold">45</p>
              <p className="text-sm text-gray-600">Bugün</p>
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle className="text-lg">Nakit Satış</CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-2xl font-bold">₺750.00</p>
              <p className="text-sm text-gray-600">%60</p>
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle className="text-lg">Kart Satış</CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-2xl font-bold">₺500.00</p>
              <p className="text-sm text-gray-600">%40</p>
            </CardContent>
          </Card>
        </div>
      </CardContent>
    </Card>
  )
}
