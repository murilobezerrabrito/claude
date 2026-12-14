// Termos de uso e política de privacidade (Fase 4a; D-078): antes dos números, o cliente lê e aceita as versões
// aprovadas pela compliance que a conta ainda não aceitou. Versão nova aprovada pede aceite de novo. Sem versão
// aprovada, o app ainda não está liberado. Celular primeiro, nos dois temas.

import { useState } from 'react'
import { Alert } from '../../ui/alert.tsx'
import { Button } from '../../ui/button.tsx'
import { TERMS_TITLE } from '../terms.ts'
import type { ClientTerms } from '../types.ts'
import { Shell } from './Entrar.tsx'

function joined(names: string[]): string {
  return names.length > 1 ? `${names.slice(0, -1).join(', ')} e ${names.at(-1)}` : names[0]
}

export function TermosIndisponiveis({ onSignOut }: { onSignOut: () => void }) {
  return (
    <Shell>
      <h1 className="font-serif text-xl font-semibold">O app ainda não está liberado</h1>
      <p className="text-sm">Os termos de uso ainda não foram publicados. Fale com o seu assessor.</p>
      <Button variant="outline" onClick={onSignOut}>
        Sair
      </Button>
    </Shell>
  )
}

export function Termos(props: {
  terms: ClientTerms
  /** Aviso de cima (ex.: a versão mudou enquanto o cliente lia). */
  notice?: string
  /** Grava o aceite das versões mostradas; erro vira mensagem (ex.: versão nova aprovada no meio da leitura). */
  onAccept: (ids: string[]) => Promise<void>
  onSignOut: () => void
}) {
  const { pending } = props.terms
  const [checked, setChecked] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const names = pending.map((p) => TERMS_TITLE[p.key].toLowerCase())

  const accept = async () => {
    setBusy(true)
    setError(null)
    try {
      await props.onAccept(pending.map((p) => p.id))
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e))
      setBusy(false)
    }
  }

  return (
    <Shell>
      <h1 className="font-serif text-xl font-semibold">{pending.length > 1 ? 'Termos de uso e privacidade' : TERMS_TITLE[pending[0].key]}</h1>
      <p className="text-sm text-muted-foreground">
        {props.terms.first
          ? `Antes de ver os números, leia ${pending.length > 1 ? 'os textos abaixo' : 'o texto abaixo'}.`
          : `${pending.length > 1 ? 'Os textos mudaram' : 'O texto mudou'}. Leia a versão nova para continuar.`}
      </p>
      {props.notice ? <Alert tone="info">{props.notice}</Alert> : null}
      {pending.map((p) => (
        <section key={p.id} className="flex flex-col gap-2" data-testid={`termo-${p.key}`}>
          <h2 className="text-sm font-semibold">
            {TERMS_TITLE[p.key]} <span className="font-normal text-muted-foreground">(versão {p.version})</span>
          </h2>
          <div tabIndex={0} className="max-h-64 overflow-y-auto rounded-md border bg-muted/40 p-3 text-sm whitespace-pre-wrap">
            {p.body}
          </div>
        </section>
      ))}
      <label className="flex items-start gap-2 text-sm">
        <input type="checkbox" className="mt-0.5 size-4 shrink-0 accent-primary" checked={checked} onChange={(e) => setChecked(e.target.checked)} />
        <span>Li e aceito {joined(names.map((n) => (n.startsWith('termos') ? `os ${n}` : `a ${n}`)))}.</span>
      </label>
      {error ? <Alert tone="error">{error}</Alert> : null}
      <Button size="lg" disabled={!checked || busy} onClick={() => void accept()}>
        Aceitar e continuar
      </Button>
      <Button variant="ghost" disabled={busy} onClick={props.onSignOut}>
        Sair
      </Button>
    </Shell>
  )
}
