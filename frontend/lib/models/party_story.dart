class PartyStory {
  final String? id;
  final String partyId;
  final String title;
  final String? description;
  final List<String> photoIds;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PartyStory({
    this.id,
    required this.partyId,
    required this.title,
    this.description,
    required this.photoIds,
    this.createdAt,
    this.updatedAt,
  });

  factory PartyStory.fromJson(Map<String, dynamic> json) {
    return PartyStory(
      id: json['id']?.toString(),
      partyId: json['partyId']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      photoIds: json['photoIds'] != null
          ? List<String>.from(json['photoIds'].map((x) => x.toString()))
          : [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'partyId': partyId,
      'title': title,
      if (description != null) 'description': description,
      'photoIds': photoIds,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  PartyStory copyWith({
    String? id,
    String? partyId,
    String? title,
    String? description,
    List<String>? photoIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PartyStory(
      id: id ?? this.id,
      partyId: partyId ?? this.partyId,
      title: title ?? this.title,
      description: description ?? this.description,
      photoIds: photoIds ?? this.photoIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
