function landlord(row) {
  return {
    id: row.id,
    name: row.name,
    email: row.email,
    phone: row.phone,
    createdAt: row.created_at,
  };
}

function property(row) {
  return {
    id: row.id,
    landlordId: row.landlord_id,
    name: row.name,
    address: row.address,
    description: row.description,
    createdAt: row.created_at,
  };
}

function unit(row) {
  return {
    id: row.id,
    propertyId: row.property_id,
    unitNumber: row.unit_number,
    rentAmount: Number(row.rent_amount),
    status: row.status,
    createdAt: row.created_at,
  };
}

function tenant(row) {
  return {
    id: row.id,
    unitId: row.unit_id,
    name: row.name,
    phone: row.phone,
    email: row.email,
    nationalId: row.national_id,
    moveInDate: row.move_in_date,
  };
}

function payment(row) {
  return {
    id: row.id,
    tenantId: row.tenant_id,
    amount: Number(row.amount),
    month: Number(row.month),
    year: Number(row.year),
    method: row.method,
    reference: row.reference,
    paymentDate: row.payment_date,
  };
}

module.exports = { landlord, property, unit, tenant, payment };
