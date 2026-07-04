insert into landlords (id, name, email, phone)
values ('L1', 'Sarah Namutebi', 'sarah@renttrack.app', '+256 700 123456')
on conflict (id) do update set
  name = excluded.name,
  email = excluded.email,
  phone = excluded.phone;

insert into properties (id, landlord_id, name, address, description)
values
  ('P1', 'L1', 'Sunrise Apartments', 'Ntinda, Kampala', '20-unit residential block'),
  ('P2', 'L1', 'Greenview Flats', 'Bukoto, Kampala', '8-unit family apartments')
on conflict (id) do nothing;

insert into units (id, property_id, unit_number, rent_amount, status)
values
  ('U1', 'P1', 'Room A1', 500000, 'occupied'),
  ('U2', 'P1', 'Room A2', 500000, 'occupied'),
  ('U3', 'P1', 'Room A3', 450000, 'vacant'),
  ('U4', 'P2', 'Flat 1', 900000, 'occupied'),
  ('U5', 'P2', 'Flat 2', 900000, 'vacant')
on conflict (id) do nothing;

insert into tenants (id, unit_id, name, phone, email, national_id, move_in_date)
values
  ('T1', 'U1', 'James Okello', '+256 701 222333', 'james@example.com', 'CM9012345', '2025-03-01'),
  ('T2', 'U2', 'Grace Atim', '+256 772 555111', 'grace@example.com', 'CF8823456', '2024-11-15'),
  ('T3', 'U4', 'Peter Mugisha', '+256 752 998877', 'peter@example.com', 'CM7711223', '2025-01-10')
on conflict (id) do nothing;

insert into payments (id, tenant_id, amount, month, year, method, reference)
values
  ('PM1', 'T1', 500000, extract(month from now())::int, extract(year from now())::int, 'mtnMomo', 'MM240601'),
  ('PM2', 'T2', 300000, extract(month from now())::int, extract(year from now())::int, 'cash', 'CASH-0021'),
  ('PM3', 'T3', 900000, extract(month from now())::int, extract(year from now())::int, 'bank', 'BNK-77231')
on conflict (id) do nothing;
