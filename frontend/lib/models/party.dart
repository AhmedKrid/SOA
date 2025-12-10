class Party {
  final String? id;
  final String name;
  final String description;
  final DateTime startTime;
  final DateTime? endTime;
  final String? ownerId;
  final String? qrCode;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? guestCount;
  final int? photoCount;

  Party({
    this.id,
    required this.name,
    required this.description,
    required this.startTime,
    this.endTime,
    this.ownerId,
    this.qrCode,
    this.createdAt,
    this.updatedAt,
    this.guestCount,
    this.photoCount,
  });

  factory Party.fromJson(Map<String, dynamic> json) {
    return Party(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'])
          : null,
      ownerId: json['ownerId']?.toString(),
      qrCode: json['qrCode'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      guestCount: json['guestCount'],
      photoCount: json['photoCount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'startTime': startTime.toIso8601String(),
      if (endTime != null) 'endTime': endTime!.toIso8601String(),
      if (ownerId != null) 'ownerId': ownerId,
      if (qrCode != null) 'qrCode': qrCode,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      if (guestCount != null) 'guestCount': guestCount,
      if (photoCount != null) 'photoCount': photoCount,
    };
  }

  Party copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    String? ownerId,
    String? qrCode,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? guestCount,
    int? photoCount,
  }) {
    return Party(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      ownerId: ownerId ?? this.ownerId,
      qrCode: qrCode ?? this.qrCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      guestCount: guestCount ?? this.guestCount,
      photoCount: photoCount ?? this.photoCount,
    );
  }
}
