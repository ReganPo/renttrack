import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'api_client.dart';

class AppStore extends ChangeNotifier {
  AppStore._internal();
  static final AppStore instance = AppStore._internal();

  Landlord landlord = Landlord(
    id: 'L1',
    name: 'Sarah Namutebi',
    email: 'sarah@renttrack.app',
    phone: '+256 700 123456',
  );

  final List<Property> properties = [];
  final List<Unit> units = [];
  final List<Tenant> tenants = [];
  final List<Payment> payments = [];

  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> loadFromApi() async {
    try {
      final meResponse = await ApiClient.getJson('/me');
      final landlordMap = meResponse['landlord'] as Map<String, dynamic>? ?? {};
      landlord = Landlord(
        id: landlordMap['id']?.toString() ?? 'L1',
        name: landlordMap['name']?.toString() ?? 'Sarah Namutebi',
        email: landlordMap['email']?.toString() ?? 'sarah@renttrack.app',
        phone: landlordMap['phone']?.toString() ?? '+256 700 123456',
      );

      final propertiesResponse = await ApiClient.getJson('/properties');
      final unitsResponse = await ApiClient.getJson('/units');
      final tenantsResponse = await ApiClient.getJson('/tenants');
      final paymentsResponse = await ApiClient.getJson('/payments');

      properties
        ..clear()
        ..addAll(_propertyListFrom(propertiesResponse['properties']));
      units
        ..clear()
        ..addAll(_unitListFrom(unitsResponse['units']));
      tenants
        ..clear()
        ..addAll(_tenantListFrom(tenantsResponse['tenants']));
      payments
        ..clear()
        ..addAll(_paymentListFrom(paymentsResponse['payments']));

      _loaded = true;
      notifyListeners();
    } catch (error) {
      debugPrint('Failed to load RentTrack data from API: $error');
      _loaded = true;
      notifyListeners();
    }
  }

  List<Property> _propertyListFrom(dynamic raw) {
    if (raw is! List) return [];
    return raw.whereType<Map>().map((item) {
      final map = Map<String, dynamic>.from(item); 
      return Property(
        id: map['id']?.toString() ?? '',
        landlordId: map['landlordId']?.toString() ?? landlord.id,
        name: map['name']?.toString() ?? '',
        address: map['address']?.toString() ?? '',
        description: map['description']?.toString() ?? '',
        createdAt: _parseDate(map['createdAt']),
      );
    }).toList();
  }

  List<Unit> _unitListFrom(dynamic raw) {
    if (raw is! List) return [];
    return raw.whereType<Map>().map((item) {
      final map = Map<String, dynamic>.from(item);
      return Unit(
        id: map['id']?.toString() ?? '',
        propertyId: map['propertyId']?.toString() ?? '',
        unitNumber: map['unitNumber']?.toString() ?? '',
        rentAmount: (map['rentAmount'] as num?)?.toDouble() ?? 0,
        status: _parseUnitStatus(map['status']),
        createdAt: _parseDate(map['createdAt']),
      );
    }).toList();
  }

  List<Tenant> _tenantListFrom(dynamic raw) {
    if (raw is! List) return [];
    return raw.whereType<Map>().map((item) {
      final map = Map<String, dynamic>.from(item);
      return Tenant(
        id: map['id']?.toString() ?? '',
        unitId: map['unitId']?.toString() ?? '',
        name: map['name']?.toString() ?? '',
        phone: map['phone']?.toString() ?? '',
        email: map['email']?.toString() ?? '',
        nationalId: map['nationalId']?.toString() ?? '',
        moveInDate: _parseDate(map['moveInDate']),
      );
    }).toList();
  }

  List<Payment> _paymentListFrom(dynamic raw) {
    if (raw is! List) return [];
    return raw.whereType<Map>().map((item) {
      final map = Map<String, dynamic>.from(item);
      return Payment(
        id: map['id']?.toString() ?? '',
        tenantId: map['tenantId']?.toString() ?? '',
        amount: (map['amount'] as num?)?.toDouble() ?? 0,
        month: (map['month'] as num?)?.toInt() ?? DateTime.now().month,
        year: (map['year'] as num?)?.toInt() ?? DateTime.now().year,
        method: _parsePaymentMethod(map['method']),
        reference: map['reference']?.toString() ?? '',
        paymentDate: _parseDate(map['paymentDate']),
      );
    }).toList();
  }

  DateTime _parseDate(dynamic raw) {
    if (raw is String && raw.isNotEmpty) {
      return DateTime.tryParse(raw) ?? DateTime.now();
    }
    return DateTime.now();
  }

  UnitStatus _parseUnitStatus(dynamic raw) {
    final value = raw?.toString().toLowerCase();
    return value == 'occupied' ? UnitStatus.occupied : UnitStatus.vacant;
  }

  PaymentMethod _parsePaymentMethod(dynamic raw) {
    final value = raw?.toString().toLowerCase();
    switch (value) {
      case 'mtnmomo':
        return PaymentMethod.mtnMomo;
      case 'airtelmoney':
        return PaymentMethod.airtelMoney;
      case 'bank':
        return PaymentMethod.bank;
      default:
        return PaymentMethod.cash;
    }
  }

  // ---- Properties ----
  Future<void> addProperty({required String name, required String address, String description = ''}) async {
    try {
      final response = await ApiClient.postJson('/properties', {
        'name': name,
        'address': address,
        'description': description,
      });
      final payload = response['property'] as Map<String, dynamic>? ?? {};
      properties.add(Property(
        id: payload['id']?.toString() ?? '',
        landlordId: payload['landlordId']?.toString() ?? landlord.id,
        name: payload['name']?.toString() ?? name,
        address: payload['address']?.toString() ?? address,
        description: payload['description']?.toString() ?? description,
        createdAt: _parseDate(payload['createdAt']),
      ));
      notifyListeners();
    } catch (error) {
      debugPrint('Failed to add property: $error');
    }
  }

  Future<void> updateProperty(Property p) async {
    final index = properties.indexWhere((item) => item.id == p.id);
    if (index >= 0) {
      properties[index] = p;
      notifyListeners();
    }
  }

  Future<void> deleteProperty(String propertyId) async {
    try {
      await ApiClient.delete('/properties/$propertyId');
    } catch (_) {}

    final unitIds = units.where((u) => u.propertyId == propertyId).map((u) => u.id).toList();
    for (final uid in unitIds) {
      _deleteUnitInternal(uid);
    }
    properties.removeWhere((p) => p.id == propertyId);
    notifyListeners();
  }

  // ---- Units ----
  Future<void> addUnit({required String propertyId, required String unitNumber, required double rentAmount}) async {
    try {
      final response = await ApiClient.postJson('/units', {
        'propertyId': propertyId,
        'unitNumber': unitNumber,
        'rentAmount': rentAmount,
        'status': 'vacant',
      });
      final payload = response['unit'] as Map<String, dynamic>? ?? {};
      units.add(Unit(
        id: payload['id']?.toString() ?? '',
        propertyId: payload['propertyId']?.toString() ?? propertyId,
        unitNumber: payload['unitNumber']?.toString() ?? unitNumber,
        rentAmount: (payload['rentAmount'] as num?)?.toDouble() ?? rentAmount,
        status: _parseUnitStatus(payload['status']),
        createdAt: _parseDate(payload['createdAt']),
      ));
      notifyListeners();
    } catch (error) {
      debugPrint('Failed to add unit: $error');
    }
  }

  Future<void> updateUnit(Unit u) async {
    final index = units.indexWhere((item) => item.id == u.id);
    if (index >= 0) {
      units[index] = u;
      notifyListeners();
    }
  }

  Future<void> setUnitStatus(String unitId, UnitStatus status) async {
    final u = units.firstWhere((item) => item.id == unitId);
    u.status = status;
    try {
      await ApiClient.patchJson('/units/$unitId', {'status': status.name});
    } catch (_) {}
    notifyListeners();
  }

  void _deleteUnitInternal(String unitId) {
    final tenantIds = tenants.where((t) => t.unitId == unitId).map((t) => t.id).toList();
    for (final tid in tenantIds) {
      payments.removeWhere((pay) => pay.tenantId == tid);
    }
    tenants.removeWhere((t) => t.unitId == unitId);
    units.removeWhere((u) => u.id == unitId);
  }

  Future<void> deleteUnit(String unitId) async {
    try {
      await ApiClient.delete('/units/$unitId');
    } catch (_) {}

    _deleteUnitInternal(unitId);
    notifyListeners();
  }

  List<Unit> unitsForProperty(String propertyId) => units.where((u) => u.propertyId == propertyId).toList();

  // ---- Tenants ----
  Future<void> addTenant({required String unitId, required String name, required String phone, String email = '', String nationalId = '', DateTime? moveInDate}) async {
    try {
      final response = await ApiClient.postJson('/tenants', {
        'unitId': unitId,
        'name': name,
        'phone': phone,
        'email': email,
        'nationalId': nationalId,
        'moveInDate': (moveInDate ?? DateTime.now()).toIso8601String(),
      });
      final payload = response['tenant'] as Map<String, dynamic>? ?? {};
      tenants.add(Tenant(
        id: payload['id']?.toString() ?? '',
        unitId: payload['unitId']?.toString() ?? unitId,
        name: payload['name']?.toString() ?? name,
        phone: payload['phone']?.toString() ?? phone,
        email: payload['email']?.toString() ?? email,
        nationalId: payload['nationalId']?.toString() ?? nationalId,
        moveInDate: _parseDate(payload['moveInDate']),
      ));
      await setUnitStatus(unitId, UnitStatus.occupied);
    } catch (error) {
      debugPrint('Failed to add tenant: $error');
    }
  }

  Future<void> updateTenant(Tenant t) async {
    final index = tenants.indexWhere((item) => item.id == t.id);
    if (index >= 0) {
      tenants[index] = t;
      notifyListeners();
    }
  }

  Future<void> removeTenant(String tenantId) async {
    try {
      await ApiClient.delete('/tenants/$tenantId');
    } catch (_) {}

    final t = tenants.firstWhere((item) => item.id == tenantId);
    await setUnitStatus(t.unitId, UnitStatus.vacant);
    tenants.removeWhere((item) => item.id == tenantId);
    notifyListeners();
  }

  Tenant? tenantForUnit(String unitId) {
    try {
      return tenants.firstWhere((t) => t.unitId == unitId);
    } catch (_) {
      return null;
    }
  }

  // ---- Payments ----
  Future<void> addPayment({required String tenantId, required double amount, required int month, required int year, PaymentMethod method = PaymentMethod.cash, String reference = ''}) async {
    try {
      final response = await ApiClient.postJson('/payments', {
        'tenantId': tenantId,
        'amount': amount,
        'month': month,
        'year': year,
        'method': method.name,
        'reference': reference,
      });
      final payload = response['payment'] as Map<String, dynamic>? ?? {};
      payments.add(Payment(
        id: payload['id']?.toString() ?? '',
        tenantId: payload['tenantId']?.toString() ?? tenantId,
        amount: (payload['amount'] as num?)?.toDouble() ?? amount,
        month: (payload['month'] as num?)?.toInt() ?? month,
        year: (payload['year'] as num?)?.toInt() ?? year,
        method: _parsePaymentMethod(payload['method']),
        reference: payload['reference']?.toString() ?? reference,
        paymentDate: _parseDate(payload['paymentDate']),
      ));
      notifyListeners();
    } catch (error) {
      debugPrint('Failed to add payment: $error');
    }
  }

  List<Payment> paymentsForTenant(String tenantId) => payments.where((p) => p.tenantId == tenantId).toList()
    ..sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

  // ---- Derived stats ----
  Property propertyById(String id) => properties.firstWhere((p) => p.id == id);
  Unit unitById(String id) => units.firstWhere((u) => u.id == id);
  Tenant tenantById(String id) => tenants.firstWhere((t) => t.id == id);

  int get totalProperties => properties.length;
  int get totalUnits => units.length;
  int get occupiedUnits => units.where((u) => u.status == UnitStatus.occupied).length;
  int get vacantUnits => units.where((u) => u.status == UnitStatus.vacant).length;

  double get expectedIncomeThisMonth => units.where((u) => u.status == UnitStatus.occupied).fold(0.0, (sum, u) => sum + u.rentAmount);

  double collectedIncomeFor(int month, int year) =>
      payments.where((p) => p.month == month && p.year == year).fold(0.0, (sum, p) => sum + p.amount);

  double get collectedIncomeThisMonth {
    final now = DateTime.now();
    return collectedIncomeFor(now.month, now.year);
  }

  double get outstandingBalanceThisMonth => expectedIncomeThisMonth - collectedIncomeThisMonth;

  List<Unit> get vacantUnitsList => units.where((u) => u.status == UnitStatus.vacant).toList();
}
