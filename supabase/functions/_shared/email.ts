// Envio de e-mail pelas funções do servidor (D-079). O provedor vem da configuração do servidor, nunca do navegador:
//   EMAIL_PROVIDER = 'resend' (RESEND_API_KEY, só nos segredos do servidor) ou 'mailpit' (MAILPIT_URL, só no ambiente
//   local, para os testes); EMAIL_FROM é o remetente ("AWARE Investments <avisos@...>").
// Sem configuração, a função responde 503 e nada sai.

import { HttpError } from './server.ts'

export interface Email {
  to: string
  subject: string
  text: string
}

interface Provider {
  send(from: string, email: Email): Promise<void>
}

const resend = (key: string): Provider => ({
  async send(from, email) {
    const res = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ from, to: [email.to], subject: email.subject, text: email.text }),
    })
    if (!res.ok) throw new Error(`O provedor de e-mail respondeu ${res.status}.`)
  },
})

const mailpit = (url: string): Provider => ({
  async send(from, email) {
    const res = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ From: { Email: from }, To: [{ Email: email.to }], Subject: email.subject, Text: email.text }),
    })
    if (!res.ok) throw new Error(`O Mailpit respondeu ${res.status}.`)
  },
})

function provider(): Provider | null {
  const kind = Deno.env.get('EMAIL_PROVIDER') ?? ''
  if (kind === 'resend') {
    const key = Deno.env.get('RESEND_API_KEY') ?? ''
    return key === '' ? null : resend(key)
  }
  if (kind === 'mailpit') {
    const url = Deno.env.get('MAILPIT_URL') ?? ''
    return url === '' ? null : mailpit(url)
  }
  return null
}

/** O remetente e o provedor configurados; sem eles, 503 antes de qualquer envio. */
export function emailSender(): (email: Email) => Promise<void> {
  const p = provider()
  const from = Deno.env.get('EMAIL_FROM') ?? ''
  if (p === null || from === '') throw new HttpError(503, 'O envio de e-mail ainda não está configurado no servidor.')
  return (email) => p.send(from, email)
}
