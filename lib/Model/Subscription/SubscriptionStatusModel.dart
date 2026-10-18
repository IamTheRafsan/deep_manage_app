enum SubscriptionTier { basic, professional }

enum SubscriptionStatus { none, pending, active, expired, rejected }

class SubscriptionStatusModel {
  final SubscriptionTier tier;
  final SubscriptionStatus status;
  final DateTime? expiresAt;
  final DateTime? cooldownUntil;
  final bool isProfessional;
  final int pricePerMonth;

  const SubscriptionStatusModel({
    required this.tier,
    required this.status,
    this.expiresAt,
    this.cooldownUntil,
    required this.isProfessional,
    required this.pricePerMonth,
  });

  factory SubscriptionStatusModel.free() => const SubscriptionStatusModel(
        tier: SubscriptionTier.basic,
        status: SubscriptionStatus.none,
        isProfessional: false,
        pricePerMonth: 299,
      );

  factory SubscriptionStatusModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionStatusModel(
      tier: _parseTier(json['tier'] as String?),
      status: _parseStatus(json['status'] as String?),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String).toLocal()
          : null,
      cooldownUntil: json['cooldownUntil'] != null
          ? DateTime.parse(json['cooldownUntil'] as String).toLocal()
          : null,
      isProfessional: json['isProfessional'] as bool? ?? false,
      pricePerMonth: json['pricePerMonth'] as int? ?? 299,
    );
  }

  static SubscriptionTier _parseTier(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'PROFESSIONAL':
        return SubscriptionTier.professional;
      default:
        return SubscriptionTier.basic;
    }
  }

  static SubscriptionStatus _parseStatus(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'PENDING':
        return SubscriptionStatus.pending;
      case 'ACTIVE':
        return SubscriptionStatus.active;
      case 'EXPIRED':
        return SubscriptionStatus.expired;
      case 'REJECTED':
        return SubscriptionStatus.rejected;
      default:
        return SubscriptionStatus.none;
    }
  }

  /// True when a cooldown is currently active (cannot re-submit).
  bool get isInCooldown =>
      cooldownUntil != null && cooldownUntil!.isAfter(DateTime.now());

  /// Days remaining in cooldown. 0 if not in cooldown.
  int get cooldownDaysLeft {
    if (!isInCooldown) return 0;
    return cooldownUntil!.difference(DateTime.now()).inDays + 1;
  }

  SubscriptionStatusModel copyWith({
    SubscriptionTier? tier,
    SubscriptionStatus? status,
    DateTime? expiresAt,
    DateTime? cooldownUntil,
    bool? isProfessional,
    int? pricePerMonth,
  }) {
    return SubscriptionStatusModel(
      tier: tier ?? this.tier,
      status: status ?? this.status,
      expiresAt: expiresAt ?? this.expiresAt,
      cooldownUntil: cooldownUntil ?? this.cooldownUntil,
      isProfessional: isProfessional ?? this.isProfessional,
      pricePerMonth: pricePerMonth ?? this.pricePerMonth,
    );
  }
}
