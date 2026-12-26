class Business {
  final String id;
  final String ownerId;
  final String name;
  final String? businessType;
  final double currencyRate;
  final DateTime? currencyRateUpdatedAt;
  final DateTime createdAt;

  /// Step that LBP change is rounded down to: 1 (no rounding), 1000, 5000 or
  /// 10000. Chosen by the owner in Settings; 1 until they pick one.
  final int lbpChangeRounding;

  const Business({
    required this.id,
    required this.ownerId,
    required this.name,
    this.businessType,
    required this.currencyRate,
    this.currencyRateUpdatedAt,
    required this.createdAt,
    this.lbpChangeRounding = 1,
  });

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      businessType: json['business_type'] as String?,
      currencyRate: (json['currency_rate'] as num).toDouble(),
      currencyRateUpdatedAt: json['currency_rate_updated_at'] != null
          ? DateTime.parse(json['currency_rate_updated_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      lbpChangeRounding: (json['lbp_change_rounding'] as int?) ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'business_type': businessType,
      'currency_rate': currencyRate,
      'currency_rate_updated_at': currencyRateUpdatedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  Business copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? businessType,
    double? currencyRate,
    DateTime? currencyRateUpdatedAt,
    DateTime? createdAt,
    int? lbpChangeRounding,
  }) {
    return Business(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      businessType: businessType ?? this.businessType,
      currencyRate: currencyRate ?? this.currencyRate,
      currencyRateUpdatedAt:
          currencyRateUpdatedAt ?? this.currencyRateUpdatedAt,
      createdAt: createdAt ?? this.createdAt,
      lbpChangeRounding: lbpChangeRounding ?? this.lbpChangeRounding,
    );
  }
}
