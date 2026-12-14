-- Termos de uso e política de privacidade do app (Fase 4a; D-078): os rascunhos nascem na migração; as regras dos
-- textos (tamanho, campos do e-mail mensal, nada com "[preencher" aprovado); sem versão aprovada, o app não libera
-- nada; com versão aprovada e sem aceite, o cliente lê só os termos; o aceite vale para as versões que o app mostrou,
-- vai para a auditoria e é lido pela equipe da família, nunca gravado direto; versão nova pede aceite de novo.
begin;
select plan(37);

\set P  'ad000000-0000-4000-8000-000000000001'
\set R1 'ad000000-0000-4000-8000-000000000002'
\set R2 'ad000000-0000-4000-8000-000000000003'
\set K  'ad000000-0000-4000-8000-000000000004'
\set HA 'bd000000-0000-4000-8000-00000000000a'
\set HB 'bd000000-0000-4000-8000-00000000000b'

create function pg_temp.entrar(p_user uuid, p_aal text default 'aal2') returns text language sql as $$
  select set_config('request.jwt.claim.sub', p_user::text, true);
  select set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated', 'aal', p_aal)::text, true)
$$;

insert into auth.users (id, instance_id, aud, role, email)
select u::uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', u || '@teste.invalid'
  from unnest(array[:'P', :'R1', :'R2', :'K']) u;
insert into public.profiles (id, name, weights_pre) values ('teste', 'Perfil de teste', '{"POS": 1}') on conflict (id) do nothing;
insert into public.households (id, code, name, channel, owner_id, profile_id, weights_source, fee_rate, seed, status) values
  (:'HA', 'T-TA', 'Termos A', 'ai', :'R1', 'teste', 'carteira_atual', 0.008, 31, 'ativa'),
  (:'HB', 'T-TB', 'Termos B', 'ai', :'R2', 'teste', 'carteira_atual', 0.008, 32, 'ativa');
insert into public.user_roles (user_id, household_id, role) values
  (:'P', null, 'compliance'), (:'R1', null, 'responsavel'), (:'R2', null, 'responsavel'), (:'K', :'HA', 'cliente_ai');

-- Os rascunhos da migração ---------------------------------------------------------------------------------------------

select ok(exists (select 1 from public.legal_texts where key = 'termos_uso'), 'os termos de uso nascem na migração');
select ok(exists (select 1 from public.legal_texts where key = 'politica_privacidade'), 'a política de privacidade também');
select ok(exists (select 1 from public.legal_texts where key = 'email_mensal' and body like '%[mês]%' and body like '%[link]%'),
  'e o e-mail mensal, com os campos [mês] e [link]');

-- O teste começa sem versão aprovada dos termos (independe da ordem: o db:import aprova uma versão de exemplo).
update public.legal_texts set status = 'arquivado' where key in ('termos_uso', 'politica_privacidade') and status = 'aprovado';

-- Regras dos textos ----------------------------------------------------------------------------------------------------

set local role authenticated;
select pg_temp.entrar(:'P');
select lives_ok(format($$ select public.save_legal_text('termos_uso', %L) $$, 'Termos de teste. ' || repeat('Texto longo. ', 600)),
  'os termos aceitam texto longo (até 12.000 caracteres)');
select throws_ok(format($$ select public.save_legal_text('rodape_app', %L) $$, repeat('Rodapé longo. ', 300)), '22023', null,
  'os outros textos seguem com até 3.000');
select throws_ok($$ select public.save_legal_text('email_mensal', 'Os números de [mês] saíram; entre no app.') $$, '22023', null,
  'o e-mail mensal precisa do campo [link]');
select lives_ok($$ select public.save_legal_text('politica_privacidade', 'Política de teste. Encarregado: [preencher: e-mail].') $$,
  'rascunho com campo a preencher é gravado');
select throws_ok(format($$ select public.approve_legal_text(%L) $$,
                        (select id from public.legal_texts where key = 'politica_privacidade' and status = 'rascunho')), '22023', null,
  'mas não é aprovado');

-- Sem versão aprovada, o app não libera nada ---------------------------------------------------------------------------

select pg_temp.entrar(:'K');
select throws_ok('select public.client_month()', 'P0001', null, 'sem termos aprovados, o cliente não vê os números');
select is(public.client_terms() - 'first', '{"ready": false, "pending": []}'::jsonb, 'e o app sabe que os termos ainda não saíram');
select throws_ok($$ select public.accept_client_terms('{}') $$, 'P0001', null, 'nem há o que aceitar');

-- A compliance aprova os dois -------------------------------------------------------------------------------------------

select pg_temp.entrar(:'P');
select lives_ok($$ select public.save_legal_text('termos_uso', 'Termos de uso de teste, versão completa.') $$, 'termos completos');
select lives_ok($$ select public.save_legal_text('politica_privacidade', 'Política de privacidade de teste, versão completa.') $$,
  'política completa');
select lives_ok(format($$ select public.approve_legal_text(%L) $$,
                       (select id from public.legal_texts where key = 'termos_uso' and status = 'rascunho')), 'termos aprovados');
select lives_ok(format($$ select public.approve_legal_text(%L) $$,
                       (select id from public.legal_texts where key = 'politica_privacidade' and status = 'rascunho')), 'política aprovada');

-- Sem aceite, o cliente só lê os termos ---------------------------------------------------------------------------------

select pg_temp.entrar(:'K', 'aal1');
select throws_ok('select public.client_terms()', '42501', null, 'sem segundo fator, nem os termos');
select pg_temp.entrar(:'K');
select public.client_terms() as termos \gset
select ok((:'termos'::jsonb ->> 'ready')::boolean and (:'termos'::jsonb ->> 'first')::boolean, 'os termos estão prontos, no primeiro aceite');
select is(array(select e ->> 'key' from jsonb_array_elements(:'termos'::jsonb -> 'pending') e), array['termos_uso', 'politica_privacidade'],
  'com os dois textos para aceitar, os termos primeiro');
select is(:'termos'::jsonb #>> '{pending,0,body}', 'Termos de uso de teste, versão completa.', 'com o texto aprovado');
select throws_ok('select public.client_month()', '42501', null, 'sem aceite, o cliente não vê os números');
select throws_ok($$ select public.save_client_scenario('Teste', '{"retirementAge": 60}') $$, '42501', null, 'nem salva cenários');
select throws_ok(format($$ select public.accept_client_terms(array[%L]::uuid[]) $$, :'termos'::jsonb #>> '{pending,0,id}'), 'P0001', null,
  'o aceite precisa das duas versões que o app mostrou');
select throws_ok(format($$ insert into public.terms_acceptances (household_id, user_id, legal_text_id, key, version)
                          values (%L, %L, %L, 'termos_uso', 1) $$, :'HA', :'K', :'termos'::jsonb #>> '{pending,0,id}'), '42501', null,
  'ninguém grava o aceite direto');

-- O aceite --------------------------------------------------------------------------------------------------------------

select is(public.accept_client_terms(array(select (e ->> 'id')::uuid from jsonb_array_elements(:'termos'::jsonb -> 'pending') e)) ->> 'accepted',
  '2', 'o cliente aceita as duas versões');
select is(public.client_month() #>> '{household,id}', :'HA', 'e passa a ver a própria família');
select is(public.client_terms() -> 'pending', '[]'::jsonb, 'sem nada pendente');
select is(public.accept_client_terms('{}') ->> 'accepted', '0', 'aceitar de novo não grava nada');
select is((select count(*)::int from public.terms_acceptances), 0, 'o cliente não lê a tabela dos aceites');
reset role;
select ok(exists (select 1 from public.audit_log where action = 'cliente_aceitou_termos' and household_id = :'HA' and actor_id = :'K'
                     and details #>> '{versoes,termos_uso}' is not null), 'o aceite vai para a auditoria, com as versões');

-- A equipe da família lê -----------------------------------------------------------------------------------------------

set local role authenticated;
select pg_temp.entrar(:'R1');
select is((select count(*)::int from public.terms_acceptances where household_id = :'HA'), 2, 'o responsável da família lê os aceites');
select ok((public.client_access_of(:'HA') #>> '{clients,0,terms_accepted_at}') is not null, 'e vê no console quando o cliente aceitou');
select pg_temp.entrar(:'R2');
select is((select count(*)::int from public.terms_acceptances where household_id = :'HA'), 0, 'o responsável de outra família não');

-- Versão nova pede aceite de novo --------------------------------------------------------------------------------------

select pg_temp.entrar(:'P');
select lives_ok(format($$ select public.approve_legal_text((public.save_legal_text('termos_uso', %L) ->> 'id')::uuid) $$,
                       'Termos de uso de teste, versão 2.'), 'versão nova dos termos aprovada');
select pg_temp.entrar(:'K');
select throws_ok('select public.client_month()', '42501', null, 'o cliente precisa aceitar a versão nova');
select is(public.client_terms() -> 'first', 'false'::jsonb, 'e o app avisa que é versão nova');
select pg_temp.entrar(:'R1');
select ok((public.client_access_of(:'HA') #>> '{clients,0,terms_accepted_at}') is null, 'e o console mostra o aceite pendente');
reset role;

select ok(not has_function_privilege('anon', 'public.client_terms()', 'EXECUTE'), 'o anônimo não lê os termos pela função do cliente');

select * from finish();
rollback;
