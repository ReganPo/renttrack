require('dotenv').config();

const cors = require('cors');
const express = require('express');
const { query, transaction } = require('./src/db');
const map = require('./src/mappers');
const {
  id,
  requireString,
  optionalString,
  requireNumber,
  requireInt,
  normalizeStatus,
  normalizePaymentMethod,
} = require('./src/utils');

const app = express();
const port = Number(process.env.PORT || 3000);
const landlordId = process.env.DEFAULT_LANDLORD_ID || 'L1';

app.use(cors({ origin: process.env.CORS_ORIGIN || '*' }));
app.use(express.json({ limit: '1mb' }));

app.get('/api/health', async (req, res, next) => {
  try {
    await query('select 1');
    res.json({ ok: true, service: 'renttrack-backend', database: 'connected' });
  } catch (error) {
    next(error);
  }
});

app.get('/api/me', async (req, res, next) => {
  try {
    const result = await query('select * from landlords where id = $1', [landlordId]);
    if (result.rowCount === 0) return res.status(404).json({ error: 'Landlord not found' });
    res.json({ landlord: map.landlord(result.rows[0]) });
  } catch (error) {
    next(error);
  }
});

app.get('/api/properties', async (req, res, next) => {
  try {
    const result = await query('select * from properties where landlord_id = $1 order by created_at desc', [landlordId]);
    res.json({ properties: result.rows.map(map.property) });
  } catch (error) {
    next(error);
  }
});

app.post('/api/properties', async (req, res, next) => {
  try {
    const name = requireString(req.body, 'name');
    const address = requireString(req.body, 'address');
    const description = optionalString(req.body, 'description');
    const result = await query(
      `insert into properties (id, landlord_id, name, address, description)
       values ($1, $2, $3, $4, $5)
       returning *`,
      [id('P'), landlordId, name, address, description],
    );
    res.status(201).json({ property: map.property(result.rows[0]) });
  } catch (error) {
    next(error);
  }
});

app.delete('/api/properties/:id', async (req, res, next) => {
  try {
    const result = await query('delete from properties where id = $1 and landlord_id = $2', [req.params.id, landlordId]);
    if (result.rowCount === 0) return res.status(404).json({ error: 'Property not found' });
    res.status(204).send();
  } catch (error) {
    next(error);
  }
});

app.get('/api/units', async (req, res, next) => {
  try {
    const result = await query(
      `select units.*
       from units
       join properties on properties.id = units.property_id
       where properties.landlord_id = $1
       order by properties.name, units.unit_number`,
      [landlordId],
    );
    res.json({ units: result.rows.map(map.unit) });
  } catch (error) {
    next(error);
  }
});

app.post('/api/units', async (req, res, next) => {
  try {
    const propertyId = requireString(req.body, 'propertyId');
    const unitNumber = requireString(req.body, 'unitNumber');
    const rentAmount = requireNumber(req.body, 'rentAmount');
    const status = normalizeStatus(req.body.status);
    const result = await query(
      `insert into units (id, property_id, unit_number, rent_amount, status)
       values ($1, $2, $3, $4, $5)
       returning *`,
      [id('U'), propertyId, unitNumber, rentAmount, status],
    );
    res.status(201).json({ unit: map.unit(result.rows[0]) });
  } catch (error) {
    next(error);
  }
});

app.patch('/api/units/:id', async (req, res, next) => {
  try {
    const status = normalizeStatus(req.body.status);
    const result = await query('update units set status = $1 where id = $2 returning *', [status, req.params.id]);
    if (result.rowCount === 0) return res.status(404).json({ error: 'Unit not found' });
    res.json({ unit: map.unit(result.rows[0]) });
  } catch (error) {
    next(error);
  }
});

app.delete('/api/units/:id', async (req, res, next) => {
  try {
    const result = await query('delete from units where id = $1', [req.params.id]);
    if (result.rowCount === 0) return res.status(404).json({ error: 'Unit not found' });
    res.status(204).send();
  } catch (error) {
    next(error);
  }
});

app.get('/api/tenants', async (req, res, next) => {
  try {
    const result = await query(
      `select tenants.*
       from tenants
       join units on units.id = tenants.unit_id
       join properties on properties.id = units.property_id
       where properties.landlord_id = $1
       order by tenants.name`,
      [landlordId],
    );
    res.json({ tenants: result.rows.map(map.tenant) });
  } catch (error) {
    next(error);
  }
});

app.post('/api/tenants', async (req, res, next) => {
  try {
    const unitId = requireString(req.body, 'unitId');
    const name = requireString(req.body, 'name');
    const phone = requireString(req.body, 'phone');
    const email = optionalString(req.body, 'email');
    const nationalId = optionalString(req.body, 'nationalId');
    const moveInDate = req.body.moveInDate || new Date().toISOString();

    const tenant = await transaction(async (client) => {
      const tenantResult = await client.query(
        `insert into tenants (id, unit_id, name, phone, email, national_id, move_in_date)
         values ($1, $2, $3, $4, $5, $6, $7)
         returning *`,
        [id('T'), unitId, name, phone, email, nationalId, moveInDate],
      );
      await client.query('update units set status = $1 where id = $2', ['occupied', unitId]);
      return map.tenant(tenantResult.rows[0]);
    });

    res.status(201).json({ tenant });
  } catch (error) {
    next(error);
  }
});

app.delete('/api/tenants/:id', async (req, res, next) => {
  try {
    const deleted = await transaction(async (client) => {
      const found = await client.query('select * from tenants where id = $1', [req.params.id]);
      if (found.rowCount === 0) return false;
      await client.query('delete from tenants where id = $1', [req.params.id]);
      await client.query('update units set status = $1 where id = $2', ['vacant', found.rows[0].unit_id]);
      return true;
    });
    if (!deleted) return res.status(404).json({ error: 'Tenant not found' });
    res.status(204).send();
  } catch (error) {
    next(error);
  }
});

app.get('/api/payments', async (req, res, next) => {
  try {
    const result = await query(
      `select payments.*
       from payments
       join tenants on tenants.id = payments.tenant_id
       join units on units.id = tenants.unit_id
       join properties on properties.id = units.property_id
       where properties.landlord_id = $1
       order by payments.payment_date desc`,
      [landlordId],
    );
    res.json({ payments: result.rows.map(map.payment) });
  } catch (error) {
    next(error);
  }
});

app.post('/api/payments', async (req, res, next) => {
  try {
    const tenantId = requireString(req.body, 'tenantId');
    const amount = requireNumber(req.body, 'amount');
    const month = requireInt(req.body, 'month', 1, 12);
    const year = requireInt(req.body, 'year', 2000, 2200);
    const method = normalizePaymentMethod(req.body.method);
    const reference = optionalString(req.body, 'reference');
    const result = await query(
      `insert into payments (id, tenant_id, amount, month, year, method, reference)
       values ($1, $2, $3, $4, $5, $6, $7)
       returning *`,
      [id('PM'), tenantId, amount, month, year, method, reference],
    );
    res.status(201).json({ payment: map.payment(result.rows[0]) });
  } catch (error) {
    next(error);
  }
});

app.get('/api/summary', async (req, res, next) => {
  try {
    const now = new Date();
    const month = now.getMonth() + 1;
    const year = now.getFullYear();
    const result = await query(
      `select
        (select count(*)::int from properties where landlord_id = $1) as total_properties,
        (select count(*)::int from units join properties on properties.id = units.property_id where properties.landlord_id = $1) as total_units,
        (select count(*)::int from units join properties on properties.id = units.property_id where properties.landlord_id = $1 and units.status = 'occupied') as occupied_units,
        (select count(*)::int from units join properties on properties.id = units.property_id where properties.landlord_id = $1 and units.status = 'vacant') as vacant_units,
        (select coalesce(sum(units.rent_amount), 0)::numeric from units join properties on properties.id = units.property_id where properties.landlord_id = $1 and units.status = 'occupied') as expected_income,
        (select coalesce(sum(payments.amount), 0)::numeric from payments join tenants on tenants.id = payments.tenant_id join units on units.id = tenants.unit_id join properties on properties.id = units.property_id where properties.landlord_id = $1 and payments.month = $2 and payments.year = $3) as collected_income`,
      [landlordId, month, year],
    );
    const row = result.rows[0];
    const expected = Number(row.expected_income);
    const collected = Number(row.collected_income);
    res.json({
      totalProperties: row.total_properties,
      totalUnits: row.total_units,
      occupiedUnits: row.occupied_units,
      vacantUnits: row.vacant_units,
      expectedIncomeThisMonth: expected,
      collectedIncomeThisMonth: collected,
      outstandingBalanceThisMonth: expected - collected,
    });
  } catch (error) {
    next(error);
  }
});

app.use((req, res) => {
  res.status(404).json({ error: 'Route not found' });
});

app.use((error, req, res, next) => {
  const status = error.status || (error.code === '23505' ? 409 : 500);
  const message = status === 500 ? 'Internal server error' : error.message;
  if (status === 500) console.error(error);
  res.status(status).json({ error: message });
});

if (require.main === module) {
  app.listen(port, '0.0.0.0', () => {
    console.log(`RentTrack backend listening on http://0.0.0.0:${port}`);
  });
}

module.exports = app;
