"use client"

import { useEffect } from "react"

interface ShortcutHandlers {
  onCashPayment?: () => void
  onCardPayment?: () => void
  onCreditPayment?: () => void
  onApplyDiscount?: () => void
  onNewSale?: () => void
  onCancelSale?: () => void
  onShowHistory?: () => void
  onShowReports?: () => void
  onProductSearch?: () => void
  onSettings?: () => void
  onToggleFullscreen?: () => void
  onHelp?: () => void
  onCancel?: () => void
  onConfirm?: () => void
  onRemoveItem?: () => void
}

export function useKeyboardShortcuts(handlers: ShortcutHandlers) {
  useEffect(() => {
    const handleKeyDown = (event: KeyboardEvent) => {
      // Don't trigger shortcuts when typing in inputs
      if (event.target instanceof HTMLInputElement || event.target instanceof HTMLTextAreaElement) {
        return
      }

      const shortcuts: Record<string, () => void> = {
        F1: () => handlers.onCashPayment?.(),
        F2: () => handlers.onCardPayment?.(),
        F3: () => handlers.onCreditPayment?.(),
        F4: () => handlers.onApplyDiscount?.(),
        F5: () => handlers.onNewSale?.(),
        F6: () => handlers.onCancelSale?.(),
        F7: () => handlers.onShowHistory?.(),
        F8: () => handlers.onShowReports?.(),
        F9: () => handlers.onProductSearch?.(),
        F10: () => handlers.onSettings?.(),
        F11: () => handlers.onToggleFullscreen?.(),
        F12: () => handlers.onHelp?.(),
        Escape: () => handlers.onCancel?.(),
        Enter: () => handlers.onConfirm?.(),
        Delete: () => handlers.onRemoveItem?.(),
      }

      const handler = shortcuts[event.key]
      if (handler) {
        event.preventDefault()
        handler()
      }
    }

    document.addEventListener("keydown", handleKeyDown)
    return () => document.removeEventListener("keydown", handleKeyDown)
  }, [handlers])
}
