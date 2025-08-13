"use client"

import type React from "react"
import { createContext, useContext, useState, useCallback } from "react"

interface CartItem {
  id: number
  product_id: number
  title: string
  sku: string
  gtin: string
  price: number
  cost: number
  quantity: number
  tax_rate: number
  discount_amount: number
}

interface CartContextType {
  items: CartItem[]
  addItem: (product: any, quantity?: number) => void
  updateQuantity: (productId: number, quantity: number) => void
  removeItem: (productId: number) => void
  clearCart: () => void
  subtotal: number
  taxAmount: number
  discountAmount: number
  total: number
  itemCount: number
}

const CartContext = createContext<CartContextType | undefined>(undefined)

export function CartProvider({ children }: { children: React.ReactNode }) {
  const [items, setItems] = useState<CartItem[]>([])

  const addItem = useCallback((product: any, quantity = 1) => {
    setItems((prevItems) => {
      const existingItem = prevItems.find((item) => item.product_id === product.id)

      if (existingItem) {
        return prevItems.map((item) =>
          item.product_id === product.id ? { ...item, quantity: item.quantity + quantity } : item,
        )
      }

      return [
        ...prevItems,
        {
          id: Date.now(),
          product_id: product.id,
          title: product.title,
          sku: product.sku,
          gtin: product.gtin,
          price: product.price,
          cost: product.cost || 0,
          quantity,
          tax_rate: product.tax_rate || 18,
          discount_amount: 0,
        },
      ]
    })
  }, [])

  const updateQuantity = useCallback((productId: number, quantity: number) => {
    if (quantity <= 0) {
      removeItem(productId)
      return
    }

    setItems((prevItems) => prevItems.map((item) => (item.product_id === productId ? { ...item, quantity } : item)))
  }, [])

  const removeItem = useCallback((productId: number) => {
    setItems((prevItems) => prevItems.filter((item) => item.product_id !== productId))
  }, [])

  const clearCart = useCallback(() => {
    setItems([])
  }, [])

  // Calculations
  const subtotal = items.reduce((sum, item) => sum + item.price * item.quantity, 0)
  const discountAmount = items.reduce((sum, item) => sum + item.discount_amount, 0)
  const taxAmount = items.reduce((sum, item) => {
    const lineTotal = item.price * item.quantity - item.discount_amount
    return sum + (lineTotal * item.tax_rate) / 100
  }, 0)
  const total = subtotal + taxAmount - discountAmount
  const itemCount = items.reduce((sum, item) => sum + item.quantity, 0)

  return (
    <CartContext.Provider
      value={{
        items,
        addItem,
        updateQuantity,
        removeItem,
        clearCart,
        subtotal,
        taxAmount,
        discountAmount,
        total,
        itemCount,
      }}
    >
      {children}
    </CartContext.Provider>
  )
}

export function useCart() {
  const context = useContext(CartContext)
  if (context === undefined) {
    throw new Error("useCart must be used within a CartProvider")
  }
  return context
}
