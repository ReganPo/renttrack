enum UnitStatus { vacant, occupied }

enum PaymentMethod { cash, mtnMomo, airtelMoney, bank }

extension PaymentMethodLabel on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.mtnMomo:
        return 'MTN Mobile Money';
      case PaymentMethod.airtelMoney:
        return 'Airtel Money';
      case PaymentMethod.bank:
        return 'Bank';
    }
  }
}

class Landlord {
  String id;
  String name;
  String email;
  String phone;
  DateTime createdAt;

  Landlord({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class Property {
  String id;
  String landlordId;
  String name;
  String address;
  String description;
  DateTime createdAt;

  Property({
    required this.id,
    required this.landlordId,
    required this.name,
    required this.address,
    this.description = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class Unit {
  String id;
  String propertyId;
  String unitNumber;
  double rentAmount;
  UnitStatus status;
  DateTime createdAt;

  Unit({
    required this.id,
    required this.propertyId,
    required this.unitNumber,
    required this.rentAmount,
    this.status = UnitStatus.vacant,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class Tenant {
  String id;
  String unitId;
  String name;
  String phone;
  String email;
  String nationalId;
  DateTime moveInDate;

  Tenant({
    required this.id,
    required this.unitId,
    required this.name,
    required this.phone,
    this.email = '',
    this.nationalId = '',
    DateTime? moveInDate,
  }) : moveInDate = moveInDate ?? DateTime.now();
}

class Payment {
  String id;
  String tenantId;
  double amount;
  DateTime paymentDate;
  int month; // 1-12
  int year;
  PaymentMethod method;
  String reference;

  Payment({
    required this.id,
    required this.tenantId,
    required this.amount,
    required this.month,
    required this.year,
    this.method = PaymentMethod.cash,
    this.reference = '',
    DateTime? paymentDate,
  }) : paymentDate = paymentDate ?? DateTime.now();
}
