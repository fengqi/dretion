import { useState, useEffect } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import { ArrowLeft } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Separator } from '@/components/ui/separator'
import { useToast } from '@/hooks/use-toast'
import { getVersionHistory, getSoftware, type VersionHistoryEntry, type Software } from '@/api/client'

export default function VersionHistoryPage() {
  const { id } = useParams<{ id: string }>()
  const navigate = useNavigate()
  const { toast } = useToast()
  const [software, setSoftware] = useState<Software | null>(null)
  const [history, setHistory] = useState<VersionHistoryEntry[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    ;(async () => {
      try {
        const [sw, list] = await Promise.all([
          getSoftware(Number(id)),
          getVersionHistory(Number(id)),
        ])
        setSoftware(sw)
        setHistory(list)
      } catch (err) {
        toast({ variant: 'destructive', title: '加载失败', description: String(err) })
      } finally {
        setLoading(false)
      }
    })()
  }, [id])

  if (loading) {
    return <p className="text-muted-foreground text-sm">加载中...</p>
  }

  return (
    <div className="space-y-6 max-w-3xl mx-auto">
      <div className="flex items-center gap-4">
        <Button variant="ghost" size="icon" onClick={() => navigate('/')}>
          <ArrowLeft className="w-4 h-4" />
        </Button>
        <h1 className="text-lg md:text-xl font-semibold">{software?.name} - 版本历史</h1>
      </div>

      <Separator />

      {history.length === 0 ? (
        <p className="text-muted-foreground text-sm">暂无版本历史记录。</p>
      ) : (
        <Card>
          <CardHeader>
            <CardTitle className="text-base">共 {history.length} 条记录</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-1">
              {history.map((h, i) => (
                <div key={h.id}>
                  <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between py-2 gap-1">
                    <div className="flex items-center gap-3">
                      <span className="text-sm font-mono">{h.version}</span>
                      {h.source && (
                        <span className="text-xs text-muted-foreground bg-muted px-1.5 py-0.5 rounded">
                          {h.source}
                        </span>
                      )}
                    </div>
                    <span className="text-xs text-muted-foreground">
                      {new Date(h.detected_at).toLocaleString('zh-CN')}
                    </span>
                  </div>
                  {i < history.length - 1 && <Separator />}
                </div>
              ))}
            </div>
          </CardContent>
        </Card>
      )}
    </div>
  )
}
