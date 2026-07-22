enum ActiveStatus {
  ACTIVE,
  INACTIVE;

  static ActiveStatus fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'ACTIVE':
        return ActiveStatus.ACTIVE;
      case 'INACTIVE':
        return ActiveStatus.INACTIVE;
      default:
        return ActiveStatus.ACTIVE;
    }
  }
}
