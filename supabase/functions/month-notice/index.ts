// Aviso mensal por e-mail aos clientes do app (D-079; SPEC, Fase 4). O console pede
//   { ref_date }
// com o token de quem pede (a gestão, com segundo fator), depois do fechamento do mês. O banco devolve o texto aprovado
// pela compliance e quem falta avisar (quem já trocou a senha provisória, das famílias AI ativas com o mês fechado);
// esta função reserva cada cliente, preenche [mês] e [link], envia um e-mail sem valores e grava o resultado.

import { emailSender } from '../_shared/email.ts'
import { bearer, CORS, HttpError, reply, rpc } from '../_shared/server.ts'
import { monthLabel, noticeEmail } from './text.ts'

const REF = /^\d{4}-\d{2}-\d{2}$/

interface Targets {
  actor: string
  text: { id: string; version: number; body: string }
  already_sent: number
  targets: { household_id: string; code: string; user_id: string; email: string }[]
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS })
  if (req.method !== 'POST') return reply(405, { erro: 'Use POST.' })
  try {
    const token = bearer(req, 'Entre no console para avisar os clientes.')
    const body = (await req.json().catch(() => null)) as { ref_date?: unknown } | null
    if (!body || typeof body.ref_date !== 'string' || !REF.test(body.ref_date)) throw new HttpError(400, 'Pedido sem o mês.')
    const link = Deno.env.get('APP_URL') ?? ''
    if (link === '') throw new HttpError(503, 'O endereço do app ainda não está configurado no servidor.')
    const send = emailSender()
    const found = await rpc<Targets>('month_notice_targets', { p_ref: body.ref_date }, { user: token })
    const month = monthLabel(body.ref_date)
    let sent = 0
    let failed = 0
    let skipped = 0
    for (const t of found.targets) {
      const who = { p_actor: found.actor, p_household: t.household_id, p_ref: body.ref_date, p_user: t.user_id }
      // A reserva antes do envio: outro pedido ao mesmo tempo não manda o mesmo e-mail de novo.
      const reserved = await rpc<boolean>('reserve_month_notice', { ...who, p_text: found.text.id }, 'servidor')
      if (!reserved) {
        skipped++
        continue
      }
      let error: string | null = null
      try {
        await send({ to: t.email, ...noticeEmail(found.text.body, month, link) })
      } catch (e) {
        error = e instanceof Error ? e.message : String(e)
        console.error(`aviso ${t.code}: ${error}`)
      }
      if (error === null) sent++
      else failed++
      try {
        await rpc('record_month_notice', { ...who, p_ok: error === null, p_error: error }, 'servidor')
      } catch (e) {
        // O e-mail já saiu (ou falhou); a reserva fica e não é retomada antes de 10 minutos. Segue para os outros.
        console.error(`aviso ${t.code}: resultado não gravado: ${e instanceof Error ? e.message : String(e)}`)
      }
    }
    return reply(200, { enviados: sent, falharam: failed, em_outro_pedido: skipped, ja_enviados: found.already_sent })
  } catch (e) {
    if (e instanceof HttpError) return reply(e.status, { erro: e.message })
    console.error(e)
    return reply(500, { erro: 'Erro inesperado ao avisar os clientes. Tente de novo; se continuar, avise a equipe técnica.' })
  }
})
