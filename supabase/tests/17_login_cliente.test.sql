-- Login do cliente AI criado pelo responsável (D-076): quem cria (a gestão e o responsável da família AI ativa, com
-- segundo fator), as recusas (e-mail inválido, de usuário interno, de cliente de outra família, família que já tem
-- cliente ativo), a gravação só pela função do servidor, a senha provisória (72 horas; sem trocá-la, o banco não libera
-- nada; trocar exige que a senha mude de verdade; vencida, não serve), a tabela das senhas provisórias fechada, a
-- situação no console, uma senha provisória nova e tirar o acesso, com a auditoria.
begin;
select plan(42);

\set G  'af000000-0000-4000-8000-000000000001'
\set R1 'af000000-0000-4000-8000-000000000002'
\set R2 'af000000-0000-4000-8000-000000000003'
\set P  'af000000-0000-4000-8000-000000000004'
\set K1 'af000000-0000-4000-8000-000000000005'
\set K2 'af000000-0000-4000-8000-000000000006'
\set KB 'af000000-0000-4000-8000-000000000007'
\set HA 'bf000000-0000-4000-8000-00000000000a'
\set HB 'bf000000-0000-4000-8000-00000000000b'
\set HC 'bf000000-0000-4000-8000-00000000000c'
\set HE 'bf000000-0000-4000-8000-00000000000e'

create function pg_temp.entrar(p_user uuid, p_aal text default 'aal2') returns text language sql as $$
  select set_config('request.jwt.claim.sub', p_user::text, true);
  select set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated', 'aal', p_aal)::text, true)
$$;

insert into auth.users (id, instance_id, aud, role, email, encrypted_password)
select u.id::uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', u.email, 'hash-provisorio-' || u.email
  from (values (:'G', 'login.gestao@teste.invalid'), (:'R1', 'login.r1@teste.invalid'), (:'R2', 'login.r2@teste.invalid'),
               (:'P', 'login.compliance@teste.invalid'), (:'K1', 'login.k1@teste.invalid'), (:'K2', 'login.k2@teste.invalid'),
               (:'KB', 'login.kb@teste.invalid')) u(id, email);
insert into public.profiles (id, name, weights_pre) values ('teste', 'Perfil de teste', '{"POS": 1}') on conflict (id) do nothing;
insert into public.households (id, code, name, channel, owner_id, profile_id, weights_source, fee_rate, seed, status) values
  (:'HA', 'T-LGA', 'Login A', 'ai', :'R1', 'teste', 'carteira_atual', 0.008, 21, 'ativa'),
  (:'HB', 'T-LGB', 'Login B', 'ai', :'R2', 'teste', 'carteira_atual', 0.008, 22, 'ativa'),
  (:'HC', 'T-LGC', 'Login C', 'cadm', null, 'teste', 'perfil', 0.008, 23, 'ativa'),
  (:'HE', 'T-LGE', 'Login E', 'ai', :'R1', 'teste', 'carteira_atual', 0.008, 24, 'encerrada');
insert into public.user_roles (user_id, household_id, role) values
  (:'G', null, 'gestao'), (:'R1', null, 'responsavel'), (:'R2', null, 'responsavel'), (:'P', null, 'compliance'), (:'KB', :'HB', 'cliente_ai');

-- Termos de uso e política aprovados e aceitos pelos clientes do teste (D-078; o fluxo do aceite está no teste 18).
update public.legal_texts set status = 'aprovado', approved_by = :'P', approved_at = now()
 where key in ('termos_uso', 'politica_privacidade') and status = 'rascunho'
   and not exists (select 1 from public.legal_texts a where a.key = legal_texts.key and a.status = 'aprovado');
insert into public.terms_acceptances (household_id, user_id, legal_text_id, key, version)
select ur.household_id, ur.user_id, t.id, t.key, t.version
  from public.user_roles ur cross join public.legal_texts t
 where ur.role = 'cliente_ai' and ur.user_id in (:'KB') and t.status = 'aprovado' and t.key in ('termos_uso', 'politica_privacidade')
on conflict (user_id, legal_text_id) do nothing;
insert into public.terms_acceptances (household_id, user_id, legal_text_id, key, version)
select :'HA', :'K1', t.id, t.key, t.version from public.legal_texts t where t.status = 'aprovado' and t.key in ('termos_uso', 'politica_privacidade');

-- Quem cria o login ---------------------------------------------------------------------------------------------------

set local role authenticated;
select pg_temp.entrar(:'R1', 'aal1');
select throws_ok(format($$ select public.client_login_check(%L, 'novo@teste.invalid') $$, :'HA'), '42501', null, 'sem segundo fator, não cria login');
select pg_temp.entrar(:'R2');
select throws_ok(format($$ select public.client_login_check(%L, 'novo@teste.invalid') $$, :'HA'), '42501', null, 'o responsável de outra família não cria');
select pg_temp.entrar(:'P');
select throws_ok(format($$ select public.client_login_check(%L, 'novo@teste.invalid') $$, :'HA'), '42501', null, 'a compliance não cria');
select pg_temp.entrar(:'G');
select throws_ok(format($$ select public.client_login_check(%L, 'novo@teste.invalid') $$, :'HC'), '42501', null, 'família CADM não tem cliente no app');
select throws_ok(format($$ select public.client_login_check(%L, 'novo@teste.invalid') $$, :'HE'), '42501', null, 'família encerrada não recebe login');
select pg_temp.entrar(:'KB');
select throws_ok(format($$ select public.client_login_check(%L, 'novo@teste.invalid') $$, :'HB'), '42501', null, 'o cliente não cria login');

-- Recusas do e-mail ---------------------------------------------------------------------------------------------------

select pg_temp.entrar(:'R1');
select throws_ok(format($$ select public.client_login_check(%L, 'sem-arroba') $$, :'HA'), '22023', null, 'e-mail inválido');
select throws_ok(format($$ select public.client_login_check(%L, 'Login.R2@teste.invalid') $$, :'HA'), 'P0001', null, 'e-mail de usuário interno');
select throws_ok(format($$ select public.client_login_check(%L, 'login.kb@teste.invalid') $$, :'HA'), 'P0001', null, 'e-mail de cliente de outra família');
select is(public.client_login_check(:'HA', '  Novo.Cliente@Teste.invalid ') ->> 'email', 'novo.cliente@teste.invalid', 'o e-mail sai normalizado');
select is(public.client_login_check(:'HA', 'novo.cliente@teste.invalid') ->> 'state', 'novo', 'e-mail sem conta: login novo');
select is(public.client_login_check(:'HA', 'login.k1@teste.invalid') ->> 'state', 'nova_senha', 'conta que já existe: senha provisória nova');

-- Gravação: só a função do servidor -----------------------------------------------------------------------------------

select throws_ok(format($$ select public.record_client_login(%L, %L, %L, 'login.k1@teste.invalid') $$, :'R1', :'HA', :'K1'), '42501', null,
  'o navegador não grava o login');
reset role;
set local role service_role;
select throws_ok(format($$ select public.record_client_login(%L, %L, %L, 'login.k1@teste.invalid') $$, :'R2', :'HA', :'K1'), '42501', null,
  'a função confere de novo quem criou');
select throws_ok(format($$ select public.record_client_login(%L, %L, %L, 'outro@teste.invalid') $$, :'R1', :'HA', :'K1'), '22023', null,
  'o login precisa ser do e-mail da conta');
select is(public.record_client_login(:'R1', :'HA', :'K1', 'login.k1@teste.invalid') ->> 'state', 'senha_provisoria', 'login gravado, com senha provisória');
reset role;
select ok((select must_change_password and temp_expires_at between now() + interval '71 hours' and now() + interval '73 hours'
             from app.client_logins where user_id = :'K1'), 'a senha provisória vale 72 horas');
select ok(exists (select 1 from public.audit_log where action = 'criar_login_cliente' and household_id = :'HA' and actor_id = :'R1'),
  'a criação vai para a auditoria');

-- A tabela das senhas provisórias é fechada -----------------------------------------------------------------------------

select ok((select relrowsecurity from pg_class where oid = 'app.client_logins'::regclass), 'acesso por linha ligado nas senhas provisórias');
set local role authenticated;
select pg_temp.entrar(:'K1');
select throws_ok('select * from app.client_logins', '42501', null, 'ninguém lê as senhas provisórias direto');

-- Com a senha provisória, o cliente não lê nada --------------------------------------------------------------------------

select pg_temp.entrar(:'K1', 'aal1');
select is(public.client_login_state(), '{"expired": false, "must_change_password": true}'::jsonb, 'o app sabe que a senha é provisória');
select pg_temp.entrar(:'K1');
select throws_ok('select public.client_month()', '42501', null, 'mesmo com segundo fator, a senha provisória não libera os números');
select throws_ok('select public.client_password_changed()', 'P0001', null, 'dizer que trocou sem trocar não passa');
reset role;
update auth.users set encrypted_password = 'hash-novo-k1' where id = :'K1';
set local role authenticated;
select pg_temp.entrar(:'K1', 'aal1');
select lives_ok('select public.client_password_changed()', 'com a senha trocada no Auth, a troca é aceita');
select is(public.client_login_state(), '{"expired": false, "must_change_password": false}'::jsonb, 'a senha deixa de ser provisória');
select pg_temp.entrar(:'K1');
select is(public.client_month() #>> '{household,id}', :'HA', 'e o cliente lê a própria família');
reset role;
select is(app.client_account_state(:'K1'), 'pendente', 'sem o autenticador, a conta fica pendente');

-- Senha provisória vencida ---------------------------------------------------------------------------------------------

set local role service_role;
select lives_ok(format($$ select public.record_client_login(%L, %L, %L, 'login.k1@teste.invalid') $$, :'R1', :'HA', :'K1'), 'uma senha provisória nova');
reset role;
select ok(exists (select 1 from public.audit_log where action = 'nova_senha_provisoria' and household_id = :'HA'), 'com o registro na auditoria');
update app.client_logins set temp_expires_at = now() - interval '1 minute' where user_id = :'K1';
set local role authenticated;
select pg_temp.entrar(:'K1', 'aal1');
select is(public.client_login_state() ->> 'expired', 'true', 'vencida, o app manda pedir outra');
reset role;
update auth.users set encrypted_password = 'hash-novo-2-k1' where id = :'K1';
set local role authenticated;
select pg_temp.entrar(:'K1', 'aal1');
select throws_ok('select public.client_password_changed()', 'P0001', null, 'e a troca não passa');

-- Cliente ativo: a família não recebe outro login ---------------------------------------------------------------------

reset role;
update app.client_logins set must_change_password = false, temp_expires_at = null where user_id = :'K1';
insert into auth.mfa_factors (id, user_id, friendly_name, factor_type, status, created_at, updated_at)
values (gen_random_uuid(), :'K1', 'teste', 'totp', 'verified', now(), now());
set local role authenticated;
select pg_temp.entrar(:'R1');
select throws_ok(format($$ select public.client_login_check(%L, 'login.k2@teste.invalid') $$, :'HA'), 'P0001', null, 'família com cliente ativo não recebe outro login');
select is(public.client_login_check(:'HA', 'login.k1@teste.invalid') ->> 'state', 'nova_senha', 'mas o cliente ativo pode receber uma senha provisória nova');
select is(public.client_access_of(:'HA') #>> '{clients,0,state}', 'ativo', 'o console vê o cliente ativo');
select is((public.client_access_of(:'HA') ->> 'can_manage')::boolean, true, 'e o responsável cuida do acesso');
select pg_temp.entrar(:'P');
select is((public.client_access_of(:'HA') ->> 'can_manage')::boolean, false, 'a compliance só lê');
select pg_temp.entrar(:'R2');
select throws_ok(format('select public.client_access_of(%L)', :'HA'), '42501', null, 'o responsável de outra família não vê');
select throws_ok(format('select public.revoke_client_access(%L, %L)', :'HA', :'K1'), '42501', null, 'nem tira o acesso');

-- Tirar o acesso ----------------------------------------------------------------------------------------------------------

select pg_temp.entrar(:'R1');
select lives_ok(format('select public.revoke_client_access(%L, %L)', :'HA', :'K1'), 'o responsável tira o acesso do cliente');
reset role;
select ok(not exists (select 1 from public.user_roles where user_id = :'K1') and not exists (select 1 from app.client_logins where user_id = :'K1')
          and exists (select 1 from public.audit_log where action = 'tirar_acesso_cliente' and household_id = :'HA'),
  'o papel e a senha provisória saem, e a auditoria registra');
-- Um login novo para outro e-mail, agora que a família não tem cliente ativo.
set local role service_role;
select is(public.record_client_login(:'G', :'HA', :'K2', 'login.k2@teste.invalid') ->> 'state', 'senha_provisoria', 'a gestão cria o login de outro e-mail');
reset role;
select is((select array_agg(user_id) from public.user_roles where household_id = :'HA' and role = 'cliente_ai'), array[:'K2']::uuid[], 'um cliente por família');

select * from finish();
rollback;
