class MarketItemModel {
  final String title;
  final int price;
  final String distance;
  final String condition; // 'Used' or 'New'
  final String? imageUrl;
  final bool isVerifiedSeller;

  MarketItemModel({
    required this.title,
    required this.price,
    required this.distance,
    required this.condition,
    this.imageUrl,
    this.isVerifiedSeller = false,
  });

  // Factory constructor for creating from JSON
  factory MarketItemModel.fromJson(Map<String, dynamic> json) {
    return MarketItemModel(
      title: json['title'] as String,
      price: json['price'] as int,
      distance: json['distance'] as String,
      condition: json['condition'] as String,
      imageUrl: json['imageUrl'] as String?,
      isVerifiedSeller: json['isVerifiedSeller'] as bool? ?? false,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'price': price,
      'distance': distance,
      'condition': condition,
      'imageUrl': imageUrl,
      'isVerifiedSeller': isVerifiedSeller,
    };
  }

  // Create a copy with modified fields
  MarketItemModel copyWith({
    String? title,
    int? price,
    String? distance,
    String? condition,
    String? imageUrl,
    bool? isVerifiedSeller,
  }) {
    return MarketItemModel(
      title: title ?? this.title,
      price: price ?? this.price,
      distance: distance ?? this.distance,
      condition: condition ?? this.condition,
      imageUrl: imageUrl ?? this.imageUrl,
      isVerifiedSeller: isVerifiedSeller ?? this.isVerifiedSeller,
    );
  }
}
