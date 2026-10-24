class StudentItem {
  final int studentId;
  final String studentName;
  final String? description;
  final String? photoFileName;
  final String photoUrl;
  final bool isActive;
  final int displayOrder;
  final String createdAt;
  final String? updatedAt;

  const StudentItem({
    required this.studentId,
    required this.studentName,
    this.description,
    this.photoFileName,
    required this.photoUrl,
    required this.isActive,
    required this.displayOrder,
    required this.createdAt,
    this.updatedAt,
  });

  factory StudentItem.fromJson(Map<String, dynamic> json) {
    return StudentItem(
      studentId: json['studentId'] as int,
      studentName: json['studentName'] as String? ?? 'Student',
      description: json['description'] as String?,
      photoFileName: json['photoFileName'] as String?,
      photoUrl: json['photoUrl'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'studentName': studentName,
        'description': description,
        'photoFileName': photoFileName,
        'photoUrl': photoUrl,
        'isActive': isActive,
        'displayOrder': displayOrder,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  StudentItem copyWith({
    int? studentId,
    String? studentName,
    String? description,
    String? photoFileName,
    String? photoUrl,
    bool? isActive,
    int? displayOrder,
    String? createdAt,
    String? updatedAt,
  }) {
    return StudentItem(
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      description: description ?? this.description,
      photoFileName: photoFileName ?? this.photoFileName,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
