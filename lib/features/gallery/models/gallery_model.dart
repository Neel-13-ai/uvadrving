class GalleryItem {
  final int galleryId;
  final String? title;
  final String? description;
  final String? imageFileName;
  final String imageUrl;
  final int displayOrder;
  final bool isActive;
  final String createdAt;

  const GalleryItem({
    required this.galleryId,
    this.title,
    this.description,
    this.imageFileName,
    required this.imageUrl,
    required this.displayOrder,
    required this.isActive,
    required this.createdAt,
  });

  factory GalleryItem.fromJson(Map<String, dynamic> json) {
    return GalleryItem(
      galleryId: json['galleryId'] as int,
      title: json['title'] as String?,
      description: json['description'] as String?,
      imageFileName: json['imageFileName'] as String?,
      imageUrl: json['imageUrl'] as String? ?? '',
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'galleryId': galleryId,
        'title': title,
        'description': description,
        'imageFileName': imageFileName,
        'imageUrl': imageUrl,
        'displayOrder': displayOrder,
        'isActive': isActive,
        'createdAt': createdAt,
      };

  GalleryItem copyWith({
    int? galleryId,
    String? title,
    String? description,
    String? imageFileName,
    String? imageUrl,
    int? displayOrder,
    bool? isActive,
    String? createdAt,
  }) {
    return GalleryItem(
      galleryId: galleryId ?? this.galleryId,
      title: title ?? this.title,
      description: description ?? this.description,
      imageFileName: imageFileName ?? this.imageFileName,
      imageUrl: imageUrl ?? this.imageUrl,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class GalleryUpdateRequest {
  final String? title;
  final String? description;
  final bool isActive;
  final int displayOrder;

  const GalleryUpdateRequest({
    this.title,
    this.description,
    required this.isActive,
    required this.displayOrder,
  });

  Map<String, dynamic> toJson() => {
        if (title != null) 'title': title,
        if (description != null) 'description': description,
        'isActive': isActive,
        'displayOrder': displayOrder,
      };
}
