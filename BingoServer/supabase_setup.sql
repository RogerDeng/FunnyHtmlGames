-- ============================================================
-- 5x5 賓果遊戲 — Supabase 資料表與 Realtime 初始化腳本
-- 請在 Supabase Dashboard -> SQL Editor 中貼上並執行 (Run)
-- ============================================================

-- 1. 房間狀態表
create table if not exists public.bingo_rooms (
  id text primary key,
  phase text not null default 'lobby' check (phase in ('lobby', 'playing', 'ended')),
  drawn integer[] not null default '{}',
  last_drawn integer,
  target integer not null default 1 check (target >= 1),
  updated_at timestamptz not null default now()
);

-- 2. 玩家資料表（每位玩家獨立一列，避免多人同時加入互相覆蓋）
create table if not exists public.bingo_players (
  id text primary key,
  room_id text not null references public.bingo_rooms(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 20),
  card integer[] not null check (array_length(card, 1) = 25),
  bingo boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists idx_bingo_players_room_id
  on public.bingo_players(room_id);

-- 讓 Realtime 的 DELETE 事件也能帶出 room_id，方便前端即時監聽重開局
alter table public.bingo_players replica identity full;

-- 3. 啟用 Row Level Security (RLS) 並開放匿名遊玩權限
alter table public.bingo_rooms enable row level security;
alter table public.bingo_players enable row level security;

drop policy if exists "bingo_rooms_public_all" on public.bingo_rooms;
create policy "bingo_rooms_public_all"
  on public.bingo_rooms
  for all
  to anon, authenticated
  using (true)
  with check (true);

drop policy if exists "bingo_players_public_all" on public.bingo_players;
create policy "bingo_players_public_all"
  on public.bingo_players
  for all
  to anon, authenticated
  using (true)
  with check (true);

-- 4. 將兩張表加入 Supabase Realtime 推播
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'bingo_rooms'
  ) then
    alter publication supabase_realtime add table public.bingo_rooms;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'bingo_players'
  ) then
    alter publication supabase_realtime add table public.bingo_players;
  end if;
end $$;
