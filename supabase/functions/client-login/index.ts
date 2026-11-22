// Login do cliente AI criado pelo responsável (D-076; SPEC, "1. Entrar"). O console pede
//   { household_id, email }
// com o token de quem cria o login (a gestão ou o responsável da família, com segundo fator). O banco confere o pedido;
// esta função gera a senha provisória (16 caracteres, com maiúsculas, minúsculas, números e símbolos), cria a conta no
// Auth (ou troca a senha da conta do cliente da família) e o banco grava o papel e a validade (72 horas). A senha
// provisória volta só nesta resposta, para quem criou passar ao cliente; no primeiro acesso, o cliente a troca.

import { authSetClientPassword, bearer, CORS, HttpError, reply, rpc } from '../_shared/server.ts'

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/
// Sem letras e números que se confundem ao ditar ou copiar (I, l, O, 0, 1).
const GROUPS = ['ABCDEFGHJKLMNPQRSTUVWXYZ', 'abcdefghijkmnpqrstuvwxyz', '23456789', '!#$%&*+-=?@']

function randomIndex(n: number): number {
  const limit = Math.floor(0x100000000 / n) * n
  const buf = new Uint32Array(1)
  for (;;) {
    crypto.getRandomValues(buf)
    if (buf[0] < limit) return buf[0] % n
  }
}

/** Senha provisória de 16 caracteres, com ao menos um de cada grupo (as regras do Auth, D-042). */
export function temporaryPassword(): string {
  const all = GROUPS.join('')
  const chars = GROUPS.map((g) => g[randomIndex(g.length)])
  while (chars.length < 16) chars.push(all[randomIndex(all.length)])
  for (let i = chars.length - 1; i > 0; i--) {
    const j = randomIndex(i + 1)
    ;[chars[i], chars[j]] = [chars[j], chars[i]]
  }
  return chars.join('')
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS })
  if (req.method !== 'POST') return reply(405, { erro: 'Use POST.' })
  try {
    const token = bearer(req, 'Entre no console para criar o login do cliente.')
    const body = (await req.json().catch(() => null)) as { household_id?: unknown; email?: unknown } | null
    if (!body || typeof body.household_id !== 'string' || !UUID.test(body.household_id)) throw new HttpError(400, 'Pedido sem a família.')
    if (typeof body.email !== 'string') throw new HttpError(400, 'Pedido sem o e-mail.')
    const check = await rpc<{ actor: string; email: string; user_id: string | null; state: 'novo' | 'nova_senha' }>(
      'client_login_check',
      { p_household: body.household_id, p_email: body.email },
      { user: token },
    )
    const password = temporaryPassword()
    const userId = await authSetClientPassword(check.email, check.user_id, password)
    const recorded = await rpc<{ email: string; state: string; expires_at: string }>(
      'record_client_login',
      { p_actor: check.actor, p_household: body.household_id, p_user: userId, p_email: check.email },
      'servidor',
    )
    return reply(200, { email: recorded.email, criacao: check.state, senha_provisoria: password, validade: recorded.expires_at })
  } catch (e) {
    if (e instanceof HttpError) return reply(e.status, { erro: e.message })
    console.error(e)
    return reply(500, { erro: 'Erro inesperado ao criar o login. Tente de novo; se continuar, avise a equipe técnica.' })
  }
})
