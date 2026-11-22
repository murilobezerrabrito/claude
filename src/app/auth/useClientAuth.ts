// Entrada do cliente AI (SPEC, "1. Entrar"; D-076): sem cadastro aberto. O responsável cria o login no console e passa
// ao cliente o e-mail e a senha provisória (vale 72 horas). No primeiro acesso, o cliente troca a senha (o banco confere
// que ela mudou) e cadastra o app autenticador; depois, e-mail, senha e o código do autenticador a cada entrada. Sem o
// segundo fator, e enquanto a senha for a provisória, o banco não libera nada (D-042); a sessão dura 30 minutos e fica
// no sessionStorage.

import type { User } from '@supabase/supabase-js'
import { useCallback, useEffect, useRef, useState } from 'react'
import { authMessage } from '../../lib/authMessages.ts'
import { supabase } from '../../lib/supabase.ts'

export type ClientAuthStage =
  | { kind: 'carregando' }
  | { kind: 'criar_senha'; email: string }
  | { kind: 'entrar'; notice?: string }
  | { kind: 'cadastrar_fator'; factorId: string; qrCode: string; secret: string }
  | { kind: 'confirmar_fator'; factorId: string }
  | { kind: 'pronto'; user: User }
  | { kind: 'sem_acesso'; email: string }

/** Regras de senha do Auth (config.toml, D-042): 12 ou mais caracteres, maiúsculas, minúsculas, números e símbolos. */
export function passwordIssue(password: string, confirm: string): string | null {
  if (password.length < 12) return 'A senha precisa de 12 ou mais caracteres.'
  if (!/[a-z]/.test(password) || !/[A-Z]/.test(password)) return 'Use letras maiúsculas e minúsculas.'
  if (!/\d/.test(password)) return 'Use ao menos um número.'
  if (!/[^A-Za-z0-9]/.test(password)) return 'Use ao menos um símbolo, como ! ou #.'
  if (password !== confirm) return 'As duas senhas não são iguais.'
  return null
}

const EXPIRED = 'A senha provisória venceu. Peça uma nova ao seu assessor.'

/** O QR code do Supabase vem como SVG; vira endereço de imagem. */
const qrSource = (qr: string) => (qr.startsWith('data:') ? qr : `data:image/svg+xml;utf8,${encodeURIComponent(qr)}`)

export function useClientAuth() {
  const [stage, setStage] = useState<ClientAuthStage>({ kind: 'carregando' })
  const [error, setError] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)
  const signingOut = useRef(false)
  const signedIn = useRef(false)

  /**
   * Depois da senha (ou ao abrir com sessão): a senha provisória pede a troca primeiro (vencida, a sessão sai); depois,
   * cadastra ou confere o segundo fator e confere o papel de cliente.
   */
  const resolve = useCallback(async () => {
    const { data: login, error: loginError } = await supabase.rpc('client_login_state')
    if (loginError) throw loginError
    const state = login as { must_change_password: boolean; expired: boolean }
    if (state.expired) {
      signingOut.current = true
      await supabase.auth.signOut()
      throw new Error(EXPIRED)
    }
    if (state.must_change_password) {
      const { data } = await supabase.auth.getUser()
      setStage({ kind: 'criar_senha', email: data.user?.email ?? '' })
      return
    }
    const aal = await supabase.auth.mfa.getAuthenticatorAssuranceLevel()
    if (aal.error) throw aal.error
    if (aal.data.currentLevel === 'aal2') {
      const { data: userData, error: userError } = await supabase.auth.getUser()
      if (userError || !userData.user) throw userError ?? new Error('Sessão sem usuário.')
      const { data, error: rolesError } = await supabase.from('user_roles').select('role').eq('user_id', userData.user.id)
      if (rolesError) throw rolesError
      signedIn.current = true
      if (!(data ?? []).some((r: { role: string }) => r.role === 'cliente_ai')) {
        setStage({ kind: 'sem_acesso', email: userData.user.email ?? '' })
        return
      }
      setStage({ kind: 'pronto', user: userData.user })
      return
    }
    const factors = await supabase.auth.mfa.listFactors()
    if (factors.error) throw factors.error
    const verified = factors.data.totp.find((f) => f.status === 'verified')
    if (verified) {
      setStage({ kind: 'confirmar_fator', factorId: verified.id })
      return
    }
    // Primeiro acesso: tira cadastros abandonados e começa um novo.
    for (const f of factors.data.all) {
      if (f.status === 'unverified') await supabase.auth.mfa.unenroll({ factorId: f.id })
    }
    const enrolled = await supabase.auth.mfa.enroll({ factorType: 'totp', friendlyName: 'AWARE Investments' })
    if (enrolled.error) throw enrolled.error
    setStage({ kind: 'cadastrar_fator', factorId: enrolled.data.id, qrCode: qrSource(enrolled.data.totp.qr_code), secret: enrolled.data.totp.secret })
  }, [])

  const run = useCallback(async (action: () => Promise<void>) => {
    setBusy(true)
    setError(null)
    try {
      await action()
    } catch (e) {
      setError(authMessage(e as { message?: string }))
    } finally {
      setBusy(false)
    }
  }, [])

  useEffect(() => {
    let cancelled = false
    // Ao abrir: com sessão guardada, segue de onde parou (troca da senha ou segundo fator); sem ela, para a senha.
    supabase.auth
      .getSession()
      .then(({ data }) => {
        if (cancelled) return
        if (data.session) return resolve()
        setStage({ kind: 'entrar' })
      })
      .catch((e: unknown) => {
        if (cancelled) return
        setError(authMessage(e as { message?: string }))
        setStage({ kind: 'entrar' })
      })
    const { data: sub } = supabase.auth.onAuthStateChange((event) => {
      if (event !== 'SIGNED_OUT') return
      // Fim da sessão (30 minutos), senha provisória vencida ou saída pelo botão.
      const notice = signingOut.current || !signedIn.current ? undefined : 'Sua sessão terminou. Entre de novo para continuar.'
      signingOut.current = false
      signedIn.current = false
      setStage({ kind: 'entrar', notice })
    })
    return () => {
      cancelled = true
      sub.subscription.unsubscribe()
    }
  }, [resolve])

  const signIn = (email: string, password: string) =>
    run(async () => {
      const { error: e } = await supabase.auth.signInWithPassword({ email, password })
      if (e) throw e
      await resolve()
    })

  const createPassword = (password: string, confirm: string) =>
    run(async () => {
      const issue = passwordIssue(password, confirm)
      if (issue) throw new Error(issue)
      const { error: e } = await supabase.auth.updateUser({ password })
      if (e) throw e
      const { error: changed } = await supabase.rpc('client_password_changed')
      if (changed) throw changed
      await resolve()
    })

  const verify = (factorId: string, code: string) =>
    run(async () => {
      const { error: e } = await supabase.auth.mfa.challengeAndVerify({ factorId, code: code.replace(/\s/g, '') })
      if (e) throw e
      await resolve()
    })

  const signOut = () =>
    run(async () => {
      signingOut.current = true
      await supabase.auth.signOut()
    })

  return { stage, error, busy, signIn, createPassword, verify, signOut }
}

export type ClientAuth = ReturnType<typeof useClientAuth>
