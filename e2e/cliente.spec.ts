// Login e entrada do cliente AI (Fase 3; D-076): o responsável cria o login pelo console e vê a senha provisória uma vez;
// no celular, o cliente entra com ela, cria a própria senha (as regras valem; recarregar não pula a troca), cadastra o
// app autenticador e aceita os termos de uso e a política (D-078); a família ainda sem mês fechado mostra o aviso; a senha provisória não serve mais; sai e entra de
// novo com senha e código; no console, o cliente aparece ativo e pode receber uma senha provisória nova. Com o mês
// fechado da Barbosa: um cenário salvo na conta (volta depois de recarregar) e uma sugestão enviada ao assessor.

import { randomUUID } from 'node:crypto'
import { expect, test } from '@playwright/test'
import { call, ensureUser, localStack, newPassword, totp } from '../scripts/localSupabase.ts'
import { signInWithEnrollment } from './helpers.ts'

test('o responsável cria o login; o cliente troca a senha provisória, cadastra o autenticador e entra no app', async ({ page, browser }) => {
  const local = localStack()
  const tag = Date.now().toString(36).toLowerCase()
  const clientEmail = `e2e.cliente.${tag}@exemplo.invalid`
  const responsavel = { email: 'e2e.responsavel@exemplo.invalid', password: newPassword() }
  const ownerId = await ensureUser(local, responsavel.email, 'responsavel', responsavel.password)
  const household = randomUUID()
  await call(local, '/rest/v1/households', {
    admin: true,
    body: {
      id: household, code: `E2E-${tag.toUpperCase()}-K`, name: 'Família K do teste (fictícia)', channel: 'ai', owner_id: ownerId,
      intermediary: 'Corretora do teste (fictícia)', profile_id: 'moderado', weights_source: 'carteira_atual', fee_rate: 0.008, horizon_age: 95, seed: 4321,
    },
  })

  // Console: o responsável cria o login e vê a senha provisória uma vez.
  await signInWithEnrollment(page, responsavel)
  await page.goto(`/familias/${household}`)
  const card = page.getByTestId('acesso-cliente')
  await expect(card.getByText('O cliente ainda não tem login.')).toBeVisible()
  await card.getByLabel('E-mail do cliente').fill(clientEmail.toUpperCase())
  await card.getByRole('button', { name: 'Criar login' }).click()
  await expect(card.getByTestId('login-criado')).toContainText(`Login criado para ${clientEmail}`)
  const provisional = ((await card.getByTestId('senha-provisoria').textContent()) ?? '').trim()
  expect(provisional).toMatch(/^\S{16}$/)
  await expect(card.getByTestId('cliente').getByText('Senha provisória', { exact: true })).toBeVisible()

  // O cliente, no celular: entra com a senha provisória e cria a própria.
  const phone = await browser.newContext({ viewport: { width: 375, height: 812 }, hasTouch: true, isMobile: true, locale: 'pt-BR' })
  const app = await phone.newPage()
  await app.goto('/app')
  await app.getByLabel('E-mail').fill(clientEmail)
  await app.getByLabel('Senha').fill(provisional)
  await app.getByRole('button', { name: 'Entrar' }).click()
  await expect(app.getByRole('heading', { name: 'Crie a sua senha' })).toBeVisible()
  await expect(app.getByText(`Primeiro acesso de ${clientEmail}`, { exact: false })).toBeVisible()
  // Recarregar a página não pula a troca (o banco sabe que a senha é provisória).
  await app.reload()
  await expect(app.getByRole('heading', { name: 'Crie a sua senha' })).toBeVisible()
  await app.getByLabel('Senha nova').fill('curta')
  await app.getByLabel('Repita a senha').fill('curta')
  await app.getByRole('button', { name: 'Criar senha' }).click()
  await expect(app.getByText('A senha precisa de 12 ou mais caracteres.')).toBeVisible()
  const password = newPassword()
  await app.getByLabel('Senha nova').fill(password)
  await app.getByLabel('Repita a senha').fill(password)
  await app.getByRole('button', { name: 'Criar senha' }).click()

  // Cadastra o app autenticador e entra: a família ainda não tem mês fechado.
  await expect(app.getByRole('heading', { name: 'Cadastre o app autenticador' })).toBeVisible()
  const secret = (await app.getByTestId('segredo-totp').textContent()) ?? ''
  await app.getByLabel('Código do app autenticador').fill(totp(secret))
  await app.getByRole('button', { name: 'Confirmar' }).click()

  // Antes dos números, os termos de uso e a política de privacidade (aprovados no `db:import -- exemplo`, D-078).
  await expect(app.getByRole('heading', { name: 'Termos de uso e privacidade' })).toBeVisible()
  await expect(app.getByTestId('termo-termos_uso')).toContainText('Termos de uso do aplicativo AWARE Investments')
  await expect(app.getByTestId('termo-politica_privacidade')).toContainText('Política de privacidade do aplicativo AWARE Investments')
  const accept = app.getByRole('button', { name: 'Aceitar e continuar' })
  await expect(accept).toBeDisabled()
  await app.getByLabel('Li e aceito os termos de uso e a política de privacidade.').check()
  await accept.click()
  await expect(app.getByTestId('sem-mes')).toContainText('Os números do seu primeiro mês ainda não saíram.')
  await expect(app.getByText('Assessoria de investimentos · Corretora do teste (fictícia)')).toBeVisible()
  expect(await app.evaluate('document.documentElement.scrollWidth <= window.innerWidth')).toBe(true)

  // A senha provisória não serve mais; a nova, com o código, sim.
  await app.getByRole('button', { name: 'Sair' }).first().click()
  await app.getByLabel('E-mail').fill(clientEmail)
  await app.getByLabel('Senha').fill(provisional)
  await app.getByRole('button', { name: 'Entrar' }).click()
  await expect(app.getByText('E-mail ou senha incorretos.')).toBeVisible()
  await app.getByLabel('Senha').fill(password)
  await app.getByRole('button', { name: 'Entrar' }).click()
  await expect(app.getByRole('heading', { name: 'Código do app autenticador' })).toBeVisible()
  // Espera o próximo código (o anterior já foi usado no cadastro).
  await new Promise((r) => setTimeout(r, 30_000 - (Date.now() % 30_000) + 500))
  await app.getByLabel('Código do app autenticador').fill(totp(secret))
  await app.getByRole('button', { name: 'Confirmar' }).click()
  // Os termos já aceitos não voltam.
  await expect(app.getByTestId('sem-mes')).toBeVisible()
  await expect(app.getByRole('heading', { name: 'Termos de uso e privacidade' })).toHaveCount(0)
  await phone.close()

  // No console, o cliente aparece ativo: a família não recebe outro login, mas ele pode receber uma senha provisória nova.
  await page.reload()
  await expect(card.getByTestId('cliente').getByText('Ativo', { exact: true })).toBeVisible()
  await expect(card.getByRole('button', { name: 'Criar login' })).toHaveCount(0)
  await expect(card.getByTestId('aceite-termos')).toContainText('Termos aceitos em')
  await card.getByRole('button', { name: 'Nova senha provisória' }).click()
  await expect(card.getByTestId('login-criado')).toContainText(`Senha provisória nova para ${clientEmail}`)
  expect(await page.content()).not.toContain(password)
})

test('com a conta: o mês fechado da família, um cenário salvo na conta e uma sugestão enviada ao assessor', async ({ browser }) => {
  // A Barbosa (AI) tem setembro fechado depois do `db:import -- exemplo`, que a integração contínua roda antes.
  const local = localStack()
  const email = 'e2e.cliente.barbosa@exemplo.invalid'
  const password = newPassword()
  await ensureUser(local, email, 'cliente_ai', password, 'BAR001')
  const phone = await browser.newContext({ viewport: { width: 375, height: 812 }, hasTouch: true, isMobile: true, locale: 'pt-BR' })
  const app = await phone.newPage()
  await app.goto('/app')
  await app.getByLabel('E-mail').fill(email)
  await app.getByLabel('Senha').fill(password)
  await app.getByRole('button', { name: 'Entrar' }).click()
  const secret = (await app.getByTestId('segredo-totp').textContent()) ?? ''
  await app.getByLabel('Código do app autenticador').fill(totp(secret))
  await app.getByRole('button', { name: 'Confirmar' }).click()
  // A conta fica de uma execução para outra: os termos aparecem só se ainda não foram aceitos.
  const terms = app.getByRole('button', { name: 'Aceitar e continuar' })
  await expect(terms.or(app.getByTestId('probabilidade'))).toBeVisible()
  if (await terms.isVisible()) {
    await app.getByRole('checkbox').check()
    await terms.click()
  }

  // Visão geral do mês fechado (setembro), sem a marca de exemplo.
  await expect(app.getByTestId('probabilidade')).toBeVisible()
  await expect(app.getByText('Números de setembro de 2026')).toBeVisible()
  await expect(app.getByText('Exemplo com dados fictícios')).toHaveCount(0)

  // E se?: salva um cenário na conta; depois de recarregar, ele continua lá; apagado, some.
  await app.getByRole('navigation', { name: 'Seções do app' }).getByRole('link', { name: 'E se?' }).click()
  const result = app.getByTestId('chance-cenario')
  await expect(app.getByText(/^Retorno que o plano precisa:/)).toBeVisible({ timeout: 60_000 })
  await app.getByRole('button', { name: 'Gastar 10% a mais' }).click()
  await expect(result).toHaveText(/ vai para /, { timeout: 30_000 })
  await app.getByRole('button', { name: 'Salvar este cenário' }).click()
  await app.getByLabel('Nome do cenário').fill('Gastar mais (e2e)')
  await app.getByRole('button', { name: 'Salvar', exact: true }).click()
  await expect(app.getByTestId('meus-cenarios').getByText('Gastar mais (e2e)')).toBeVisible()
  await expect(app.getByTestId('comparacao')).toContainText('Gastar mais (e2e)')
  await app.reload()
  const mine = app.getByTestId('meus-cenarios').getByTestId('cenario-salvo').filter({ hasText: 'Gastar mais (e2e)' })
  await expect(mine).toBeVisible({ timeout: 30_000 })
  await mine.getByRole('button', { name: 'Abrir' }).click()
  await expect(result).toHaveText(/ vai para /, { timeout: 30_000 })
  await mine.getByRole('button', { name: 'Apagar' }).click()
  await expect(app.getByTestId('meus-cenarios')).toHaveCount(0)

  // Plano: a sugestão vai para o assessor e aparece esperando a resposta.
  // Como calculamos: os termos aceitos ficam para reler.
  await app.getByRole('link', { name: 'Como calculamos' }).click()
  await expect(app.getByTestId('como-termos_uso')).toBeVisible()
  await expect(app.getByTestId('como-politica_privacidade')).toBeVisible()

  await app.getByRole('navigation', { name: 'Seções do app' }).getByRole('link', { name: 'Plano' }).click()
  await app.getByRole('button', { name: 'Sugerir uma mudança' }).click()
  const text = `A viagem de 2027 foi cancelada (e2e ${Date.now()}).`
  await app.getByLabel('Sugestão de mudança no plano').fill(text)
  await app.getByRole('button', { name: 'Enviar ao assessor' }).click()
  await expect(app.getByText('Sugestão enviada ao seu assessor. Ele confirma a mudança no plano.')).toBeVisible()
  const item = app.getByTestId('minhas-sugestoes').getByRole('listitem').filter({ hasText: text })
  await expect(item.getByText('Esperando o assessor')).toBeVisible()
  await expect(app.getByRole('button', { name: 'Sugerir outra mudança' })).toBeVisible()
  await phone.close()

  // Responde a sugestão do teste (o banco limita a 10 pendentes por família).
  const [request] = (await call(local, `/rest/v1/plan_change_requests?payload->>texto=eq.${encodeURIComponent(text)}&select=id`, { admin: true })) as { id: string }[]
  await call(local, `/rest/v1/plan_change_requests?id=eq.${request.id}`, {
    admin: true,
    method: 'PATCH',
    body: { status: 'recusada', reviewed_at: new Date().toISOString(), review_note: 'Resposta automática do teste.' },
  })
})
