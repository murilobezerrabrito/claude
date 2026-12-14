-- Aviso mensal por e-mail ao cliente AI (Fase 4a; D-079): recebe quem já trocou a senha provisória, das famílias AI
-- ativas com o mês fechado; só a gestão pede; sem o texto aprovado pela compliance, nada sai; um aviso por cliente e
-- mês (o que falhou pode sair de novo); só a função do servidor grava o resultado, que vai para a auditoria; a equipe
-- da família lê o registro, ninguém grava direto.
begin;
select plan(38);

\set G  'ae000000-0000-4000-8000-000000000001'
\set CM 'ae000000-0000-4000-8000-000000000002'
\set P  'ae000000-0000-4000-8000-000000000003'
\set R1 'ae000000-0000-4000-8000-000000000004'
\set R2 'ae000000-0000-4000-8000-000000000005'
\set K1 'ae000000-0000-4000-8000-000000000006'
\set K2 'ae000000-0000-4000-8000-000000000007'
\set K3 'ae000000-0000-4000-8000-000000000008'
\set K4 'ae000000-0000-4000-8000-000000000009'
\set HA 'be000000-0000-4000-8000-00000000000a'
\set HB 'be000000-0000-4000-8000-00000000000b'
\set HC 'be000000-0000-4000-8000-00000000000c'
\set HD 'be000000-0000-4000-8000-00000000000d'
\set M  '2026-11-30'

create function pg_temp.entrar(p_user uuid, p_aal text default 'aal2') returns text language sql as $$
  select set_config('request.jwt.claim.sub', p_user::text, true);
  select set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated', 'aal', p_aal)::text, true)
$$;

insert into auth.users (id, instance_id, aud, role, email)
select u::uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', u || '@teste.invalid'
  from unnest(array[:'G', :'CM', :'P', :'R1', :'R2', :'K1', :'K2', :'K3', :'K4']) u;
insert into public.profiles (id, name, weights_pre) values ('teste', 'Perfil de teste', '{"POS": 1}') on conflict (id) do nothing;
-- HA: AI ativa, mês fechado, cliente K1 que já trocou a senha. HB: AI ativa, mês fechado, cliente K2 ainda com a senha
-- provisória. HC: AI encerrada, mês fechado, cliente K3. HD: AI ativa, mês só rodado, cliente K4.
insert into public.households (id, code, name, channel, owner_id, profile_id, weights_source, fee_rate, seed, status) values
  (:'HA', 'T-AA', 'Aviso A', 'ai', :'R1', 'teste', 'carteira_atual', 0.008, 41, 'ativa'),
  (:'HB', 'T-AB', 'Aviso B', 'ai', :'R2', 'teste', 'carteira_atual', 0.008, 42, 'ativa'),
  (:'HC', 'T-AC', 'Aviso C', 'ai', :'R1', 'teste', 'carteira_atual', 0.008, 43, 'encerrada'),
  (:'HD', 'T-AD', 'Aviso D', 'ai', :'R1', 'teste', 'carteira_atual', 0.008, 44, 'ativa');
insert into public.user_roles (user_id, household_id, role) values
  (:'G', null, 'gestao'), (:'CM', null, 'comite'), (:'P', null, 'compliance'), (:'R1', null, 'responsavel'),
  (:'R2', null, 'responsavel'), (:'K1', :'HA', 'cliente_ai'), (:'K2', :'HB', 'cliente_ai'), (:'K3', :'HC', 'cliente_ai'),
  (:'K4', :'HD', 'cliente_ai');
insert into app.client_logins (user_id, household_id, must_change_password) values
  (:'K1', :'HA', false), (:'K2', :'HB', true), (:'K3', :'HC', false), (:'K4', :'HD', false);
insert into public.household_months (household_id, ref_date, status) values
  (:'HA', :'M', 'importado'), (:'HB', :'M', 'importado'), (:'HC', :'M', 'importado'), (:'HD', :'M', 'importado');
update public.household_months set status = 'conferido' where ref_date = :'M' and household_id in (:'HA', :'HB', :'HC', :'HD');
update public.household_months set status = 'rodado' where ref_date = :'M' and household_id in (:'HA', :'HB', :'HC', :'HD');
update public.household_months set status = 'fechado' where ref_date = :'M' and household_id in (:'HA', :'HB', :'HC');

-- O teste começa sem o texto do e-mail aprovado (independe da ordem: o db:import aprova uma versão de exemplo).
update public.legal_texts set status = 'arquivado' where key = 'email_mensal' and status = 'aprovado';

-- Quem vê e quem pede ---------------------------------------------------------------------------------------------------

set local role authenticated;
select pg_temp.entrar(:'G', 'aal1');
select throws_ok(format('select public.month_notice_overview(%L)', :'M'), '42501', null, 'sem o segundo fator, a gestão não vê o aviso');
select pg_temp.entrar(:'K1');
select throws_ok(format('select public.month_notice_overview(%L)', :'M'), '42501', null, 'o cliente não vê o aviso do mês');
select pg_temp.entrar(:'CM');
select is(public.month_notice_overview(:'M'),
  '{"can_send": false, "text_approved": false, "pending": 1, "sending": 0, "sent": 0, "failed": 0}'::jsonb,
  'o comitê vê que falta avisar só quem já trocou a senha, de família AI ativa com o mês fechado');
select throws_ok(format('select public.month_notice_targets(%L)', :'M'), '42501', null, 'mas só a gestão pede o aviso');
select pg_temp.entrar(:'G');
select throws_ok(format('select public.month_notice_targets(%L)', :'M'), 'P0001', 'A compliance ainda não aprovou o texto do e-mail mensal.',
  'sem o texto aprovado, nada sai');

select pg_temp.entrar(:'P');
reset role;
update public.legal_texts set status = 'aprovado', approved_by = :'P', approved_at = now()
 where id = (select id from public.legal_texts where key = 'email_mensal' and status = 'rascunho' order by version desc limit 1);
select id as "T" from public.legal_texts where key = 'email_mensal' and status = 'aprovado' \gset
select id as "TR" from public.legal_texts where key = 'termos_uso' order by version limit 1 \gset

set local role authenticated;
select pg_temp.entrar(:'G');
select is(public.month_notice_targets(:'M') -> 'targets',
  jsonb_build_array(jsonb_build_object('household_id', :'HA', 'code', 'T-AA', 'user_id', :'K1', 'email', :'K1' || '@teste.invalid')),
  'a gestão recebe só o cliente que pode ser avisado');
select is(public.month_notice_targets(:'M') -> 'text' ->> 'id', :'T', 'com o texto aprovado');
select is(public.month_notice_targets(:'M') ->> 'actor', :'G', 'e quem pediu');
select is((public.month_notice_targets(:'M') ->> 'already_sent')::integer, 0, 'nenhum aviso saiu ainda');
select is(jsonb_array_length(public.month_notice_targets('2026-10-31') -> 'targets'), 0, 'mês sem fechamento não tem quem avisar');

-- Só a função do servidor reserva e grava -------------------------------------------------------------------------------

select throws_ok(format('select public.reserve_month_notice(%L, %L, %L, %L, %L)', :'G', :'HA', :'M', :'K1', :'T'), '42501', null,
  'a gestão não reserva o envio pelo navegador');
select throws_ok(format('select public.record_month_notice(%L, %L, %L, %L, true)', :'G', :'HA', :'M', :'K1'), '42501', null,
  'nem grava o resultado');
select throws_ok(format($$insert into public.client_notices (household_id, ref_date, user_id, legal_text_id, status, sent_by)
  values (%L, %L, %L, %L, 'enviado', %L)$$, :'HA', :'M', :'K1', :'T', :'G'), '42501', null, 'nem direto na tabela');
reset role;

select throws_ok(format('select public.reserve_month_notice(%L, %L, %L, %L, %L)', :'CM', :'HA', :'M', :'K1', :'T'), '42501', null,
  'o servidor só reserva em nome da gestão');
select throws_ok(format('select public.reserve_month_notice(%L, %L, %L, %L, %L)', :'G', :'HB', :'M', :'K2', :'T'), 'P0001', null,
  'nem para quem ainda está com a senha provisória');
select throws_ok(format('select public.reserve_month_notice(%L, %L, %L, %L, %L)', :'G', :'HC', :'M', :'K3', :'T'), 'P0001', null,
  'nem para família encerrada');
select throws_ok(format('select public.reserve_month_notice(%L, %L, %L, %L, %L)', :'G', :'HD', :'M', :'K4', :'T'), 'P0001', null,
  'nem para mês que não fechou');
select throws_ok(format('select public.reserve_month_notice(%L, %L, %L, %L, %L)', :'G', :'HA', :'M', :'K1', :'TR'), 'P0001', null,
  'nem com outro texto que não o e-mail aprovado');
select throws_ok(format('select public.record_month_notice(%L, %L, %L, %L, true)', :'G', :'HA', :'M', :'K1'), 'P0001', null,
  'sem reserva, não há resultado a gravar');

select is(public.reserve_month_notice(:'G', :'HA', :'M', :'K1', :'T'), true, 'o primeiro pedido reserva o cliente');
select is(public.reserve_month_notice(:'G', :'HA', :'M', :'K1', :'T'), false, 'um segundo pedido ao mesmo tempo não reserva de novo');
select lives_ok(format($$select public.record_month_notice(%L, %L, %L, %L, false, 'o provedor recusou')$$, :'G', :'HA', :'M', :'K1'),
  'a falha do envio fica gravada');
select is((select status || ':' || error from public.client_notices where household_id = :'HA' and user_id = :'K1'), 'falhou:o provedor recusou',
  'com o motivo');
set local role authenticated;
select pg_temp.entrar(:'G');
select is(jsonb_array_length(public.month_notice_targets(:'M') -> 'targets'), 1, 'quem falhou continua na lista');
select is((public.month_notice_overview(:'M') ->> 'failed')::integer, 1, 'e o console mostra a falha');
reset role;
select is(public.reserve_month_notice(:'G', :'HA', :'M', :'K1', :'T'), true, 'quem falhou pode ser reservado de novo');
select lives_ok(format('select public.record_month_notice(%L, %L, %L, %L, true)', :'G', :'HA', :'M', :'K1'), 'e avisado');
select is((select status || ':' || coalesce(error, '-') from public.client_notices where household_id = :'HA' and user_id = :'K1'), 'enviado:-',
  'o registro passa a enviado');
select is(public.reserve_month_notice(:'G', :'HA', :'M', :'K1', :'T'), false, 'quem recebeu não é reservado de novo');
select throws_ok(format('select public.record_month_notice(%L, %L, %L, %L, false)', :'G', :'HA', :'M', :'K1'), 'P0001', null,
  'e o que saiu não troca de resultado');
select is((select count(*)::integer from public.audit_log where household_id = :'HA' and action in ('avisar_cliente_mes', 'aviso_cliente_falhou')
            and actor_id = :'G' and details ->> 'mes' = :'M'), 2, 'a auditoria registra a falha e o envio, em nome da gestão');
-- Reserva parada (a função caiu no meio): só é retomada depois de 10 minutos.
select is(app.month_notice_open('enviando', now() - interval '5 minutes'), false, 'reserva de 5 minutos ainda vale');
select is(app.month_notice_open('enviando', now() - interval '11 minutes'), true, 'reserva parada há mais de 10 minutos pode ser retomada');

-- Depois do envio --------------------------------------------------------------------------------------------------------

set local role authenticated;
select pg_temp.entrar(:'G');
select is(jsonb_array_length(public.month_notice_targets(:'M') -> 'targets'), 0, 'quem recebeu não recebe de novo');
select is(public.month_notice_overview(:'M'),
  '{"can_send": true, "text_approved": true, "pending": 0, "sending": 0, "sent": 1, "failed": 0}'::jsonb, 'o console mostra o envio');
select pg_temp.entrar(:'R1');
select is((select count(*)::integer from public.client_notices), 1, 'o responsável da família lê o registro do aviso');
select pg_temp.entrar(:'R2');
select is((select count(*)::integer from public.client_notices), 0, 'o de outra família não');
reset role;

set local role anon;
select throws_ok(format('select public.month_notice_overview(%L)', :'M'), '42501', null, 'sem login, nada');
reset role;

select * from finish();
rollback;
