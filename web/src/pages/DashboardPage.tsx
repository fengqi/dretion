import { useState, useEffect, useCallback } from 'react'
import { useNavigate } from 'react-router-dom'
import { RefreshCw, Pencil, Trash2, Plus, History } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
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
import { listSoftware, checkSoftware, checkAll, deleteSoftware, Software, type CheckResult } from '@/api/client'

function statusBadge(software: Software) {
  if (!software.current_version) {
    return <Badge variant="secondary" className="bg-amber-100 text-amber-800 hover:bg-amber-100">待确认</Badge>
  }
  if (software.current_version === software.latest_version) {
    return <Badge variant="secondary" className="bg-green-100 text-green-800 hover:bg-green-100">已最新</Badge>
  }
  return <Badge variant="secondary" className="bg-red-100 text-red-800 hover:bg-red-100">有更新</Badge>
}

export default function DashboardPage() {
  const [software, setSoftware] = useState<Software[]>([])
  const [loading, setLoading] = useState(true)
  const [deleteTarget, setDeleteTarget] = useState<Software | null>(null)
  const [deleting, setDeleting] = useState(false)
  const [checkingAll, setCheckingAll] = useState(false)
  const [checkingIds, setCheckingIds] = useState<Set<number>>(new Set())
  const navigate = useNavigate()
  const { toast } = useToast()

  const load = useCallback(async () => {
    try {
      const data = await listSoftware()
      setSoftware(data)
    } catch (err) {
      toast({ variant: 'destructive', title: '加载失败', description: String(err) })
    } finally {
      setLoading(false)
    }
  }, [])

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

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-3">
          <h1 className="text-xl font-semibold">软件管理</h1>
          <span className="text-sm text-muted-foreground">{software.length} 条</span>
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

      {loading ? (
        <p className="text-muted-foreground text-sm">加载中...</p>
      ) : software.length === 0 ? (
        <p className="text-muted-foreground text-sm">暂无软件，点击"新增软件"开始添加。</p>
      ) : (
        <div className="border rounded-lg">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>名称</TableHead>
                <TableHead>版本状态</TableHead>
                <TableHead>状态标签</TableHead>
                <TableHead className="w-[180px]">操作</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {software.map((s) => (
                <TableRow key={s.id}>
                  <TableCell className="font-medium">{s.name}</TableCell>
                  <TableCell>
                    <div className="flex items-center gap-2 text-sm">
                      {s.current_version ? (
                        <span className="text-muted-foreground">{s.current_version}</span>
                      ) : (
                        <span className="text-muted-foreground italic">—</span>
                      )}
                      {s.latest_version && (
                        <>
                          {s.current_version && s.current_version !== s.latest_version && (
                            <span className="text-muted-foreground">→</span>
                          )}
                          <span className={s.current_version !== s.latest_version ? 'text-foreground' : 'text-muted-foreground'}>
                            {s.latest_version}
                          </span>
                        </>
                      )}
                    </div>
                  </TableCell>
                  <TableCell>{statusBadge(s)}</TableCell>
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
                        onClick={() => navigate(`/software/${s.id}/history`)}
                        title="版本历史"
                      >
                        <History className="w-4 h-4" />
                      </Button>
                      <Button
                        variant="ghost"
                        size="icon"
                        className="h-8 w-8"
                        onClick={() => navigate(`/software/${s.id}/edit`)}
                        title="编辑"
                      >
                        <Pencil className="w-4 h-4" />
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
