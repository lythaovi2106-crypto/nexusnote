-- NEXUS NOTE — chạy một lần trong Supabase: SQL Editor → New query → dán toàn bộ → Run.
-- Tạo bảng lưu ghi chú (mỗi người chỉ đọc/ghi được dữ liệu của chính mình) và kho ảnh/PDF riêng tư.

create table if not exists public.docs (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id         text not null,
  kind       text not null,
  body       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);
create index if not exists docs_kind_idx on public.docs (user_id, kind, id);

alter table public.docs enable row level security;

drop policy if exists "docs: select own" on public.docs;
drop policy if exists "docs: insert own" on public.docs;
drop policy if exists "docs: update own" on public.docs;
drop policy if exists "docs: delete own" on public.docs;
create policy "docs: select own" on public.docs for select using (auth.uid() = user_id);
create policy "docs: insert own" on public.docs for insert with check (auth.uid() = user_id);
create policy "docs: update own" on public.docs for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "docs: delete own" on public.docs for delete using (auth.uid() = user_id);

-- Kho tệp riêng tư cho ảnh, trang PDF
insert into storage.buckets (id, name, public) values ('assets', 'assets', false) on conflict (id) do nothing;

drop policy if exists "assets: read own" on storage.objects;
drop policy if exists "assets: insert own" on storage.objects;
drop policy if exists "assets: update own" on storage.objects;
drop policy if exists "assets: delete own" on storage.objects;
create policy "assets: read own"   on storage.objects for select using (bucket_id = 'assets' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "assets: insert own" on storage.objects for insert with check (bucket_id = 'assets' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "assets: update own" on storage.objects for update using (bucket_id = 'assets' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "assets: delete own" on storage.objects for delete using (bucket_id = 'assets' and (storage.foldername(name))[1] = auth.uid()::text);
