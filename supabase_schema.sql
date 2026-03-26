-- Supabase SQL Schema for KenCoworks hi


-- 1. Create Profiles table (linked to auth.users)
create table public.profiles (
  id uuid references auth.users on delete cascade not null primary key,
  email text not null,
  name text,
  role text default 'member' check (role in ('admin', 'member')),
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Automatically create a profile when a new user signs up
create function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, name, role)
  values (new.id, new.email, new.raw_user_meta_data->>'full_name', 'member');
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 2. Create Spaces table
create table public.spaces (
  id text primary key,
  name text not null,
  type text not null,
  hourly_price numeric not null,
  capacity integer not null,
  amenities text[] not null,
  description text,
  image_url text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Insert Seed Spaces
insert into public.spaces (id, name, type, hourly_price, capacity, amenities, description, image_url) values
('conf-1', 'Conference Room Alpha', 'meeting_room', 500, 12, '{"AI-powered Touch TV", "Video Conferencing", "High-fidelity speakers"}', 'Perfect for board meetings and high-stakes presentations.', '/images/conference_alpha.jpg'),
('cabin-4-1', 'Private Cabin (4 Seater)', 'private_cabin', 400, 4, '{"Secured authorized entry", "Sound-proofing", "Ergonomic Chairs"}', 'A quiet space for small teams to focus.', 'https://picsum.photos/800/600?random=2'),
('cabin-6-1', 'Private Cabin (6 Seater)', 'private_cabin', 600, 6, '{"Whiteboard", "LAN ports", "Natural Light"}', 'Ideal for project war rooms.', 'https://picsum.photos/800/600?random=3'),
('cabin-3-1', 'Private Cabin (3 Seater)', 'private_cabin', 300, 3, '{"Privacy Glass", "Lockable storage"}', 'Compact private office for startups.', 'https://picsum.photos/800/600?random=4'),
('cabin-8-1', 'Private Cabin (8 Seater)', 'private_cabin', 800, 8, '{"Executive interior", "Dedicated AC control"}', 'Premium suite for larger teams.', 'https://picsum.photos/800/600?random=5'),
('lounge-hightop', 'common desk space', 'desk', 100, 1, '{"Standing desk option", "High-speed Wi-Fi"}', 'For quick tasks and standing meetings.', 'https://picsum.photos/800/600?random=7');

-- 3. Create Bookings table
create table public.bookings (
  id text primary key,
  user_id uuid references public.profiles(id) not null,
  space_id text references public.spaces(id) not null,
  start_time timestamp with time zone not null,
  end_time timestamp with time zone not null,
  total_amount numeric not null,
  status text not null check (status in ('paid', 'cancelled', 'pending')),
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 4. Create Temporary Reservations table
create table public.temporary_reservations (
  id text primary key,
  user_id uuid references public.profiles(id) not null,
  space_id text references public.spaces(id) not null,
  start_time timestamp with time zone not null,
  end_time timestamp with time zone not null,
  expires_at bigint not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Row Level Security (RLS) policies
alter table public.profiles enable row level security;
alter table public.spaces enable row level security;
alter table public.bookings enable row level security;
alter table public.temporary_reservations enable row level security;

-- Profiles: Users can view and update their own profile.
create policy "Users can view own profile" on public.profiles for select using (auth.uid() = id);
create policy "Users can update own profile" on public.profiles for update using (auth.uid() = id);

-- Spaces: Anyone can view spaces.
create policy "Spaces are viewable by everyone" on public.spaces for select using (true);

-- Bookings: Users can view their own bookings. Admins can view all. (For simplicity here, users can view their own)
create policy "Users can view own bookings" on public.bookings for select using (auth.uid() = user_id);
create policy "Users can insert own bookings" on public.bookings for insert with check (auth.uid() = user_id);
create policy "Users can update own bookings" on public.bookings for update using (auth.uid() = user_id);

-- Temporary Reservations: Users can manage their own
create policy "Users can manage own temporary reservations" on public.temporary_reservations for all using (auth.uid() = user_id);

-- Note: We will need more complex admin policies later, but this is a solid start.

-- 5. Create Storage Bucket for Space Images
insert into storage.buckets (id, name, public) 
values ('space-images', 'space-images', true)
on conflict (id) do nothing;

create policy "Images are publicly accessible"
  on storage.objects for select
  using ( bucket_id = 'space-images' );

create policy "Admins can upload images"
  on storage.objects for insert
  with check (
    bucket_id = 'space-images' 
    and (select role from public.profiles where id = auth.uid()) = 'admin'
  );
  
create policy "Admins can update images"
  on storage.objects for update
  using (
    bucket_id = 'space-images' 
    and (select role from public.profiles where id = auth.uid()) = 'admin'
  );
  
create policy "Admins can delete images"
  on storage.objects for delete
  using (
    bucket_id = 'space-images' 
    and (select role from public.profiles where id = auth.uid()) = 'admin'
  );

-- ============================================================
-- MIGRATION: Manual Booking Support & Admin Policies
-- Run these statements in the Supabase SQL Editor
-- ============================================================

-- 1. Update bookings status constraint to allow 'confirmed'
ALTER TABLE public.bookings DROP CONSTRAINT IF EXISTS bookings_status_check;
ALTER TABLE public.bookings ADD CONSTRAINT bookings_status_check 
  CHECK (status IN ('paid', 'cancelled', 'pending', 'confirmed'));

-- 2. Make user_id nullable for manual (guest) bookings
ALTER TABLE public.bookings ALTER COLUMN user_id DROP NOT NULL;

-- 3. Add guest info columns for manual bookings
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS user_name text;
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS user_email text;

-- 4. Admin RLS: Allow admins to view all bookings
CREATE POLICY "Admins can view all bookings" ON public.bookings 
  FOR SELECT USING (
    (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'admin'
  );

-- 5. Admin RLS: Allow admins to insert bookings (manual booking)
CREATE POLICY "Admins can insert bookings" ON public.bookings 
  FOR INSERT WITH CHECK (
    (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'admin'
  );

-- 6. Admin RLS: Allow admins to insert spaces
CREATE POLICY "Admins can insert spaces" ON public.spaces 
  FOR INSERT WITH CHECK (
    (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'admin'
  );

-- 7. Admin RLS: Allow admins to update/delete spaces
CREATE POLICY "Admins can update spaces" ON public.spaces 
  FOR UPDATE USING (
    (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'admin'
  );

CREATE POLICY "Admins can delete spaces" ON public.spaces 
  FOR DELETE USING (
    (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'admin'
  );
