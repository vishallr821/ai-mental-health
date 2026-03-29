-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- Users profile table (extends auth.users)
create table if not exists public.profiles (
  id uuid references auth.users(id) on delete cascade primary key,
  name text not null,
  age integer not null check (age between 10 and 100),
  default_sleep_hours float default 7.5,
  work_study_type text check (work_study_type in ('student', 'professional', 'other')),
  onboarding_complete boolean default false,
  ai_suggestions_enabled boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Add column if not exists (for existing installations)
do $$ begin
  if not exists (select 1 from information_schema.columns where table_name='profiles' and column_name='ai_suggestions_enabled') then
    alter table public.profiles add column ai_suggestions_enabled boolean default false;
  end if;
end $$;
-- Daily mood + behavior logs
create table if not exists public.daily_logs (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  log_date date not null,
  mood text not null check (mood in ('happy', 'neutral', 'stressed', 'sad')),
  notes text,
  sleep_hours float not null,
  screen_time_hours float not null,
  social_level integer not null check (social_level between 0 and 10),
  risk_score integer,
  risk_level text check (risk_level in ('low', 'moderate', 'high')),
  created_at timestamptz default now(),
  unique(user_id, log_date)
);

-- Wellness suggestions log
create table if not exists public.wellness_completions (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  log_date date not null,
  suggestion_id text not null,
  completed_at timestamptz default now()
);

-- Row Level Security
alter table public.profiles enable row level security;
alter table public.daily_logs enable row level security;
alter table public.wellness_completions enable row level security;

-- Policies (using do block to avoid errors if they exist)
do $$
begin
  if not exists (select 1 from pg_policies where policyname = 'Users can manage their own profile') then
    create policy "Users can manage their own profile" on public.profiles for all using (auth.uid() = id);
  end if;
  if not exists (select 1 from pg_policies where policyname = 'Users can manage their own logs') then
    create policy "Users can manage their own logs" on public.daily_logs for all using (auth.uid() = user_id);
  end if;
  if not exists (select 1 from pg_policies where policyname = 'Users can manage their own completions') then
    create policy "Users can manage their own completions" on public.wellness_completions for all using (auth.uid() = user_id);
  end if;
end
$$;

-- Auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, name, age)
  values (new.id, '', 18);
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
