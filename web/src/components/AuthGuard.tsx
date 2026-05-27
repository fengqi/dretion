import { Navigate, Outlet } from 'react-router-dom'

export default function AuthGuard() {
  const token = localStorage.getItem('dretion_token')
  if (!token) {
    return <Navigate to="/login" replace />
  }
  return <Outlet />
}
