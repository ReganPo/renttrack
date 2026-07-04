function id(prefix) {
  return `${prefix}${Date.now().toString(36)}${Math.random().toString(36).slice(2, 8)}`.toUpperCase();
}

function requireString(body, field) {
  const value = body[field];
  if (typeof value !== 'string' || value.trim() === '') {
    const error = new Error(`${field} is required`);
    error.status = 400;
    throw error;
  }
  return value.trim();
}

function optionalString(body, field) {
  const value = body[field];
  return typeof value === 'string' ? value.trim() : '';
}

function requireNumber(body, field) {
  const value = Number(body[field]);
  if (!Number.isFinite(value)) {
    const error = new Error(`${field} must be a number`);
    error.status = 400;
    throw error;
  }
  return value;
}

function requireInt(body, field, min, max) {
  const value = Number(body[field]);
  if (!Number.isInteger(value) || value < min || value > max) {
    const error = new Error(`${field} must be between ${min} and ${max}`);
    error.status = 400;
    throw error;
  }
  return value;
}

function normalizeStatus(value) {
  return value === 'occupied' ? 'occupied' : 'vacant';
}

function normalizePaymentMethod(value) {
  const allowed = new Set(['cash', 'mtnMomo', 'airtelMoney', 'bank']);
  return allowed.has(value) ? value : 'cash';
}

module.exports = {
  id,
  requireString,
  optionalString,
  requireNumber,
  requireInt,
  normalizeStatus,
  normalizePaymentMethod,
};
