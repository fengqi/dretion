import { useState, useEffect } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Separator } from '@/components/ui/separator'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import { useToast } from '@/hooks/use-toast'
import { createSoftware, updateSoftware, getSoftware, SoftwareInput } from '@/api/client'

type CheckType = 'github_release' | 'api' | 'html_scrape'
type VersionType = 'manual' | 'api' | 'html_scrape'
type AuthType = 'none' | 'basic' | 'bearer' | 'header'

interface AuthConfig {
  type: AuthType
  username?: string
  password?: string
  token?: string
  key?: string
  value?: string
}

interface FormState {
  name: string
  website: string
  check_type: CheckType
  check_repo: string
  check_expression: string
  check_url: string
  check_method: string
  check_body: string
  check_selector: string
  check_auth: AuthConfig
  current_version_type: VersionType
  current_version_manual: string
  current_version_url: string
  current_version_method: string
  current_version_expression: string
  current_version_body: string
  current_version_selector: string
  current_version_auth: AuthConfig
}

const emptyAuth: AuthConfig = { type: 'none' }

const emptyForm: FormState = {
  name: '',
  website: '',
  check_type: 'github_release',
  check_repo: '',
  check_expression: '',
  check_url: '',
  check_method: 'GET',
  check_body: '',
  check_selector: '',
  check_auth: { ...emptyAuth },
  current_version_type: 'manual',
  current_version_manual: '',
  current_version_url: '',
  current_version_method: 'GET',
  current_version_expression: '',
  current_version_body: '',
  current_version_selector: '',
  current_version_auth: { ...emptyAuth },
}

function parseGitHubRepo(url: string): string {
  const m = url.match(/github\.com\/([^/]+\/[^/]+)/)
  return m ? m[1].replace(/\/$/, '') : ''
}

function buildCheckConfig(form: FormState): Record<string, unknown> {
  if (form.check_type === 'github_release') {
    return { repo: form.check_repo, expression: form.check_expression || undefined }
  }
  const base: Record<string, unknown> = {
    url: form.check_url,
    method: form.check_method,
    expression: form.check_expression || undefined,
  }
  if (form.check_type === 'html_scrape') {
    base.selector = form.check_selector
  }
  if (form.check_body && ['POST', 'PUT', 'PATCH'].includes(form.check_method)) {
    base.body = form.check_body
  }
  if (form.check_auth.type !== 'none') {
    base.auth = form.check_auth
  }
  return base
}

function buildCurrentVersionConfig(form: FormState): Record<string, unknown> | null {
  if (form.current_version_type === 'manual') return null
  const base: Record<string, unknown> = {
    url: form.current_version_url,
    method: form.current_version_method,
    expression: form.current_version_expression || undefined,
  }
  if (form.current_version_type === 'html_scrape') {
    base.selector = form.current_version_selector
  }
  if (form.current_version_body && ['POST', 'PUT', 'PATCH'].includes(form.current_version_method)) {
    base.body = form.current_version_body
  }
  if (form.current_version_auth.type !== 'none') {
    base.auth = form.current_version_auth
  }
  return base
}

function SegmentControl<T extends string>({
  value,
  onChange,
  options,
}: {
  value: T
  onChange: (v: T) => void
  options: { value: T; label: string }[]
}) {
  return (
    <div className="inline-flex rounded-md border overflow-hidden">
      {options.map((opt) => (
        <button
          key={opt.value}
          type="button"
          className={`px-3 py-1.5 text-sm transition-colors ${
            value === opt.value
              ? 'bg-primary text-primary-foreground'
              : 'bg-background text-muted-foreground hover:bg-accent'
          }`}
          onClick={() => onChange(opt.value)}
        >
          {opt.label}
        </button>
      ))}
    </div>
  )
}

function AuthForm({
  auth,
  onChange,
}: {
  auth: AuthConfig
  onChange: (a: AuthConfig) => void
}) {
  return (
    <div className="space-y-3 border rounded-md p-3">
      <div className="flex items-center gap-2">
        <Label className="w-[80px] text-right text-sm shrink-0">认证方式</Label>
        <SegmentControl
          value={auth.type}
          onChange={(type) => onChange({ ...auth, type })}
          options={[
            { value: 'none' as AuthType, label: '无' },
            { value: 'basic' as AuthType, label: 'Basic' },
            { value: 'bearer' as AuthType, label: 'Bearer' },
            { value: 'header' as AuthType, label: 'Header' },
          ]}
        />
      </div>

      {auth.type === 'basic' && (
        <div className="flex items-center gap-4">
          <Label className="w-[80px] text-right text-sm shrink-0">用户名</Label>
          <Input
            value={auth.username || ''}
            onChange={(e) => onChange({ ...auth, username: e.target.value })}
            className="flex-1"
          />
          <Input
            value={auth.password || ''}
            onChange={(e) => onChange({ ...auth, password: e.target.value })}
            placeholder="密码"
            type="password"
            className="flex-1"
          />
        </div>
      )}

      {auth.type === 'bearer' && (
        <div className="flex items-center gap-2">
          <Label className="w-[80px] text-right text-sm shrink-0">Token</Label>
          <Input
            value={auth.token || ''}
            onChange={(e) => onChange({ ...auth, token: e.target.value })}
            type="password"
            className="flex-1"
          />
        </div>
      )}

      {auth.type === 'header' && (
        <div className="flex items-center gap-4">
          <Label className="w-[80px] text-right text-sm shrink-0">Header</Label>
          <Input
            value={auth.key || ''}
            onChange={(e) => onChange({ ...auth, key: e.target.value })}
            placeholder="Key"
            className="flex-1"
          />
          <Input
            value={auth.value || ''}
            onChange={(e) => onChange({ ...auth, value: e.target.value })}
            placeholder="Value"
            type="password"
            className="flex-1"
          />
        </div>
      )}
    </div>
  )
}

function FormRow({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex items-start gap-3">
      <Label className="w-[120px] text-right text-sm shrink-0 pt-2">{label}</Label>
      <div className="flex-1">{children}</div>
    </div>
  )
}

export default function SoftwareFormPage() {
  const { id } = useParams<{ id: string }>()
  const isEdit = !!id
  const navigate = useNavigate()
  const { toast } = useToast()
  const [form, setForm] = useState<FormState>(emptyForm)
  const [loading, setLoading] = useState(false)
  const [initialLoading, setInitialLoading] = useState(isEdit)

  const set = (patch: Partial<FormState>) => setForm((prev) => ({ ...prev, ...patch }))

  useEffect(() => {
    if (!id) return
    ;(async () => {
      try {
        const sw = await getSoftware(Number(id))
        const config = (sw.check_config || {}) as Record<string, unknown>
        const cvConfig = (sw.current_version_config || {}) as Record<string, unknown>
        setForm({
          name: sw.name || '',
          website: sw.website || '',
          check_type: (sw.check_type as CheckType) || 'github_release',
          check_repo: (config.repo as string) || '',
          check_expression: (config.expression as string) || '',
          check_url: (config.url as string) || '',
          check_method: (config.method as string) || 'GET',
          check_body: (config.body as string) || '',
          check_selector: (config.selector as string) || '',
          check_auth: (config.auth as AuthConfig) || { ...emptyAuth },
          current_version_type: (sw.current_version_type as VersionType) || 'manual',
          current_version_manual: sw.current_version || '',
          current_version_url: (cvConfig.url as string) || '',
          current_version_method: (cvConfig.method as string) || 'GET',
          current_version_expression: (cvConfig.expression as string) || '',
          current_version_body: (cvConfig.body as string) || '',
          current_version_selector: (cvConfig.selector as string) || '',
          current_version_auth: (cvConfig.auth as AuthConfig) || { ...emptyAuth },
        })
      } catch (err) {
        toast({ variant: 'destructive', title: '加载失败', description: String(err) })
      } finally {
        setInitialLoading(false)
      }
    })()
  }, [id])

  const handleWebsiteChange = (url: string) => {
    set({ website: url })
    const repo = parseGitHubRepo(url)
    if (repo) {
      set({ check_type: 'github_release', check_repo: repo })
    }
  }

  const handleSave = async () => {
    if (!form.name.trim()) {
      toast({ variant: 'destructive', title: '名称不能为空' })
      return
    }
    if (form.check_type === 'github_release' && !form.check_repo.trim()) {
      toast({ variant: 'destructive', title: '仓库地址不能为空' })
      return
    }

    setLoading(true)
    try {
      const data: SoftwareInput = {
        name: form.name.trim(),
        website: form.website.trim() || undefined,
        check_type: form.check_type,
        check_config: buildCheckConfig(form),
        current_version: form.current_version_type === 'manual' ? form.current_version_manual.trim() : undefined,
        current_version_type: form.current_version_type,
        current_version_config: buildCurrentVersionConfig(form),
      }

      if (isEdit) {
        await updateSoftware(Number(id), data)
        toast({ title: '已保存' })
      } else {
        await createSoftware(data)
        toast({ title: '已创建' })
      }
      navigate('/')
    } catch (err) {
      toast({ variant: 'destructive', title: '保存失败', description: String(err) })
    } finally {
      setLoading(false)
    }
  }

  if (initialLoading) {
    return <p className="text-muted-foreground text-sm">加载中...</p>
  }

  const httpMethods = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'HEAD']

  return (
    <div className="space-y-6 max-w-3xl mx-auto">
      <h1 className="text-xl font-semibold">{isEdit ? '编辑软件' : '新增软件'}</h1>

      {/* Section 1: 基本信息 */}
      <Card>
        <CardHeader className="pb-4">
          <CardTitle className="text-base">基本信息</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <FormRow label="名称">
            <Input
              value={form.name}
              onChange={(e) => set({ name: e.target.value })}
              placeholder="软件名称"
              required
            />
          </FormRow>
          <FormRow label="官网">
            <Input
              value={form.website}
              onChange={(e) => handleWebsiteChange(e.target.value)}
              placeholder="https://github.com/owner/repo"
            />
          </FormRow>
        </CardContent>
      </Card>

      {/* Section 2: 最新版本检测方式 */}
      <Card>
        <CardHeader className="pb-4">
          <CardTitle className="text-base">最新版本检测方式</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <FormRow label="检测方式">
            <SegmentControl
              value={form.check_type}
              onChange={(v) => set({ check_type: v })}
              options={[
                { value: 'github_release' as CheckType, label: 'GitHub Release' },
                { value: 'api' as CheckType, label: 'HTTP API' },
                { value: 'html_scrape' as CheckType, label: 'HTML 抓取' },
              ]}
            />
          </FormRow>

          {form.check_type === 'github_release' && (
            <>
              <FormRow label="仓库地址">
                <Input
                  value={form.check_repo}
                  onChange={(e) => set({ check_repo: e.target.value })}
                  placeholder="owner/repo"
                />
              </FormRow>
              <FormRow label="表达式">
                <Input
                  value={form.check_expression}
                  onChange={(e) => set({ check_expression: e.target.value })}
                  placeholder=".tag_name"
                />
              </FormRow>
            </>
          )}

          {form.check_type === 'api' && (
            <>
              <FormRow label="API URL">
                <Input
                  value={form.check_url}
                  onChange={(e) => set({ check_url: e.target.value })}
                  placeholder="https://api.example.com/version"
                />
              </FormRow>
              <FormRow label="请求方式">
                <Select value={form.check_method} onValueChange={(v) => set({ check_method: v })}>
                  <SelectTrigger className="w-[140px]">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    {httpMethods.map((m) => (
                      <SelectItem key={m} value={m}>{m}</SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </FormRow>
              {['POST', 'PUT', 'PATCH'].includes(form.check_method) && (
                <FormRow label="Body">
                  <Input
                    value={form.check_body}
                    onChange={(e) => set({ check_body: e.target.value })}
                    placeholder='{"query": "..."}'
                  />
                </FormRow>
              )}
              <FormRow label="表达式">
                <Input
                  value={form.check_expression}
                  onChange={(e) => set({ check_expression: e.target.value })}
                  placeholder=".data.latest_version"
                />
              </FormRow>
              <FormRow label="认证">
                <AuthForm auth={form.check_auth} onChange={(a) => set({ check_auth: a })} />
              </FormRow>
            </>
          )}

          {form.check_type === 'html_scrape' && (
            <>
              <FormRow label="页面 URL">
                <Input
                  value={form.check_url}
                  onChange={(e) => set({ check_url: e.target.value })}
                  placeholder="https://example.com/download"
                />
              </FormRow>
              <FormRow label="请求方式">
                <Select value={form.check_method} onValueChange={(v) => set({ check_method: v })}>
                  <SelectTrigger className="w-[140px]">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    {httpMethods.map((m) => (
                      <SelectItem key={m} value={m}>{m}</SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </FormRow>
              <FormRow label="CSS 选择器">
                <Input
                  value={form.check_selector}
                  onChange={(e) => set({ check_selector: e.target.value })}
                  placeholder=".version > a"
                />
              </FormRow>
              <FormRow label="认证">
                <AuthForm auth={form.check_auth} onChange={(a) => set({ check_auth: a })} />
              </FormRow>
            </>
          )}
        </CardContent>
      </Card>

      {/* Section 3: 当前部署版本 */}
      <Card>
        <CardHeader className="pb-4">
          <CardTitle className="text-base">当前部署版本</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <FormRow label="版本来源">
            <SegmentControl
              value={form.current_version_type}
              onChange={(v) => set({ current_version_type: v })}
              options={[
                { value: 'manual' as VersionType, label: '手动填写' },
                { value: 'api' as VersionType, label: 'API 获取' },
                { value: 'html_scrape' as VersionType, label: 'HTML 抓取' },
              ]}
            />
          </FormRow>

          {form.current_version_type === 'manual' && (
            <FormRow label="版本号">
              <Input
                value={form.current_version_manual}
                onChange={(e) => set({ current_version_manual: e.target.value })}
                placeholder="1.0.0"
              />
            </FormRow>
          )}

          {form.current_version_type === 'api' && (
            <>
              <FormRow label="API URL">
                <Input
                  value={form.current_version_url}
                  onChange={(e) => set({ current_version_url: e.target.value })}
                  placeholder="https://api.example.com/version"
                />
              </FormRow>
              <FormRow label="请求方式">
                <Select value={form.current_version_method} onValueChange={(v) => set({ current_version_method: v })}>
                  <SelectTrigger className="w-[140px]">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    {httpMethods.map((m) => (
                      <SelectItem key={m} value={m}>{m}</SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </FormRow>
              {['POST', 'PUT', 'PATCH'].includes(form.current_version_method) && (
                <FormRow label="Body">
                  <Input
                    value={form.current_version_body}
                    onChange={(e) => set({ current_version_body: e.target.value })}
                    placeholder='{"query": "..."}'
                  />
                </FormRow>
              )}
              <FormRow label="表达式">
                <Input
                  value={form.current_version_expression}
                  onChange={(e) => set({ current_version_expression: e.target.value })}
                  placeholder=".version"
                />
              </FormRow>
              <FormRow label="认证">
                <AuthForm auth={form.current_version_auth} onChange={(a) => set({ current_version_auth: a })} />
              </FormRow>
            </>
          )}

          {form.current_version_type === 'html_scrape' && (
            <>
              <FormRow label="页面 URL">
                <Input
                  value={form.current_version_url}
                  onChange={(e) => set({ current_version_url: e.target.value })}
                  placeholder="https://example.com/status"
                />
              </FormRow>
              <FormRow label="请求方式">
                <Select value={form.current_version_method} onValueChange={(v) => set({ current_version_method: v })}>
                  <SelectTrigger className="w-[140px]">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    {httpMethods.map((m) => (
                      <SelectItem key={m} value={m}>{m}</SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </FormRow>
              <FormRow label="CSS 选择器">
                <Input
                  value={form.current_version_selector}
                  onChange={(e) => set({ current_version_selector: e.target.value })}
                  placeholder=".version"
                />
              </FormRow>
              <FormRow label="认证">
                <AuthForm auth={form.current_version_auth} onChange={(a) => set({ current_version_auth: a })} />
              </FormRow>
            </>
          )}
        </CardContent>
      </Card>

      <Separator />
      <div className="flex justify-end gap-3">
        <Button variant="outline" onClick={() => navigate('/')} disabled={loading}>
          取消
        </Button>
        <Button onClick={handleSave} disabled={loading}>
          {loading ? '保存中...' : (isEdit ? '保存' : '创建')}
        </Button>
      </div>
    </div>
  )
}
