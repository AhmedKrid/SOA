class Guest {
  final String? id;
  final String partyId;
  final String name;
  final String? email;
  final String? phoneNumber;
  final DateTime? joinedAt;
  final String? avatarUrl;
  final bool? isOwner;

  Guest({
    this.id,
    required this.partyId,
    required this.name,
    this.email,
    this.phoneNumber,
    this.joinedAt,
    this.avatarUrl,
    this.isOwner,
  });

  factory Guest.fromJson(Map<String, dynamic> json) {
    return Guest(
      id: json['id']?.toString(),
      partyId: json['partyId']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'])
          : null,
      avatarUrl: json['avatarUrl'],
      isOwner: json['isOwner'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'partyId': partyId,
      'name': name,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (joinedAt != null) 'joinedAt': joinedAt!.toIso8601String(),
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (isOwner != null) 'isOwner': isOwner,
    };
  }

  Guest copyWith({
    String? id,
    String? partyId,
    String? name,
    String? email,
    String? phoneNumber,
    DateTime? joinedAt,
    String? avatarUrl,
    bool? isOwner,
  }) {
    return Guest(
      id: id ?? this.id,
      partyId: partyId ?? this.partyId,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      joinedAt: joinedAt ?? this.joinedAt,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isOwner: isOwner ?? this.isOwner,
    );
  }
}
