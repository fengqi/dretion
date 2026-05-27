import { Routes, Route } from 'react-router-dom'
import AuthGuard from '@/components/AuthGuard'
import AppLayout from '@/layouts/AppLayout'
import LoginPage from '@/pages/LoginPage'
import DashboardPage from '@/pages/DashboardPage'
import SoftwareFormPage from '@/pages/SoftwareFormPage'
import SettingsPage from '@/pages/SettingsPage'
import NotificationSettingsPage from '@/pages/NotificationSettingsPage'
import VersionHistoryPage from '@/pages/VersionHistoryPage'

export default function AppRoutes() {
  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />
      <Route element={<AuthGuard />}>
        <Route element={<AppLayout />}>
          <Route path="/" element={<DashboardPage />} />
          <Route path="/settings" element={<SettingsPage />} />
          <Route path="/settings/notify" element={<NotificationSettingsPage />} />
          <Route path="/software/new" element={<SoftwareFormPage />} />
          <Route path="/software/:id/edit" element={<SoftwareFormPage />} />
          <Route path="/software/:id/history" element={<VersionHistoryPage />} />
        </Route>
      </Route>
    </Routes>
  )
}
