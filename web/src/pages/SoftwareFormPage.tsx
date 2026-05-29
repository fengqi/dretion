import { useState, useEffect } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Textarea } from '@/components/ui/textarea'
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
import { createSoftware, updateSoftware, getSoftware, getSettings, testAgentExtraction, checkPreview, SoftwareInput } from '@/api/client'

type CheckType = 'github_release' | 'api' | 'html_scrape'
type VersionType = 'manual' | 'api' | 'html_scrape' | 'agent'
type AuthType = 'none' | 'basic' | 'bearer' | 'header'
type ExtractMode = 'regex' | 'pipe' | 'none'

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
  check_extract_mode: ExtractMode
  check_extract_regex: string
  check_extract_pipe: string
  check_sample_output: string
  check_test_result: string
  current_version_type: VersionType
  current_version_manual: string
  current_version_url: string
  current_version_method: string
  current_version_expression: string
  current_version_body: string
  current_version_selector: string
  current_version_auth: AuthConfig
  agent_command: string
  agent_output_source: string
  agent_extract_mode: ExtractMode
  agent_extract_regex: string
  agent_extract_pipe: string
  agent_sample_output: string
  agent_test_result: string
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
  check_extract_mode: 'none',
  check_extract_regex: '',
  check_extract_pipe: '',
  check_sample_output: '',
  check_test_result: '',
  current_version_type: 'manual',
  current_version_manual: '',
  current_version_url: '',
  current_version_method: 'GET',
  current_version_expression: '',
  current_version_body: '',
  current_version_selector: '',
  current_version_auth: { ...emptyAuth },
  agent_command: '',
  agent_output_source: 'combined',
  agent_extract_mode: 'none',
  agent_extract_regex: '',
  agent_extract_pipe: '',
  agent_sample_output: '',
  agent_test_result: '',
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
  if (form.check_extract_mode !== 'none') {
    base.extract_mode = form.check_extract_mode
    if (form.check_extract_regex) base.extract_regex = form.check_extract_regex
    if (form.check_extract_pipe) base.extract_pipe = form.check_extract_pipe
  }
  return base
}

function buildCurrentVersionConfig(form: FormState): Record<string, unknown> | null {
  if (form.current_version_type === 'manual') return null
  if (form.current_version_type === 'agent') {
    const cfg: Record<string, unknown> = {
      command: form.agent_command,
      output_source: form.agent_output_source,
      extract_mode: form.agent_extract_mode,
    }
    if (form.agent_extract_regex) cfg.extract_regex = form.agent_extract_regex
    if (form.agent_extract_pipe) cfg.extract_pipe = form.agent_extract_pipe
    return cfg
  }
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
    <div className="space-y-3">
      <div className="flex items-center gap-2">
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
  const [agentEndpoint, setAgentEndpoint] = useState('')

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
          agent_command: (cvConfig.command as string) || '',
          agent_output_source: (cvConfig.output_source as string) || 'combined',
          agent_extract_mode: (cvConfig.extract_mode as ExtractMode) || 'none',
          agent_extract_regex: (cvConfig.extract_regex as string) || '',
          agent_extract_pipe: (cvConfig.extract_pipe as string) || '',
          agent_sample_output: '',
          agent_test_result: '',
          check_extract_mode: (config.extract_mode as ExtractMode) || 'none',
          check_extract_regex: (config.extract_regex as string) || '',
          check_extract_pipe: (config.extract_pipe as string) || '',
          check_sample_output: '',
          check_test_result: '',
        })
      } catch (err) {
        toast({ variant: 'destructive', title: '加载失败', description: String(err) })
      } finally {
        setInitialLoading(false)
      }
    })()
  }, [id])

  useEffect(() => {
    ;(async () => {
      try {
        const s = await getSettings()
        setAgentEndpoint(s.agent_endpoint || '')
      } catch { }
    })()
  }, [])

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

  const handleTestExtraction = async () => {
    if (!form.agent_sample_output.trim()) {
      toast({ variant: 'destructive', title: '请先填写输出示例' })
      return
    }
    if (form.agent_extract_mode === 'regex' && form.agent_extract_regex) {
      try {
        const re = new RegExp(form.agent_extract_regex)
        const m = re.exec(form.agent_sample_output)
        set({ agent_test_result: m ? (m[1] || m[0]).trim() : '(无匹配)' })
      } catch (e) {
        set({ agent_test_result: '(正则无效)' })
      }
      return
    }
    if (form.agent_extract_mode === 'none') {
      set({ agent_test_result: form.agent_sample_output.trim() })
      return
    }
    if (!id) {
      toast({ variant: 'destructive', title: '请先保存软件后再测试管道模式' })
      return
    }
    try {
      const res = await testAgentExtraction(Number(id), {
        raw_output: form.agent_sample_output,
        extract_mode: form.agent_extract_mode,
        extract_regex: form.agent_extract_regex || undefined,
        extract_pipe: form.agent_extract_pipe || undefined,
      })
      set({ agent_test_result: res.result || res.error || '(提取失败)' })
    } catch (err) {
      set({ agent_test_result: '(请求失败)' })
    }
  }

  const handleCheckTestExtraction = async () => {
    if (!form.check_url.trim()) {
      toast({ variant: 'destructive', title: '请先填写 API URL 或页面 URL' })
      return
    }
    try {
      const checkConfig: Record<string, unknown> = {
        url: form.check_url,
        method: form.check_method,
      }
      if (form.check_body) checkConfig.body = form.check_body
      if (form.check_auth.type !== 'none') checkConfig.auth = form.check_auth
      if (form.check_extract_regex) checkConfig.extract_regex = form.check_extract_regex
      if (form.check_extract_pipe) checkConfig.extract_pipe = form.check_extract_pipe

      const res = await checkPreview({
        check_type: form.check_type,
        check_config: checkConfig,
        extract_mode: form.check_extract_mode,
      })
      set({ check_sample_output: res.raw_output, check_test_result: res.result || res.error || '(提取失败)' })
    } catch (err) {
      set({ check_test_result: '(请求失败)' })
    }
  }

  const modeLabel = { regex: '正则提取', pipe: 'Shell 管道', none: '无需提取' } as const

  const buildAIPrompt = () => {
    const lines: string[] = [
      `软件: ${form.name || '(未填写)'}`,
      `官网: ${form.website || '(未设置)'}`,
    ]
    if (form.current_version_type === 'agent') {
      lines.push(
        `检测命令: ${form.agent_command || '(未设置)'}`,
        `输出来源: ${form.agent_output_source}`,
        `提取方式: ${modeLabel[form.agent_extract_mode]}`,
      )
      if (form.agent_extract_regex) lines.push(`当前正则: ${form.agent_extract_regex}`)
      if (form.agent_extract_pipe) lines.push(`当前管道: ${form.agent_extract_pipe}`)
    }
    if (form.agent_sample_output) {
      lines.push(`样本输出:`, form.agent_sample_output)
    }
    lines.push(
      '',
      '---',
      `请根据以上信息，写一个提取版本号的${form.agent_extract_mode === 'regex' ? '正则表达式' : form.agent_extract_mode === 'pipe' ? 'shell 管道命令' : '方法'}。`,
      '要求：输出纯版本号，不要多余内容。',
    )
    if (form.agent_extract_mode === 'pipe') {
      lines.push('兼容 Alpine/BusyBox shell，不使用 grep -P，只返回一行命令。')
    }
    if (form.agent_extract_mode === 'regex') {
      lines.push('只返回一行正则，不含命令前缀。')
    }
    return lines.join('\n')
  }

  const copyAIPrompt = async () => {
    try {
      await navigator.clipboard.writeText(buildAIPrompt())
      toast({ title: 'AI 提示词已复制' })
    } catch {
      toast({ variant: 'destructive', title: '复制失败' })
    }
  }

  const detectedScriptPreview = () => {
    if (form.current_version_type !== 'agent') return ''
    const cmd = form.agent_command
    const src = form.agent_output_source
    const redir = src === 'stderr' ? '2>&1 >/dev/null' : src === 'combined' ? '2>&1' : ''
    return `${cmd} ${redir}`.trim()
  }

  const installCommands = () => ({
    curl: `curl -fsSL "${agentEndpoint}/api/software/${id}/install.sh" | sh`,
    wget: `wget -qO- "${agentEndpoint}/api/software/${id}/install.sh" | sh`,
  })

  const copyInstallScript = async (cmd: string) => {
    try {
      await navigator.clipboard.writeText(cmd)
      toast({ title: '安装命令已复制' })
    } catch {
      toast({ variant: 'destructive', title: '复制失败' })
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

          {(form.check_type === 'api' || form.check_type === 'html_scrape') && (
            <>
              <FormRow label="提取方式">
                <SegmentControl
                  value={form.check_extract_mode}
                  onChange={(v) => set({ check_extract_mode: v as ExtractMode, check_test_result: '' })}
                  options={[
                    { value: 'none' as ExtractMode, label: '无需提取' },
                    { value: 'pipe' as ExtractMode, label: 'Shell 管道' },
                    { value: 'regex' as ExtractMode, label: '正则提取' },
                  ]}
                />
              </FormRow>
              {form.check_extract_mode === 'regex' && (
                <FormRow label="提取规则">
                  <Input
                    value={form.check_extract_regex}
                    onChange={(e) => set({ check_extract_regex: e.target.value })}
                    placeholder="nginx/([\d.]+)"
                  />
                </FormRow>
              )}
              {form.check_extract_mode === 'pipe' && (
                <FormRow label="提取管道">
                  <Input
                    value={form.check_extract_pipe}
                    onChange={(e) => set({ check_extract_pipe: e.target.value })}
                    placeholder="grep -oP 'nginx/\K[\d.]+'"
                  />
                </FormRow>
              )}
              <div className="border rounded-md p-4 space-y-3">
                <p className="text-sm font-medium text-muted-foreground">提取测试</p>
                <FormRow label="输出示例">
                  <Textarea
                    value={form.check_sample_output}
                    onChange={(e) => set({ check_sample_output: e.target.value, check_test_result: '' })}
                    placeholder="nginx version: nginx/1.24.0"
                    className="min-h-[60px]"
                  />
                </FormRow>
                <div className="flex items-start gap-3">
                  <Label className="w-[120px] text-right text-sm shrink-0 pt-2">提取结果</Label>
                  <div className="flex-1 flex items-center gap-3">
                    <code className="text-sm bg-muted px-2 py-1 rounded min-w-[60px]">
                      {form.check_test_result || '(等待测试)'}
                    </code>
                    <Button type="button" variant="outline" size="sm" onClick={handleCheckTestExtraction}>
                      测试提取
                    </Button>
                  </div>
                </div>
              </div>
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
                { value: 'agent' as VersionType, label: '自动上报' },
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

          {form.current_version_type === 'agent' && (
            <>
              <FormRow label="检测命令">
                <Input
                  value={form.agent_command}
                  onChange={(e) => set({ agent_command: e.target.value })}
                  placeholder="/usr/sbin/nginx -v"
                />
              </FormRow>
              <FormRow label="输出来源">
                <Select value={form.agent_output_source} onValueChange={(v) => set({ agent_output_source: v })}>
                  <SelectTrigger className="w-[140px]">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="combined">合并</SelectItem>
                    <SelectItem value="stdout">stdout</SelectItem>
                    <SelectItem value="stderr">stderr</SelectItem>
                  </SelectContent>
                </Select>
              </FormRow>
              <FormRow label="提取方式">
                <SegmentControl
                  value={form.agent_extract_mode}
                  onChange={(v) => set({ agent_extract_mode: v, agent_test_result: '' })}
                  options={[
                    { value: 'none' as ExtractMode, label: '无需提取' },
                    { value: 'pipe' as ExtractMode, label: 'Shell 管道' },
                    { value: 'regex' as ExtractMode, label: '正则提取' },
                  ]}
                />
              </FormRow>
              {form.agent_extract_mode === 'regex' && (
                <FormRow label="提取规则">
                  <Input
                    value={form.agent_extract_regex}
                    onChange={(e) => set({ agent_extract_regex: e.target.value })}
                    placeholder="nginx/([\d.]+)"
                  />
                </FormRow>
              )}
              {form.agent_extract_mode === 'pipe' && (
                <FormRow label="提取管道">
                  <Input
                    value={form.agent_extract_pipe}
                    onChange={(e) => set({ agent_extract_pipe: e.target.value })}
                    placeholder="grep -oP 'nginx/\K[\d.]+'"
                  />
                </FormRow>
              )}
              <FormRow label="检测命令预览">
                <code className="text-xs bg-muted px-2 py-1 rounded break-all">
                  {detectedScriptPreview() || '(未填写)'}
                </code>
              </FormRow>

              {/* 提取测试 */}
              <div className="border rounded-md p-4 space-y-3">
                <p className="text-sm font-medium text-muted-foreground">提取测试</p>
                <FormRow label="输出示例">
                  <Textarea
                    value={form.agent_sample_output}
                    onChange={(e) => set({ agent_sample_output: e.target.value, agent_test_result: '' })}
                    placeholder="nginx version: nginx/1.24.0"
                    className="min-h-[60px]"
                  />
                </FormRow>
                <div className="flex items-start gap-3">
                  <Label className="w-[120px] text-right text-sm shrink-0 pt-2">提取结果</Label>
                  <div className="flex-1 flex items-center gap-3">
                    <code className="text-sm bg-muted px-2 py-1 rounded min-w-[60px]">
                      {form.agent_test_result || '(等待测试)'}
                    </code>
                    <Button type="button" variant="outline" size="sm" onClick={handleTestExtraction}>
                      测试提取
                    </Button>
                  </div>
                </div>

                <FormRow label="AI 提示词">
                  <div className="relative">
                    <Button
                      type="button"
                      variant="outline"
                      size="sm"
                      className="absolute top-2 right-2 z-10"
                      onClick={copyAIPrompt}
                    >
                      复制
                    </Button>
                    <pre className="text-xs bg-muted p-3 rounded overflow-x-auto max-h-[200px] overflow-y-auto whitespace-pre-wrap pr-16">
                      {buildAIPrompt() || '(请输入软件信息后自动生成)'}
                    </pre>
                  </div>
                </FormRow>
              </div>

              {/* 安装命令 */}
              {isEdit && id && agentEndpoint && (() => {
                const cmds = installCommands()
                return (
                  <div className="border rounded-md p-4 space-y-3">
                    <p className="text-sm font-medium text-muted-foreground">安装命令（任选其一）</p>
                    {(['curl', 'wget'] as const).map(tool => (
                      <div key={tool} className="flex items-center gap-2">
                        <code className="text-sm bg-muted p-3 rounded flex-1 overflow-x-auto whitespace-nowrap">
                          {cmds[tool]}
                        </code>
                        <Button type="button" variant="outline" size="sm" onClick={() => copyInstallScript(cmds[tool])}>
                          复制
                        </Button>
                      </div>
                    ))}
                  </div>
                )
              })()}
              {isEdit && !agentEndpoint && (
                <p className="text-xs text-muted-foreground">请先在「设置」中配置 Agent 上报地址</p>
              )}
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
