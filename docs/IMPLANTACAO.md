# Roteiro de implantação na nuvem (Fase 4b)

Roteiro para pôr o AWARE Objective no ar para o piloto. **Nada deste roteiro roda sem a autorização de Murilo** (CLAUDE.md: recursos em nuvem e serviços pagos só com confirmação). Os valores de verdade (senhas, chaves, domínio) nunca entram no repositório nem na conversa com o Claude Code: quem implanta digita direto no painel ou no terminal.

Decisões de referência: D-042 (segurança no Supabase), D-076 (login do cliente), D-078 (termos), D-079 (aviso mensal), D-080 (publicação).

## 0. Antes de começar

| Item | Quem decide | Situação |
|---|---|---|
| Plano do Supabase. Conferir no momento da contratação: limite de sessão de 30 minutos (`timebox`), ganchos de tentativa de senha e de segundo fator (o bloqueio na 5ª tentativa usa os dois), backups com 30 dias de retenção e região São Paulo | Murilo | Em aberto (D-042) |
| Hospedagem do console e do app (Netlify ou Cloudflare Pages leem o `_headers` e o `_redirects` do build; na Vercel, é preciso um `vercel.json` com os mesmos valores) e domínio | Murilo e TI | Em aberto (D-080) |
| Provedor de e-mail do aviso mensal e o remetente (domínio com SPF, DKIM e DMARC) | Murilo e TI | Em aberto (D-079) |
| Contratos de tratamento de dados com o Supabase, a hospedagem e o provedor de e-mail | Jurídico | Em aberto |
| Textos legais aprovados pela compliance (termos, política, rodapés, e-mail mensal) | Compliance | Rascunhos prontos |
| Teste de invasão independente (ver `docs/CHECKLIST-PENTEST.md`) | Murilo | Antes de qualquer dado real |

Se o plano escolhido não tiver os ganchos de tentativa, o bloqueio depois de 5 erros precisa de outra solução antes do piloto (não subir sem ele: é regra do SPEC).

## 1. Projeto do Supabase

1. Criar o projeto na região **South America (São Paulo)**. Guardar a senha do banco num cofre de senhas da Aware.
2. No terminal, na pasta do projeto: `npx supabase login` e `npx supabase link --project-ref <ref do projeto>`.
3. Conferir que o ambiente local está verde antes de subir: `npm run typecheck`, `npm run lint`, `npm test`, `npx supabase test db` e `E2E_PREVIEW=1 npm run test:e2e`.

## 2. Banco

1. `npx supabase db push` aplica só as migrações. **O seed de exemplo não vai para a nuvem** (não usar `--include-seed`). As migrações já criam os perfis, os buckets privados e os rascunhos dos textos legais.
2. Conferir no painel: as tabelas com acesso por linha ligado (Advisors → Security), os buckets `planilhas` e `relatorios` privados.
3. **Perfis e premissas (pendente):** hoje os três perfis e a versão das premissas só entram pelo seed de exemplo (`src/data/premissas-ilustrativas-2026-10.json`), e o console não tem tela para o comitê cadastrar e aprovar uma versão. Sem eles, não dá para cadastrar família nem rodar o mês. Antes da implantação, falta decidir com Murilo: uma tela de premissas no console (o comitê cadastra, aprova e põe em vigor, com auditoria) ou uma migração com os valores aprovados pelo comitê.

## 3. Login (Auth)

Os valores de `supabase/config.toml` valem para o ambiente local. Na nuvem, conferir um por um no painel (Authentication) ou com `npx supabase config push`, trocando antes os endereços:

- **Site URL:** `https://<domínio>`; **Redirect URLs:** `https://<domínio>/app/`. Sem `localhost`.
- Cadastro fechado (`enable_signup = false`), sem login anônimo.
- Senha: 12 ou mais caracteres, com maiúsculas, minúsculas, números e símbolos.
- Segundo fator por app autenticador ligado; telefone desligado.
- Sessão de 30 minutos (`timebox = 30m`).
- Ganchos: `hook_password_verification_attempt` e `hook_mfa_verification_attempt` (bloqueio na 5ª tentativa).
- Rotação do token de renovação ligada.

## 4. Funções do servidor

1. `npm run sync:engine` (copia o motor para `supabase/functions/_shared/aware`) e conferir que não ficou diferença no git.
2. Segredos (digitados por quem implanta):
   ```bash
   npx supabase secrets set EMAIL_PROVIDER=resend EMAIL_FROM='AWARE Investments <avisos@<domínio>>' APP_URL='https://<domínio>/app/'
   npx supabase secrets set RESEND_API_KEY   # o terminal pede o valor; não pôr no histórico
   ```
   `SUPABASE_URL`, `SUPABASE_ANON_KEY` e `SUPABASE_SERVICE_ROLE_KEY` o Supabase já fornece. **Não** definir `MAILPIT_URL` nem `SGS_BASE_URL` na nuvem.
3. `npx supabase functions deploy client-login market-sync official-run report month-notice`.
4. Medir o tempo da rodada por chamada no servidor de verdade (pendente da D-061): rodar o mês de uma família fictícia e anotar o maior tempo de cálculo mostrado no console.

## 5. Busca diária das séries do Banco Central

Agendar a função `market-sync` uma vez por dia com `pg_cron` e `pg_net`, com a chave do servidor guardada no Vault (nunca no texto do agendamento). Modelo, a rodar no editor SQL do painel:

```sql
-- Guardar a chave uma vez (o valor é digitado no painel, não fica no repositório):
select vault.create_secret('<chave secreta do projeto>', 'market_sync_key');

select cron.schedule('market-sync-diario', '7 22 * * *', $$  -- 19h07 em Brasília, depois do dólar e do CDI do dia
  select net.http_post(
    url := 'https://<ref do projeto>.supabase.co/functions/v1/market-sync',
    headers := jsonb_build_object('Content-Type', 'application/json',
      'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'market_sync_key')),
    body := '{}'::jsonb)
$$);
```

No dia seguinte, a página Mercado do console mostra a busca automática e nenhuma série atrasada.

## 6. Backups

- Conferir a retenção do plano. O SPEC pede backups diários com **30 dias**; se o plano guardar menos, contratar a recuperação a um ponto no tempo ou montar uma cópia diária própria (`pg_dump` cifrado num bucket fora do projeto), com decisão registrada.
- Teste de restauração a cada trimestre num projeto separado, com registro de quem fez e do resultado.

## 7. Console e app

1. Build com as variáveis do navegador (só a chave publicável):
   ```bash
   VITE_SUPABASE_URL=https://<ref>.supabase.co VITE_SUPABASE_PUBLISHABLE_KEY=<chave publicável> npm run build
   ```
2. Conferir que nenhuma chave secreta entrou no build: `grep -rE "sb_secret|service_role" dist/` não pode achar nada.
3. Publicar a pasta `dist/` (com `_headers` e `_redirects`). HTTPS obrigatório.
4. Conferir os cabeçalhos: `curl -sI https://<domínio>/app/ | grep -iE "content-security|strict-transport|x-frame|x-content-type|referrer|permissions"` (os seis aparecem) e que `/app/qualquer-coisa` abre o app e `/familias` abre o console.

## 8. Primeiros usuários

1. A primeira pessoa da gestão, do comitê e da compliance é criada no painel (Authentication → Add user, com senha provisória entregue em mãos), e o papel entra pelo editor SQL: `insert into public.user_roles (user_id, role) values ('<id>', 'gestao');`. Cada uma cadastra o app autenticador no primeiro acesso.
2. A compliance aprova os textos legais pelo console (Textos legais). Sem os termos e a política aprovados, o app não libera nada; sem o e-mail mensal aprovado, nenhum aviso sai.
3. Os logins dos clientes AI são criados pelo responsável, no console (D-076).

## 9. Teste de ponta a ponta com contas fictícias

Antes de qualquer dado real, numa família fictícia (código começando com `TESTE-`):

- [ ] Login de cada papel com segundo fator; senha errada 5 vezes bloqueia; o comitê desbloqueia.
- [ ] Sessão cai depois de 30 minutos.
- [ ] Importação, conferência, mapeamento, rodada e fechamento do mês.
- [ ] Relatório: rascunho, quatro olhos, aprovação, PDF guardado e baixado (download na auditoria).
- [ ] Cliente AI: login criado pelo responsável, troca da senha, autenticador, aceite dos termos, números do mês, "E se?", cenário salvo, sugestão ao assessor.
- [ ] Aviso mensal: chega ao e-mail de teste, sem valores, com o endereço do app.
- [ ] Busca das séries pelo agendamento.
- [ ] Auditoria registra cada passo.

Depois: apagar a família e as contas fictícias, com registro, e só então o teste de invasão e os dados reais.

## 10. Se algo der errado

- Função com erro: `npx supabase functions deploy <nome>` com a versão anterior do git.
- Migração com erro: não editar migração já aplicada; criar uma migração nova que corrige.
- Vazamento ou suspeita: tirar o acesso dos clientes (Tirar acesso, no console), avisar o encarregado de dados e seguir o plano de incidentes da Aware.
