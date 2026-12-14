-- Fase 4a: e-mail mensal ao cliente AI avisando que os números do mês saíram, sem valores no corpo (SPEC, Fase 4; D-079).
-- (1) A gestão pede o aviso do mês pelo console, depois do fechamento; a função do servidor `month-notice` envia.
-- (2) Recebe quem já trocou a senha provisória (conta pendente ou ativa) das famílias AI ativas com o mês fechado.
-- (3) Um aviso por cliente, família e mês: o que já saiu não sai de novo; o que falhou pode ser pedido outra vez.
-- (4) O corpo é o texto legal `email_mensal` aprovado pela compliance, com [mês] e [link]; sem ele aprovado, nada sai.
-- (5) Cada envio (ou falha) fica gravado e vai para a auditoria.

create table public.client_notices (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id),
  ref_date date not null,
  user_id uuid not null references auth.users (id) on delete cascade,
  legal_text_id uuid not null references public.legal_texts (id),
  status text not null check (status in ('enviado', 'falhou')),
  error text,
  sent_by uuid not null references auth.users (id),
  updated_at timestamptz not null default now(),
  unique (household_id, ref_date, user_id)
);
create index client_notices_ref_idx on public.client_notices (ref_date);
alter table public.client_notices enable row level security;
create policy le_avisos on public.client_notices for select to authenticated using (app.can_read_household(household_id));
revoke all on public.client_notices from anon, authenticated;
grant select on public.client_notices to authenticated;

-- Quem recebe o aviso do mês: clientes que já trocaram a senha provisória, das famílias AI ativas com o mês fechado.
create function app.month_notice_candidates(p_ref date)
returns table (household_id uuid, code text, user_id uuid, email text, status text)
language sql stable security definer
set search_path = ''
as $$
  select h.id, h.code, u.id, u.email::text, n.status
    from public.households h
    join public.household_months m on m.household_id = h.id and m.ref_date = p_ref and m.status = 'fechado'
    join public.user_roles ur on ur.household_id = h.id and ur.role = 'cliente_ai'
    join auth.users u on u.id = ur.user_id
    left join public.client_notices n on n.household_id = h.id and n.ref_date = p_ref and n.user_id = u.id
   where h.channel = 'ai' and h.status = 'ativa' and app.client_account_state(u.id) in ('pendente', 'ativo')
$$;

-- Para o console: o texto aprovado e quantos clientes faltam, já receberam ou falharam no mês.
create function public.month_notice_overview(p_ref date)
returns jsonb
language plpgsql stable security definer
set search_path = ''
as $$
begin
  if not app.mfa_ok() then
    raise exception 'Confirme o segundo fator para ver o aviso do mês.' using errcode = '42501', hint = 'segundo_fator';
  end if;
  if not app.is_internal() then
    raise exception 'Sem permissão para ver o aviso do mês.' using errcode = '42501', hint = 'sem_acesso';
  end if;
  return (select jsonb_build_object(
      'can_send', app.has_role('gestao'),
      'text_approved', exists (select 1 from public.legal_texts where key = 'email_mensal' and status = 'aprovado'),
      'pending', count(*) filter (where c.status is distinct from 'enviado'),
      'sent', count(*) filter (where c.status = 'enviado'),
      'failed', count(*) filter (where c.status = 'falhou'))
    from app.month_notice_candidates(p_ref) c);
end
$$;

-- Para a função do servidor, com o token de quem pede (a gestão, com segundo fator): o texto aprovado e quem falta avisar.
create function public.month_notice_targets(p_ref date)
returns jsonb
language plpgsql stable security definer
set search_path = ''
as $$
declare t public.legal_texts;
begin
  perform app.require_role('gestao', 'avisar os clientes do app');
  select * into t from public.legal_texts where key = 'email_mensal' and status = 'aprovado';
  if not found then
    raise exception 'A compliance ainda não aprovou o texto do e-mail mensal.' using errcode = 'P0001', hint = 'texto_pendente';
  end if;
  return jsonb_build_object(
    'actor', auth.uid(),
    'text', jsonb_build_object('id', t.id, 'version', t.version, 'body', t.body),
    'already_sent', (select count(*) from app.month_notice_candidates(p_ref) c where c.status = 'enviado'),
    'targets', (select coalesce(jsonb_agg(jsonb_build_object('household_id', c.household_id, 'code', c.code, 'user_id', c.user_id,
                                                             'email', c.email) order by c.code), '[]'::jsonb)
                  from app.month_notice_candidates(p_ref) c where c.status is distinct from 'enviado'));
end
$$;

-- Só a função do servidor grava o resultado de cada envio, em nome de quem pediu (a gestão).
create function public.record_month_notice(p_actor uuid, p_household uuid, p_ref date, p_user uuid, p_text uuid, p_ok boolean,
                                           p_error text default null)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
  perform app.act_as(p_actor, 'o aviso do mês');
  -- O que já saiu fica como está (dois pedidos ao mesmo tempo não viram dois registros nem trocam o resultado).
  if exists (select 1 from public.client_notices n
              where n.household_id = p_household and n.ref_date = p_ref and n.user_id = p_user and n.status = 'enviado') then
    return;
  end if;
  if not exists (select 1 from app.month_notice_candidates(p_ref) c where c.household_id = p_household and c.user_id = p_user) then
    raise exception 'Este cliente não recebe o aviso deste mês.' using errcode = 'P0001', hint = 'aviso_invalido';
  end if;
  if not exists (select 1 from public.legal_texts where id = p_text and key = 'email_mensal' and status = 'aprovado') then
    raise exception 'O texto do e-mail mensal mudou; peça o aviso de novo.' using errcode = 'P0001', hint = 'texto_pendente';
  end if;
  insert into public.client_notices (household_id, ref_date, user_id, legal_text_id, status, error, sent_by)
  values (p_household, p_ref, p_user, p_text, case when p_ok then 'enviado' else 'falhou' end,
          case when p_ok then null else left(coalesce(p_error, 'Falha sem detalhe.'), 500) end, p_actor)
  on conflict (household_id, ref_date, user_id) do update
    set legal_text_id = excluded.legal_text_id, status = excluded.status, error = excluded.error, sent_by = excluded.sent_by,
        updated_at = now()
    where public.client_notices.status <> 'enviado';
  perform app.audit(case when p_ok then 'avisar_cliente_mes' else 'aviso_cliente_falhou' end, 'client_notices', p_user::text, p_household,
                    jsonb_build_object('mes', p_ref));
end
$$;

revoke all on function app.month_notice_candidates(date) from public;
revoke all on function public.month_notice_overview(date), public.month_notice_targets(date) from public, anon;
grant execute on function public.month_notice_overview(date), public.month_notice_targets(date) to authenticated;
revoke all on function public.record_month_notice(uuid, uuid, date, uuid, uuid, boolean, text) from public, anon, authenticated;
grant execute on function public.record_month_notice(uuid, uuid, date, uuid, uuid, boolean, text) to service_role;
