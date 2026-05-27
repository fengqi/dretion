import { useState, useEffect } from 'react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Card, CardContent } from '@/components/ui/card'
import { Separator } from '@/components/ui/separator'
import { useToast } from '@/hooks/use-toast'
import { getSettings, updateSettings } from '@/api/client'

interface NotifyForm {
  ntfy_server: string
  ntfy_topic: string
  gotify_server: string
  gotify_token: string
  email_smtp_host: string
  email_smtp_port: string
  email_username: string
  email_password: string
  email_from: string
  email_to: string
}

const emptyNotify: NotifyForm = {
  ntfy_server: '',
  ntfy_topic: '',
  gotify_server: '',
  gotify_token: '',
  email_smtp_host: '',
  email_smtp_port: '',
  email_username: '',
  email_password: '',
  email_from: '',
  email_to: '',
}

function FormRow({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex items-start gap-3">
      <Label className="w-[120px] text-right text-sm shrink-0 pt-2">{label}</Label>
      <div className="flex-1">{children}</div>
    </div>
  )
}

export default function NotificationSettingsPage() {
  const [notify, setNotify] = useState<NotifyForm>(emptyNotify)
  const [loading, setLoading] = useState(false)
  const [initialLoading, setInitialLoading] = useState(true)
  const { toast } = useToast()

  useEffect(() => {
    ;(async () => {
      try {
        const s = await getSettings()
        const nc = s.notify_config || {}
        setNotify({
          ntfy_server: nc.ntfy?.server || '',
          ntfy_topic: nc.ntfy?.topic || '',
          gotify_server: nc.gotify?.server || '',
          gotify_token: nc.gotify?.token || '',
          email_smtp_host: nc.email?.smtp_host || '',
          email_smtp_port: nc.email?.smtp_port ? String(nc.email.smtp_port) : '',
          email_username: nc.email?.username || '',
          email_password: nc.email?.password || '',
          email_from: nc.email?.from || '',
          email_to: nc.email?.to || '',
        })
      } catch (err) {
        toast({ variant: 'destructive', title: '加载失败', description: String(err) })
      } finally {
        setInitialLoading(false)
      }
    })()
  }, [])

  const handleSave = async () => {
    setLoading(true)
    try {
      await updateSettings({
        notify_config: {
          ntfy: { server: notify.ntfy_server, topic: notify.ntfy_topic },
          gotify: { server: notify.gotify_server, token: notify.gotify_token },
          email: {
            smtp_host: notify.email_smtp_host,
            smtp_port: Number(notify.email_smtp_port) || 587,
            username: notify.email_username,
            password: notify.email_password,
            from: notify.email_from,
            to: notify.email_to,
          },
        },
      })
      toast({ title: '通知设置已保存' })
    } catch (err) {
      toast({ variant: 'destructive', title: '保存失败', description: String(err) })
    } finally {
      setLoading(false)
    }
  }

  if (initialLoading) {
    return <p className="text-muted-foreground text-sm">加载中...</p>
  }

  return (
    <div className="space-y-6">
      <h1 className="text-xl font-semibold">通知设置</h1>
      <p className="text-xs text-muted-foreground -mt-4">
        通知推送功能暂未实现，配置将保留供后续版本使用。
      </p>

      <Card>
        <CardContent className="space-y-6 pt-6">
          {/* ntfy */}
          <div className="space-y-3">
            <h3 className="text-sm font-medium">ntfy</h3>
            <FormRow label="服务器">
              <Input
                value={notify.ntfy_server}
                onChange={(e) => setNotify({ ...notify, ntfy_server: e.target.value })}
                placeholder="https://ntfy.sh"
              />
            </FormRow>
            <FormRow label="Topic">
              <Input
                value={notify.ntfy_topic}
                onChange={(e) => setNotify({ ...notify, ntfy_topic: e.target.value })}
                placeholder="mytopic"
              />
            </FormRow>
          </div>

          <Separator />

          {/* Gotify */}
          <div className="space-y-3">
            <h3 className="text-sm font-medium">Gotify</h3>
            <FormRow label="服务器">
              <Input
                value={notify.gotify_server}
                onChange={(e) => setNotify({ ...notify, gotify_server: e.target.value })}
                placeholder="https://gotify.example.com"
              />
            </FormRow>
            <FormRow label="Token">
              <Input
                type="password"
                value={notify.gotify_token}
                onChange={(e) => setNotify({ ...notify, gotify_token: e.target.value })}
                placeholder="App Token"
              />
            </FormRow>
          </div>

          <Separator />

          {/* Email */}
          <div className="space-y-3">
            <h3 className="text-sm font-medium">Email (SMTP)</h3>
            <FormRow label="SMTP 主机">
              <Input
                value={notify.email_smtp_host}
                onChange={(e) => setNotify({ ...notify, email_smtp_host: e.target.value })}
                placeholder="smtp.example.com"
              />
            </FormRow>
            <FormRow label="端口">
              <Input
                value={notify.email_smtp_port}
                onChange={(e) => setNotify({ ...notify, email_smtp_port: e.target.value })}
                placeholder="587"
              />
            </FormRow>
            <FormRow label="用户名">
              <Input
                value={notify.email_username}
                onChange={(e) => setNotify({ ...notify, email_username: e.target.value })}
                placeholder="user@example.com"
              />
            </FormRow>
            <FormRow label="密码">
              <Input
                type="password"
                value={notify.email_password}
                onChange={(e) => setNotify({ ...notify, email_password: e.target.value })}
                placeholder="SMTP 密码"
              />
            </FormRow>
            <FormRow label="发件人">
              <Input
                value={notify.email_from}
                onChange={(e) => setNotify({ ...notify, email_from: e.target.value })}
                placeholder="noreply@example.com"
              />
            </FormRow>
            <FormRow label="收件人">
              <Input
                value={notify.email_to}
                onChange={(e) => setNotify({ ...notify, email_to: e.target.value })}
                placeholder="admin@example.com"
              />
            </FormRow>
          </div>
        </CardContent>
      </Card>

      <Separator />
      <div className="flex justify-end">
        <Button onClick={handleSave} disabled={loading}>
          {loading ? '保存中...' : '保存'}
        </Button>
      </div>
    </div>
  )
}
