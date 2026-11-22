-- AWARE Objective, Fase 3: o login do cliente AI criado pelo responsável (D-076, que substitui o convite por e-mail da
-- D-074 e o item 2 da D-071). No console, a gestão ou o responsável da família cria o login com o e-mail do cliente; a
-- função do servidor `client-login` gera uma senha provisória (vale 72 horas, mostrada uma vez a quem criou) e cria a
-- conta no Auth. No primeiro acesso, o cliente troca a senha e cadastra o app autenticador; até trocar, o banco não
-- libera os números. Quem cria o login conhece só a senha provisória; o autenticador fica no celular do cliente.

drop function public.client_invite_check(uuid, text);
drop function public.record_client_invite(uuid, uuid, uuid, text);

-- Senha provisória de cada conta de cliente: só as funções do banco leem e escrevem.
create table app.client_logins (
  user_id uuid primary key references auth.users (id) on delete cascade,
  household_id uuid not null references public.households (id),
  must_change_password boolean not null default true,
  temp_expires_at timestamptz,
  -- O hash da senha provisória no Auth, para conferir que o cliente trocou de verdade.
  temp_password_hash text,
  created_by uuid references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table app.client_logins enable row level security;
revoke all on app.client_logins from public, anon, authenticated;

-- Validade da senha provisória.
create function app.client_temp_password_ttl() returns interval
language sql immutable
set search_path = ''
as $$ select interval '72 hours' $$;

-- Situação da conta: senha provisória (ainda não trocou), pendente (trocou e não cadastrou o autenticador) ou ativa.
create or replace function app.client_account_state(p_user uuid) returns text
language sql stable security definer
set search_path = ''
as $$
  select case
    when exists (select 1 from app.client_logins l where l.user_id = p_user and l.must_change_password) then 'senha_provisoria'
    when exists (select 1 from auth.mfa_factors f where f.user_id = p_user and f.status = 'verified') then 'ativo'
    else 'pendente' end
$$;

-- A família do cliente: além das regras da 3b, a conta com senha provisória não lê nada.
create or replace function app.client_household(p_what text) returns uuid
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_ids uuid[];
  v_status text;
begin
  if not app.mfa_ok() then
    raise exception 'Confirme o segundo fator para %.', p_what using errcode = '42501', hint = 'segundo_fator';
  end if;
  select array_agg(ur.household_id) into v_ids
    from public.user_roles ur join public.households h on h.id = ur.household_id
   where ur.user_id = auth.uid() and ur.role = 'cliente_ai' and h.channel = 'ai';
  if v_ids is null then
    raise exception 'Sem permissão para %.', p_what using errcode = '42501', hint = 'sem_acesso';
  end if;
  if exists (select 1 from app.client_logins l where l.user_id = auth.uid() and l.must_change_password) then
    raise exception 'Troque a senha provisória antes de continuar.' using errcode = '42501', hint = 'senha_provisoria';
  end if;
  if cardinality(v_ids) > 1 then
    raise exception 'Esta conta está ligada a mais de uma família; fale com o seu assessor.' using errcode = 'P0001', hint = 'varias_familias';
  end if;
  select status into v_status from public.households where id = v_ids[1];
  if v_status <> 'ativa' then
    raise exception 'O acompanhamento desta família foi encerrado; fale com o seu assessor.' using errcode = 'P0001', hint = 'familia_encerrada';
  end if;
  return v_ids[1];
end
$$;

-- Confere o pedido com o token de quem cria o login (segundo fator): um login novo ou uma senha provisória nova para a
-- conta do cliente da família (esqueceu a senha, ou a provisória venceu).
create function public.client_login_check(p_household uuid, p_email text)
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare
  v_email text := lower(trim(coalesce(p_email, '')));
  v_user uuid;
  v_other record;
begin
  if not app.mfa_ok() then
    raise exception 'Confirme o segundo fator para criar o login do cliente.' using errcode = '42501', hint = 'segundo_fator';
  end if;
  if not app.can_manage_client(auth.uid(), p_household) then
    raise exception 'Só a gestão ou o responsável da família AI ativa cria o login do cliente.' using errcode = '42501', hint = 'sem_acesso';
  end if;
  if v_email !~ '^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$' or length(v_email) > 254 then
    raise exception 'Informe um e-mail válido.' using errcode = '22023', hint = 'email_invalido';
  end if;
  select id into v_user from auth.users where lower(email) = v_email;
  if v_user is not null and exists (select 1 from public.user_roles where user_id = v_user and role <> 'cliente_ai') then
    raise exception 'Este e-mail é de um usuário interno; o cliente precisa de um e-mail próprio.' using errcode = 'P0001', hint = 'email_interno';
  end if;
  if v_user is not null and exists (select 1 from public.user_roles where user_id = v_user and role = 'cliente_ai' and household_id <> p_household) then
    raise exception 'Este e-mail já é de cliente de outra família.' using errcode = 'P0001', hint = 'email_de_outra_familia';
  end if;
  for v_other in select ur.user_id from public.user_roles ur where ur.household_id = p_household and ur.role = 'cliente_ai' and ur.user_id is distinct from v_user loop
    if app.client_account_state(v_other.user_id) = 'ativo' then
      raise exception 'A família já tem um cliente com acesso; tire o acesso antes de criar outro login.' using errcode = 'P0001', hint = 'familia_com_cliente';
    end if;
  end loop;
  return jsonb_build_object('actor', auth.uid(), 'email', v_email, 'user_id', v_user,
                            'state', case when v_user is null then 'novo' else 'nova_senha' end);
end
$$;

-- Grava o login criado (só a função do servidor, depois de pôr a senha provisória no Auth): o papel de cliente na
-- família (no lugar de outra conta que ainda não ficou ativa), a senha provisória a trocar e a auditoria.
create function public.record_client_login(p_actor uuid, p_household uuid, p_user uuid, p_email text)
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare
  v_replaced text[];
  v_new boolean;
  v_expires timestamptz := now() + app.client_temp_password_ttl();
begin
  if p_actor is null or not app.can_manage_client(p_actor, p_household) then
    raise exception 'Só a gestão ou o responsável da família AI ativa cria o login do cliente.' using errcode = '42501', hint = 'sem_acesso';
  end if;
  perform set_config('request.jwt.claim.sub', p_actor::text, true);
  if not exists (select 1 from auth.users where id = p_user and lower(email) = lower(trim(p_email))) then
    raise exception 'O login não é deste e-mail.' using errcode = '22023', hint = 'login_invalido';
  end if;
  if exists (select 1 from public.user_roles where user_id = p_user and (role <> 'cliente_ai' or household_id <> p_household)) then
    raise exception 'Este e-mail já tem outro papel.' using errcode = 'P0001', hint = 'email_com_papel';
  end if;
  if exists (select 1 from public.user_roles ur where ur.household_id = p_household and ur.role = 'cliente_ai' and ur.user_id <> p_user
                and app.client_account_state(ur.user_id) = 'ativo') then
    raise exception 'A família já tem um cliente com acesso; tire o acesso antes de criar outro login.' using errcode = 'P0001', hint = 'familia_com_cliente';
  end if;
  -- Outra conta da família que ainda não ficou ativa sai: um cliente por família.
  with gone as (
    delete from public.user_roles ur
     where ur.household_id = p_household and ur.role = 'cliente_ai' and ur.user_id <> p_user
    returning ur.user_id
  )
  select array_agg(u.email) into v_replaced from gone join auth.users u on u.id = gone.user_id;
  delete from app.client_logins l where l.household_id = p_household and l.user_id <> p_user;
  v_new := not exists (select 1 from public.user_roles where user_id = p_user and household_id = p_household and role = 'cliente_ai');
  insert into public.user_roles (user_id, household_id, role) values (p_user, p_household, 'cliente_ai')
  on conflict (user_id, role, household_id) do nothing;
  insert into app.client_logins (user_id, household_id, must_change_password, temp_expires_at, temp_password_hash, created_by)
  select p_user, p_household, true, v_expires, u.encrypted_password, p_actor from auth.users u where u.id = p_user
  on conflict (user_id) do update
     set household_id = excluded.household_id, must_change_password = true, temp_expires_at = excluded.temp_expires_at,
         temp_password_hash = excluded.temp_password_hash, created_by = excluded.created_by, updated_at = now();
  perform app.audit(case when v_new then 'criar_login_cliente' else 'nova_senha_provisoria' end, 'user_roles', p_user::text, p_household,
                    jsonb_build_object('email', lower(trim(p_email)), 'login_trocado', v_replaced, 'validade', v_expires));
  return jsonb_build_object('email', lower(trim(p_email)), 'state', 'senha_provisoria', 'expires_at', v_expires);
end
$$;

-- O que o app precisa saber logo depois da senha (antes do segundo fator): se a senha é provisória e se venceu.
create function public.client_login_state()
returns jsonb
language sql stable security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'must_change_password', coalesce(l.must_change_password, false),
    'expired', coalesce(l.must_change_password and l.temp_expires_at < now(), false))
    from (select 1) one left join app.client_logins l on l.user_id = auth.uid()
$$;

-- O cliente trocou a senha provisória: o banco confere que a senha do Auth mudou e que a provisória não venceu.
create function public.client_password_changed()
returns void
language plpgsql security definer
set search_path = ''
as $$
declare l app.client_logins;
begin
  select * into l from app.client_logins where user_id = auth.uid() for update;
  if not found or not l.must_change_password then
    return;
  end if;
  if l.temp_expires_at < now() then
    raise exception 'A senha provisória venceu. Peça uma nova ao seu assessor.' using errcode = 'P0001', hint = 'senha_vencida';
  end if;
  if (select encrypted_password from auth.users where id = auth.uid()) is not distinct from l.temp_password_hash then
    raise exception 'Crie uma senha nova antes de continuar.' using errcode = 'P0001', hint = 'senha_nao_trocada';
  end if;
  update app.client_logins set must_change_password = false, temp_expires_at = null, temp_password_hash = null, updated_at = now()
   where user_id = l.user_id;
  perform app.audit('cliente_trocou_senha', 'user_roles', l.user_id::text, l.household_id, null);
end
$$;

-- Acesso do cliente na página da família: o e-mail, quando o login foi criado, a validade da senha provisória, o
-- último acesso e a situação.
create or replace function public.client_access_of(p_household uuid)
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare result jsonb;
begin
  if not app.can_read_household(p_household) or not (app.is_internal() or app.can_write_plan(p_household)) then
    raise exception 'Sem acesso a esta família.' using errcode = '42501', hint = 'sem_acesso';
  end if;
  perform app.audit('ver_acesso_cliente', 'user_roles', null, p_household, null);
  select coalesce(jsonb_agg(jsonb_build_object(
           'user_id', u.id, 'email', u.email, 'created_at', coalesce(l.updated_at, ur.created_at),
           'temp_expires_at', case when l.must_change_password then l.temp_expires_at end,
           'last_sign_in_at', u.last_sign_in_at, 'state', app.client_account_state(u.id)) order by ur.created_at), '[]'::jsonb)
    into result
    from public.user_roles ur
    join auth.users u on u.id = ur.user_id
    left join app.client_logins l on l.user_id = ur.user_id
   where ur.household_id = p_household and ur.role = 'cliente_ai';
  return jsonb_build_object('can_manage', app.mfa_ok() and app.can_manage_client(auth.uid(), p_household), 'clients', result);
end
$$;

-- Tirar o acesso também apaga a senha provisória que estiver pendente.
create or replace function public.revoke_client_access(p_household uuid, p_user uuid)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
  if not app.mfa_ok() or not app.can_manage_client(auth.uid(), p_household) then
    raise exception 'Só a gestão ou o responsável da família AI ativa cuida do acesso do cliente.' using errcode = '42501', hint = 'sem_acesso';
  end if;
  delete from public.user_roles where user_id = p_user and household_id = p_household and role = 'cliente_ai';
  if not found then
    raise exception 'Este cliente não tem acesso a esta família.' using errcode = 'P0002', hint = 'cliente_inexistente';
  end if;
  delete from app.client_logins where user_id = p_user and household_id = p_household;
  perform app.audit('tirar_acesso_cliente', 'user_roles', p_user::text, p_household,
                    jsonb_build_object('email', (select email from auth.users where id = p_user)));
end
$$;

revoke all on function app.client_temp_password_ttl() from public;
revoke all on function public.client_login_check(uuid, text), public.record_client_login(uuid, uuid, uuid, text),
  public.client_login_state(), public.client_password_changed() from public, anon, authenticated;
grant execute on function public.client_login_check(uuid, text), public.client_login_state(), public.client_password_changed() to authenticated;
grant execute on function public.record_client_login(uuid, uuid, uuid, text) to service_role;
