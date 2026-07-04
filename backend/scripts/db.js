require('dotenv').config();

const fs = require('fs/promises');
const path = require('path');
const { query, closePool } = require('../src/db');

async function runSql(fileName) {
  const sql = await fs.readFile(path.join(__dirname, '..', 'db', fileName), 'utf8');
  await query(sql);
}

async function reset() {
  await query(`
    drop table if exists payments cascade;
    drop table if exists tenants cascade;
    drop table if exists units cascade;
    drop table if exists properties cascade;
    drop table if exists landlords cascade;
  `);
  await runSql('schema.sql');
  await runSql('seed.sql');
}

async function main() {
  const command = process.argv[2];
  if (command === 'migrate') {
    await runSql('schema.sql');
    console.log('Database schema is ready.');
  } else if (command === 'seed') {
    await runSql('seed.sql');
    console.log('Seed data loaded.');
  } else if (command === 'reset') {
    await reset();
    console.log('Database reset and seed data loaded.');
  } else {
    console.log('Usage: node scripts/db.js <migrate|seed|reset>');
    process.exitCode = 1;
  }
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(closePool);
