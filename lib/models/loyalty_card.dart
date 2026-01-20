import 'dart:convert';

enum CardType { barcode, qrcode }

class LoyaltyCard {
  final String id;
  final String name;
  final String value;
  final CardType type;
  final String? thumbnailPath;
  final DateTime createdAt;
  int usageCount;
  DateTime lastUsed;
  bool isDeleted;

  LoyaltyCard({
    required this.id,
    required this.name,
    required this.value,
    required this.type,
    this.thumbnailPath,
    required this.createdAt,
    this.usageCount = 0,
    DateTime? lastUsed,
    this.isDeleted = false,
  }) : lastUsed = lastUsed ?? createdAt;

  LoyaltyCard copyWith({
    String? id,
    String? name,
    String? value,
    CardType? type,
    String? thumbnailPath,
    DateTime? createdAt,
    int? usageCount,
    DateTime? lastUsed,
    bool? isDeleted,
  }) {
    return LoyaltyCard(
      id: id ?? this.id,
      name: name ?? this.name,
      value: value ?? this.value,
      type: type ?? this.type,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
      usageCount: usageCount ?? this.usageCount,
      lastUsed: lastUsed ?? this.lastUsed,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'value': value,
    'type': type.index,
    'thumbnailPath': thumbnailPath,
    'createdAt': createdAt.toIso8601String(),
    'usageCount': usageCount,
    'lastUsed': lastUsed.toIso8601String(),
    'isDeleted': isDeleted,
  };

  factory LoyaltyCard.fromJson(Map<String, dynamic> json) => LoyaltyCard(
    id: json['id'],
    name: json['name'],
    value: json['value'],
    type: CardType.values[json['type']],
    thumbnailPath: json['thumbnailPath'],
    createdAt: DateTime.parse(json['createdAt']),
    usageCount: json['usageCount'] ?? 0,
    lastUsed: json['lastUsed'] != null
        ? DateTime.parse(json['lastUsed'])
        : DateTime.parse(json['createdAt']),
    isDeleted: json['isDeleted'] ?? false,
  );

  static String encode(List<LoyaltyCard> cards) =>
      json.encode(cards.map((c) => c.toJson()).toList());

  static List<LoyaltyCard> decode(String cardsString) =>
      (json.decode(cardsString) as List)
          .map((item) => LoyaltyCard.fromJson(item))
          .toList();
}
