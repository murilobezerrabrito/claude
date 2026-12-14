// Aviso mensal aos clientes do app (D-079; SPEC, Fase 4): depois do fechamento, a gestão pede um e-mail sem valores
// avisando que os números do mês saíram. Cada cliente recebe um aviso por mês; o que falhou pode ser pedido de novo.
// A equipe interna acompanha quantos faltam, quantos receberam e quantos falharam.

import { Mail } from 'lucide-react'
import { useEffect, useState } from 'react'
import type { MonthNoticeOverview, MonthNoticeResult } from '../../lib/apiTypes.ts'
import { formatMonthLabel } from '../../lib/format.ts'
import { callFunction, errorText, rpc } from '../api.ts'
import { plural } from '../display.ts'
import { Alert } from '../../ui/alert.tsx'
import { Button } from '../../ui/button.tsx'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '../../ui/card.tsx'
import { ConfirmDialog } from '../../ui/dialog.tsx'

export function MonthNoticeCard({ month, refDate, version }: { month: string; refDate: string; version: number }) {
  const [overview, setOverview] = useState<MonthNoticeOverview | null>(null)
  const [failure, setFailure] = useState<string | null>(null)
  const [message, setMessage] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)
  const [own, setOwn] = useState(0)

  useEffect(() => {
    let cancelled = false
    rpc<MonthNoticeOverview>('month_notice_overview', { p_ref: refDate })
      .then((r) => !cancelled && setOverview(r))
      .catch((e: unknown) => !cancelled && setFailure(errorText(e)))
    return () => {
      cancelled = true
    }
  }, [refDate, version, own])

  const send = async () => {
    setBusy(true)
    setFailure(null)
    setMessage(null)
    try {
      const r = await callFunction<MonthNoticeResult>('month-notice', { ref_date: refDate })
      const other = r.em_outro_pedido > 0 ? ` ${plural(r.em_outro_pedido, 'aviso estava', 'avisos estavam')} saindo por outro pedido.` : ''
      const done = `${plural(r.enviados, 'cliente avisado', 'clientes avisados')}.${other}`
      if (r.falharam > 0) setFailure(`${done} ${plural(r.falharam, 'aviso falhou', 'avisos falharam')}; peça de novo daqui a pouco.`)
      else setMessage(r.enviados === 0 ? 'Nenhum cliente a avisar.' : done)
    } catch (e) {
      setFailure(errorText(e))
    } finally {
      setBusy(false)
      setOwn((v) => v + 1)
    }
  }

  const pending = overview?.pending ?? 0
  return (
    <Card>
      <CardHeader className="flex-row flex-wrap items-start justify-between gap-3">
        <div>
          <CardTitle>Aviso aos clientes do app</CardTitle>
          <CardDescription>
            Um e-mail sem valores avisa que os números de {formatMonthLabel(month)} já estão no app. Recebe quem já trocou a senha
            provisória, das famílias AI fechadas no mês; cada cliente recebe um aviso por mês.
          </CardDescription>
        </div>
        {overview?.can_send ? (
          <ConfirmDialog
            trigger={
              <Button variant="outline" disabled={busy || pending === 0 || !overview.text_approved}>
                <Mail />
                Avisar clientes{pending > 0 ? ` (${pending})` : ''}
              </Button>
            }
            title={`Avisar ${plural(pending, 'cliente', 'clientes')} de ${formatMonthLabel(month)}?`}
            description="O e-mail usa o texto aprovado pela compliance e não traz valores. Cada envio fica registrado na auditoria; quem já recebeu não recebe de novo."
            confirmLabel="Enviar os avisos"
            onConfirm={() => void send()}
          />
        ) : null}
      </CardHeader>
      <CardContent className="flex flex-col gap-3">
        {failure ? <Alert tone="error">{failure}</Alert> : null}
        {message ? <Alert tone="success">{message}</Alert> : null}
        {overview && !overview.text_approved ? (
          <Alert tone="warning">A compliance ainda não aprovou o texto do e-mail mensal (Textos legais). Sem ele, nenhum aviso sai.</Alert>
        ) : null}
        {overview ? (
          <p className="text-sm text-muted-foreground" data-testid="aviso-situacao">
            {pending} a avisar · {overview.sent} {overview.sent === 1 ? 'avisado' : 'avisados'}
            {overview.sending > 0 ? ` · ${overview.sending} saindo agora` : ''}
            {overview.failed > 0 ? ` · ${overview.failed} com falha` : ''}
          </p>
        ) : null}
      </CardContent>
    </Card>
  )
}
