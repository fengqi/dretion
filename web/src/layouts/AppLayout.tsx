import { NavLink, Outlet, useNavigate } from 'react-router-dom'
import { Toaster } from '@/components/ui/toaster'

export default function AppLayout() {
  const navigate = useNavigate()

  const handleLogout = () => {
    localStorage.removeItem('dretion_token')
    navigate('/login')
  }

  const linkClass = ({ isActive }: { isActive: boolean }) =>
    `text-sm transition-colors ${isActive ? 'text-foreground font-medium' : 'text-muted-foreground hover:text-foreground'}`

  return (
    <div className="min-h-screen bg-background">
      <nav className="h-14 border-b bg-background flex items-center justify-between px-6 sticky top-0 z-50">
        <span className="text-lg font-semibold tracking-tight">dretion</span>
        <div className="flex items-center gap-6">
          <NavLink to="/" end className={linkClass}>
            仪表盘
          </NavLink>
          <NavLink to="/settings" className={linkClass}>
            基本设置
          </NavLink>
          <NavLink to="/settings/notify" className={linkClass}>
            通知设置
          </NavLink>
          <button onClick={handleLogout} className="text-sm text-muted-foreground hover:text-foreground transition-colors">
            退出
          </button>
        </div>
      </nav>
      <main className="max-w-[1200px] mx-auto px-6 py-8">
        <Outlet />
      </main>
      <Toaster />
    </div>
  )
}
