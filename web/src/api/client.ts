const BASE_URL = '/api'

interface ApiResponse<T> {
  ok: boolean
  data: T
  error?: { code: string; message: string }
}

async function request<T>(path: string, options: RequestInit = {}): Promise<T> {
  const token = localStorage.getItem('dretion_token')
  const headers: Record<string, string> = {
    'Content-Type': 'application/json',
    ...(options.headers as Record<string, string>),
  }
  if (token) {
    headers['Authorization'] = `Bearer ${token}`
  }

  const resp = await fetch(`${BASE_URL}${path}`, { ...options, headers })

  if (resp.status === 401) {
    localStorage.removeItem('dretion_token')
    window.location.href = '/login'
    throw new Error('Unauthorized')
  }

  const json: ApiResponse<T> = await resp.json()
  if (!json.ok) {
    throw new Error(json.error?.message || 'Request failed')
  }

  return json.data
}

function tryParseJSON(v: unknown): Record<string, unknown> {
  if (typeof v === 'string') {
    try { return JSON.parse(v) as Record<string, unknown> } catch { return {} }
  }
  if (v && typeof v === 'object') return v as Record<string, unknown>
  return {}
}

export interface Software {
  id: number
  name: string
  website: string
  check_type: string
  check_config: Record<string, unknown>
  current_version: string
  current_version_type: string
  current_version_config: Record<string, unknown> | null
  latest_version: string
  last_checked_at: string
  latest_found_at: string
  status: 'unknown' | 'current' | 'outdated'
  enabled: boolean
  created_at: string
  updated_at: string
}

export interface SoftwareInput {
  name: string
  website?: string
  check_type: string
  check_config: Record<string, unknown>
  current_version?: string
  current_version_type: string
  current_version_config?: Record<string, unknown> | null
  enabled?: boolean
}

interface SoftwareRaw {
  check_config: unknown
  current_version_config: unknown
  [key: string]: unknown
}

function normalizeSoftware(raw: SoftwareRaw): Software {
  return {
    ...raw,
    check_config: tryParseJSON(raw.check_config),
    current_version_config: raw.current_version_config ? tryParseJSON(raw.current_version_config) : null,
  } as unknown as Software
}

function toSoftwareBody(data: SoftwareInput) {
  return {
    ...data,
    enabled: data.enabled,
    check_config: JSON.stringify(data.check_config),
    current_version_config: data.current_version_config ? JSON.stringify(data.current_version_config) : undefined,
  }
}

export interface Settings {
  github_token: string
  check_interval_minutes: number
  check_cache_minutes: number
  page_size: number
  http_timeout_seconds: number
  http_retry_count: number
  notify_config: {
    ntfy?: { server: string; topic: string }
    gotify?: { server: string; token: string }
    bark?: { server: string; device_keys: string[] }
    serverchan3?: { uid: string; sendkey: string }
  }
  notify_channel: string
  agent_endpoint: string
  agent_report_frequency: string
}

export function login(password: string): Promise<{ token: string }> {
  return request('/login', {
    method: 'POST',
    body: JSON.stringify({ password }),
  })
}

export interface PaginatedSoftware {
  items: Software[]
  total: number
  page: number
  page_size: number
}

export function listSoftware(params?: { q?: string; status?: string; page?: number; page_size?: number }): Promise<PaginatedSoftware> {
  const query = new URLSearchParams()
  if (params?.q) query.set('q', params.q)
  if (params?.status && params.status !== 'all') query.set('status', params.status)
  if (params?.page && params.page > 1) query.set('page', String(params.page))
  if (params?.page_size) query.set('page_size', String(params.page_size))
  const qs = query.toString()
  return request<{ items: SoftwareRaw[]; total: number; page: number; page_size: number }>(`/software${qs ? '?' + qs : ''}`).then((data) => ({
    items: data.items.map(normalizeSoftware),
    total: data.total,
    page: data.page,
    page_size: data.page_size,
  }))
}

export function getSoftware(id: number): Promise<Software> {
  return request<SoftwareRaw>(`/software/${id}`).then(normalizeSoftware)
}

export interface VersionHistoryEntry {
  id: number
  software_id: number
  version: string
  detected_at: string
  source: string
}

export function getVersionHistory(id: number): Promise<VersionHistoryEntry[]> {
  return request(`/software/${id}/history`)
}

export function createSoftware(data: SoftwareInput): Promise<Software> {
  return request('/software', {
    method: 'POST',
    body: JSON.stringify(toSoftwareBody(data)),
  })
}

export function updateSoftware(id: number, data: SoftwareInput): Promise<Software> {
  return request(`/software/${id}`, {
    method: 'PUT',
    body: JSON.stringify(toSoftwareBody(data)),
  })
}

export function deleteSoftware(id: number): Promise<void> {
  return request(`/software/${id}`, { method: 'DELETE' })
}

export function toggleSoftwareEnabled(id: number, enabled: boolean): Promise<void> {
  return request(`/software/${id}/enabled`, {
    method: 'PUT',
    body: JSON.stringify({ enabled }),
  })
}

export interface CheckResult {
  software_id: number
  name: string
  cached: boolean
  latest_version?: string
  current_version?: string
  error?: string
}

export function checkSoftware(id: number): Promise<CheckResult> {
  return request<CheckResult>(`/check/${id}`, { method: 'POST' })
}

export function checkAll(): Promise<CheckResult[]> {
  return request<CheckResult[]>('/check-all', { method: 'POST' })
}

interface SettingsRaw {
  github_token: string
  check_interval_minutes: number
  check_cache_minutes: number
  page_size: number
  http_timeout_seconds: number
  http_retry_count: number
  notify_config: unknown
  notify_channel: string
  agent_endpoint: string
  agent_report_frequency: string
}

export function getSettings(): Promise<Settings> {
  return request<SettingsRaw>('/settings').then((raw) => ({
    ...raw,
    notify_config: tryParseJSON(raw.notify_config) as Settings['notify_config'],
  }))
}

export function updateSettings(data: Partial<Settings>): Promise<Settings> {
  return request('/settings', {
    method: 'PUT',
    body: JSON.stringify({
      ...data,
      notify_config: data.notify_config ? JSON.stringify(data.notify_config) : undefined,
    }),
  })
}

interface AgentScriptTestResult {
  result?: string
  error?: string
}

export function testAgentExtraction(id: number, data: {
  raw_output: string
  extract_mode: string
  extract_regex?: string
  extract_pipe?: string
}): Promise<AgentScriptTestResult> {
  return request(`/software/${id}/agent-script/test`, {
    method: 'POST',
    body: JSON.stringify(data),
  })
}

export function testExtraction(data: {
  raw_output: string
  extract_mode: string
  extract_regex?: string
  extract_pipe?: string
}): Promise<AgentScriptTestResult> {
  return request('/extract-test', {
    method: 'POST',
    body: JSON.stringify(data),
  })
}

export function checkPreview(data: {
  check_type: string
  check_config: Record<string, unknown>
  extract_mode: string
}): Promise<{ raw_output: string; result?: string; error?: string }> {
  return request('/check-preview', {
    method: 'POST',
    body: JSON.stringify(data),
  })
}
