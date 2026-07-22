enum UserType {
  ADMIN,
  STAFF,
  CUSTOMER,
  SUPPLIER;

  static UserType fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'ADMIN':
        return UserType.ADMIN;
      case 'STAFF':
        return UserType.STAFF;
      case 'CUSTOMER':
        return UserType.CUSTOMER;
      case 'SUPPLIER':
        return UserType.SUPPLIER;
      default:
        return UserType.STAFF;
    }
  }
}
