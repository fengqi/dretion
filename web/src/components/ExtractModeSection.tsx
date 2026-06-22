import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Textarea } from '@/components/ui/textarea'
import { Label } from '@/components/ui/label'
import { useToast } from '@/hooks/use-toast'
import { copyToClipboard } from '@/lib/utils'

type ExtractMode = 'regex' | 'pipe' | 'none'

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
          className={`px-2 md:px-3 py-1.5 text-xs md:text-sm transition-colors ${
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

function FormRow({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-col gap-1.5 md:flex-row md:items-start md:gap-3">
      <Label className="text-sm shrink-0 md:w-[120px] md:text-right md:pt-2">{label}</Label>
      <div className="flex-1">{children}</div>
    </div>
  )
}

export function ExtractModeSection({
  extractMode,
  onExtractModeChange,
  extractRegex,
  onExtractRegexChange,
  extractPipe,
  onExtractPipeChange,
  sampleOutput,
  onSampleOutputChange,
  testResult,
  onTest,
  prompt,
}: {
  extractMode: ExtractMode
  onExtractModeChange: (v: ExtractMode) => void
  extractRegex: string
  onExtractRegexChange: (v: string) => void
  extractPipe: string
  onExtractPipeChange: (v: string) => void
  sampleOutput: string
  onSampleOutputChange: (v: string) => void
  testResult: string
  onTest: () => void
  prompt: string
}) {
  const { toast } = useToast()

  const copyPrompt = async (text: string) => {
    const ok = await copyToClipboard(text)
    if (ok) {
      toast({ title: 'AI 提示词已复制' })
    } else {
      toast({ variant: 'destructive', title: '复制失败' })
    }
  }
  return (
    <>
      <FormRow label="提取方式">
        <SegmentControl
          value={extractMode}
          onChange={(v) => onExtractModeChange(v)}
          options={[
            { value: 'none' as ExtractMode, label: '无需提取' },
            { value: 'pipe' as ExtractMode, label: 'Shell 管道' },
            { value: 'regex' as ExtractMode, label: '正则提取' },
          ]}
        />
      </FormRow>
      {extractMode === 'regex' && (
        <FormRow label="提取规则">
          <Input
            value={extractRegex}
            onChange={(e) => onExtractRegexChange(e.target.value)}
            placeholder="([\d.]+)"
          />
        </FormRow>
      )}
      {extractMode === 'pipe' && (
        <FormRow label="提取管道">
          <Input
            value={extractPipe}
            onChange={(e) => onExtractPipeChange(e.target.value)}
            placeholder="grep -oP 'version/\K[\d.]+'"
          />
        </FormRow>
      )}
      <div className="border rounded-md p-4 space-y-3">
        <p className="text-sm font-medium text-muted-foreground">提取测试</p>
        <FormRow label="输出示例">
          <Textarea
            value={sampleOutput}
            onChange={(e) => onSampleOutputChange(e.target.value)}
            placeholder="nginx version: nginx/1.24.0"
            className="min-h-[60px]"
          />
        </FormRow>
        <div className="flex flex-col gap-1.5 md:flex-row md:items-start md:gap-3">
          <Label className="text-sm shrink-0 md:w-[120px] md:text-right md:pt-2">提取结果</Label>
          <div className="flex-1 flex flex-col sm:flex-row sm:items-center gap-2">
            <code className="text-sm bg-muted px-2 py-1 rounded min-w-[60px]">
              {testResult || '(等待测试)'}
            </code>
            <Button type="button" variant="outline" size="sm" onClick={onTest}>
              测试提取
            </Button>
          </div>
        </div>
        {extractMode !== 'none' && (
          <FormRow label="AI 提示词">
            <div className="relative">
              <Button
                type="button"
                variant="outline"
                size="sm"
                className="absolute top-2 right-2 z-10"
                onClick={() => copyPrompt(prompt)}
              >
                复制
              </Button>
              <pre className="text-xs bg-muted p-3 rounded overflow-x-auto max-h-[200px] overflow-y-auto whitespace-pre-wrap pr-16">
                {prompt || '(请输入软件信息后自动生成)'}
              </pre>
            </div>
          </FormRow>
        )}
      </div>
    </>
  )
}
