import { useState, useEffect, useCallback, useRef } from 'react'
import { useNavigate, useSearchParams, Link } from 'react-router-dom'
import { RefreshCw, Pencil, Trash2, Plus, History, Search, X, ChevronLeft, ChevronRight } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { Input } from '@/components/ui/input'
import { Switch } from '@/components/ui/switch'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog'

import { useToast } from '@/hooks/use-toast'
import { listSoftware, checkSoftware, checkAll, deleteSoftware, toggleSoftwareEnabled, Software, type CheckResult } from '@/api/client'

function statusBadge(software: Software) {
  if (software.status === 'current') {
    return <Badge variant="secondary" className="bg-green-100 text-green-800 hover:bg-green-100 whitespace-nowrap">已最新</Badge>
  }
  if (software.status === 'outdated') {
    return <Badge variant="secondary" className="bg-red-100 text-red-800 hover:bg-red-100 whitespace-nowrap">有更新</Badge>
  }
  return <Badge variant="secondary" className="bg-amber-100 text-amber-800 hover:bg-amber-100 whitespace-nowrap">待确认</Badge>
}

export default function DashboardPage() {
  const [software, setSoftware] = useState<Software[]>([])
  const [loading, setLoading] = useState(true)
  const [total, setTotal] = useState(0)
  const [searchParams, setSearchParams] = useSearchParams()
  const currentPage = Number(searchParams.get('page')) || 1
  const statusFilter = searchParams.get('status') || 'all'
  const debouncedSearch = searchParams.get('q') || ''
  const [pageSize, setPageSize] = useState(10)
  const [deleteTarget, setDeleteTarget] = useState<Software | null>(null)
  const [deleting, setDeleting] = useState(false)
  const [checkingAll, setCheckingAll] = useState(false)
  const [checkingIds, setCheckingIds] = useState<Set<number>>(new Set())
  const [searchInput, setSearchInput] = useState(searchParams.get('q') || '')

  const debounceRef = useRef<ReturnType<typeof setTimeout>>()
  const isFirstRender = useRef(true)
  const { toast } = useToast()
  const toastRef = useRef(toast)
  toastRef.current = toast
  const navigate = useNavigate()

  const updateUrl = (params: Record<string, string | null>) => {
    setSearchParams(prev => {
      const next = new URLSearchParams(prev)
      for (const [k, v] of Object.entries(params)) {
        if (v === null) next.delete(k)
        else next.set(k, v)
      }
      return next
    }, { replace: true })
  }

  function toSearch(overrides: Record<string, string | null>): string {
    const p = new URLSearchParams(searchParams)
    for (const [k, v] of Object.entries(overrides)) {
      if (v === null) p.delete(k)
      else p.set(k, v)
    }
    if (p.get('page') === '1') p.delete('page')
    if (p.get('status') === 'all') p.delete('status')
    if (!p.get('q')) p.delete('q')
    const s = p.toString()
    return s ? `/?${s}` : '/'
  }

  const totalPages = Math.max(1, Math.ceil(total / pageSize))

  useEffect(() => {
    if (isFirstRender.current) {
      isFirstRender.current = false
      return
    }
    if (debounceRef.current) clearTimeout(debounceRef.current)
    debounceRef.current = setTimeout(() => {
      updateUrl({ q: searchInput || null, page: null })
    }, 3000)
    return () => {
      if (debounceRef.current) clearTimeout(debounceRef.current)
    }
  }, [searchInput])

  const load = useCallback(async () => {
    setLoading(true)
    try {
      const data = await listSoftware({
        q: debouncedSearch || undefined,
        status: statusFilter,
        page: currentPage,
      })
      setSoftware(data.items)
      setTotal(data.total)
      setPageSize(data.page_size)
    } catch (err) {
      toastRef.current({ variant: 'destructive', title: '加载失败', description: String(err) })
    } finally {
      setLoading(false)
    }
  }, [debouncedSearch, statusFilter, currentPage])

  useEffect(() => { load() }, [load])

  const handleCheckAll = async () => {
    setCheckingAll(true)
    try {
      const results = await checkAll()
      const errors = results.filter((r) => r.error)
      const cached = results.filter((r) => r.cached)
      const ok = results.length - errors.length
      if (errors.length > 0) {
        toast({ variant: 'destructive', title: `检测完成: ${ok} 成功, ${errors.length} 失败` })
      } else if (cached.length > 0) {
        toast({ title: `${cached.length} 个在缓存期内已跳过, ${ok - cached.length} 个检测完成` })
      } else {
        toast({ title: `全部检测完成 (${ok} 个)` })
      }
      await load()
    } catch (err) {
      toast({ variant: 'destructive', title: '检测失败', description: String(err) })
    } finally {
      setCheckingAll(false)
    }
  }

  const handleCheckOne = async (id: number) => {
    setCheckingIds((prev) => new Set(prev).add(id))
    try {
      const r: CheckResult = await checkSoftware(id)
      if (r.error) {
        toast({ variant: 'destructive', title: `检测失败: ${r.name}`, description: r.error })
      } else if (r.cached) {
        toast({ title: `${r.name}: 缓存命中，跳过检测` })
      } else if (r.latest_version) {
        toast({ title: `${r.name}: ${r.latest_version}` })
      } else {
        toast({ title: `${r.name}: 检测完成` })
      }
      await load()
    } catch (err) {
      toast({ variant: 'destructive', title: '检测失败', description: String(err) })
    } finally {
      setCheckingIds((prev) => {
        const next = new Set(prev)
        next.delete(id)
        return next
      })
    }
  }

  const handleDelete = async () => {
    if (!deleteTarget) return
    setDeleting(true)
    try {
      await deleteSoftware(deleteTarget.id)
      toast({ title: '已删除' })
      setDeleteTarget(null)
      await load()
    } catch (err) {
      toast({ variant: 'destructive', title: '删除失败', description: String(err) })
    } finally {
      setDeleting(false)
    }
  }

  const handleToggleEnabled = async (id: number, enabled: boolean) => {
    try {
      await toggleSoftwareEnabled(id, enabled)
      setSoftware((prev) =>
        prev.map((s) => (s.id === id ? { ...s, enabled } : s))
      )
    } catch (err) {
      toast({ variant: 'destructive', title: '操作失败', description: String(err) })
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
        <div className="flex items-center gap-3">
          <h1 className="text-lg md:text-xl font-semibold">软件管理</h1>
          <span className="text-sm text-muted-foreground">{software.length}/{total} 条</span>
        </div>
        <div className="flex items-center gap-2">
          <Button variant="outline" size="sm" onClick={handleCheckAll} disabled={checkingAll || software.length === 0}>
            <RefreshCw className={`w-4 h-4 mr-1 ${checkingAll ? 'animate-spin' : ''}`} />
            全部检测
          </Button>
          <Button size="sm" onClick={() => navigate('/software/new')}>
            <Plus className="w-4 h-4 mr-1" />
            新增软件
          </Button>
        </div>
      </div>

      <div className="flex flex-col gap-3 md:flex-row md:items-center">
        <div className="relative flex-1 md:max-w-sm">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
          <Input
            value={searchInput}
            onChange={(e) => setSearchInput(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === 'Enter') {
                if (debounceRef.current) clearTimeout(debounceRef.current)
                updateUrl({ q: searchInput || null, page: null })
              }
            }}
            placeholder="搜索软件名称..."
            className="pl-9 pr-9"
          />
          {searchInput && (
            <button
              onClick={() => {
                setSearchInput('')
                if (debounceRef.current) clearTimeout(debounceRef.current)
                updateUrl({ q: null, page: null })
              }}
              className="absolute right-3 top-1/2 -translate-y-1/2 text-muted-foreground hover:text-foreground transition-colors"
            >
              <X className="w-4 h-4" />
            </button>
          )}
        </div>
        <div className="flex items-center gap-1 bg-muted p-1 rounded-lg">
          {[
            { value: 'all', label: '全部' },
            { value: 'untracked', label: '待确认' },
            { value: 'uptodate', label: '已最新' },
            { value: 'outdated', label: '有更新' },
          ].map((item) => (
            <Link
              key={item.value}
              to={toSearch({ status: item.value === 'all' ? null : item.value, page: null })}
              className={`px-2 md:px-3 py-1.5 text-xs md:text-sm font-medium rounded-md transition-colors ${
                statusFilter === item.value
                  ? 'bg-background text-foreground shadow-sm'
                  : 'text-muted-foreground hover:text-foreground'
              }`}
            >
              {item.label}
            </Link>
          ))}
        </div>
      </div>

      {loading ? (
        <p className="text-muted-foreground text-sm">加载中...</p>
      ) : software.length === 0 ? (
        <p className="text-muted-foreground text-sm">暂无软件，点击"新增软件"开始添加。</p>
      ) : (
        <div className="border rounded-lg overflow-x-auto">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>名称</TableHead>
                <TableHead>版本状态</TableHead>
                <TableHead>状态标签</TableHead>
                <TableHead className="w-[60px]">启用</TableHead>
                <TableHead className="w-[180px]">操作</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {software.map((s) => (
                <TableRow key={s.id}>
                  <TableCell className="font-medium">{s.name}</TableCell>
                  <TableCell className="max-w-[300px]">
                    <div className="flex items-center gap-2 text-sm min-w-0">
                      {s.status === 'outdated' ? (
                        <>
                          {s.current_version ? (
                            <span className="text-muted-foreground truncate max-w-[130px]" title={s.current_version}>{s.current_version}</span>
                          ) : (
                            <span className="text-muted-foreground italic">—</span>
                          )}
                          <span className="text-muted-foreground shrink-0">→</span>
                          <span className="truncate max-w-[130px] text-foreground" title={s.latest_version}>
                            {s.latest_version}
                          </span>
                        </>
                      ) : s.latest_version || s.current_version ? (
                        <span className="text-muted-foreground truncate max-w-[130px]" title={s.latest_version || s.current_version}>
                          {s.latest_version || s.current_version}
                        </span>
                      ) : (
                        <span className="text-muted-foreground italic">—</span>
                      )}
                    </div>
                  </TableCell>
                  <TableCell>{statusBadge(s)}</TableCell>
                  <TableCell>
                    <Switch
                      checked={s.enabled}
                      onCheckedChange={(v) => handleToggleEnabled(s.id, v)}
                    />
                  </TableCell>
                  <TableCell>
                    <div className="flex items-center gap-1">
                      <Button
                        variant="ghost"
                        size="icon"
                        className="h-8 w-8"
                        onClick={() => handleCheckOne(s.id)}
                        disabled={checkingIds.has(s.id)}
                        title="检测"
                      >
                        <RefreshCw className={`w-4 h-4 ${checkingIds.has(s.id) ? 'animate-spin' : ''}`} />
                      </Button>
                      <Button
                        variant="ghost"
                        size="icon"
                        className="h-8 w-8"
                        asChild
                        title="版本历史"
                      >
                        <Link to={`/software/${s.id}/history`}>
                          <History className="w-4 h-4" />
                        </Link>
                      </Button>
                      <Button
                        variant="ghost"
                        size="icon"
                        className="h-8 w-8"
                        asChild
                        title="编辑"
                      >
                        <Link to={`/software/${s.id}/edit`}>
                          <Pencil className="w-4 h-4" />
                        </Link>
                      </Button>
                      <Button
                        variant="ghost"
                        size="icon"
                        className="h-8 w-8 text-destructive hover:text-destructive"
                        onClick={() => setDeleteTarget(s)}
                        title="删除"
                      >
                        <Trash2 className="w-4 h-4" />
                      </Button>
                    </div>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      )}

      {!loading && total > 0 && (
        <div className="flex items-center justify-center gap-2">
          <Button
            variant="outline"
            size="sm"
            disabled={currentPage <= 1}
            asChild={currentPage > 1}
          >
            {currentPage > 1 ? (
              <Link to={toSearch({ page: String(currentPage - 1) })}>
                <ChevronLeft className="w-4 h-4" />
              </Link>
            ) : (
              <span>
                <ChevronLeft className="w-4 h-4" />
              </span>
            )}
          </Button>
          <span className="text-sm text-muted-foreground px-3">
            {currentPage} / {totalPages}
          </span>
          <Button
            variant="outline"
            size="sm"
            disabled={currentPage >= totalPages}
            asChild={currentPage < totalPages}
          >
            {currentPage < totalPages ? (
              <Link to={toSearch({ page: String(currentPage + 1) })}>
                <ChevronRight className="w-4 h-4" />
              </Link>
            ) : (
              <span>
                <ChevronRight className="w-4 h-4" />
              </span>
            )}
          </Button>
        </div>
      )}

      <Dialog open={!!deleteTarget} onOpenChange={(open) => !open && setDeleteTarget(null)}>
        <DialogContent className="sm:max-w-[400px]">
          <DialogHeader>
            <DialogTitle>确认删除</DialogTitle>
            <DialogDescription>
              确定要删除「{deleteTarget?.name}」吗？此操作不可撤销。
            </DialogDescription>
          </DialogHeader>
          <DialogFooter>
            <Button variant="outline" onClick={() => setDeleteTarget(null)} disabled={deleting}>
              取消
            </Button>
            <Button variant="destructive" onClick={handleDelete} disabled={deleting}>
              {deleting ? '删除中...' : '删除'}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  )
}
