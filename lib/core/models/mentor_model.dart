class MentorModel {
  final String name;
  final String college;
  final double rating;
  final String? imageUrl;
  final bool isVerified;

  MentorModel({
    required this.name,
    this.college = 'NIT Patna',
    required this.rating,
    this.imageUrl,
    this.isVerified = true,
  });

  // Factory constructor for creating from JSON
  factory MentorModel.fromJson(Map<String, dynamic> json) {
    return MentorModel(
      name: json['name'] as String,
      college: json['college'] as String? ?? 'NIT Patna',
      rating: (json['rating'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      isVerified: json['isVerified'] as bool? ?? true,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'college': college,
      'rating': rating,
      'imageUrl': imageUrl,
      'isVerified': isVerified,
    };
  }

  // Create a copy with modified fields
  MentorModel copyWith({
    String? name,
    String? college,
    double? rating,
    String? imageUrl,
    bool? isVerified,
  }) {
    return MentorModel(
      name: name ?? this.name,
      college: college ?? this.college,
      rating: rating ?? this.rating,
      imageUrl: imageUrl ?? this.imageUrl,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
