import { useState, useEffect } from 'react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Card, CardContent } from '@/components/ui/card'
import { Separator } from '@/components/ui/separator'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import { useToast } from '@/hooks/use-toast'
import { getSettings, updateSettings } from '@/api/client'

function FormRow({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-col gap-1.5 md:flex-row md:items-start md:gap-3">
      <Label className="text-sm shrink-0 md:w-[140px] md:text-right md:pt-2">{label}</Label>
      <div className="flex-1">{children}</div>
    </div>
  )
}

const intervalOptions = [
  { value: '1440', label: '1 天' },
  { value: '4320', label: '3 天' },
  { value: '10080', label: '1 周' },
  { value: '21600', label: '15 天' },
]

const cacheOptions = [
  { value: '1', label: '1 分钟' },
  { value: '60', label: '1 小时' },
  { value: '720', label: '12 小时' },
  { value: '1440', label: '24 小时' },
]

const timeoutOptions = [
  { value: '10', label: '10 秒' },
  { value: '30', label: '30 秒' },
  { value: '60', label: '60 秒' },
  { value: '120', label: '120 秒' },
]

const retryOptions = [
  { value: '0', label: '不重试' },
  { value: '1', label: '1 次' },
  { value: '2', label: '2 次' },
  { value: '3', label: '3 次' },
  { value: '5', label: '5 次' },
]

export default function SettingsPage() {
  const [githubToken, setGithubToken] = useState('')
  const [checkInterval, setCheckInterval] = useState('1440')
  const [checkCache, setCheckCache] = useState('10')
  const [pageSize, setPageSize] = useState('10')
  const [httpTimeout, setHttpTimeout] = useState('30')
  const [httpRetry, setHttpRetry] = useState('0')
  const [notifyChannel, setNotifyChannel] = useState('')
  const [agentEndpoint, setAgentEndpoint] = useState('')
  const [agentReportFrequency, setAgentReportFrequency] = useState('weekly')
  const [loading, setLoading] = useState(false)
  const [initialLoading, setInitialLoading] = useState(true)
  const { toast } = useToast()

  useEffect(() => {
    ;(async () => {
      try {
        const s = await getSettings()
        setGithubToken(s.github_token || '')
        setCheckInterval(String(s.check_interval_minutes || 1440))
        setCheckCache(String(s.check_cache_minutes || 10))
        setPageSize(String(s.page_size || 10))
        setHttpTimeout(String(s.http_timeout_seconds || 30))
        setHttpRetry(String(s.http_retry_count ?? 0))
        setNotifyChannel(s.notify_channel || 'none')
        setAgentEndpoint(s.agent_endpoint || '')
        setAgentReportFrequency(s.agent_report_frequency || 'weekly')
      } catch (err) {
        toast({ variant: 'destructive', title: '加载设置失败', description: String(err) })
      } finally {
        setInitialLoading(false)
      }
    })()
  }, [])

  const handleSave = async () => {
    setLoading(true)
    try {
      await updateSettings({
        github_token: githubToken,
        check_interval_minutes: Number(checkInterval),
        check_cache_minutes: Number(checkCache),
        page_size: Number(pageSize),
        http_timeout_seconds: Number(httpTimeout),
        http_retry_count: Number(httpRetry),
        notify_channel: notifyChannel === 'none' ? '' : notifyChannel,
        agent_endpoint: agentEndpoint,
        agent_report_frequency: agentReportFrequency,
      })
      toast({ title: '设置已保存' })
    } catch (err) {
      toast({ variant: 'destructive', title: '保存失败', description: String(err) })
    } finally {
      setLoading(false)
    }
  }

  if (initialLoading) {
    return <p className="text-muted-foreground text-sm">加载中...</p>
  }

  const pageSizeOptions = [
  { value: '5', label: '5 条' },
  { value: '10', label: '10 条' },
  { value: '20', label: '20 条' },
  { value: '50', label: '50 条' },
]

  const frequencyOptions = [
  { value: 'daily', label: '每天' },
  { value: 'weekly', label: '每周' },
  { value: 'monthly', label: '每月' },
]

return (
    <div className="space-y-6">
      <h1 className="text-lg md:text-xl font-semibold">基本设置</h1>

      <Card>
        <CardContent className="space-y-4 pt-6">
          <FormRow label="GitHub Token">
            <Input
              type="password"
              value={githubToken}
              onChange={(e) => setGithubToken(e.target.value)}
              placeholder="ghp_xxxxxxxxxxxx"
            />
          </FormRow>
          <FormRow label="自动检测间隔">
            <Select value={checkInterval} onValueChange={setCheckInterval}>
              <SelectTrigger className="w-[180px]">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {intervalOptions.map((opt) => (
                  <SelectItem key={opt.value} value={opt.value}>{opt.label}</SelectItem>
                ))}
              </SelectContent>
            </Select>
          </FormRow>
          <FormRow label="检测缓存时间">
            <Select value={checkCache} onValueChange={setCheckCache}>
              <SelectTrigger className="w-[180px]">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {cacheOptions.map((opt) => (
                  <SelectItem key={opt.value} value={opt.value}>{opt.label}</SelectItem>
                ))}
              </SelectContent>
            </Select>
            <span className="text-xs text-muted-foreground ml-0 md:ml-3">
              距离上次检查未超过该时间则跳过
            </span>
          </FormRow>
          <FormRow label="请求超时">
            <Select value={httpTimeout} onValueChange={setHttpTimeout}>
              <SelectTrigger className="w-[180px]">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {timeoutOptions.map((opt) => (
                  <SelectItem key={opt.value} value={opt.value}>{opt.label}</SelectItem>
                ))}
              </SelectContent>
            </Select>
            <span className="text-xs text-muted-foreground ml-0 md:ml-3">
              版本检测与通知推送的 HTTP 超时时间
            </span>
          </FormRow>
          <FormRow label="请求重试次数">
            <Select value={httpRetry} onValueChange={setHttpRetry}>
              <SelectTrigger className="w-[180px]">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {retryOptions.map((opt) => (
                  <SelectItem key={opt.value} value={opt.value}>{opt.label}</SelectItem>
                ))}
              </SelectContent>
            </Select>
            <span className="text-xs text-muted-foreground ml-0 md:ml-3">
              仅网络错误（连接失败、超时）时重试
            </span>
          </FormRow>
          <FormRow label="每页条数">
            <Select value={pageSize} onValueChange={setPageSize}>
              <SelectTrigger className="w-[180px]">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {pageSizeOptions.map((opt) => (
                  <SelectItem key={opt.value} value={opt.value}>{opt.label}</SelectItem>
                ))}
              </SelectContent>
            </Select>
          </FormRow>
          <FormRow label="通知渠道">
            <Select value={notifyChannel} onValueChange={setNotifyChannel}>
              <SelectTrigger className="w-[180px]">
                <SelectValue placeholder="不通知" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="none">不通知</SelectItem>
                <SelectItem value="ntfy">ntfy</SelectItem>
                <SelectItem value="gotify">Gotify</SelectItem>
                <SelectItem value="bark">Bark</SelectItem>
                <SelectItem value="serverchan3">Server酱³</SelectItem>
              </SelectContent>
            </Select>
          </FormRow>
          <FormRow label="Agent 上报地址">
            <Input
              value={agentEndpoint}
              onChange={(e) => setAgentEndpoint(e.target.value)}
              placeholder="https://dretion.example.com"
            />
          </FormRow>
          <FormRow label="Agent 上报频率">
            <Select value={agentReportFrequency} onValueChange={setAgentReportFrequency}>
              <SelectTrigger className="w-[180px]">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {frequencyOptions.map((opt) => (
                  <SelectItem key={opt.value} value={opt.value}>{opt.label}</SelectItem>
                ))}
              </SelectContent>
            </Select>
          </FormRow>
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
