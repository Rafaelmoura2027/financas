-- Banco de dados do app Finanças. Rode uma vez no Supabase: SQL Editor > New query > cole tudo > Run.
-- Cada linha guarda um item (lançamento, conta, cartão ou categoria) de um usuário.
create table if not exists public.items (
  user_id    uuid not null default auth.uid() references auth.users on delete cascade,
  kind       text not null check (kind in ('tx','acc','card','cat')),
  id         text not null,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, kind, id)
);

-- Segurança: cada pessoa só lê e altera os próprios dados.
alter table public.items enable row level security;
drop policy if exists "ler os proprios"     on public.items;
drop policy if exists "criar os proprios"   on public.items;
drop policy if exists "alterar os proprios" on public.items;
drop policy if exists "excluir os proprios" on public.items;
create policy "ler os proprios"     on public.items for select using (auth.uid() = user_id);
create policy "criar os proprios"   on public.items for insert with check (auth.uid() = user_id);
create policy "alterar os proprios" on public.items for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "excluir os proprios" on public.items for delete using (auth.uid() = user_id);

-- Acesso pela API do app (necessário se "Grant API access" estiver desligado no projeto).
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.items to authenticated;
revoke all on public.items from anon;

-- Atualização em tempo real entre celular e computador.
alter table public.items replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.items;
exception when duplicate_object then null; end $$;
