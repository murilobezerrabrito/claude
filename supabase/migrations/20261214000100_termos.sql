-- Fase 4a: termos de uso e política de privacidade do app, com o aceite do cliente (D-078).
-- (1) Os textos legais do SPEC e os três novos (termos de uso, política de privacidade e e-mail mensal) nascem como
--     rascunho também na nuvem, onde o seed de exemplo não roda; a compliance escreve e aprova pelo console.
-- (2) Termos e política têm até 12.000 caracteres; o e-mail mensal precisa dos campos [mês] e [link]; nenhum texto com
--     "[preencher" é aprovado (os rascunhos trazem esses campos para a compliance e o jurídico completarem).
-- (3) O cliente só vê os números depois de aceitar a versão aprovada dos termos e da política; sem versão aprovada, o app
--     não libera nada. Versão nova aprovada pede aceite de novo. O aceite fica gravado (quem, qual versão, quando) e vai
--     para a auditoria.

-- Rascunhos (só das chaves que ainda não existem) ---------------------------------------------------------------------

insert into public.legal_texts (key, version, body)
select v.key, 1, v.body
  from (values
    ('rodape_relatorio', 'Relatório de acompanhamento do plano, preparado pela gestão da Aware Investments com as posições de [mês] e as premissas [versão]. Simulação ilustrativa; não é promessa de rentabilidade nem recomendação de investimento.'),
    ('rodape_app', 'Simulação com base na sua carteira atual. Não é recomendação de investimento; para decisões, fale com seu assessor.'),
    ('nota_ponte', 'A variação foi separada trocando um fator de cada vez. A ordem dos fatores muda a divisão entre eles, não o total.'),
    ('primeiro_relatorio', 'Este é o primeiro mês do acompanhamento. A partir do próximo, mostramos o que mudou de um mês para o outro.'),
    ('aviso_completo', 'As projeções deste relatório e deste aplicativo são simulações estatísticas. Elas usam premissas de retorno, risco e correlação definidas pelo comitê de investimentos da Aware Investments e as informações do seu plano. Não garantem resultados futuros, não constituem recomendação de investimento e não substituem a análise da gestão ou do seu assessor. Rentabilidade obtida no passado não representa garantia de rentabilidade futura. Os valores estão em reais de hoje, corrigidos pela inflação. Quando as premissas ou o seu plano mudam, os resultados mudam junto.'),
    ('perfil_acima_suitability', 'Este perfil está acima do perfil de investidor do cliente. Use apenas como ilustração.'),
    ('termos_uso', $termos$Termos de uso do aplicativo AWARE Investments

1. O que é o aplicativo
O aplicativo mostra a simulação do seu plano financeiro feita pela Aware Investments ([preencher: razão social e CNPJ]), com os números do fechamento de cada mês e a ferramenta "E se?", para testar hipóteses.

2. O que ele não é
O aplicativo não é recomendação de investimento, não oferece produtos, não executa ordens, aplicações ou resgates e não substitui a conversa com o seu assessor. As projeções são simulações estatísticas e não garantem resultados futuros. Rentabilidade obtida no passado não representa garantia de rentabilidade futura.

3. Quem pode usar
O acesso é pessoal, para o titular do acompanhamento, e é criado pelo seu assessor. Não há cadastro aberto. Guarde a sua senha e o app autenticador do celular e não os compartilhe com ninguém.

4. Segurança
Para entrar, você usa o e-mail, a senha e o código do app autenticador. A sessão termina depois de 30 minutos. Se perder o celular ou suspeitar de uso indevido, avise o seu assessor para bloquear o acesso. A Aware nunca pede a sua senha nem o código do autenticador por e-mail, telefone ou mensagem.

5. Seus números
Os números vêm das posições informadas por [preencher: corretora ou intermediário] e do plano combinado com o seu assessor. Se algo estiver errado, use "Sugerir uma mudança", na tela Plano, ou fale com o assessor. Mudanças no plano só valem depois que o assessor confirma.

6. Cenários do "E se?"
Os cenários que você salva ficam na sua conta e servem só para comparar hipóteses. Eles não mudam o plano oficial.

7. Disponibilidade
O aplicativo pode ficar fora do ar para manutenção. Os números oficiais continuam no fechamento mensal com o seu assessor.

8. Fim do acesso
O acesso termina quando o acompanhamento é encerrado ou quando você ou o seu assessor pedem.

9. Mudanças nestes termos
Quando estes termos mudarem, o aplicativo pede um novo aceite antes de mostrar os números.

10. Privacidade
O tratamento dos seus dados pessoais está descrito na Política de privacidade.

11. Contato
Dúvidas: [preencher: canal de atendimento]. [preencher: lei aplicável e foro, a definir pelo jurídico.]$termos$),
    ('politica_privacidade', $politica$Política de privacidade do aplicativo AWARE Investments

1. Quem cuida dos seus dados
A Aware Investments ([preencher: razão social, CNPJ e endereço]) é a controladora dos dados tratados neste aplicativo. Encarregado de dados: [preencher: nome e e-mail do encarregado].

2. Quais dados
E-mail de acesso; dados do plano (idades da família, rendas, gastos, metas e eventos); patrimônio e posições da carteira por classe de ativo; aportes e resgates; cenários que você salva e sugestões que envia; registros de acesso (data, hora e ações no aplicativo). Não guardamos CPF, dados bancários nem senhas de corretoras ou custodiantes.

3. Para que usamos
Para calcular e mostrar a simulação do seu plano, preparar o fechamento mensal, permitir que o seu assessor acompanhe o plano, avisar por e-mail quando os números do mês saem, manter a segurança do acesso e cumprir obrigações legais e regulatórias.

4. Base legal
[preencher: base legal confirmada pelo encarregado de dados, conforme o art. 7º da LGPD.]

5. Com quem compartilhamos
Com o seu assessor e com a equipe da Aware que acompanha o seu plano, cada um com acesso só ao necessário; com fornecedores que guardam e processam os dados em nosso nome, sob contrato ([preencher: fornecedores de banco de dados, hospedagem e e-mail, e os países onde os dados ficam]); e com autoridades, quando a lei exigir. Não vendemos dados.

6. Onde e por quanto tempo
Os dados ficam em [preencher: região dos servidores] e são guardados enquanto durar o acompanhamento e, depois, pelo prazo que a lei e a regulação exigem ([preencher: prazo]).

7. Segurança
Acesso com segundo fator, criptografia em trânsito e em repouso, acesso limitado à sua família e registro de quem vê e muda os dados.

8. Seus direitos
Você pode pedir a confirmação do tratamento, o acesso, a correção, a anonimização, a portabilidade, a eliminação quando cabível, a informação sobre o compartilhamento e a revisão de decisões, como prevê o art. 18 da LGPD, pelo contato do encarregado. Você também pode reclamar à Autoridade Nacional de Proteção de Dados (ANPD).

9. O que fica no seu aparelho
O aplicativo guarda no navegador só a sessão de acesso, que termina ao fechar a aba ou depois de 30 minutos, e a preferência de tema. Não usamos cookies de publicidade nem ferramentas de rastreamento.

10. Mudanças nesta política
Quando esta política mudar, o aplicativo pede um novo aceite antes de mostrar os números.$politica$),
    ('email_mensal', 'Os números do seu plano de [mês] já estão no aplicativo AWARE Investments. Para ver, entre em [link] com o seu e-mail, a sua senha e o código do app autenticador. Por segurança, este e-mail não traz valores, e a Aware nunca pede a sua senha ou o código do autenticador. Se você não reconhece este e-mail, fale com o seu assessor.')
  ) v(key, body)
 where not exists (select 1 from public.legal_texts t where t.key = v.key);

-- Regras dos textos: tamanho, campos e "[preencher" --------------------------------------------------------------------

create function app.legal_text_max(p_key text) returns integer
language sql immutable
set search_path = ''
as $$ select case when p_key in ('termos_uso', 'politica_privacidade') then 12000 else 3000 end $$;

create or replace function public.save_legal_text(p_key text, p_body text)
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare
  v text := trim(coalesce(p_body, ''));
  d public.legal_texts;
  v_id uuid;
  v_version integer;
begin
  perform app.require_role('compliance', 'escrever textos legais');
  if not exists (select 1 from public.legal_texts where key = p_key) then
    raise exception 'Texto legal desconhecido: %.', p_key using errcode = 'P0002', hint = 'texto_inexistente';
  end if;
  if length(v) < 10 or length(v) > app.legal_text_max(p_key) then
    raise exception 'O texto tem de 10 a % caracteres.', case app.legal_text_max(p_key) when 12000 then '12.000' else '3.000' end
      using errcode = '22023', hint = 'texto_invalido';
  end if;
  if p_key = 'rodape_relatorio' and (position('[mês]' in v) = 0 or position('[versão]' in v) = 0) then
    raise exception 'O rodapé do relatório precisa dos campos [mês] e [versão].' using errcode = '22023', hint = 'texto_invalido';
  end if;
  if p_key = 'email_mensal' and (position('[mês]' in v) = 0 or position('[link]' in v) = 0) then
    raise exception 'O e-mail mensal precisa dos campos [mês] e [link].' using errcode = '22023', hint = 'texto_invalido';
  end if;
  if exists (select 1 from public.legal_texts where key = p_key and status = 'aprovado' and body = v) then
    raise exception 'É o texto já aprovado: nada a mudar.' using errcode = '22023', hint = 'texto_igual';
  end if;
  select * into d from public.legal_texts where key = p_key and status = 'rascunho' for update;
  if found then
    update public.legal_texts set body = v where id = d.id;
    v_id := d.id;
    v_version := d.version;
  else
    select coalesce(max(version), 0) + 1 into v_version from public.legal_texts where key = p_key;
    insert into public.legal_texts (key, version, body) values (p_key, v_version, v) returning id into v_id;
  end if;
  return jsonb_build_object('id', v_id, 'key', p_key, 'version', v_version);
end
$$;

create or replace function public.approve_legal_text(p_id uuid)
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare d public.legal_texts;
begin
  perform app.require_role('compliance', 'aprovar textos legais');
  select * into d from public.legal_texts where id = p_id for update;
  if not found or d.status <> 'rascunho' then
    raise exception 'Só um rascunho de texto legal é aprovado.' using errcode = 'P0001', hint = 'texto_status';
  end if;
  if position('[preencher' in d.body) > 0 then
    raise exception 'Complete os campos [preencher: ...] antes de aprovar.' using errcode = '22023', hint = 'texto_incompleto';
  end if;
  update public.legal_texts set status = 'arquivado' where key = d.key and status = 'aprovado';
  update public.legal_texts set status = 'aprovado', approved_by = auth.uid(), approved_at = now() where id = d.id;
  perform app.audit('aprovar_texto_legal', 'legal_texts', d.id::text, null, jsonb_build_object('chave', d.key, 'versao', d.version));
  return jsonb_build_object('id', d.id, 'key', d.key, 'version', d.version, 'status', 'aprovado');
end
$$;

-- O app também mostra os termos e a política (em Como calculamos).
create or replace function app.client_legal_keys() returns text[]
language sql immutable
set search_path = ''
as $$ select array['rodape_app', 'rodape_relatorio', 'nota_ponte', 'primeiro_relatorio', 'aviso_completo', 'termos_uso', 'politica_privacidade'] $$;

-- Aceites -------------------------------------------------------------------------------------------------------------

create table public.terms_acceptances (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id),
  user_id uuid not null references auth.users (id) on delete cascade,
  legal_text_id uuid not null references public.legal_texts (id),
  key text not null,
  version integer not null,
  accepted_at timestamptz not null default now(),
  unique (user_id, legal_text_id)
);
create index terms_acceptances_household_idx on public.terms_acceptances (household_id);
alter table public.terms_acceptances enable row level security;
-- A equipe interna e o responsável leem os aceites das famílias que enxergam; ninguém grava direto (só `accept_client_terms`).
create policy le_aceites on public.terms_acceptances for select to authenticated using (app.can_read_household(household_id));
revoke all on public.terms_acceptances from anon, authenticated;
grant select on public.terms_acceptances to authenticated;

create function app.client_terms_keys() returns text[]
language sql immutable
set search_path = ''
as $$ select array['termos_uso', 'politica_privacidade'] $$;

-- Há versão aprovada dos termos e da política.
create function app.client_terms_ready() returns boolean
language sql stable security definer
set search_path = ''
as $$
  select (select count(distinct t.key) from public.legal_texts t
           where t.status = 'aprovado' and t.key = any (app.client_terms_keys())) = cardinality(app.client_terms_keys())
$$;

-- As versões aprovadas que a conta ainda não aceitou.
create function app.client_terms_pending(p_user uuid) returns setof public.legal_texts
language sql stable security definer
set search_path = ''
as $$
  select t.* from public.legal_texts t
   where t.status = 'aprovado' and t.key = any (app.client_terms_keys())
     and not exists (select 1 from public.terms_acceptances a where a.user_id = p_user and a.legal_text_id = t.id)
$$;

-- A conta do cliente e a família, sem olhar os termos (para ler e aceitar os termos); a regra é a de antes (D-076).
alter function app.client_household(text) rename to client_household_open;

-- A família do cliente, para tudo o mais: só com os termos e a política aceitos.
create function app.client_household(p_what text) returns uuid
language plpgsql stable security definer
set search_path = ''
as $$
declare v_household uuid := app.client_household_open(p_what);
begin
  if not app.client_terms_ready() then
    raise exception 'O app ainda não está liberado; fale com o seu assessor.' using errcode = 'P0001', hint = 'termos_indisponiveis';
  end if;
  if exists (select 1 from app.client_terms_pending(auth.uid())) then
    raise exception 'Aceite os termos de uso e a política de privacidade para continuar.' using errcode = '42501', hint = 'aceite_pendente';
  end if;
  return v_household;
end
$$;

-- O que o cliente precisa aceitar: termos e política aprovados que a conta ainda não aceitou (texto completo), e se é o
-- primeiro aceite da conta (sem nenhum antes) ou uma versão nova.
create function public.client_terms()
returns jsonb
language plpgsql stable security definer
set search_path = ''
as $$
begin
  perform app.client_household_open('ver os termos de uso');
  return jsonb_build_object(
    'ready', app.client_terms_ready(),
    'first', not exists (select 1 from public.terms_acceptances a where a.user_id = auth.uid()),
    'pending', (select coalesce(jsonb_agg(jsonb_build_object('id', p.id, 'key', p.key, 'version', p.version, 'body', p.body)
                                          order by p.key desc), '[]'::jsonb)
                  from app.client_terms_pending(auth.uid()) p));
end
$$;

-- O aceite: exatamente as versões pendentes que o app mostrou (se a compliance aprovou outra no meio, recusa).
create function public.accept_client_terms(p_ids uuid[])
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare
  v_household uuid := app.client_household_open('aceitar os termos de uso');
  v_pending uuid[];
  v_versions jsonb;
begin
  if not app.client_terms_ready() then
    raise exception 'O app ainda não está liberado; fale com o seu assessor.' using errcode = 'P0001', hint = 'termos_indisponiveis';
  end if;
  select array_agg(p.id order by p.id), jsonb_object_agg(p.key, p.version) into v_pending, v_versions
    from app.client_terms_pending(auth.uid()) p;
  if v_pending is null then
    return jsonb_build_object('accepted', 0);
  end if;
  if (select array_agg(distinct x order by x) from unnest(coalesce(p_ids, '{}')) x) is distinct from v_pending then
    raise exception 'Os termos mudaram enquanto você lia; leia a versão nova.' using errcode = 'P0001', hint = 'termos_mudaram';
  end if;
  -- Grava exatamente as versões conferidas acima (não as que a compliance aprovar depois) e aceita o pedido repetido.
  insert into public.terms_acceptances (household_id, user_id, legal_text_id, key, version)
  select v_household, auth.uid(), t.id, t.key, t.version from public.legal_texts t where t.id = any (v_pending)
  on conflict (user_id, legal_text_id) do nothing;
  perform app.audit('cliente_aceitou_termos', 'terms_acceptances', null, v_household, jsonb_build_object('versoes', v_versions));
  return jsonb_build_object('accepted', cardinality(v_pending));
end
$$;

-- No console, o acesso do cliente mostra quando ele aceitou a versão em vigor (nulo enquanto falta aceite).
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
           'last_sign_in_at', u.last_sign_in_at, 'state', app.client_account_state(u.id),
           'terms_accepted_at', case when app.client_terms_ready() and not exists (select 1 from app.client_terms_pending(u.id))
                                     then (select max(a.accepted_at) from public.terms_acceptances a where a.user_id = u.id) end)
           order by ur.created_at), '[]'::jsonb)
    into result
    from public.user_roles ur
    join auth.users u on u.id = ur.user_id
    left join app.client_logins l on l.user_id = ur.user_id
   where ur.household_id = p_household and ur.role = 'cliente_ai';
  return jsonb_build_object('can_manage', app.mfa_ok() and app.can_manage_client(auth.uid(), p_household), 'clients', result);
end
$$;

revoke all on function app.legal_text_max(text), app.client_terms_keys(), app.client_terms_ready(), app.client_terms_pending(uuid),
  app.client_household(text), app.client_household_open(text) from public;
revoke all on function public.client_terms(), public.accept_client_terms(uuid[]) from public, anon;
grant execute on function public.client_terms(), public.accept_client_terms(uuid[]) to authenticated;
