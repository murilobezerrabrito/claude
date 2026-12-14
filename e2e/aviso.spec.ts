// Aviso mensal por e-mail (Fase 4a; D-079): com setembro da Barbosa (AI) fechado e o texto do e-mail aprovado no
// `db:import -- exemplo`, a gestão avisa os clientes pelo console; o e-mail chega ao Mailpit local com o mês e o
// endereço do app, sem valores; quem recebeu não recebe de novo.

import { expect, test } from '@playwright/test'
import { call, ensureUser, localStack, newPassword } from '../scripts/localSupabase.ts'
import { signInWithEnrollment, testUser } from './helpers.ts'

const MAILPIT = 'http://127.0.0.1:54324/api/v1'
const CLIENT = 'e2e.cliente.barbosa@exemplo.invalid'

async function mailpit(path: string, method = 'GET'): Promise<unknown> {
  const res = await fetch(`${MAILPIT}${path}`, { method })
  if (!res.ok) throw new Error(`Mailpit ${path}: ${res.status}`)
  const text = await res.text()
  // As rotas de apagar respondem "ok", sem JSON.
  return method === 'GET' ? JSON.parse(text) : text
}

test('a gestão avisa os clientes do app de que o mês saiu; o e-mail não traz valores', async ({ page }) => {
  const local = localStack()
  await ensureUser(local, CLIENT, 'cliente_ai', newPassword(), 'BAR001')
  // Começa sem aviso de setembro registrado nem e-mail para o cliente (a conta fica de uma execução para outra).
  await call(local, '/rest/v1/client_notices?ref_date=eq.2026-09-30', { admin: true, method: 'DELETE' })
  const query = encodeURIComponent(`to:"${CLIENT}"`)
  await mailpit(`/search?query=${query}`, 'DELETE')

  const gestao = await testUser('e2e.aviso@exemplo.invalid', 'gestao')
  await signInWithEnrollment(page, gestao)
  await page.getByRole('link', { name: 'Mês' }).click()
  await page.getByLabel('Mês de referência').selectOption('2026-09')
  const situation = page.getByTestId('aviso-situacao')
  await expect(situation).toContainText(/[1-9]\d* a avisar/)
  await page.getByRole('button', { name: /^Avisar clientes/ }).click()
  await page.getByRole('button', { name: 'Enviar os avisos' }).click()
  await expect(page.getByText(/clientes? avisados?\.$/)).toBeVisible({ timeout: 30_000 })
  await expect(situation).toContainText('0 a avisar')
  await expect(page.getByRole('button', { name: /^Avisar clientes/ })).toBeDisabled()

  // O e-mail no Mailpit: o mês e o endereço do app, sem valores.
  const found = (await mailpit(`/search?query=${query}`)) as { messages: { ID: string; Subject: string }[] }
  expect(found.messages).toHaveLength(1)
  expect(found.messages[0].Subject).toBe('AWARE Investments: os números de setembro de 2026 já estão no app')
  const message = (await mailpit(`/message/${found.messages[0].ID}`)) as { Text: string }
  expect(message.Text).toContain('setembro de 2026')
  expect(message.Text).toContain('http://127.0.0.1:5173/app/')
  expect(message.Text).not.toMatch(/R\$|\d+(,\d+)?\s?%/)
  expect(message.Text).not.toMatch(/\[(mês|link)\]/)
})
