create table if not exists landlords (
  id text primary key,
  name text not null,
  email text not null unique,
  phone text not null default '',
  password_hash text,
  created_at timestamptz not null default now()
);

create table if not exists properties (
  id text primary key,
  landlord_id text not null references landlords(id) on delete cascade,
  name text not null,
  address text not null,
  description text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists units (
  id text primary key,
  property_id text not null references properties(id) on delete cascade,
  unit_number text not null,
  rent_amount numeric(12, 2) not null check (rent_amount >= 0),
  status text not null default 'vacant' check (status in ('vacant', 'occupied')),
  created_at timestamptz not null default now(),
  unique (property_id, unit_number)
);

create table if not exists tenants (
  id text primary key,
  unit_id text not null unique references units(id) on delete cascade,
  name text not null,
  phone text not null,
  email text not null default '',
  national_id text not null default '',
  move_in_date date not null default current_date,
  created_at timestamptz not null default now()
);

create table if not exists payments (
  id text primary key,
  tenant_id text not null references tenants(id) on delete cascade,
  amount numeric(12, 2) not null check (amount > 0),
  month integer not null check (month between 1 and 12),
  year integer not null check (year between 2000 and 2200),
  method text not null default 'cash' check (method in ('cash', 'mtnMomo', 'airtelMoney', 'bank')),
  reference text not null default '',
  payment_date timestamptz not null default now()
);

create index if not exists idx_properties_landlord_id on properties(landlord_id);
create index if not exists idx_units_property_id on units(property_id);
create index if not exists idx_tenants_unit_id on tenants(unit_id);
create index if not exists idx_payments_tenant_id on payments(tenant_id);
create index if not exists idx_payments_period on payments(year, month);
