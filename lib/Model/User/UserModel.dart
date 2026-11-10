class UserModel {
  final String userId;
  final String firstName;
  final String lastName;
  final String email;
  final String gender;
  final String mobile;
  final String country;
  final String city;
  final String address;
  final String? companyName;
  final String? taxId;
  final double? creditLimit;
  final double? outstandingBalance;
  final String? userType;
  final List<String> roles;

  /// What this person is allowed to do, flattened across all their roles.
  ///
  /// Sent by `/auth/login` and `/auth/refresh` only — the user-list and
  /// user-detail endpoints return roles without permissions, so this is empty
  /// for anyone but the signed-in user. Read it through [Permissions] rather
  /// than off a `UserModel` picked out of a list.
  final List<String> permissions;

  final List<String> warehouses;
  final List<String> outlets;
  final bool deleted;
  final String? created_date;
  final String? created_time;
  final String? updated_date;
  final String? updated_time;


  UserModel({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.gender,
    required this.mobile,
    required this.country,
    required this.city,
    required this.address,
    this.companyName,
    this.taxId,
    this.creditLimit,
    this.outstandingBalance,
    this.userType,
    required this.roles,
    this.permissions = const [],
    this.warehouses = const [],
    this.outlets = const [],
    this.deleted = false,
    this.created_date,
    this.created_time,
    this.updated_date,
    this.updated_time,
  });


  factory UserModel.fromJson(Map<String, dynamic> json) {

    List<String> roleList = [];

    // Handle login response format: "roles": ["MANAGER"]
    if (json['roles'] != null && json['roles'] is List) {
      roleList = List<String>.from(json['roles']);
    }
    // Handle full user response format: "role": [{"name": "MANAGER"}]
    else if (json['role'] != null && json['role'] is List) {
      roleList = List<String>.from(
          json['role'].map((r) => r['name'] ?? '')
      );
    }
    
    List<String> permissionList = [];
    if (json['permissions'] != null && json['permissions'] is List) {
      permissionList = List<String>.from(json['permissions']);
    }

    List<String> warehouseList = [];
    if (json['warehouseIds'] != null && json['warehouseIds'] is List) {
      warehouseList = List<String>.from(
          (json['warehouseIds'] as List).map((w) => w.toString())
      );
    } else if (json['warehouse'] != null && json['warehouse'] is List) {
      warehouseList = List<String>.from(
          (json['warehouse'] as List).map((w) => w is Map ? w['id']?.toString() ?? '' : w.toString())
      );
    }

    List<String> outletList = [];
    if (json['outletIds'] != null && json['outletIds'] is List) {
      outletList = List<String>.from(
          (json['outletIds'] as List).map((o) => o.toString())
      );
    } else if (json['outlet'] != null && json['outlet'] is List) {
      outletList = List<String>.from(
          (json['outlet'] as List).map((o) => o is Map ? o['id']?.toString() ?? '' : o.toString())
      );
    }

    String _sanitizeStr(dynamic val) {
      if (val == null) return '';
      final str = val.toString().trim();
      return str.toLowerCase() == 'null' ? '' : str;
    }

    return UserModel(
      userId: json['user_id']?.toString() ?? json['userId']?.toString() ?? '',
      firstName: _sanitizeStr(json['firstName']),
      lastName: _sanitizeStr(json['lastName']),
      email: _sanitizeStr(json['email']),
      gender: _sanitizeStr(json['gender']),
      mobile: _sanitizeStr(json['mobile']),
      country: _sanitizeStr(json['country']),
      city: _sanitizeStr(json['city']),
      address: _sanitizeStr(json['address']),
      companyName: json['companyName'] != null ? _sanitizeStr(json['companyName']) : null,
      taxId: json['taxId'] != null ? _sanitizeStr(json['taxId']) : null,
      creditLimit: double.tryParse((json['creditLimit'] ?? 0).toString()),
      userType: json['userType']?.toString().isNotEmpty == true
          ? json['userType'].toString()
          : (roleList.any((r) => r.toLowerCase() == 'customer')
              ? 'CUSTOMER'
              : (roleList.any((r) => r.toLowerCase() == 'supplier')
                  ? 'SUPPLIER'
                  : 'STAFF')),
      roles: roleList,
      permissions: permissionList,
      warehouses: warehouseList,
      outlets: outletList,
      deleted: json['deleted'] == true ||
          json['isDeleted'] == true ||
          json['deleted'] == 1 ||
          json['deleted'].toString().toLowerCase() == 'true' ||
          json['isDeleted'].toString().toLowerCase() == 'true',
      created_date: json['created_date'] ?? '',
      created_time: json['created_time'] ?? '',
      updated_date: json['updated_date'] ?? '',
      updated_time: json['updated_time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'gender': gender,
      'mobile': mobile,
      'country': country,
      'city': city,
      'address': address,
      if (companyName != null) 'companyName': companyName,
      if (taxId != null) 'taxId': taxId,
      'creditLimit': creditLimit,
      'outstandingBalance': outstandingBalance,
      if (userType != null) 'userType': userType,
      'role': roles.map((role) => {'name': role}).toList(),
      'permissions': permissions,
      'warehouse': warehouses,
      'outlet': outlets,
      'deleted': deleted,
      'created_date': created_date,
      'created_time': created_time,
      'updated_date': updated_date,
      'updated_time': updated_time,
    };
  }
}
