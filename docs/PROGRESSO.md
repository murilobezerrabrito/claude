# Progresso do AWARE Objective

## Status atual

- **Rota 2 adotada** em 02/10/2026 (D-024): app para os clientes AI; relatório mensal da gestão para os clientes CADM. A documentação foi atualizada para a nova rota; o `docs/SPEC.md` é a fonte única, e `docs/ROTA-2.md` fica como registro da mudança.
- **Fase 0 (fundação e motor, sem servidor): concluída** em 02/10/2026, no commit `b875e27` (último commit de código: `c1006e0`), com a integração contínua verde.
- **Fase 1 (relatório de exemplo, sem servidor):** iniciada em 04/10/2026 e **concluída** em 05/10/2026: Murilo aprovou o PDF de out/2026, com as cores da AWARE (azul-escuro e branco), e confirmou em 06/10/2026 a aprovação do Alex.
- **Fase 2 (ciclo mensal interno, com dados reais): em andamento** desde 05/10/2026. Etapa 1 (Supabase local, acesso por linha, segundo fator e pgTAP) concluída. Etapa 2 (importação, conferência, mapeamento de ativos e fechamento do mês) concluída em 06/10/2026, menos a leitura de XLSX, que espera a rede (D-056). Etapa 3 concluída em 30/10/2026: parte 3a (console com login, Mês e Mapeamento) aprovada por Murilo no ponto de parada A; parte 3b (rodada oficial em lote numa Edge Function e famílias com a chance) pronta em 10/10/2026, abaixo do limite do ponto de parada B (1,5 s por chamada) no servidor local; parte 3c (cadastro da família e editor do plano com versões) pronta em 10/10/2026; parte 3d (séries do Banco Central: função de busca, página Mercado e aviso de série atrasada) pronta em 30/10/2026, com respostas gravadas no formato do SGS (a chamada real espera a rede). Etapa 4 (relatórios no banco) concluída em 20/11/2026: o relatório de out/2026 da Andrade feito pelo fluxo do banco foi aprovado por Murilo no ponto de parada D, com os mesmos números do relatório da Fase 1.
- **Fase 3 (app dos clientes AI): etapas 3a a 3e feitas** em 21/11/2026, no ambiente local, com o portão da fase cumprido aqui (tela inicial em 375 px e no tema escuro; "E se?" em até ~0,36 s com a CPU 6x mais lenta; teste de vazamento do papel cliente_ai; uso de ponta a ponta com contas fictícias). Decisões D-072 a D-076 confirmadas por Murilo (a D-074, convite por e-mail, foi trocada pela D-076, login criado pelo responsável); falta, como na Fase 2, o que depende da nuvem e de dados reais (D-071).
- **Fase 4 (piloto): etapa 4a feita no ambiente local** em 14/12/2026 (Murilo: "pode começar"): termos de uso e política com aceite no app (D-078), aviso mensal por e-mail sem valores (D-079), cabeçalhos de segurança e rotas da publicação (D-080) e os roteiros de implantação, do teste de invasão e do fechamento do mês. Ponto de parada: Murilo revisa os textos, o e-mail e os roteiros. A revisão encontrou o que o console ainda não tem e o SPEC pede para operar de verdade: premissas e perfis (comitê), usuários internos e os pedidos do titular pela LGPD. Nada foi criado na nuvem.
- **Branch:** `claude/bold-pascal-rd6kif`, hoje o branch principal do repositório (D-002, D-026, D-028 e D-045). Não há pull request aberto.
- **Próximo passo:** ponto de parada da etapa 4a. Murilo revisa os rascunhos dos termos, da política e do e-mail mensal (a compliance e o jurídico completam os campos `[preencher: ...]`) e os três roteiros (`docs/IMPLANTACAO.md`, `docs/CHECKLIST-PENTEST.md` e `docs/CHECKLIST-FECHAMENTO.md`), e decide se as quatro lacunas do console (premissas, perfis, usuários e pedidos do titular) entram antes da nuvem. Seguem com Murilo: o plano do Supabase (D-042), a hospedagem e o domínio (D-080), o provedor de e-mail (D-079), a empresa do teste de invasão, os itens da D-070 e os modelos de e-mail sem uso em `supabase/templates/`.
- **Pendente da Fase 2:** com as quatro etapas da Fase 2 feitas no ambiente local, o portão da fase pede o que só existe fora dele: o projeto na nuvem (região São Paulo, só com autorização de Murilo, e antes a escolha do plano do Supabase, D-042), uma família CADM real anonimizada importada, conferida e com relatório aprovado, os textos legais aprovados pela compliance de verdade e a rodada de todas as famílias CADM em menos de 20 minutos. Murilo também confirma os itens da D-070 que vieram da revisão de código. XLSX e a chamada real ao Banco Central esperam a rede (D-044, D-056; em 30/10/2026 o proxy do ambiente ainda recusava os dois endereços). O tempo por chamada da rodada e o agendamento diário das séries ficam para a etapa da nuvem.

### Comandos de teste

```bash
npm install
npm run typecheck     # tsc -b: motor (só ES2023), interface, testes e scripts
npm run lint          # ESLint; barra imports externos e imports sem .ts no motor
npm test              # Vitest: 412 testes, incluindo T01 a T20, textos, números congelados, o PDF do relatório, o relatório montado das rodadas, os cenários, o seed, a importação, a rodada por partes, o console, o esquema do plano e as séries do Banco Central, com as paridades (~30 s)
npm run test:engine   # só o motor
npm run reference     # Família Andrade com 50.000 trajetórias contra reference/resultados_referencia.json (~6 a 12 s)
npm run report:snapshot  # regrava src/data/relatorios/andrade-2026-10.json (relatório de exemplo, ~11 s)
npm run report:pdf    # gera relatorios-pdf/andrade-2026-10.pdf (fora do git) a partir do snapshot
npm run dev           # página local com a prévia do relatório, "Baixar PDF" e o modo apresentação; o app dos clientes AI em /app (entrada de verdade) e /app/exemplo (Andrade, sem login)
npm run app:example   # regrava src/data/app/andrade-2026-10.json (o mês da Andrade como cliente AI, para o app sem banco)

# Banco local (Fase 2; precisa do Docker ligado)
npm run db:start      # Supabase local com as migrações e o seed fictício (nesta sessão na nuvem: SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io, D-044)
npm run db:test       # testes pgTAP (764)
npx supabase functions serve   # funções do servidor (official-run, market-sync e report), num terminal à parte, quando o db:start exclui o edge-runtime
npm run db:import -- exemplo   # importação de exemplo de ponta a ponta, com login e segundo fator: setembro rodado e fechado, outubro rodado, a Andrade conferida contra src/report e o rascunho do relatório de out/2026 (com os três cenários) conferido contra o da Fase 1, e o app do cliente AI da Barbosa pelo banco (mês fechado montado no aparelho, "E se?" igual à rodada oficial, cenário salvo e sugestão confirmada)
npm run db:import             # lista os comandos: previa, pl, conferir, fila, mapear, situacao, rodar, fechar
npm run sync:engine   # copia o motor, src/report, src/market e a formatação para supabase/functions/_shared/aware (--check só confere)
npm run db:plan-cases # regrava supabase/tests/12_paridade_plano.test.sql a partir de src/data/plano/casos-invalidos.json
npm run db:market-cases  # regrava supabase/tests/14_paridade_mercado.test.sql a partir de SERIES (src/market/sgs.ts)
npm run market:sync   # busca as séries do Banco Central pela função market-sync, no Supabase local, como a gestão (precisa da rede)
npm run market:check  # só testa a conexão com o SGS (/ultimos/3); nesta sessão na nuvem: NODE_USE_ENV_PROXY=1 npm run market:check
npm run env:local     # grava .env.local com o Supabase local, para o console (npm run dev)
npm run test:e2e      # console no navegador (Playwright): login com segundo fator, importação, conferência, mapeamento, rodada em lote, famílias com a chance (famílias e mês próprios, D-064), cadastro e versões do plano, séries do Banco Central (busca simulada, D-069) e o relatório do mês (rascunho, cenário, quatro olhos, PDF guardado, apresentação, banker e auditoria); o app dos clientes AI em 375 px nos dois temas, com o fluxo do "E se?"; a sugestão do cliente respondida pelo responsável no console; o login do cliente criado pelo responsável (console → senha provisória → troca da senha, autenticador, aceite dos termos e entrada no celular); e o aviso mensal por e-mail (console → Mailpit, sem valores)
npm run db:reset      # refaz o banco local (migrações e seed)
npm run db:seed       # regrava supabase/seed.sql a partir de src/data
npm run db:stop
```

## Fases e portões (Rota 2)

| Fase | O quê | Branch | Portão | Status |
|---|---|---|---|---|
| 0 | Fundação e motor, sem servidor | `fase-0-motor` | Testes 1 a 14 passando, `npm run reference` dentro das tolerâncias e `revisor-motor` sem divergências abertas | **Cumprido** (02/10/2026) |
| 1 | Relatório de exemplo, sem servidor | `fase-1-relatorio-exemplo` | Testes do motor e `npm run reference` com os resultados novos; testes da ponte (hashes dos extremos e soma em trajetórias); `revisor-motor` sem divergências; PDF de out/2026 da Andrade aprovado por Murilo e Alex | **Cumprido** (05/10/2026); aprovação do Alex confirmada por Murilo em 06/10/2026 |
| 2 | Ciclo mensal interno, com dados reais | `fase-2-ciclo-mensal` | pgTAP passando; família CADM real anonimizada importada, conferida e com relatório aprovado; textos do relatório aprovados por compliance; rodada de todas as famílias CADM em menos de 20 minutos | Em andamento (etapas 1 a 4 concluídas no ambiente local; o portão pede a nuvem e dados reais anonimizados; faltam o XLSX da etapa 2 e a chamada real ao SGS, que esperam a rede) |
| 3 | App dos clientes AI | `fase-3-app-ai` | Tela inicial em 375 px e tema escuro; "E se?" em menos de 1 s num celular intermediário; vazamento do papel cliente_ai bloqueado; uso de ponta a ponta com contas fictícias | Cumprido no ambiente local (21/11/2026; login do cliente refeito em 22/11/2026, D-076) |
| 4 | Piloto e operação | `fase-4-piloto` | Dois fechamentos sem erro de conferência e retorno da gestão e dos clientes do piloto | Pendente |

## Fase 4: o que foi feito

Plano apresentado em 14/12/2026 e etapa 4a autorizada por Murilo ("pode começar"), só no ambiente local: 4a preparar o piloto (termos e privacidade, e-mail mensal, publicação, roteiros); 4b nuvem, só com autorização; 4c teste de invasão independente; 4d piloto.

### Termos de uso e política de privacidade (14/12/2026, D-078)
- **Banco** (`20261214000100_termos.sql`): os textos legais nascem como rascunho na migração (também na nuvem); novos `termos_uso`, `politica_privacidade` e `email_mensal`; nada com `[preencher` é aprovado; `terms_acceptances` com acesso por linha; `client_terms` e `accept_client_terms`; o cliente só lê os números depois de aceitar a versão aprovada.
- **App:** tela de termos antes dos números; os textos aceitos em "Como calculamos". **Console:** quando o cliente aceitou; textos longos na página Textos legais.
- **Testes:** pgTAP `18_termos.test.sql` (37); os testes 10, 15, 16 e 17 ajustados; e2e `cliente.spec.ts` com o aceite.

### Aviso mensal por e-mail (14/12/2026, D-079)
- **Banco** (`20261214000200_aviso_mensal.sql`): `client_notices` com acesso por linha; `month_notice_overview` (equipe interna), `month_notice_targets` (gestão, com o texto aprovado e quem falta avisar) e `record_month_notice` (só a chave do servidor, em nome da gestão, com auditoria).
- **Função** `month-notice` e `_shared/email.ts`: preenche `[mês]` e `[link]`, envia um e-mail por cliente e grava cada resultado; provedor `resend` ou `mailpit` pela configuração do servidor.
- **Console:** cartão "Aviso aos clientes do app" na página Mês. **Local:** `[edge_runtime.secrets]` do `config.toml` aponta para o Mailpit; a integração contínua volta a subir o Mailpit.
- **Testes:** pgTAP `19_aviso_mensal.test.sql` (38); e2e `aviso.spec.ts` (o e-mail chega ao Mailpit com o mês e o endereço do app, sem valores).
- **Contagens:** `npm test` 412 (com os cabeçalhos); pgTAP 764; e2e 14.
- **Revisão de código** (14/12/2026, sobre a etapa 4a): o aviso agora reserva cada cliente antes de enviar (nada de e-mail em dobro com dois pedidos ao mesmo tempo, e uma falha ao gravar não para os outros envios); o cartão do aviso aparece só para gestão, comitê e compliance; o aceite grava só as versões conferidas; uma versão nova dos termos durante o uso leva o cliente de volta à tela de aceite.
- **Ambiente:** liberado `pkg-containers.githubusercontent.com`, para baixar do ghcr.io as imagens do Supabase local (o Docker Hub limitava os downloads).

### Publicação (14/12/2026, D-080)
- `src/deploy/securityHeaders.ts`: a política de conteúdo e os outros cabeçalhos; o build grava `dist/_headers` e `dist/_redirects`; a prévia aplica os mesmos cabeçalhos. Teste unitário (5).
- `E2E_PREVIEW=1 npm run test:e2e` roda os testes no navegador contra o build de produção; a integração contínua passou a usar esse modo. Os 14 passam, sem violação da política no navegador.

### Roteiros (14/12/2026)
- `docs/IMPLANTACAO.md` (Fase 4b: projeto em São Paulo, migrações sem o seed, login, segredos, funções, agendamento das séries, backups, publicação, primeiros usuários, teste com contas fictícias).
- `docs/CHECKLIST-PENTEST.md` (escopo e pontos de atenção para a empresa do teste de invasão).
- `docs/CHECKLIST-FECHAMENTO.md` (o mês do piloto, passo a passo).

### O que falta no console para operar de verdade (achado na revisão dos roteiros)
O SPEC pede e o console ainda não tem; hoje só existem pelo seed de exemplo ou por SQL:
1. **Premissas (comitê):** editor de versões, validação da matriz, rascunho → aprovada → vigente, recálculo das famílias. Sem uma versão vigente, nada roda na nuvem.
2. **Perfis de alocação (comitê):** pesos-alvo por perfil. Sem perfis, não dá para cadastrar família.
3. **Usuários internos e convites (comitê):** criar usuário, dar e tirar papel, desbloquear pelo console.
4. **LGPD, pedidos do titular:** exportar e excluir os dados a pedido, com o pedido registrado.

## Fase 3: o que foi feito

Plano aprovado em 20/11/2026 (D-071; escolhas da 3a na D-072): 3a telas com a Família Andrade, sem banco (ponto de parada E); 3b banco do cliente; 3c convite e entrada; 3d telas ligadas ao banco e ajustes do canal; 3e fechamento.

### Login do cliente criado pelo responsável (22/11/2026, D-076)

Murilo trocou o convite por e-mail (D-074) pelo login criado pelo responsável.
- **Banco** (`20261122000100_login_cliente.sql`): saem `client_invite_check` e `record_client_invite`; entram `client_login_check`, `record_client_login` (só a chave do servidor), `client_login_state` e `client_password_changed`, e a tabela `app.client_logins` (marca de troca, validade de 72 horas e o hash da provisória, com acesso por linha e sem leitura pela API). Com a senha provisória, `client_month` e as demais funções do cliente recusam (`senha_provisoria`); a situação da conta passa a ter "senha provisória", "pendente" (falta o autenticador) e "ativo".
- **Função** `client-login` (no lugar de `client-invite`): gera a senha provisória, cria a conta (ou troca a senha da conta do cliente da família) e devolve a senha só nesta resposta.
- **Auth:** voltam os valores de antes do convite (sem os endereços de retorno do app, link de 1 hora, sem modelos de e-mail); a integração contínua deixa de subir o Mailpit. Os arquivos `supabase/templates/convite.html` e `criar-senha.html` ficaram sem uso.
- **Console:** o cartão "Acesso do cliente" cria o login, mostra a senha provisória uma vez, gera uma senha provisória nova e tira o acesso.
- **App:** entrada com e-mail e senha provisória, troca da senha (o banco confere; recarregar não pula), autenticador; sem leitura de link no endereço.
- **Testes:** pgTAP `17_login_cliente.test.sql` (42, no lugar do `17_convite`); e2e `cliente.spec.ts` refeito (login criado no console, senha provisória, troca, autenticador, a provisória recusada depois da troca, cliente ativo e senha provisória nova).
- **Contagens:** `npm test` 407; pgTAP 689; e2e 13.

### Etapa 3e: fechamento (21/11/2026)

- **Revisão de código** (`/code-review` em `de39354..HEAD`, nível alto): 9 achados, 8 corrigidos:
  - recarregar a página na etapa de criar a senha pulava a senha (a sessão do link ficava na aba): marca na aba até a senha ser criada, com e2e;
  - worker do "E se?" que não carrega ou cai deixava "Calculando" para sempre: os pedidos recebem o erro;
  - anos da venda sempre os do primeiro imóvel: agora os do imóvel escolhido, e a venda começa no primeiro ano dele;
  - cenário repetido não era reconhecido depois de voltar do banco (ordem das chaves do jsonb): comparação pela forma canônica;
  - o cenário salvo podia levar hipóteses diferentes do nome sugerido: salva o que estava na tela quando o formulário abriu;
  - a mensagem de erro do "E se?" não sumia; depois de uma sugestão, não dava para mandar outra (com e2e);
  - linha da ponte: meio ponto para cima ou para baixo arredonda igual (teste).
  - O nono (trabalho fora do branch `fase-3-app-ai`) não se aplica: o projeto usa `claude/bold-pascal-rd6kif` como branch principal (D-002, D-026, D-028 e D-045).
- **Motor:** só o `sliceMarket` mudou na fase (etapa 3a), revisado pelo `revisor-motor` sem divergências.
- **Portão da Fase 3** (SPEC, "Plano de entrega por fases"), no ambiente local:
  - tela inicial em 375 px e no tema escuro: `e2e/app.spec.ts` (claro e escuro, sem rolagem lateral) e `cliente.spec.ts` (no celular, com a conta);
  - "E se?" em menos de 1 s num celular intermediário: ~0,15 a 0,22 s por cenário com a CPU 4x mais lenta (até ~0,36 s a 6x), etapa 3a;
  - teste de vazamento do papel cliente_ai: `supabase/tests/16_cliente_ai.test.sql`;
  - uso de ponta a ponta com contas fictícias: `e2e/cliente.spec.ts` (convite pelo console, e-mail, senha, autenticador, app com o mês fechado, cenário salvo e sugestão) e `sugestoes.spec.ts` (a resposta do responsável).
- **Contagens finais:** `npm test` 407; pgTAP 678; e2e 13.

### Etapa 3d: telas ligadas ao banco (21/11/2026)

- **Ações do cliente** (`src/app/actions.ts`, D-075): salvar e apagar cenário e sugerir mudança, pelo banco com a conta (`save_client_scenario`, `delete_client_scenario`, `suggest_plan_change`) e só na tela no exemplo.
- **"E se?":** salvar grava na conta e põe o cenário na comparação (até 3); "Meus cenários" abre nos controles (`fromParams`, com teste de ida e volta), compara ou apaga; o salvo que não cabe mais no mês fica marcado.
- **Plano:** a sugestão vai para o assessor; a lista mostra a situação e a nota da resposta.
- **Ajustes do canal:** já cobertos (carteira atual e custo do cadastro nas entradas, linha da ponte, rodapé e aviso aprovados, intermediário no topo).
- **Testes:** e2e `cliente.spec.ts` ganhou o caso com a conta e o mês fechado da Barbosa (o cenário salvo volta depois de recarregar e é apagado; a sugestão aparece esperando o assessor); `controls.test.ts` com `fromParams`.
- **Contagens:** `npm test` 407; pgTAP 678; e2e 13. Build: app 69 kB, worker 31 kB.

### Etapa 3c: convite e entrada do cliente (21/11/2026)

- **Banco** (`20261121000200_convite.sql`, D-074): `client_invite_check` (com o token de quem convida: gestão ou responsável da família AI ativa, segundo fator, e-mail válido, não interno, não de outra família, família sem cliente ativo), `record_client_invite` (só a chave do servidor: grava o papel, troca o convite pendente, auditoria `convidar_cliente`), `client_access_of` (situação no console: pendente ou ativo) e `revoke_client_access` (auditoria `tirar_acesso_cliente`). O pgTAP pegou uma falha antes do commit: o Supabase dá execução às funções para `authenticated` por padrão, e `record_client_invite` ficava ao alcance do navegador; a permissão foi tirada e o teste ficou.
- **Função** `client-invite`: confere, convida pelo Auth (`/auth/v1/invite`) ou, para quem abriu o convite e não terminou, manda o link de criar senha (`/auth/v1/recover`), e grava; a resposta não traz o link.
- **Auth** (`config.toml`): `/app/entrar` na lista de endereços; links de 24 horas; e-mails em português (`supabase/templates/convite.html` e `criar-senha.html`).
- **Console:** cartão "Acesso do cliente" na página da família AI (`ClientAccess.tsx`): convidar, reenviar, trocar o e-mail pendente e tirar o acesso.
- **App:** `useClientAuth` (link do e-mail lido uma vez, senha nova com as regras, cadastro do autenticador, senha e código, fim da sessão) e a tela Entrar de verdade; `/app` mostra o mês fechado da própria família (`loadClientView`) ou, sem mês fechado, o aviso de boas-vindas com o intermediário; `/app/exemplo` mostra a Andrade sem login.
- **Testes:** pgTAP `17_convite.test.sql` (31); e2e `cliente.spec.ts` (o responsável convida sem ver o link; o e-mail chega no Mailpit; no celular, senha recusada pelas regras, senha boa, autenticador, aviso sem mês, sair e entrar com senha e código, link usado de novo recusado; no console, cliente ativo e sem novo convite); `app.spec.ts` passa a usar `/app/exemplo`. A integração contínua sobe o Mailpit.
- **Contagens:** `npm test` 406; pgTAP 678; e2e 12.

### Etapa 3b: o banco do cliente AI (21/11/2026)

- **Migração** `20261121000100_cliente_ai.sql` (D-073):
  - o cliente lê só por `client_month`: o mês fechado mais recente da própria família, os meses fechados até ele (pacote de entradas e rodada publicada), a ponte, o IPCA, o CDI do período, os textos legais aprovados, os seus cenários salvos e as suas sugestões; cada leitura vai para a auditoria (`cliente_ver_mes`);
  - saem as políticas de leitura direta das tabelas de família para o cliente; `list_households` e `household_detail` deixam de atendê-lo (`app.can_read_household` sem o cliente);
  - as entradas vão sem o banker e sem perfis-modelo (`app.client_pkg`);
  - cenários: `save_client_scenario` (até 20, nome único, até 4 KB) e `delete_client_scenario`;
  - sugestões: `suggest_plan_change` (5 a 1.000 caracteres, até 10 pendentes, com a versão do plano em vigor); `plan_change_requests_of` e `review_plan_change` para o responsável e a gestão (recusar pede a nota; coluna nova `review_note`).
- **App** (`src/app/clientView.ts`): `buildClientView` monta a visão do mês no aparelho com `assembleReportSnapshot` (sem simular) e o histórico de cada mês; `npm run app:example` passa a gravar o exemplo da Andrade pelo mesmo caminho, com as entradas no formato do banco. Os números do exemplo não mudaram (só os hashes de entrada, sem os perfis-modelo).
- **Console:** cartão "Sugestões do cliente" na página da família AI (`PlanRequests.tsx`), com confirmar e recusar.
- **Testes:**
  - pgTAP `16_cliente_ai.test.sql` (68), o teste de vazamento do portão: o cliente não lê outra família, famílias CADM, relatórios, a auditoria, mês só rodado nem rascunho de texto legal; nada direto das tabelas; sem segundo fator, nada; conta com duas famílias e família encerrada recusadas; cenários, sugestões, a fila do responsável e a auditoria. `01_acesso`, `06_importacao` e `10_rodada` ajustados à leitura só pela função;
  - `clientView.test.ts`: o exemplo gravado sai de `buildClientView`, histórico, família sem mês fechado e erros de montagem;
  - `db:import exemplo`: o cliente fictício da Barbosa entra com segundo fator, lê setembro (o último mês fechado da AI), a chance no app é a publicada, e o "E se?" sem mudanças com 10.000 trajetórias dá o mesmo número; salva e apaga um cenário; sugere, e a gestão confirma;
  - e2e `sugestoes.spec.ts`: o cliente sugere, o responsável vê a fila no console, recusar pede a nota, confirma, e o cliente recebe a resposta.
- **Contagens:** `npm test` 406; pgTAP 647; e2e 11.
- **Ordem do pgTAP:** `15_relatorios_fluxo` espera os textos legais do seed em rascunho e falha se rodar depois do `db:import exemplo` (que os aprova); já era assim antes da 3b. A integração contínua roda o pgTAP antes da importação; o `16_cliente_ai` passa nas duas ordens.

### Etapa 3a: as sete telas com a Família Andrade (20/11/2026; ponto de parada E aprovado em 21/11/2026)

- **Ponto de entrada próprio:** `app.html` e `src/app/main.tsx`, servidos em `/app` (plugin `appPage` no `vite.config.ts`; no build, `console` e `app` separados). O app pesa 46 kB e o worker 31 kB, sem o código do console. Componentes visuais e tema saíram do console para `src/ui` e `src/lib/theme.ts`.
- **Dados de exemplo:** `npm run app:example` grava `src/data/app/andrade-2026-10.json` (`ClientMonthView`, `src/app/types.ts`): a Andrade como cliente AI (canal `ai`, pesos da carteira atual), chance oficial de 59%, intermediário fictício e os textos legais do app.
- **Telas** (`src/app/screens`): Visão geral (chance, faixa, variação do mês com a frase da ponte, retorno necessário e leitura), "E se?", Patrimônio, Plano (sugestão de mudança só local nesta etapa), Histórico, Como calculamos (aviso completo) e Entrar (demonstração em dois passos). A moldura (`AppRoot.tsx`) tem a marca da Aware, o intermediário, o tema (sistema, claro, escuro), "Sair" e a navegação embaixo. Termos com explicação ao tocar e rodapé com a data das posições, a versão das premissas e o aviso curto.
- **Gráfico de trajetória** (`TrajectoryChart.tsx`): SVG de 260 px, faixas do cenário ruim ao bom e central, mediana grossa, cenário ruim em vermelho, marcos tracejados, eixo em passos redondos e valores ao tocar; nas comparações, a mediana de cada cenário por cima.
- **"E se?"** (`whatIf.ts`, `controls.ts`, `whatIf.worker.ts`, `useWhatIf.ts`): plano e cenário com 5.000 trajetórias e a mesma semente; a chance oficial (10.000) fica no topo, e a diferença é cenário menos plano nas 5.000. O mercado é sorteado uma vez para 105 anos e recortado para o horizonte de cada cenário (`sliceMarket`, novo no motor; resultado idêntico ao de `simulate`, testado). Roda num Web Worker criado ao abrir o app, que já calcula o plano em segundo plano; controles com 250 ms de espera; até três cenários salvos para comparar (só na sessão nesta etapa); "Quanto posso gastar?" sob demanda.
- **Tempos** (thread principal com a CPU do Chrome desacelerada; o worker não pega a desaceleração do CDP):

  | Cálculo | 1x | 4x (celular intermediário) | 6x |
  |---|---|---|---|
  | Cenário (mercado já sorteado) | ~30 a 40 ms | ~150 a 220 ms | até ~360 ms |
  | Plano ao abrir (sorteia o mercado; em segundo plano) | 0,84 s | 3,7 s | 5,6 s |
  | Quanto posso gastar? | 0,37 s | 1,68 s | 2,46 s |

- **Testes:** `src/app/__tests__` (o "E se?" igual ao `simulate` em vários cenários, mercado reaproveitado; controles e faixas do SPEC), teste do recorte no motor (`sorteios.test.ts`) e `e2e/app.spec.ts` (375 px, temas claro e escuro, todas as telas sem rolagem lateral e o fluxo do "E se?").
- **Revisão do `revisor-motor` (`sliceMarket`):** aprovado, sem divergências. A premissa vale para G e Q (fluxos por trajetória e classe, sem sorteio depois do laço); choques, IPCA e passo final curto ficam fora do mercado; pesos não dependem do horizonte. As três observações menores foram feitas: teste com `paths`, pesos e sem pesos de depois da aposentadoria; `Market` documentado como somente leitura; comentário do `generateMarket` corrigido.
- **Contagens:** `npm test` 399; pgTAP 578 (sem mudança).

## Fase 2: andamento

Plano da etapa 1 aprovado por Murilo em 05/10/2026, com a opção (a) para o registro de leituras (D-041); plano da etapa 2 aprovado em 06/10/2026 ("prossiga"). Etapas:

| # | Etapa | Status |
|---|---|---|
| 1 | Supabase local: migrações, acesso por linha, segundo fator e pgTAP | Concluída |
| 2 | Importação de posições e de aportes e resgates, conferência, mapeamento de ativos e fechamento do mês | Concluída, menos a leitura de XLSX (espera a rede, D-056) |
| 3 | Console, rodada oficial em lote numa Edge Function (tempo de CPU medido) e séries do Banco Central | Concluída em 30/10/2026 (3a aprovada no ponto de parada A; 3b, 3c e 3d prontas); a chamada real ao SGS espera a rede, e o agendamento diário, a etapa da nuvem |
| 4 | Relatórios no banco: rascunho, revisão, quatro olhos, PDF no Storage, apresentação e auditoria | Concluída em 20/11/2026 (ponto de parada D aprovado por Murilo; D-070) |
| — | Nuvem (região São Paulo), só com autorização de Murilo | Pendente |

### Etapa 4: relatórios no banco

Plano aprovado por Murilo em 06/11/2026 ("yes, continue"), com as decisões 1 a 8: (1) rascunho com o mês rodado ou fechado, aprovação só com a família fechada, mudança nos dados descarta a versão aberta (situação "descartado"), sem reabrir mês fechado; (2) números do rascunho e dos cenários montados no servidor a partir da rodada gravada; (3) CDI na página 4, descontada a inflação, só com a série completa; (4) cenários do relatório sem mudança de alocação; (5) nome do cenário automático, o comentário é o único texto livre; (6) "gestor responsável" no cadastro, obrigatório para o rascunho; (7) rascunho só com os textos legais aprovados pela compliance, aprovação recusada se eles mudarem; (8) o banker só vê e baixa os aprovados das suas famílias. Fora do escopo: "E se?" ao vivo no modo apresentação (Fase 3), comentários do banker, telas de usuários e de premissas, retenção, XLSX e SGS real (rede), nuvem. Partes: 4a `src/report`, 4b banco, 4c função `report`, 4d console, ponto de parada D, 4e.

**4a, relatório montado das rodadas publicadas (`src/report`):**
- `assembleReportSnapshot` monta o relatório sem simular, a partir das rodadas gravadas de cada mês, da ponte, do IPCA, do CDI e dos textos legais aprovados (com a versão de cada um); confere a sequência dos meses, o mês de cada rodada e a coerência da ponte. O relatório de exemplo da Fase 1 (`buildReportSnapshot`) calcula as rodadas e usa a mesma montagem: o `andrade-2026-10.json` só ganhou o CDI (vazio), as versões dos textos legais e o contexto dos cenários.
- CDI do mês (`cdiMonthReal`): produto das taxas diárias de todos os dias úteis, descontado o IPCA do mês; sem um dia útil ou sem o IPCA, fica de fora (traço na página 4).
- Cenários do relatório (`scenarios.ts`): os controles do SPEC sem perfil nem pesos, conferidos com as faixas e os passos do SPEC (até três mudanças), nome automático ("Aposentar 3 anos antes (aos 59) e gastar 10% a mais"), cenários prontos de choque iguais a `choques.json`; cada cenário roda 10.000 trajetórias com os sorteios da rodada oficial.
- Classes nas páginas 5 e 7 na ordem da tabela do SPEC, também com as premissas do banco (que vêm em ordem de código).

**4b, banco (`20261106000100_relatorios_status.sql` e `20261106000200_relatorios.sql`):**
- Gestor responsável no cadastro (só CADM); situação "descartado"; uma versão aberta por família e mês; PDF (caminho, hash SHA-256 e tamanho) e apresentação gravados uma vez; o mês que volta para a conferência descarta a versão aberta, com o motivo.
- Funções da gestão (revisão com quatro olhos: quem prepara não aprova), da leitura (gestão, comitê e compliance; banker só os aprovados das suas famílias; cada leitura e cada download na auditoria), do servidor (entradas e gravação do rascunho, dos cenários e do PDF) e dos textos legais (rascunho, aprovação e descarte pela compliance); trilha de auditoria filtrada para a compliance e o comitê; pasta privada `relatorios` no Storage.
- O mesmo cenário (mesmo nome) não entra duas vezes. pgTAP: 89 testes em `15_relatorios_fluxo` (571 no total).

**4c, função `report` (Edge Function):** rascunho (monta o snapshot das rodadas publicadas, sem simular), cenário (confere e roda uma simulação por chamada), PDF (confere o arquivo, guarda na pasta privada com o hash) e baixar (link assinado de 60 segundos). Conferida de ponta a ponta no Supabase local: no servidor local de funções, cada cenário da Andrade custou de 0,4 s a 0,7 s de cálculo (1,0 s a 1,4 s na tela).

**4d, console (pronta em 08/11/2026):**
- Relatórios do mês (`/relatorios`): famílias CADM com a situação do mês, o gestor responsável e a última versão; "Preparar rascunho" (a partir da segunda versão, com motivo) e o que falta quando não dá.
- Página do relatório (`/relatorios/:id`): prévia em PDF com o comentário e os cenários gravados; comentário da gestão; cenários da conversa do mês (até três mudanças, conferidas no navegador com a mesma regra do servidor, com o nome automático antes de rodar); enviar, retirar, aprovar ou devolver (outra pessoa da gestão), descartar com motivo; versões do mês. Na aprovação, o PDF é gerado no navegador e guardado pela função; "Baixar PDF" pelo link assinado; modo apresentação com o PDF guardado; registro da apresentação.
- Textos legais (`/textos-legais`): a compliance grava a versão nova, aprova ou descarta; a equipe interna lê. Auditoria (`/auditoria`, compliance e comitê): período, família e ação, com as ações em português.
- "Gestor responsável" no cadastro da família (sem o campo, gravar o cadastro pelo console apagava o gestor). Datas digitadas em dd/mm/aaaa (o seletor do navegador segue o idioma do sistema). A capa só leva a marca "Exemplo com dados fictícios" no relatório de exemplo da Fase 1.
- Conferido pelas telas no Chromium, com o Supabase local depois do `db:import exemplo`: compliance aprova os textos; gestão 1 põe o banker no cadastro, prepara, comenta, roda os três cenários do exemplo (11%, 50% e 28%, iguais aos da Fase 1), envia e fecha a família; o banker não vê a versão em revisão; gestão 2 aprova (PDF de 60 KB guardado), baixa, apresenta e registra; o banker vê e baixa o aprovado; a auditoria mostra cada passo.
- PDF guardado contra o PDF da Fase 1, página a página: páginas 2, 3 e 5 iguais pixel a pixel; as diferenças são as esperadas: capa sem a marca de exemplo e com o gestor do cadastro, CDI na página 4 (série fictícia do seed), nomes automáticos dos cenários e o comentário na página 6, e o registro do cálculo na página 7 (as entradas do banco têm os identificadores do banco).

**Ponto de parada D (aprovado por Murilo em 20/11/2026, "prossiga"):** o relatório de out/2026 da Andrade feito pelo fluxo do banco, com a comparação página a página com o PDF da Fase 1, as telas e as decisões que entraram na D-070.

**4e, fechamento (pronta em 20/11/2026):**
- `db:import exemplo` termina com o rascunho do relatório de out/2026 da Andrade: a compliance aprova os textos legais, a gestão prepara o rascunho pela função e roda os três cenários do exemplo; 470 números conferidos contra o relatório da Fase 1 (tolerância de 1e-9), com as diferenças esperadas listadas. Pode rodar de novo. Os passos da importação foram para `scripts/importSteps.ts`.
- Teste no navegador `e2e/relatorio.spec.ts`: prepara o próprio mês pela API e passa por todas as telas e papéis (compliance, duas pessoas da gestão, banker); `e2e/mercado.spec.ts` deixou de depender do CDI do seed.
- `/code-review` da etapa 4 (de `f5e3d56` em diante): 10 achados, todos corrigidos: aporte, resgate ou venda depois do horizonte do cenário (passava e não mudava nada); PDF guardado por quem preparou e dois envios ao mesmo tempo (agora só quem aprovou, um arquivo por envio, migração `20261120000100_relatorios_revisao.sql`); valores na auditoria para quem não pode vê-los; ordem de avaliação nas conversões do cenário; rodapé com campo repetido; observação da devolução que voltava; descarte sem ação própria na auditoria; campos da página que passavam de uma versão para outra; dois valores acima de R$ 1 mi com o mesmo nome. O motor não mudou (sem `revisor-motor`).
- Verificação local na ordem da integração contínua: typecheck, lint, 390 testes, referência, 578 testes pgTAP, `db:import exemplo` e 7 testes no navegador.

### Etapa 3: console, rodada oficial em lote e séries do Banco Central

Plano aprovado por Murilo em 09/10/2026 ("aprovado"), em quatro partes: 3a console (login, Mês, Mapeamento), 3b rodada oficial em lote, 3c cadastro e editor do plano, 3d séries do Banco Central. Medição prévia no Node: uma simulação de 10.000 trajetórias da Andrade custa 1,3 s de CPU a frio e 0,7 s a quente; por isso, uma simulação por chamada ao servidor.

**3d, séries do Banco Central (pronta em 30/10/2026):**
- Módulo puro `src/market` (copiado para as funções pelo `sync:engine`): leitura do SGS no formato `dd/MM/aaaa` com as armadilhas do SPEC (janelas de até 3 anos, `dataFinal` sempre preenchida, `/ultimos/N` até 20), conferência de cada linha (faixa plausível, IPCA no dia 1, data repetida), calendário de dias úteis com os feriados nacionais da ANBIMA, "hoje" no horário de Brasília e o atraso de cada série (D-069).
- Edge Function `market-sync`: busca o CDI (12), o IPCA (433) e o dólar de venda (1) do último dado do Banco Central gravado até hoje, as três ao mesmo tempo, tudo ou nada por série; pedem o agendamento (chave do servidor) e a gestão e o comitê, com segundo fator. As partes comuns das funções foram para `_shared/server.ts`.
- Banco (`20261030000100_mercado.sql`): `record_market_sync` (inserção idempotente; valor diferente atualiza e fica contado; confere as linhas de novo), registro de cada busca em `market_syncs`, `market_last_dates` e `market_status` (só a equipe interna, com segundo fator); 31 testes pgTAP em `13_mercado` e 16 na paridade `14_paridade_mercado` (gerada por `npm run db:market-cases`).
- Console: página Mercado (último dado, origem, última busca e situação de cada série; "Buscar agora" para a gestão e o comitê) e o aviso "Séries do Banco Central com atraso" no topo de todas as páginas para a gestão e o comitê, com o atraso calculado no console (aparece mesmo se o agendamento parar).
- Comandos: `npm run market:sync` (pela função, no Supabase local) e `npm run market:check` (só a conexão).
- Testes com respostas no formato do SGS e valores fictícios (`src/data/sgs`); o teste do navegador simula a busca, e a integração contínua nunca chama o SGS de verdade. Conferido aqui, de ponta a ponta, com um SGS falso local que serve essas respostas: 41 linhas novas do CDI; na busca seguinte, 0 novas e 1 atualizada (um valor alterado de propósito).
- `/code-review` da 3d: 9 achados; 8 corrigidos (o aviso que ficava na tela depois da busca, a recusa do banco sem registro, o início da busca em dado fictício, as séries em sequência, a paridade das faixas, a formatação repetida, o erro da consulta sem "Tentar de novo" e a consulta duplicada) e a regra do IPCA registrada na D-069, aprovada por Murilo em 30/10/2026 (com a Selic meta fora).
- Fica para depois: a chamada real ao SGS (a rede do ambiente ainda recusa `api.bcb.gov.br`) e o agendamento diário, todo dia útil à noite (etapa da nuvem).

**3c, cadastro e editor do plano (pronta em 10/10/2026):**
- Página da família (`/familias/:id` e `/familias/nova`): cadastro (canal, banker ou responsável, intermediário, perfil, suitability, custo, idade-limite, semente e situação), editor do plano e a lista de versões; a tela Famílias ganhou "Nova família" e o link de cada família.
- Editor com React Hook Form e o esquema do plano (`src/lib/planSchema.ts`): pessoas, renda e gastos, eventos com mês, bens declarados, metas (legado num campo só) e regras de gasto flexível; cada gravação é uma versão com mês-base, depois de uma confirmação (D-067).
- Banco (`20261010000200_cadastro.sql`): `save_household`, `save_plan_version` (confere a versão de novo, espelha nas tabelas da família e volta para importado os meses a partir do mês-base), `household_editor` e `plan_options`; 51 testes pgTAP em `11_cadastro`.
- Paridade entre o esquema do console e a conferência do banco: 66 casos inválidos nos dois (D-068; pgTAP `12_paridade_plano`, gerado).
- Playwright: cadastro de uma família, erro do esquema, primeira e segunda versão no mesmo mês-base, cadastro atualizado.
- `/code-review` da 3c: 15 achados, todos corrigidos (D-067 e D-068).
- Fica para a Fase 3: a fila de sugestões dos clientes AI.

**3b, rodada oficial em lote (pronta em 10/10/2026; ponto de parada B não acionado):**
- Rodada por partes em `src/report` (`runTasks.ts`): a rodada principal, a com gasto flexível (só com as regras ligadas) e os cinco estados da ponte, cada parte com o hash das suas entradas, conferido na montagem (`assembleRun`). Os números são os mesmos de `officialRun` e `monthAttribution` (testes `rodada-por-partes` e `rodada-servidor`).
- `npm run sync:engine` copia o motor, `src/report` e `src/lib/format.ts` para `supabase/functions/_shared/aware`; o teste `sincronia` falha se a cópia ficar velha.
- Edge Function `official-run`: ações `partes`, `parte` (uma simulação por chamada) e `concluir`; quem pede precisa ser da gestão, com segundo fator; entradas, partes e gravação com a chave do servidor (D-061).
- Banco (`20261010000100_rodada.sql`, 45 testes pgTAP em `10_rodada`): entradas da rodada, partes, gravação (`simulation_runs` só inserção, `monthly_snapshots`, família "rodado"), mês anterior fechado obrigatório, IPCA oficial do mês obrigatório, retrato apagado quando a família volta para "importado", retrato do mês fechado travado, auditoria em nome de quem pediu; `families_overview` e a chance em `month_overview`; o cliente AI só lê retrato e rodada de mês fechado (D-065).
- Console: botão "Rodar o mês" (duas partes em paralelo; a que falha por erro do servidor é refeita sozinha) com o andamento por família e a coluna Chance (D-062); tela Famílias com chance, variação no mês, folga, selo da faixa, data das posições e status do mês, ordenável, com o filtro "precisam de atenção" (D-063).
- `npm run db:import -- exemplo` roda e fecha setembro, roda outubro e confere a Andrade contra `src/report`: chance de 61,95%, variação de −2.456 trajetórias e rentabilidade real de −2,4925%, iguais.
- **Tempo por chamada (ponto de parada B, limite de 1,5 s):** no servidor local de funções, contando a montagem das entradas e a simulação de 10.000 trajetórias, uma chamada de cada vez: de 0,34 s (Costa) a 1,20 s (Barbosa, 52 passos); com o servidor de funções limitado a dois núcleos, como na integração contínua, até 1,16 s. Abaixo do limite, mas perto: famílias mais jovens têm mais passos e podem passar. A confirmação vale só no Supabase hospedado (etapa da nuvem); se passar, a alternativa do SPEC entra antes do piloto.
- Integração contínua: o `supabase start` passa a subir as funções; o teste do navegador tem famílias e mês próprios (D-064).
- `/code-review` da 3b: 15 achados; 14 corrigidos (D-065 e ajustes na D-061 a D-063) e um mantido de propósito (a leitura das entradas registrada a cada chamada, D-041).
- A primeira integração contínua depois da revisão falhou: com quatro simulações simultâneas na máquina de dois núcleos, o servidor local de funções recusou partes por carga (546). Corrigido com duas partes em paralelo, a nova tentativa sozinha e o `db:import` em sequência (D-062), conferido aqui com o servidor de funções limitado a dois núcleos.

**3a, console (pronta em 09/10/2026; aprovada por Murilo no ponto de parada A):**
- `index.html` é o console (D-057): Tailwind, componentes no padrão shadcn/ui em `src/console/ui`, temas claro, escuro e do sistema, menu por papel.
- Login com senha e segundo fator; cadastro do app autenticador no primeiro acesso (D-058).
- Telas: Mês (importação com prévia, PL oficial, conferência por família, confirmação da rentabilidade, apagar importação, fechar o mês), Mapeamento de ativos (fila do comitê) e Famílias (cadastro; a chance chega na 3b). O relatório de exemplo da Fase 1 é um item do menu.
- Planilha original na pasta privada `planilhas` do Storage, antes de confirmar (D-059; 10 testes pgTAP em `09_planilhas`).
- Playwright (`npm run test:e2e`, D-060): 2 testes, também na integração contínua.

### Etapa 2: importação, conferência, mapeamento de ativos e fechamento do mês

- Leitura e validação (`src/import/`, TypeScript puro, sem dependências): planilhas de posições, de aportes e resgates e de PL oficial, com os erros pelo número da linha (D-049); prévia por família e moeda; conversão para o fechamento do relatório (`closingFromRows`) e para as funções do banco. A leitura do arquivo fica em `src/lib/planilhas.ts` (Papa Parse; UTF-8 ou Windows-1252; vírgula, ponto e vírgula ou tabulação). XLSX ainda não (D-056).
- Exemplos fictícios em `src/data/importacao/` (D-055): os da Andrade geram exatamente os fechamentos de set e out/2026 do relatório de exemplo.
- Migrações:
  - `…20261006000100_importacao.sql`: `import_preview`, `import_confirm`, `import_discard`, `import_clear` e `set_official_pl` (D-046, D-048); gatilhos de status do mês, de mês fechado e do fechamento do canal (D-053); colunas de câmbio (D-051); o cliente AI lê só status e PL do mês (D-054).
  - `…20261006000200_conferencia.sql`: `check_month` e `confirm_return` (D-052), `unmapped_assets` e `map_asset` (D-050), `month_overview` (D-054), `close_month` e `close_household_month` (D-053); o mês seguinte reabre quando o anterior muda.
- Testes pgTAP novos (123; 263 no total): `06_importacao` (quem importa, tudo ou nada, reimportação, prévia desatualizada, moedas, apagar, mês fechado, colunas do cliente), `07_conferencia` (PL a 0,01%, fila e mapeamento, dólar, plano, Dietz igual ao de `src/report` a 1e-12, faixa e confirmação por quem importou, IPCA, transferências, mês anterior, cadeia de reabertura) e `08_fechamento` (canal, família atrasada, sem reabertura, quem vê o quê, máscara de valores).
- `npm run db:import` (D-047): o caminho completo pela API, com login de verdade (senha e segundo fator) em usuários fictícios. `exemplo` roda setembro (bloqueio por ativo sem classe, mapeamento do comitê, conferido) e outubro (rentabilidade real: Andrade −2,49%, Barbosa −1,50% e Costa −0,69%, com o aviso de datas aproximadas), e confere a Andrade contra `src/report`. Roda também na integração contínua.
- Conferido que os testes pegam falhas: com a tolerância do PL em 0,02% e sem a trava de mês fechado nas posições, falham exatamente os 2 testes dessas regras; com o banco refeito, todos passam. A trava de confirmação foi conferida com duas sessões ao mesmo tempo: a segunda espera e é recusada como desatualizada, sem duplicar posições.
- `/code-review`: 10 achados, todos corrigidos (os mais sérios: "1.500" virava R$ 1,50; duas confirmações simultâneas somavam linhas; mudar o mês anterior não reabria o seguinte; mês anterior não conferido pulava a faixa de −10% a +10%).

### Etapa 1: Supabase local, acesso por linha, segundo fator e pgTAP

- `supabase/config.toml`: cadastro só por convite, senha forte, segundo fator por app autenticador, sessão de 30 minutos e os ganchos de bloqueio (D-042).
- Migrações (`supabase/migrations/`):
  - `…100_estrutura.sql`: as tabelas do "Modelo de dados" (mais `legal_texts`), com `household_id` em toda tabela de família (D-043).
  - `…200_acesso.sql`: funções de acesso (`app.*`) e política por linha em todas as 26 tabelas; nada sem segundo fator; usuários internos sem leitura direta das tabelas de família (D-041).
  - `…300_integridade.sql`: relatório aprovado imutável e quatro olhos; auditoria só de inserção, com toda escrita registrada; premissas e textos legais aprovados imutáveis; aprovadores com o papel certo.
  - `…400_api_leitura.sql`: `list_households` e `household_detail`, que conferem o papel e gravam cada leitura; versão do plano em vigor; valores escondidos para quem não pode vê-los.
  - `…500_bloqueio.sql`: bloqueio na 5ª tentativa errada de senha ou de segundo fator, até o comitê desbloquear.
- `supabase/seed.sql` (gerado por `npm run db:seed`): só dados fictícios (Família Andrade na CADM, Barbosa na AI, Costa na CADM de outro banker, um usuário fictício por papel, premissas ilustrativas vigentes e os textos legais do SPEC em rascunho). Nunca vai para a nuvem.
- Testes pgTAP (`supabase/tests/`, 140): estrutura e privilégios; vazamento entre famílias para cada papel (o cliente AI da família A não lê nada da B, nem relatórios, auditoria ou famílias CADM); sem segundo fator ninguém lê; leituras registradas; valores escondidos; relatório imutável e quatro olhos; auditoria; premissas e textos; bloqueio, inclusive o caso de quem sabe a senha e tenta códigos do autenticador.
- Conferido de ponta a ponta no Auth local: cadastro aberto recusado; login sem segundo fator sai com `aal1` e a API recusa; 5 senhas erradas bloqueiam e nem a senha certa entra depois; o bloqueio vai para a auditoria.
- Conferido que os testes pegam falhas: com uma política aberta em `people` e o gatilho do relatório desligado, 3 testes falham; com o banco refeito, todos passam.
- Integração contínua: novo job "Banco" sobe o Supabase local e roda o pgTAP a cada envio.
- `/code-review`: 10 achados, todos corrigidos (o mais sério: senha e segundo fator dividiam o contador de bloqueio, e a senha certa zerava os códigos errados).

## Fase 1: o que foi feito

Plano aprovado por Murilo em 04/10/2026. Etapas, uma por commit:

| # | Etapa | Status |
|---|---|---|
| 1 | Motor: pesos explícitos (T15) | Concluída |
| 2 | Motor: sorteios alinhados por trajetória e ano (T16, T17) | Concluída |
| 3a | Referência em Python atualizada (mudança isolada) | Concluída |
| 3b | Motor: passo de 12 meses (T18) | Concluída |
| 4 | Plano corrigido pelo IPCA e entradas do mês (`src/report`) | Concluída |
| 5 | Fechamentos fictícios de set e out/2026 | Concluída |
| 6 | Rentabilidade do mês (T20) | Concluída |
| 7 | Rodada oficial e ponte (T19) | Concluída |
| 8 | Textos, formatação e números congelados | Concluída |
| 9 | PDF de sete páginas | Concluída |
| 10 | Modo apresentação | Concluída |

Pontos de parada combinados: (A) testes antigos que dependem da convenção anual, mostrados antes de alterar; (B) divergências do `revisor-motor`, mostradas antes de corrigir; (C) PDF de out/2026 para Murilo e Alex aprovarem.

### Etapa 1: pesos explícitos

- `weights` no cadastro da família e no cenário (D-029); `Plan.weightsSource` diz a origem e `Plan.profileId` fica null com pesos explícitos.
- Teste 15 (`pesos.test.ts`): com os pesos do perfil, o resultado é idêntico, bit a bit, ao do `profileId` (com e sem gasto flexível), menos o hash das entradas.
- `npm run reference`: as 11 métricas saíram idênticas, bit a bit, às de antes da mudança. A versão do motor segue 0.2.0, porque nenhum número mudou.

### Etapa 2: sorteios alinhados

- `rng.ts` e `returns.ts` (D-030): um gerador por classe (pela chave do código) e um por componente de Q em cada trajetória; o ano t usa o t-ésimo sorteio de cada um. Motor 0.3.0.
- Testes 16 e 17 (`alinhamento.test.ts`): o mesmo mercado com patrimônio e plano diferentes; o ano t igual com outro horizonte; carteiras diferentes combinam os mesmos retornos por classe; os mesmos G e Q com outros retornos, volatilidades e correlações; com ν de 3, 5 ou 7, os mesmos G e as mesmas normais de Q; sem uma classe, com as classes em outra ordem ou com uma classe a mais, cada classe mantém o seu G; um resgate de R$ 1 mil nunca aumenta a chance nem o patrimônio de nenhuma trajetória.
- `bissecoes.test.ts`: o caso de borda do gasto sustentável (k = 3 bate 90% com 2.000 trajetórias e não com 5.000) estava calibrado nos sorteios antigos. Com os novos, as primeiras 2.000 trajetórias da semente 20261002 ficam sempre abaixo das 5.000, então o teste passou a usar a semente 3 com POS de R$ 54.425.000. A lógica testada não mudou.
- Desempenho (T14, Node do ambiente): com o cache quente, de 282 ms para 324 ms; com o cache frio, de cerca de 650 ms para cerca de 780 ms.

Família Andrade, 50.000 trajetórias, semente 20261002 (antes = motor 0.2.0; depois = motor 0.3.0):

| Métrica | Antes | Depois | Referência |
|---|---|---|---|
| Retorno composto líquido | 3,914% | 3,910% | 3,90% |
| Benchmark com legado | 2,981% | 2,981% | 2,98% |
| Benchmark sem legado | 2,770% | 2,770% | 2,77% |
| Folga | 0,933 p.p. | 0,930 p.p. | 0,92 p.p. |
| Probabilidade de sucesso, sem regras | 93,30% | 93,06% | 92,9% |
| Probabilidade do legado, sem regras | 89,32% | 88,91% | 88,6% |
| Patrimônio mediano aos 95, sem regras | R$ 20,87 mi | R$ 20,76 mi | R$ 20,52 mi |
| Probabilidade de sucesso, com regras | 99,26% | 99,31% | 99,3% |
| Chance de corte, trajetória de referência | 34,22% | 34,42% | 34,6% |
| Chance de corte, Guyton-Klinger | 99,60% | 99,59% | 99,6% |
| Gasto sustentável com 90% | R$ 86.677 | R$ 85.691 | R$ 86.698 |

### Etapa 3a: referência em Python (mudança isolada de `reference/`)

- `motor_referencia.py` passou a sortear por trajetória (o ano t na linha t) e a usar o passo de 12 meses a partir de 30/09/2026: 45 passos até ago/2071, o último com 11 meses.
- Na mesma mudança, alinhado ao TypeScript (D-027, aprovado por Murilo): as regras param depois da falha e a trajetória de referência que zera fica em zero.
- `resultados_referencia.json` regenerado com as mesmas tolerâncias. Os números estão na tabela da etapa 3b, coluna "Referência nova".

### Etapa 3b: passo de 12 meses

- `plan.ts` (D-031): data de referência no último dia do mês; o passo t vai do mês seguinte à data de referência mais t anos; o último termina no mês do aniversário da idade-limite do membro mais jovem e pode ter m < 12 meses (`stepMonths`, `stepFrac`). Fluxos e eventos anuais entram pro rata pelos meses; evento único e cada ocorrência de "a cada N anos" entram no seu mês (`events.month`; sem mês, julho); data antes do primeiro mês sai do cálculo com aviso. Aposentado no passo t só se a aposentadoria foi antes do início do passo. O plano guarda o fluxo do primeiro mês (`firstMonthFlow`), para a ponte.
- `simulate.ts`, `requiredReturn.ts` e `guardrails.ts`: o passo curto rende (1 + R)^(m/12) − 1 na simulação, no benchmark e na trajetória de referência. Os "últimos 15 anos" são os últimos 15 passos. Motor 0.4.0.
- Teste 18 (`passo.test.ts`, 7 testes): data de referência no fim do mês; calendário da Andrade (45 passos, só o último com 11 meses, fluxo do primeiro mês); fluxos pro rata; eventos no seu mês, em julho sem mês e fora do cálculo quando já passaram; retorno do passo curto; aposentadoria antes do início do passo; nenhum corte nos últimos 15 passos.
- **Ponto de parada A** (aprovado por Murilo, "Pode aplicar"): 16 testes antigos dependiam da convenção anual e foram ajustados, sem mudar o que cada um testa:
  - `helpers.ts`: a família sintética passou a ter data de referência em 31/12/2026 e aniversário em dezembro, para que o passo t seja exatamente o ano civil 2027 + t; os testes de T01 a T12 que a usam continuam com os mesmos números.
  - `plano.test.ts`: as expectativas por ano civil viraram expectativas por passo, calculadas à mão (ex.: renda do passo 9 = 3 meses de pró-labore e dividendos mais o aluguel).
  - `deterministico.test.ts` e `simulacao.test.ts`: o benchmark da Andrade é comparado com o JSON da referência (3,24% e 3,04%), e não mais com os números antigos escritos no teste; as projeções determinísticas recebem `stepFrac`; o teste de horizonte compara só os passos inteiros comuns aos dois horizontes.
  - `bissecoes.test.ts`: o caso de borda do gasto sustentável foi recalibrado para semente 3 e POS de R$ 55.525.000 (a lógica testada não mudou).
- Desempenho (T14, Node do ambiente): cerca de 300 ms com o cache quente e 780 ms com o cache frio, como antes.

Família Andrade, 50.000 trajetórias, semente 20261002 (antes = motor 0.3.0, convenção anual; depois = motor 0.4.0):

| Métrica | Antes | Depois | Referência antiga | Referência nova |
|---|---|---|---|---|
| Retorno composto líquido | 3,910% | 3,910% | 3,90% | 3,90% |
| Benchmark com legado | 2,981% | 3,244% | 2,98% | 3,244% |
| Benchmark sem legado | 2,770% | 3,044% | 2,77% | 3,044% |
| Folga | 0,930 p.p. | 0,666 p.p. | 0,92 p.p. | 0,656 p.p. |
| Probabilidade de sucesso, sem regras | 93,06% | 86,42% | 92,9% | 86,23% |
| Probabilidade do legado, sem regras | 88,91% | 80,31% | 88,6% | 80,12% |
| Patrimônio mediano aos 95, sem regras | R$ 20,76 mi | R$ 15,23 mi | R$ 20,52 mi | R$ 14,91 mi |
| Probabilidade de sucesso, com regras | 99,31% | 97,76% | 99,3% | 97,72% |
| Chance de corte, trajetória de referência | 34,42% | 35,80% | 34,6% | 35,81% |
| Chance de corte, Guyton-Klinger | 99,59% | 99,87% | 99,6% | 99,90% |
| Gasto sustentável com 90% | R$ 85.691 | R$ 82.301 | R$ 86.698 | R$ 83.285 |

As 11 métricas ficam dentro das tolerâncias da referência nova. A queda da chance vem do calendário, como o SPEC previa: a convenção anual contava de novo os fluxos de jan a set/2026 e encerrava o plano em dez/2070, e não em ago/2071.

### Revisão do `revisor-motor` (etapas 1 a 3b, ponto de parada B)

1ª rodada, em 04/10/2026: o calendário do motor bate com o do Python (45 passos, o último com 11 meses, aposentado a partir do passo 10, fluxos idênticos em todos os passos). Foram 5 divergências, nenhuma bloqueante, mostradas a Murilo antes de corrigir:

| # | Divergência | Decisão de Murilo | Correção |
|---|---|---|---|
| 1 | Só reordenar as classes mudava os retornos (Cholesky na ordem da lista) | Ordem fixa pelos códigos | `returns.ts`: correlação na ordem dos códigos; texto da D-030 corrigido; novo caso no teste 16. Motor 0.5.0 |
| 2 | Gasto mensal do "E se?" comparado com o total do passo 0 (com o essencial a partir de 2027, o mesmo valor do plano subia o gasto em 1/3) | Gasto do primeiro mês simulado | `plan.ts` e `solvers.ts` (D-032); casos no teste 18 |
| 3 | Testes não pegavam o (1 + r)^(m/12) no benchmark nem "a cada N anos" com mês | Sem consulta (só testes) | Teste 18: benchmark com passo curto (r* = 4%, que viraria 3,0% sem a fração), "a cada N anos" com mês e datas passadas |
| 4 | Evento com data passada saía do cálculo, inclusive saídas | Saídas ficam, entradas saem (revista na 2ª rodada, abaixo) | `plan.ts` (D-031, item 3) |
| 5 | Tabela de referência do SPEC com os números da Fase 0 | Atualizar | `docs/SPEC.md`: tabela e frase do Guyton-Klinger com os números novos, mesmas tolerâncias |

2ª rodada, em 04/10/2026: as divergências 1, 2, 3 e 5 foram confirmadas como fechadas, e o índice indireto em `classReturns` não piorou o tempo. A correção da 4 abriu uma divergência nova: levar ao primeiro mês toda saída dos 12 meses anteriores contava de novo, por até 12 fechamentos, uma saída que já aconteceu (na Andrade, a troca de carros de jul/2028 tirava 5,6 p.p. da chance de ago/2028 a jun/2029, e a ponte mostraria um aporte fantasma de R$ 400 mil por mês). Murilo escolheu "só a data incerta volta": a ocorrência sem mês no ano do primeiro mês simulado, com julho já passado, leva a saída ao primeiro mês (a entrada sai), com aviso; qualquer outra data passada sai do cálculo, sem aviso (D-031, item 3). O teste 18 ganhou o caso do ciclo mensal com a Andrade em datas de referência de jun/2028 a jul/2029.

3ª rodada, em 04/10/2026: **sem divergências abertas.** O revisor refez o ciclo mensal da Andrade: a troca de carros sem mês de 2028 só volta ao primeiro mês nos 5 fechamentos de ago a dez/2028, sempre com aviso, e a ponte continua fechando. Duas observações, que não são divergências, ficam em "Pendências".

Também: o teste 11 passou a usar a regra de aposentadoria do motor, comentários de "anos" viraram passos em `types.ts`, e o caso de borda do gasto sustentável foi recalibrado (POS de R$ 55.550.000).

Família Andrade, 50.000 trajetórias, semente 20261002 (antes = motor 0.4.0; depois = motor 0.5.0). Só a divergência 1 muda os números da Andrade (ela não tem eventos com data passada, e o gasto do primeiro mês é igual à média do passo 0):

| Métrica | Antes | Depois | Referência |
|---|---|---|---|
| Retorno composto líquido | 3,910% | 3,911% | 3,90% |
| Benchmark com legado | 3,244% | 3,244% | 3,244% |
| Benchmark sem legado | 3,044% | 3,044% | 3,044% |
| Folga | 0,666 p.p. | 0,667 p.p. | 0,656 p.p. |
| Probabilidade de sucesso, sem regras | 86,42% | 86,53% | 86,23% |
| Probabilidade do legado, sem regras | 80,31% | 80,50% | 80,12% |
| Patrimônio mediano aos 95, sem regras | R$ 15,23 mi | R$ 15,13 mi | R$ 14,91 mi |
| Probabilidade de sucesso, com regras | 97,76% | 97,79% | 97,72% |
| Chance de corte, trajetória de referência | 35,80% | 36,03% | 35,81% |
| Chance de corte, Guyton-Klinger | 99,87% | 99,88% | 99,90% |
| Gasto sustentável com 90% | R$ 82.301 | R$ 83.327 | R$ 83.285 |

### Etapa 4: plano corrigido pelo IPCA e entradas do mês

- `src/report/` (novo, puro como o motor: o projeto `tsconfig.engine.json` e a regra de imports do ESLint passaram a cobrir a pasta):
  - `types.ts`: cadastro da família (`HouseholdRecord`, com canal, origem dos pesos e semente), versão do plano (`PlanVersion`, com o mês-base) e fechamento do mês (`MonthClosing`: posições por classe, PL oficial e aportes e resgates).
  - `inflation.ts`: IPCA acumulado do mês seguinte ao mês-base até o mês de referência (falta de IPCA é erro) e o plano corrigido, em centavos.
  - `monthInputs.ts`: confere o fechamento (último dia do mês e PL com tolerância de 0,01%), corrige o plano, monta os pesos da carteira atual dos clientes AI e devolve as entradas do motor com a semente da família.
  - Decisões em D-033.
- Testes (`src/report/__tests__/entradas.test.ts`, 10 testes): o fator do IPCA e os erros; o VGBL de R$ 1,8 mi vai a R$ 1.807.200 com 0,40%; em setembro (mês-base), as entradas são idênticas às de `andrade.json`, com o mesmo hash e o mesmo resultado; em outubro, o gasto do primeiro mês fica em R$ 85 mil × 1,004 e o legado em R$ 3.012.000, sem aviso; a conferência do PL; a carteira atual com o VGBL nos pesos.
- O motor não mudou (versão 0.5.0): `npm run reference` deu os mesmos números.

### Etapa 5: fechamentos fictícios

- `src/data/andrade-fechamentos.json`: cadastro da família (canal CADM, pesos do perfil, semente 20261002), plano v1 (mês-base set/2026, igual a `andrade.json`) e v2 (mês-base out/2026: v1 × 1,004, com o estilo de vida em R$ 35 mil por mês), IPCA fictício de 0,40% em outubro e os fechamentos:
  - set/2026: posições de `andrade.json`, PL de R$ 12 mi, sem movimentos;
  - out/2026: resgate de R$ 300 mil em 15/10 (do pós-fixado) e PL de R$ 11.450.961,29. Retornos nominais ilustrativos por classe: ações −8%, exterior −5,5%, FII −5%, inflação −3%, prefixado −2,5%, multimercado −2%, crédito +0,6% e pós-fixado +0,8%. O mês fecha em −2,10% nominal e −2,49% real (Dietz modificado). O VGBL vai a R$ 1.807.200, com valor real constante.
- Ajuste da etapa 4: o legado mínimo passou do cadastro para a versão do plano (D-033), porque é valor em reais e precisa do mês-base; `planVersionFor` escolhe a versão em vigor no mês.
- Testes (`fechamentos.test.ts`, 4 testes; e mais um em `entradas.test.ts`): setembro reproduz `andrade.json`; v2 = v1 corrigido com o estilo de vida novo; PL conferido e rentabilidade real entre −2,6% e −2,4%; entradas de outubro sem aviso, com W0 de R$ 13.258.161,29 e legado de R$ 3.012.000.

### Etapa 6: rentabilidade do mês

- `src/report/performance.ts` (D-034): `monthReturn` (Dietz modificado sobre o PL oficial, deflacionado pelo IPCA, com "datas aproximadas" e o aviso de plausibilidade) e `performanceSummary` (mês, no ano, 12 meses e desde o início, contra o benchmark pessoal acumulado com o r* publicado no fechamento anterior).
- Teste 20 (`rentabilidade.test.ts`, 8 testes): Andrade em out/2026, com −2,10% nominal e −2,49% real; movimento sem data no meio do mês; pesos por dia; plausibilidade; erros; encadeamento, "no ano" e "12 meses" só com histórico suficiente; benchmark acumulado e mês faltando.

### Etapa 7: rodada oficial e ponte

- `src/report/officialRun.ts`: rodada do mês (10.000 trajetórias, semente da família), com "a chance" sem gasto flexível e a chance com gasto flexível ao lado.
- `src/report/attribution.ts`: ponte em seis passos, do número publicado no mês anterior até a rodada do mês (D-035).
- Teste 19 (`ponte.test.ts`, 10 testes): hashes dos extremos iguais aos das rodadas oficiais; soma das barras em trajetórias igual à variação total; decomposição do r*; passos sem mudança não mexem em nada; fluxo previsto de R$ 62.248 no passo 1; décimos de p.p. com o resíduo na maior barra e "sem efeito"; primeiro mês sem ponte; "Atualização do método"; pesos dos clientes AI até o passo "Carteira"; erros.

Família Andrade, 10.000 trajetórias, semente 20261002:

| | set/2026 | out/2026 |
|---|---|---|
| Chance (sem gasto flexível) | 86,5% | 62,0% |
| Chance com gasto flexível | 97,8% | 79,0% |
| Benchmark pessoal | IPCA + 3,24% | IPCA + 3,81% |
| Folga | 0,67 p.p. | 0,10 p.p. |
| Patrimônio simulado | R$ 13,80 mi | R$ 13,26 mi |

| Passo da ponte | Chance | r* |
|---|---|---|
| Passagem do tempo | −0,3 p.p. | +0,01 p.p. |
| Mercado (−2,1% nominal) | −2,7 p.p. | +0,08 p.p. |
| Aportes e resgates fora do plano (resgate de R$ 300 mil contra +R$ 62 mil previstos) | −3,4 p.p. | +0,10 p.p. |
| Carteira | sem efeito | 0 |
| Plano (estilo de vida de R$ 30 mil para R$ 35 mil por mês) | −18,1 p.p. | +0,38 p.p. |
| Premissas | sem efeito | 0 |

Em 04/10/2026, Murilo decidiu manter os dados de outubro do SPEC (estilo de vida de R$ 35 mil): o relatório de exemplo mostra a queda para a faixa vermelha, com a mudança do plano como maior fator. Para comparar: sem a mudança do estilo de vida, out/2026 daria 80,1%; com R$ 32 mil, 73,6%.

### Etapa 8: textos, formatação e números congelados

- `src/lib/format.ts`: formatação do SPEC (moeda resumida e exata, probabilidade e frequência, retornos, p.p., meses e datas), pura como o motor.
- `src/report/texts.ts`: frases automáticas e avisos do SPEC (D-036). Exemplo de out/2026:
  - "A chance foi de 86,5% para 62,0% em outubro, principalmente pela mudança no plano (−18,1 p.p.). O plano passou para a faixa vermelha."
  - "O retorno que o plano precisa foi de IPCA + 3,2% a.a. para IPCA + 3,8% a.a., principalmente pela mudança no plano (+0,38 p.p.)."
  - "Em 62 de cada 100 cenários o dinheiro dura até os 95. No cenário ruim, ele acaba aos 85. Vale revisar o plano na conversa do mês."
- `src/report/snapshot.ts` e `npm run report:snapshot`: `src/data/relatorios/andrade-2026-10.json`, com tudo o que as sete páginas mostram. Cenários da conversa do mês: aposentar 3 anos antes (11,1%), crise como a de 2008 no 1º ano (49,5%) e gastar 10% a mais (27,7%).
- Testes: `format.test.ts` (5), `textos.test.ts` (6, um deles gera mais de 500 frases e procura palavras de recomendação) e `snapshot.test.ts` (2, recalcula e compara com o arquivo).

### Etapa 9: PDF de sete páginas

- `src/console/report/`: `ReportDocument.tsx` (o único componente de layout), `charts.tsx` (ponte em cascata e leque da trajetória em `<Svg>`), `theme.ts` (cores e fontes; azul-escuro e branco desde 05/10/2026, D-040) e `renderNode.tsx`.
- Dependências novas, gratuitas: `@react-pdf/renderer`, `@fontsource/fraunces` e `@fontsource/ibm-plex-sans`.
- `npm run report:pdf` grava `relatorios-pdf/andrade-2026-10.pdf` (fora do git). Conferido página a página em imagem: capa, resumo, o que mudou, carteira, trajetória, conversa do mês e notas, com o rodapé de posições, premissas e aviso.
- Teste `pdf.test.tsx`: gera o PDF em memória e confere as sete páginas A4 paisagem e as fontes embutidas.
- Decisões de layout em D-037.

### Etapa 10: modo apresentação

- `npm run dev` abre a página local do relatório de exemplo (`src/console/report/ReportPreview.tsx`): o navegador gera o PDF a partir do snapshot congelado, mostra a prévia, baixa o arquivo ("Baixar PDF") e abre o modo apresentação, com o próprio PDF em tela cheia e sem menus (D-038).
- Conferido no Chromium com Playwright: o download traz as sete páginas, o modo apresentação entra em tela cheia, "Sair" e Esc fecham, e o console fica sem erros. `npm run build` passa (aviso só do tamanho do pacote, por causa do @react-pdf/renderer).

### Fechamento da Fase 1

- **`/code-review` no que não é motor** (`src/report`, `src/lib`, `src/console`, `scripts`): 10 achados. 9 corrigidos, com testes onde cabia (arredondamento da ponte, marcos da trajetória, alvo do perfil depois da aposentadoria, marca do perfil na mesma escala, "datas aproximadas" por período, número publicado na ponte, Esc no modo apresentação e funções repetidas). 1 ficou de fora com motivo (a ponte refaz a rodada do mês para conferir o hash; D-039).
- **`revisor-motor`:** o motor não mudou depois da 3ª rodada (sem divergências abertas), então não houve nova rodada.
- **Portão da Fase 1, item por item:**
  - Testes do motor e `npm run reference` com os resultados novos: **ok** (172 testes; 11 de 11 métricas).
  - Testes da ponte (hashes dos extremos e soma em trajetórias): **ok** (teste 19).
  - `revisor-motor` sem divergências: **ok** (3ª rodada).
  - PDF de out/2026 da Andrade aprovado por Murilo e Alex: **aprovado por Murilo** em 05/10/2026 ("Gostei, pode continuar"), com a troca para as cores da AWARE, azul-escuro e branco (D-040); a aprovação do Alex foi confirmada por Murilo em 06/10/2026.

## Fase 0: o que foi feito

### Arquivos

- **Projeto:** `package.json`, `tsconfig*.json` (quatro projetos), `eslint.config.js`, `vitest.config.ts`, `vite.config.ts`, `index.html`, `src/main.tsx`, `src/App.tsx` (página provisória), `.gitignore`, `.env.example`, `README.md` e `.github/workflows/ci.yml`.
- **Dados:** `src/data/andrade.json` (cópia de `reference/`), `src/data/premissas-ilustrativas-2026-10.json` e `src/data/choques.json`.
- **Motor (`src/engine/`, versão 0.2.0):** `rng.ts`, `linalg.ts`, `returns.ts`, `plan.ts`, `shocks.ts`, `guardrails.ts`, `simulate.ts`, `metrics.ts`, `requiredReturn.ts`, `solvers.ts`, `hash.ts`, `types.ts`, `errors.ts`, `version.ts` e `index.ts` (API pública).
- **Testes (`src/engine/__tests__/`):**
  - `deterministico`: T01 a T03.
  - `simulacao`: T04, T05, T06, T09, T10, T12, mais horizonte e idade de esgotamento.
  - `sorteios`: T07 e T08.
  - `gasto-flexivel`: T11.
  - `andrade`: T13.
  - `desempenho`: T14.
  - `plano`, `bissecoes` e `versao`.
- **Referência:** `scripts/reference.ts` e `scripts/referenceMetrics.ts` (o teste 13 usa o mesmo cálculo).

### O que o motor entrega (`simulate`)

- Probabilidade de sucesso e do legado.
- Percentis P10, P25, P50, P75 e P90 por idade.
- Idade de esgotamento.
- Retorno composto realizado e esperado.
- Benchmark pessoal e folga.
- Com gasto flexível: chance de corte, maior corte mediano e anos com corte.
- Para refazer o cálculo: hash das entradas, versão do motor e das premissas, semente e avisos.

À parte, há `sustainableSpending` ("Quanto posso gastar?"), `earliestRetirement` ("Quando posso parar?"), `requiredReturn` e `probabilityBand` (faixas azul, verde, amarela e vermelha).

### Família Andrade contra a referência (50.000 trajetórias, semente 20261002)

| Métrica | Obtido | Referência | Tolerância |
|---|---|---|---|
| Retorno composto líquido (moderado) | 3,914% | 3,90% | ±0,05 p.p. |
| Benchmark pessoal com legado | 2,981% | 2,98% | ±0,01 p.p. |
| Benchmark pessoal sem legado | 2,770% | 2,77% | ±0,01 p.p. |
| Folga | 0,933 p.p. | 0,92 p.p. | ±0,05 p.p. |
| Probabilidade de sucesso, sem regras | 93,3% | 92,9% | ±2 p.p. |
| Probabilidade do legado, sem regras | 89,3% | 89% | ±2 p.p. |
| Patrimônio mediano aos 95, sem regras | R$ 20,87 mi | R$ 20,5 mi | ±R$ 1,5 mi |
| Probabilidade de sucesso, com regras | 99,3% | 99% | ±1 p.p. |
| Chance de corte, trajetória de referência | 34,2% | 35% | ±5 p.p. |
| Chance de corte, Guyton-Klinger | 99,6% | 99,6% | ±1 p.p. |
| Gasto sustentável com 90% | R$ 86.677/mês | R$ 87 mil | ±R$ 3 mil |

### Desempenho

5.000 trajetórias × 45 anos × 8 classes, no Node do ambiente de desenvolvimento:

- cerca de 280 ms com o cache quente;
- cerca de 700 ms na primeira chamada, que estima ln E[exp(sZ)] com 1 milhão de sorteios.

Na Fase 1, o Web Worker pode aquecer o cache ao abrir o app.

### Revisões

- **`/code-review` no que não é motor:** um achado (testes `.test.tsx` sem checagem de tipos), corrigido.
- **`revisor-motor`, três rodadas:**
  - 1ª rodada: 9 divergências, 2 bloqueantes (horizonte longo sem gastos; gasto sustentável podendo devolver k = 0,3). O Murilo aprovou corrigir todas.
  - 2ª rodada: as 9 confirmadas como fechadas; sobraram 2 menores (estado de módulo no gerador; cobertura do teste 7).
  - 3ª rodada: **sem divergências abertas**.

## Pendências

- **Rede do ambiente (D-044):** Murilo liberou `cdn.sheetjs.com` (etapa 2, leitura de XLSX) e `api.bcb.gov.br` (etapa 3, IPCA, CDI e dólar) em 06/10/2026. Em 30/10/2026, o proxy do ambiente ainda recusava os dois (403 no CONNECT). Em 14/12/2026, `api.bcb.gov.br` entrou na lista de endereços do ambiente e `NODE_USE_ENV_PROXY=1 npm run market:check` passou com o SGS real (CDI, IPCA e dólar); `cdn.sheetjs.com` continua fora da lista. Quando responderem: ligar o XLSX (D-056) e rodar `NODE_USE_ENV_PROXY=1 npm run market:check` (o `fetch` do Node só usa o proxy com essa variável). A busca pela função local roda dentro do Docker, que pode não passar pelo proxy; a busca de ponta a ponta com o SGS real se confirma de vez na etapa da nuvem.
- **Dólar do custodiante (etapa 2, risco):** se o custodiante converter o dólar por uma cotação diferente da do Banco Central, a tolerância de 0,01% pode bloquear famílias com muito dinheiro fora do país (ex.: US$ 1 milhão com 0,1% de diferença na cotação ≈ 0,045% de um PL de R$ 12 milhões). Segue o SPEC; se acontecer com dados reais, decidir com Murilo antes de qualquer ajuste.
- **App da Fase 3:** em `household_months`, o cliente AI só pode selecionar `household_id`, `ref_date`, `official_pl` e `status` pelo nome (`select *` é recusado, D-054).
- **Tempo da rodada no servidor hospedado (ponto de parada B, D-061):** medido só no servidor local de funções (até 1,20 s por chamada em 10/10/2026 e até 1,22 s em 30/10/2026, uma de cada vez; limite de 1,5 s). Medir de novo no Supabase hospedado, com a família mais jovem da carteira, antes do piloto; se passar do limite, trazer a alternativa do SPEC.
- **Nuvem (D-042):** pela documentação do Supabase (consultada em 06/10/2026), o limite de sessão (`timebox`) exige o plano Pro ou superior, e os ganchos de tentativa de senha e de segundo fator, que fazem o bloqueio após 5 erros, só existem nos planos Team e Enterprise. Antes de criar o projeto em São Paulo, Murilo decide o plano e, se não for o Team, como fazer o bloqueio (decisão a registrar).
- **Eventos do "E se?" sem mês (para o app da Fase 3):** o motor trata aportes e resgates do "E se?" como os eventos do plano. Sem mês, um aporte "em 2026" com julho já passado fica fora do cálculo, e o aviso fala em conferência. O controle do "E se?" deve sempre informar o mês; nos cenários do relatório (etapa 4), o mês já é obrigatório.
- **Virada do ano (D-031, item 3), para o Murilo decidir se quer:** no fechamento de 31/12, a saída sem mês do ano que acabou sai do cálculo sem aviso. Um último aviso nesse fechamento ajudaria a conferência a registrar a saída; não muda nenhum número.
- **Rota 2, perguntas em aberto:** em vigor os padrões da D-025 (corretora e formato das posições AI, custo AI de 0,80% "a validar", responsável por família, regras da assessoria, preparo e aprovação dos relatórios, piloto e identidade visual).
- **Referências do kit:** recebidas em 04/10/2026 (D-001 resolvida). O motor em Python reproduz o JSON do kit, e o motor em TypeScript fica dentro das tolerâncias em todas as 11 métricas. As diferenças conhecidas entre os dois estão em D-027; Murilo aprovou alinhar duas delas (regras depois da falha e trajetória de referência que zera) na mudança isolada de `reference/` da Fase 1.
- **D-019, para o Murilo confirmar:** com horizonte maior no "E se?", também estendemos rendas e aluguéis que vão até o fim do plano. É a leitura coerente, mas não a mais conservadora (na Andrade com 100 anos, R$ 84 mil por ano a mais durante 5 anos).
- **D-010, para a Fase 1:** o relatório e o app precisam dizer que o gasto sustentável é calculado sem gasto flexível.
- **Demais decisões:** D-006 a D-023, a confirmar com quem está indicado em `docs/DECISOES.md`.
- **Perguntas em aberto do SPEC:** continuam com os padrões da D-004.

## Histórico

### 04/10/2026: referências do kit

- `reference/gemeo.html` e `reference/motor_referencia.py` entraram no repositório; `resultados_referencia.json` foi trocado pelo original do kit (D-003), e `andrade.json` já era igual.
- `python3 reference/motor_referencia.py` (numpy) reproduz exatamente o JSON do kit, em cerca de 2 s.
- `npm run reference` e o teste 13 passaram a ler o formato original; as 11 métricas seguem dentro das tolerâncias.

### 02/10/2026: Rota 2

- Nova rota decidida por Murilo Brito (D-024), registrada em `docs/ROTA-2.md`.
- Documentação atualizada: `docs/SPEC.md`, `CLAUDE.md`, `README.md`, este arquivo, o comando `/fase` e o `revisor-motor`. Nada mudou em `src/engine` nem em `reference/`.
- Conferência antes da mudança: typecheck e lint limpos, 91 testes passando e 11 de 11 métricas da referência dentro das tolerâncias.

### 02/10/2026: Fase 0 concluída

- Doações retiradas do projeto a pedido do Murilo (D-005).
- Projeto base, CI, motor completo, testes 1 a 14 e `npm run reference`.
- Três rodadas do `revisor-motor`; correções com teste próprio para cada divergência.
- CI verde no GitHub (tipos, lint, testes e referência).

### 02/10/2026: kit montado

- `CLAUDE.md`, `docs/SPEC.md` (transcrição do PDF, com os links), `reference/andrade.json`, `reference/resultados_referencia.json` (formato próprio, D-003), comando `/fase` e subagente `revisor-motor`.
