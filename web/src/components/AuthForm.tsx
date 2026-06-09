import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'

export type AuthType = 'none' | 'basic' | 'bearer' | 'header'

export interface AuthConfig {
  type: AuthType
  username?: string
  password?: string
  token?: string
  key?: string
  value?: string
}

export function SegmentControl<T extends string>({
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

export function AuthForm({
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
        <div className="flex flex-col gap-2 sm:flex-row sm:items-center sm:gap-4">
          <Label className="sm:w-[80px] sm:text-right text-sm shrink-0">用户名</Label>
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
        <div className="flex flex-col gap-1.5 sm:flex-row sm:items-center sm:gap-2">
          <Label className="sm:w-[80px] sm:text-right text-sm shrink-0">Token</Label>
          <Input
            value={auth.token || ''}
            onChange={(e) => onChange({ ...auth, token: e.target.value })}
            type="password"
            className="flex-1"
          />
        </div>
      )}

      {auth.type === 'header' && (
        <div className="flex flex-col gap-2 sm:flex-row sm:items-center sm:gap-4">
          <Label className="sm:w-[80px] sm:text-right text-sm shrink-0">Header</Label>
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
