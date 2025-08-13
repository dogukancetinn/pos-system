"use client"

import { useAuth } from "@/contexts/AuthContext"
import LoginPage from "@/components/LoginPage"
import POSMain from "@/components/POSMain"
import LoadingSpinner from "@/components/LoadingSpinner"

export default function HomePage() {
  const { user, loading } = useAuth()

  if (loading) {
    return <LoadingSpinner />
  }

  if (!user) {
    return <LoginPage />
  }

  return <POSMain />
}
