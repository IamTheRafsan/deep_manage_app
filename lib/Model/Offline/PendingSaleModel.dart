/// Where a sale saved on this phone stands in the sync queue.
enum PendingSaleStatus {
  /// Waiting to be sent; sent automatically when online.
  pending,

  /// The server refused it (e.g. not enough stock). Needs the user.
  failed,

  /// The connection dropped while it was being saved, so it may already be on
  /// the server and could not be verified. Needs the user before resending.
  review,
}

/// A sale saved on this phone while offline, waiting to reach the server.
///
/// [payload] is exactly what `/sale/add` expects (`SaleModel.toApiJson()`),
/// stored as-is and sent as-is: it is never re-parsed through a model.
class PendingSaleModel {
  /// Unique per queued sale; the queue is keyed by this, never by reference.
  final String localId;

  /// Shop (tenant) the sale belongs to; it only syncs under that shop.
  final String ownerKey;
  final DateTime createdAt;
  final Map<String, dynamic> payload;
  final PendingSaleStatus status;
  final int attempts;

  /// Server message for [PendingSaleStatus.failed].
  final String? lastError;

  /// True when an earlier send may have reached the server (the reply timed
  /// out), so sync looks the sale up by reference before sending it again.
  final bool checkServer;

  /// Display details captured when the sale was made (names, total).
  final Map<String, dynamic> meta;

  const PendingSaleModel({
    required this.localId,
    required this.ownerKey,
    required this.createdAt,
    required this.payload,
    this.status = PendingSaleStatus.pending,
    this.attempts = 0,
    this.lastError,
    this.checkServer = false,
    this.meta = const {},
  });

  String get reference => payload['reference']?.toString() ?? '';
  String? get customerName => _str(meta['customerName']);
  String? get outletName => _str(meta['outletName']);
  String? get outletId => payload['outlet']?.toString();

  List<Map<String, dynamic>> get items {
    final raw = payload['saleItem'];
    if (raw is! List) return const [];
    return raw.whereType<Map>().map((m) => m.cast<String, dynamic>()).toList();
  }

  int get itemCount => items.length;

  /// Sale total: the captured total if there was one, else item totals less
  /// the sale-level discount.
  double get total {
    final captured = meta['total'];
    if (captured is num && captured > 0) return captured.toDouble();
    double sum = 0;
    for (final i in items) {
      sum += (i['itemTotal'] as num?)?.toDouble() ?? 0;
    }
    final discount = (payload['totalDiscountAmount'] as num?)?.toDouble() ?? 0;
    return (sum - discount).clamp(0, double.infinity).toDouble();
  }

  bool get needsAttention => status != PendingSaleStatus.pending;

  PendingSaleModel copyWith({
    String? ownerKey,
    PendingSaleStatus? status,
    int? attempts,
    String? lastError,
    bool clearError = false,
    bool? checkServer,
  }) {
    return PendingSaleModel(
      localId: localId,
      ownerKey: ownerKey ?? this.ownerKey,
      createdAt: createdAt,
      payload: payload,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: clearError ? null : (lastError ?? this.lastError),
      checkServer: checkServer ?? this.checkServer,
      meta: meta,
    );
  }

  Map<String, dynamic> toJson() => {
        'localId': localId,
        'ownerKey': ownerKey,
        'createdAt': createdAt.toIso8601String(),
        'payload': payload,
        'status': status.name,
        'attempts': attempts,
        if (lastError != null) 'lastError': lastError,
        'checkServer': checkServer,
        'meta': meta,
      };

  factory PendingSaleModel.fromJson(Map<String, dynamic> json) {
    return PendingSaleModel(
      localId: json['localId'].toString(),
      ownerKey: json['ownerKey']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      payload: (json['payload'] as Map).cast<String, dynamic>(),
      status: PendingSaleStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => PendingSaleStatus.pending,
      ),
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      lastError: json['lastError']?.toString(),
      checkServer: json['checkServer'] == true,
      meta: (json['meta'] as Map?)?.cast<String, dynamic>() ?? const {},
    );
  }

  static String? _str(dynamic v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }
}
