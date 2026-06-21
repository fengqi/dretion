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
    <div className="min-h-screen bg-muted">
      <nav className="h-14 border-b bg-background sticky top-0 z-50">
        <div className="max-w-[1200px] mx-auto px-3 md:px-6 h-full flex items-center justify-between">
          <NavLink to="/" className="flex items-center gap-2 text-base md:text-lg font-semibold tracking-tight hover:opacity-80 transition-opacity">
            <img src="/favicon.svg" alt="dretion" className="h-5 w-5 md:h-6 md:w-6" />
            dretion
          </NavLink>
          <div className="flex items-center gap-3 md:gap-6">
            <NavLink to="/" end className={linkClass}>
              首页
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
        </div>
      </nav>
      <main className="max-w-[1200px] mx-auto px-3 md:px-6 py-4 md:py-6">
        <div className="bg-background rounded-lg p-4 md:p-6">
          <Outlet />
        </div>
      </main>
      <Toaster />
    </div>
  )
}
