-- Jardim 3D · REFORÇO DE SEGURANÇA (execute depois do supabase.sql)
-- Supabase → SQL Editor. Antes de rodar, troque SEU-UUID-AQUI pelo ID do seu usuário:
--   Authentication → Users → clique no seu usuário → copie o "User UID".

-- 1) Só o dono acessa os dados (mesmo que alguém consiga criar uma conta, não lê nada).
drop policy if exists "jardim_autenticados" on public.jardim_docs;
drop policy if exists "jardim_dono" on public.jardim_docs;
create policy "jardim_dono" on public.jardim_docs
  for all to authenticated
  using      (auth.uid() = 'SEU-UUID-AQUI'::uuid)
  with check (auth.uid() = 'SEU-UUID-AQUI'::uuid);

-- 2) Visitante sem login não tem nenhum acesso à tabela.
revoke all on table public.jardim_docs from anon;

-- 3) Limites contra lixo ou abuso: só coleções conhecidas, ids curtos, documento até ~1,5 MB.
alter table public.jardim_docs drop constraint if exists jardim_col_valida;
alter table public.jardim_docs add constraint jardim_col_valida
  check (col in ('clientes','pedidos','filamentos','movimentos','impressoras','lancamentos','config'));
alter table public.jardim_docs drop constraint if exists jardim_id_valido;
alter table public.jardim_docs add constraint jardim_id_valido check (char_length(id) between 1 and 64);
alter table public.jardim_docs drop constraint if exists jardim_tamanho;
alter table public.jardim_docs add constraint jardim_tamanho check (pg_column_size(data) < 1500000);
