/// Template model for WhatsApp message templates
class Template {
  final String id;
  final String name;
  final String type; // text, media, interactive
  final String status; // approved, pending, rejected
  final String body;
  final String? footer;
  final List<String>? buttons;
  final String merchantId;
  final String createdBy; // Merchant or Admin
  final DateTime createdAt;
  final DateTime? lastUsed;

  const Template({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.body,
    this.footer,
    this.buttons,
    required this.merchantId,
    required this.createdBy,
    required this.createdAt,
    this.lastUsed,
  });

  Template copyWith({
    String? id,
    String? name,
    String? type,
    String? status,
    String? body,
    String? footer,
    List<String>? buttons,
    String? merchantId,
    String? createdBy,
    DateTime? createdAt,
    DateTime? lastUsed,
  }) {
    return Template(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      status: status ?? this.status,
      body: body ?? this.body,
      footer: footer ?? this.footer,
      buttons: buttons ?? this.buttons,
      merchantId: merchantId ?? this.merchantId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }

  /// Count the number of variables ({{1}}, {{2}}, etc.) in the template body
  int get variableCount {
    final regex = RegExp(r'\{\{\d+\}\}');
    return regex.allMatches(body).length;
  }

  /// Get list of variable placeholders in the template
  List<String> get variables {
    final regex = RegExp(r'\{\{\d+\}\}');
    return regex.allMatches(body).map((m) => m.group(0)!).toList();
  }
}
