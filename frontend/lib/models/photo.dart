class Photo {
  final String? id;
  final String partyId;
  final String guestId;
  final String guestName;
  final String imageUrl;
  final String? thumbnailUrl;
  final String? caption;
  final DateTime? takenAt;
  final DateTime? uploadedAt;
  final bool? isApproved;
  final int? likes;

  Photo({
    this.id,
    required this.partyId,
    required this.guestId,
    required this.guestName,
    required this.imageUrl,
    this.thumbnailUrl,
    this.caption,
    this.takenAt,
    this.uploadedAt,
    this.isApproved,
    this.likes,
  });

  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      id: json['id']?.toString(),
      partyId: json['partyId']?.toString() ?? '',
      guestId: json['guestId']?.toString() ?? '',
      guestName: json['guestName'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      thumbnailUrl: json['thumbnailUrl'],
      caption: json['caption'],
      takenAt: json['takenAt'] != null
          ? DateTime.parse(json['takenAt'])
          : null,
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.parse(json['uploadedAt'])
          : null,
      isApproved: json['isApproved'] ?? true,
      likes: json['likes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'partyId': partyId,
      'guestId': guestId,
      'guestName': guestName,
      'imageUrl': imageUrl,
      if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
      if (caption != null) 'caption': caption,
      if (takenAt != null) 'takenAt': takenAt!.toIso8601String(),
      if (uploadedAt != null) 'uploadedAt': uploadedAt!.toIso8601String(),
      if (isApproved != null) 'isApproved': isApproved,
      if (likes != null) 'likes': likes,
    };
  }

  Photo copyWith({
    String? id,
    String? partyId,
    String? guestId,
    String? guestName,
    String? imageUrl,
    String? thumbnailUrl,
    String? caption,
    DateTime? takenAt,
    DateTime? uploadedAt,
    bool? isApproved,
    int? likes,
  }) {
    return Photo(
      id: id ?? this.id,
      partyId: partyId ?? this.partyId,
      guestId: guestId ?? this.guestId,
      guestName: guestName ?? this.guestName,
      imageUrl: imageUrl ?? this.imageUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      caption: caption ?? this.caption,
      takenAt: takenAt ?? this.takenAt,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      isApproved: isApproved ?? this.isApproved,
      likes: likes ?? this.likes,
    );
  }
}
