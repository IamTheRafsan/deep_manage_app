/// A lightweight {id, name} option for a report party picker (customer /
/// supplier). Deliberately hand-written (no json_serializable / .g.dart) — it
/// has exactly two string fields, so a manual [fromJson] is simpler than
/// wiring up code generation for it.
class PartyOption {
  final String id;
  final String name;

  const PartyOption({
    required this.id,
    required this.name,
  });

  factory PartyOption.fromJson(Map<String, dynamic> json) {
    return PartyOption(
      id: json['id']?.toString() ?? '',
      name: (json['name']?.toString() ?? '').trim(),
    );
  }
}
