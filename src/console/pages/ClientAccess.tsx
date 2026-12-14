// Acesso do cliente AI na página da família (SPEC, "1. Entrar"; D-076): a gestão ou o responsável da família cria o
// login com o e-mail do cliente; o servidor gera a senha provisória (vale 72 horas), mostrada uma vez aqui para ser
// passada ao cliente. No primeiro acesso, o cliente troca a senha e cadastra o app autenticador. Um cliente por família
// (o titular); a senha provisória pode ser gerada de novo (esqueceu a senha, ou a provisória venceu) e o acesso pode
// ser tirado. Comitê e compliance só veem.

import { useEffect, useState, type FormEvent } from 'react'
import type { ClientAccess as ClientAccessData, ClientLoginResult } from '../../lib/apiTypes.ts'
import { callFunction, errorText, rpc } from '../api.ts'
import { Alert } from '../../ui/alert.tsx'
import { Badge } from '../../ui/badge.tsx'
import { Button } from '../../ui/button.tsx'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '../../ui/card.tsx'
import { Input } from '../../ui/input.tsx'
import { Label } from '../../ui/label.tsx'

const when = (iso: string | null) => (iso ? new Date(iso).toLocaleString('pt-BR') : '—')

const STATE: Record<ClientAccessData['clients'][number]['state'], { label: string; tone: 'yellow' | 'green' | 'neutral' }> = {
  senha_provisoria: { label: 'Senha provisória', tone: 'yellow' },
  pendente: { label: 'Falta o autenticador', tone: 'yellow' },
  ativo: { label: 'Ativo', tone: 'green' },
}

export function ClientAccess({ household }: { household: string }) {
  const [data, setData] = useState<ClientAccessData | null>(null)
  const [failure, setFailure] = useState<string | null>(null)
  const [notice, setNotice] = useState<string | null>(null)
  const [created, setCreated] = useState<ClientLoginResult | null>(null)
  const [email, setEmail] = useState('')
  const [busy, setBusy] = useState(false)
  const [version, setVersion] = useState(0)

  useEffect(() => {
    let cancelled = false
    rpc<ClientAccessData>('client_access_of', { p_household: household })
      .then((d) => !cancelled && setData(d))
      .catch((e: unknown) => !cancelled && setFailure(errorText(e)))
    return () => {
      cancelled = true
    }
  }, [household, version])

  const act = async (action: () => Promise<void>) => {
    setBusy(true)
    setFailure(null)
    setNotice(null)
    setCreated(null)
    try {
      await action()
      setVersion((v) => v + 1)
    } catch (e) {
      setFailure(errorText(e))
    } finally {
      setBusy(false)
    }
  }
  const createLogin = (to: string) =>
    act(async () => {
      setCreated(await callFunction<ClientLoginResult>('client-login', { household_id: household, email: to }))
      setEmail('')
    })
  const revoke = (userId: string, address: string) => {
    if (!window.confirm(`Tirar o acesso de ${address} ao app? A conta deixa de ver os números da família.`)) return
    void act(async () => {
      await rpc('revoke_client_access', { p_household: household, p_user: userId })
      setNotice(`Acesso de ${address} retirado.`)
    })
  }
  const onSubmit = (e: FormEvent) => {
    e.preventDefault()
    void createLogin(email)
  }

  const active = data?.clients.find((c) => c.state === 'ativo')
  return (
    <Card data-testid="acesso-cliente">
      <CardHeader>
        <CardTitle>Acesso do cliente</CardTitle>
        <CardDescription>
          Crie o login com o e-mail do cliente (titular) e passe a ele a senha provisória, que vale 72 horas. No primeiro acesso, o cliente cria a
          própria senha e cadastra o app autenticador.
        </CardDescription>
      </CardHeader>
      <CardContent className="flex flex-col gap-3">
        {failure ? <Alert tone="error">{failure}</Alert> : null}
        {notice ? <Alert tone="success">{notice}</Alert> : null}
        {created ? (
          <Alert tone="success" data-testid="login-criado">
            <p>
              {created.criacao === 'novo' ? 'Login criado' : 'Senha provisória nova'} para <strong>{created.email}</strong>. Senha provisória:{' '}
              <code className="rounded bg-card px-1.5 py-0.5 font-mono text-foreground" data-testid="senha-provisoria">
                {created.senha_provisoria}
              </code>
            </p>
            <p className="mt-1 text-xs">
              Vale até {when(created.validade)} e só serve para o primeiro acesso. Passe ao cliente por um canal seguro; ela não aparece de novo.
            </p>
          </Alert>
        ) : null}
        {!data && !failure ? <p className="text-sm text-muted-foreground">Carregando…</p> : null}
        {data && data.clients.length === 0 ? <p className="text-sm text-muted-foreground">O cliente ainda não tem login.</p> : null}
        {data?.clients.map((c) => (
          <div key={c.user_id} className="flex flex-wrap items-center justify-between gap-2 rounded-lg border p-3" data-testid="cliente">
            <div className="flex flex-col gap-1 text-sm">
              <span className="font-medium">{c.email}</span>
              <span className="text-xs text-muted-foreground">
                {c.temp_expires_at ? `Senha provisória até ${when(c.temp_expires_at)}` : `Login de ${when(c.created_at)}`} · último acesso:{' '}
                {when(c.last_sign_in_at)}
              </span>
              {c.state !== 'senha_provisoria' ? (
                <span className="text-xs text-muted-foreground" data-testid="aceite-termos">
                  {c.terms_accepted_at ? `Termos aceitos em ${when(c.terms_accepted_at)}` : 'Ainda não aceitou os termos em vigor'}
                </span>
              ) : null}
            </div>
            <div className="flex items-center gap-2">
              <Badge tone={STATE[c.state].tone}>{STATE[c.state].label}</Badge>
              {data.can_manage ? (
                <Button size="sm" variant="outline" disabled={busy} onClick={() => void createLogin(c.email)}>
                  Nova senha provisória
                </Button>
              ) : null}
              {data.can_manage ? (
                <Button size="sm" variant="ghost" disabled={busy} onClick={() => revoke(c.user_id, c.email)}>
                  Tirar acesso
                </Button>
              ) : null}
            </div>
          </div>
        ))}
        {data?.can_manage && !active ? (
          <form onSubmit={onSubmit} className="flex flex-wrap items-end gap-2">
            <div className="flex min-w-64 flex-1 flex-col gap-2">
              <Label htmlFor="email-cliente">{data.clients.length > 0 ? 'Criar o login com outro e-mail (troca o atual)' : 'E-mail do cliente'}</Label>
              <Input id="email-cliente" type="email" value={email} onChange={(e) => setEmail(e.target.value)} required />
            </div>
            <Button type="submit" disabled={busy || email.trim() === ''}>
              Criar login
            </Button>
          </form>
        ) : null}
      </CardContent>
    </Card>
  )
}
