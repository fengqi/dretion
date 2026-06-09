import { useState, useEffect } from 'react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Card, CardContent } from '@/components/ui/card'
import { Separator } from '@/components/ui/separator'
import { useToast } from '@/hooks/use-toast'
import { getSettings, updateSettings } from '@/api/client'
import { Plus, X } from 'lucide-react'

interface NotifyForm {
  ntfy_server: string
  ntfy_topic: string
  gotify_server: string
  gotify_token: string
  bark_server: string
  bark_device_keys: string[]
  serverchan3_uid: string
  serverchan3_sendkey: string
}

const emptyNotify: NotifyForm = {
  ntfy_server: '',
  ntfy_topic: '',
  gotify_server: '',
  gotify_token: '',
  bark_server: '',
  bark_device_keys: [''],
  serverchan3_uid: '',
  serverchan3_sendkey: '',
}

function FormRow({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-col gap-1.5 md:flex-row md:items-start md:gap-3">
      <Label className="text-sm shrink-0 md:w-[120px] md:text-right md:pt-2">{label}</Label>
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
          bark_server: nc.bark?.server || '',
          bark_device_keys: nc.bark?.device_keys?.length ? nc.bark.device_keys : [''],
          serverchan3_uid: nc.serverchan3?.uid || '',
          serverchan3_sendkey: nc.serverchan3?.sendkey || '',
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
      const notify_config: Record<string, unknown> = {}
      if (notify.ntfy_topic) {
        notify_config.ntfy = { server: notify.ntfy_server || 'https://ntfy.sh', topic: notify.ntfy_topic }
      }
      if (notify.gotify_server && notify.gotify_token) {
        notify_config.gotify = { server: notify.gotify_server, token: notify.gotify_token }
      }
      const filteredKeys = notify.bark_device_keys.map((s) => s.trim()).filter(Boolean)
      if (filteredKeys.length > 0) {
        notify_config.bark = {
          server: notify.bark_server || 'https://api.day.app',
          device_keys: filteredKeys,
        }
      }
      if (notify.serverchan3_uid && notify.serverchan3_sendkey) {
        notify_config.serverchan3 = { uid: notify.serverchan3_uid, sendkey: notify.serverchan3_sendkey }
      }
      await updateSettings({ notify_config })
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
      <h1 className="text-lg md:text-xl font-semibold">通知设置</h1>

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

          {/* Bark */}
          <div className="space-y-3">
            <h3 className="text-sm font-medium">Bark</h3>
            <p className="text-xs text-muted-foreground">支持批量推送</p>
            <FormRow label="服务器">
              <Input
                value={notify.bark_server}
                onChange={(e) => setNotify({ ...notify, bark_server: e.target.value })}
                placeholder="https://api.day.app（留空使用默认）"
              />
            </FormRow>
            <FormRow label="Device Keys">
              <div className="space-y-2 w-full">
                {notify.bark_device_keys.map((key, i) => (
                  <div key={i} className="flex gap-2 items-center">
                    <Input
                      value={key}
                      onChange={(e) => {
                        const next = [...notify.bark_device_keys]
                        next[i] = e.target.value
                        setNotify({ ...notify, bark_device_keys: next })
                      }}
                      placeholder="Device Key"
                    />
                    <Button
                      type="button"
                      variant="ghost"
                      size="icon"
                      className="shrink-0 h-9 w-9"
                      onClick={() => {
                        const next = notify.bark_device_keys.filter((_, j) => j !== i)
                        setNotify({ ...notify, bark_device_keys: next.length ? next : [''] })
                      }}
                    >
                      <X className="h-4 w-4" />
                    </Button>
                  </div>
                ))}
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  onClick={() => setNotify({ ...notify, bark_device_keys: [...notify.bark_device_keys, ''] })}
                >
                  <Plus className="h-4 w-4 mr-1" /> 添加
                </Button>
              </div>
            </FormRow>
          </div>

          <Separator />

          {/* Server酱3 */}
          <div className="space-y-3">
            <h3 className="text-sm font-medium">Server酱³</h3>
            <FormRow label="UID">
              <Input
                value={notify.serverchan3_uid}
                onChange={(e) => setNotify({ ...notify, serverchan3_uid: e.target.value })}
                placeholder="uid"
              />
            </FormRow>
            <FormRow label="SendKey">
              <Input
                type="password"
                value={notify.serverchan3_sendkey}
                onChange={(e) => setNotify({ ...notify, serverchan3_sendkey: e.target.value })}
                placeholder="SCUxxxxx..."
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
