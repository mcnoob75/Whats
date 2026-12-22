create table if not exists profiles (
  user_id text primary key references "user" ("id") on delete cascade,
  username text not null unique,
  display_name text not null,
  bio text not null default '',
  avatar text,
  public_code text not null unique,
  public_key text not null,
  wrapped_private text not null,
  wrap_iv text not null,
  key_salt text not null,
  read_receipts boolean not null default true,
  last_seen_mode text not null default 'everyone',
  photo_mode text not null default 'everyone',
  about_mode text not null default 'everyone',
  last_seen timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists blocks (
  blocker_id text not null references "user" ("id") on delete cascade,
  blocked_id text not null references "user" ("id") on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id)
);

create table if not exists conversations (
  id text primary key,
  kind text not null check (kind in ('dm', 'group')),
  title text,
  avatar text,
  description text not null default '',
  dm_key text unique,
  created_by text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists members (
  conversation_id text not null references conversations (id) on delete cascade,
  user_id text not null,
  role text not null default 'member' check (role in ('admin', 'member')),
  joined_at timestamptz not null default now(),
  pinned boolean not null default false,
  archived boolean not null default false,
  muted_until timestamptz,
  unread_mark boolean not null default false,
  last_read_at timestamptz,
  hidden boolean not null default false,
  primary key (conversation_id, user_id)
);

create index if not exists members_user_idx on members (user_id);

create table if not exists messages (
  id text primary key,
  conversation_id text not null references conversations (id) on delete cascade,
  sender_id text not null,
  kind text not null,
  envelope text,
  system_text text,
  sender_key text,
  created_at timestamptz not null default now(),
  constraint messages_body check (system_text is not null or envelope is not null)
);

create index if not exists messages_conv_idx on messages (conversation_id, created_at);

create table if not exists receipts (
  message_id text not null references messages (id) on delete cascade,
  user_id text not null,
  delivered_at timestamptz,
  read_at timestamptz,
  primary key (message_id, user_id)
);

create table if not exists statuses (
  id text primary key,
  user_id text not null,
  kind text not null,
  envelope text not null,
  sender_key text not null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null
);

create index if not exists statuses_user_idx on statuses (user_id, expires_at);

create table if not exists status_views (
  status_id text not null references statuses (id) on delete cascade,
  viewer_id text not null,
  viewed_at timestamptz not null default now(),
  primary key (status_id, viewer_id)
);

create table if not exists calls (
  id text primary key,
  conversation_id text not null references conversations (id) on delete cascade,
  caller_id text not null,
  kind text not null check (kind in ('audio', 'video')),
  state text not null,
  created_at timestamptz not null default now(),
  accepted_at timestamptz,
  ended_at timestamptz
);

create index if not exists calls_conv_idx on calls (conversation_id, created_at);

create table if not exists call_members (
  call_id text not null references calls (id) on delete cascade,
  user_id text not null,
  state text not null,
  primary key (call_id, user_id)
);

create table if not exists call_signals (
  id bigserial primary key,
  call_id text not null,
  to_user text not null,
  from_user text not null,
  kind text not null,
  payload text not null,
  created_at timestamptz not null default now()
);

create index if not exists call_signals_inbox on call_signals (call_id, to_user, id);
