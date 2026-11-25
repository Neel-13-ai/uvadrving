class PricingModel {
  final int pricingId;
  final String courseName;
  final double pricePerHour;
  final String currencySymbol;
  final bool isActive;
  final String? updatedAt;

  const PricingModel({
    required this.pricingId,
    required this.courseName,
    required this.pricePerHour,
    required this.currencySymbol,
    required this.isActive,
    this.updatedAt,
  });

  factory PricingModel.fromJson(Map<String, dynamic> json) {
    return PricingModel(
      pricingId: json['pricingId'] as int,
      courseName: json['courseName'] as String? ?? 'Driving Lesson',
      pricePerHour: (json['pricePerHour'] as num?)?.toDouble() ?? 0.0,
      currencySymbol: json['currencySymbol'] as String? ?? '\$',
      isActive: json['isActive'] as bool? ?? true,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'pricingId': pricingId,
        'courseName': courseName,
        'pricePerHour': pricePerHour,
        'currencySymbol': currencySymbol,
        'isActive': isActive,
        'updatedAt': updatedAt,
      };

  PricingModel copyWith({
    int? pricingId,
    String? courseName,
    double? pricePerHour,
    String? currencySymbol,
    bool? isActive,
    String? updatedAt,
  }) {
    return PricingModel(
      pricingId: pricingId ?? this.pricingId,
      courseName: courseName ?? this.courseName,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PricingUpdateRequest {
  final double pricePerHour;
  final String? courseName;
  final String? currencySymbol;
  final bool isActive;

  const PricingUpdateRequest({
    required this.pricePerHour,
    this.courseName,
    this.currencySymbol,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
        'pricePerHour': pricePerHour,
        'isActive': isActive,
        if (courseName != null) 'courseName': courseName,
        if (currencySymbol != null) 'currencySymbol': currencySymbol,
      };
}
