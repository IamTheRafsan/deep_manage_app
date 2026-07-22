enum PaymentStatus {
  PAID,
  UNPAID,
  DUE;

  static PaymentStatus fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'PAID':
        return PaymentStatus.PAID;
      case 'UNPAID':
        return PaymentStatus.UNPAID;
      case 'DUE':
        return PaymentStatus.DUE;
      default:
        return PaymentStatus.PAID;
    }
  }
}
