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
import { ExtractModeSection } from '@/components/ExtractModeSection'
import { AuthForm, SegmentControl, AuthConfig } from '@/components/AuthForm'
import { createSoftware, updateSoftware, getSoftware, getSettings, testAgentExtraction, checkPreview, testExtraction, SoftwareInput } from '@/api/client'

type CheckType = 'github_release' | 'api' | 'html_scrape'
type VersionType = 'manual' | 'api' | 'html_scrape' | 'agent'
type ExtractMode = 'regex' | 'pipe' | 'none'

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
  current_version_extract_mode: ExtractMode
  current_version_extract_regex: string
  current_version_extract_pipe: string
  current_version_sample_output: string
  current_version_test_result: string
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
  current_version_extract_mode: 'none',
  current_version_extract_regex: '',
  current_version_extract_pipe: '',
  current_version_sample_output: '',
  current_version_test_result: '',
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
  const base: Record<string, unknown> = {}
  if (form.check_type === 'github_release') {
    base.repo = form.check_repo
    base.expression = form.check_expression || undefined
  } else {
    base.url = form.check_url
    base.method = form.check_method
    base.expression = form.check_expression || undefined
    if (form.check_type === 'html_scrape') {
      base.selector = form.check_selector
    }
    if (form.check_body && ['POST', 'PUT', 'PATCH'].includes(form.check_method)) {
      base.body = form.check_body
    }
    if (form.check_auth.type !== 'none') {
      base.auth = form.check_auth
    }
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
  if (form.current_version_extract_mode !== 'none') {
    base.extract_mode = form.current_version_extract_mode
    if (form.current_version_extract_regex) base.extract_regex = form.current_version_extract_regex
    if (form.current_version_extract_pipe) base.extract_pipe = form.current_version_extract_pipe
  }
  return base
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
          current_version_extract_mode: (cvConfig.extract_mode as ExtractMode) || 'none',
          current_version_extract_regex: (cvConfig.extract_regex as string) || '',
          current_version_extract_pipe: (cvConfig.extract_pipe as string) || '',
          current_version_sample_output: '',
          current_version_test_result: '',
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
    if (form.check_type === 'github_release' && !form.check_repo.trim()) {
      toast({ variant: 'destructive', title: '请先填写仓库地址' })
      return
    }
    if (form.check_type !== 'github_release' && !form.check_url.trim()) {
      toast({ variant: 'destructive', title: '请先填写 API URL 或页面 URL' })
      return
    }
    try {
      const checkConfig: Record<string, unknown> = {}
      if (form.check_type === 'github_release') {
        checkConfig.repo = form.check_repo
      } else {
        checkConfig.url = form.check_url
        checkConfig.method = form.check_method
        if (form.check_body) checkConfig.body = form.check_body
        if (form.check_auth.type !== 'none') checkConfig.auth = form.check_auth
      }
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

  const handleCurrentVersionExtractionTest = async () => {
    if (!form.current_version_sample_output.trim()) {
      toast({ variant: 'destructive', title: '请先填写输出示例' })
      return
    }
    if (form.current_version_extract_mode === 'regex' && form.current_version_extract_regex) {
      try {
        const re = new RegExp(form.current_version_extract_regex)
        const m = re.exec(form.current_version_sample_output)
        set({ current_version_test_result: m ? (m[1] || m[0]).trim() : '(无匹配)' })
      } catch {
        set({ current_version_test_result: '(正则无效)' })
      }
      return
    }
    if (form.current_version_extract_mode === 'none') {
      set({ current_version_test_result: form.current_version_sample_output.trim() })
      return
    }
    try {
      const res = await testExtraction({
        raw_output: form.current_version_sample_output,
        extract_mode: form.current_version_extract_mode,
        extract_regex: form.current_version_extract_regex || undefined,
        extract_pipe: form.current_version_extract_pipe || undefined,
      })
      set({ current_version_test_result: res.result || res.error || '(提取失败)' })
    } catch {
      set({ current_version_test_result: '(请求失败)' })
    }
  }

  const modeLabel = { regex: '正则提取', pipe: 'Shell 管道', none: '无需提取' } as const

  const buildPrompt = (opts: {
    extractMode: ExtractMode
    extractRegex: string
    extractPipe: string
    sampleOutput: string
    command?: string
    outputSource?: string
  }) => {
    const lines: string[] = [
      `软件: ${form.name || '(未填写)'}`,
      `官网: ${form.website || '(未设置)'}`,
      `提取方式: ${modeLabel[opts.extractMode]}`,
    ]
    if (opts.command) lines.push(`检测命令: ${opts.command}`)
    if (opts.outputSource) lines.push(`输出来源: ${opts.outputSource}`)
    if (opts.extractRegex) lines.push(`当前正则: ${opts.extractRegex}`)
    if (opts.extractPipe) lines.push(`当前管道: ${opts.extractPipe}`)
    if (opts.sampleOutput) {
      lines.push(`样本输出:`, opts.sampleOutput)
    }
    lines.push(
      '',
      '---',
      `请根据以上信息，写一个提取版本号的${opts.extractMode === 'regex' ? '正则表达式' : opts.extractMode === 'pipe' ? 'shell 管道命令' : '方法'}。`,
      '要求：输出纯版本号，不要多余内容。',
    )
    if (opts.extractMode === 'pipe') {
      lines.push('兼容 Alpine/BusyBox shell，不使用 grep -P，只返回一行命令。')
    }
    if (opts.extractMode === 'regex') {
      lines.push('只返回一行正则，不含命令前缀。')
    }
    return lines.join('\n')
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

          {(form.check_type === 'github_release' || form.check_type === 'api' || form.check_type === 'html_scrape') && (
            <ExtractModeSection
              extractMode={form.check_extract_mode}
              onExtractModeChange={(v) => set({ check_extract_mode: v, check_test_result: '' })}
              extractRegex={form.check_extract_regex}
              onExtractRegexChange={(v) => set({ check_extract_regex: v })}
              extractPipe={form.check_extract_pipe}
              onExtractPipeChange={(v) => set({ check_extract_pipe: v })}
              sampleOutput={form.check_sample_output}
              onSampleOutputChange={(v) => set({ check_sample_output: v, check_test_result: '' })}
              testResult={form.check_test_result}
              onTest={handleCheckTestExtraction}
              prompt={buildPrompt({
                extractMode: form.check_extract_mode,
                extractRegex: form.check_extract_regex,
                extractPipe: form.check_extract_pipe,
                sampleOutput: form.check_sample_output,
              })}
            />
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
                { value: 'api' as VersionType, label: 'HTTP API' },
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

          {(form.current_version_type === 'api' || form.current_version_type === 'html_scrape') && (
            <ExtractModeSection
              extractMode={form.current_version_extract_mode}
              onExtractModeChange={(v) => set({ current_version_extract_mode: v, current_version_test_result: '' })}
              extractRegex={form.current_version_extract_regex}
              onExtractRegexChange={(v) => set({ current_version_extract_regex: v })}
              extractPipe={form.current_version_extract_pipe}
              onExtractPipeChange={(v) => set({ current_version_extract_pipe: v })}
              sampleOutput={form.current_version_sample_output}
              onSampleOutputChange={(v) => set({ current_version_sample_output: v, current_version_test_result: '' })}
              testResult={form.current_version_test_result}
              onTest={handleCurrentVersionExtractionTest}
              prompt={buildPrompt({
                extractMode: form.check_extract_mode,
                extractRegex: form.check_extract_regex,
                extractPipe: form.check_extract_pipe,
                sampleOutput: form.check_sample_output,
              })}
            />
          )}

          {(form.current_version_type === 'api' || form.current_version_type === 'html_scrape') && (
            <ExtractModeSection
              extractMode={form.current_version_extract_mode}
              onExtractModeChange={(v) => set({ current_version_extract_mode: v, current_version_test_result: '' })}
              extractRegex={form.current_version_extract_regex}
              onExtractRegexChange={(v) => set({ current_version_extract_regex: v })}
              extractPipe={form.current_version_extract_pipe}
              onExtractPipeChange={(v) => set({ current_version_extract_pipe: v })}
              sampleOutput={form.current_version_sample_output}
              onSampleOutputChange={(v) => set({ current_version_sample_output: v, current_version_test_result: '' })}
              testResult={form.current_version_test_result}
              onTest={handleCurrentVersionExtractionTest}
              prompt={buildPrompt({
                extractMode: form.current_version_extract_mode,
                extractRegex: form.current_version_extract_regex,
                extractPipe: form.current_version_extract_pipe,
                sampleOutput: form.current_version_sample_output,
              })}
            />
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
              <FormRow label="检测命令预览">
                <code className="text-xs bg-muted px-2 py-1 rounded break-all">
                  {detectedScriptPreview() || '(未填写)'}
                </code>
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
              <ExtractModeSection
                extractMode={form.agent_extract_mode}
                onExtractModeChange={(v) => set({ agent_extract_mode: v, agent_test_result: '' })}
                extractRegex={form.agent_extract_regex}
                onExtractRegexChange={(v) => set({ agent_extract_regex: v })}
                extractPipe={form.agent_extract_pipe}
                onExtractPipeChange={(v) => set({ agent_extract_pipe: v })}
                sampleOutput={form.agent_sample_output}
                onSampleOutputChange={(v) => set({ agent_sample_output: v, agent_test_result: '' })}
                testResult={form.agent_test_result}
                onTest={handleTestExtraction}
                prompt={buildPrompt({
                  extractMode: form.agent_extract_mode,
                  extractRegex: form.agent_extract_regex,
                  extractPipe: form.agent_extract_pipe,
                  sampleOutput: form.agent_sample_output,
                  command: form.agent_command,
                  outputSource: form.agent_output_source,
                })}
              />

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
