class PaginatedResponse<T> {
  final List<T> content;
  final int totalPages;
  final int totalElements;
  final int size;
  final int number;
  final bool last;
  final bool first;
  final bool empty;

  PaginatedResponse({
    required this.content,
    required this.totalPages,
    required this.totalElements,
    required this.size,
    required this.number,
    required this.last,
    required this.first,
    required this.empty,
  });

  factory PaginatedResponse.fromJson(
      Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJsonT) {
    final content = (json['content'] as List<dynamic>?)
            ?.map((e) => fromJsonT(e as Map<String, dynamic>))
            .toList() ??
        [];

    // Spring Boot serializes Page either flat (classic) or nested under a
    // "page" object when page-serialization-mode=via_dto is enabled.
    final Map<String, dynamic> meta =
        (json['page'] as Map<String, dynamic>?) ?? json;

    final totalPages = (meta['totalPages'] as num?)?.toInt() ?? 0;
    final totalElements = (meta['totalElements'] as num?)?.toInt() ?? 0;
    final size = (meta['size'] as num?)?.toInt() ?? 0;
    final number = (meta['number'] as num?)?.toInt() ?? 0;

    return PaginatedResponse<T>(
      content: content,
      totalPages: totalPages,
      totalElements: totalElements,
      size: size,
      number: number,
      last: json['last'] as bool? ?? (number >= totalPages - 1),
      first: json['first'] as bool? ?? (number == 0),
      empty: json['empty'] as bool? ?? content.isEmpty,
    );
  }
}
