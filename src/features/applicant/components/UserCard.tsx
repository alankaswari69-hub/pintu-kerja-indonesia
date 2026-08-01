import { Badge, Card } from '../../../components/ui'

export function UserCard() {
  return (
    <Card className="border-slate-200 bg-gradient-to-br from-sky-600 to-slate-900 p-6 text-white">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div className="space-y-3">
          <Badge tone="secondary" rounded>
            Ready for new opportunities
          </Badge>
          <div>
            <h3 className="text-xl font-semibold">Ari Putra</h3>
            <p className="mt-1 text-sm text-sky-100">Senior Frontend Engineer • Jakarta, Indonesia</p>
          </div>
        </div>
        <div className="rounded-2xl border border-white/20 bg-white/10 px-4 py-3 text-sm backdrop-blur">
          <p className="font-semibold">Profile strength</p>
          <p className="mt-1 text-sky-100">82% complete</p>
        </div>
      </div>
    </Card>
  )
}
