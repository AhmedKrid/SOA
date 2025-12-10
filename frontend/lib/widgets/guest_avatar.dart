import 'package:flutter/material.dart';

class GuestAvatar extends StatelessWidget {
  final String? name;
  final String? avatarUrl;
  final double? radius;
  final bool isOwner;

  const GuestAvatar({
    super.key,
    this.name,
    this.avatarUrl,
    this.radius,
    this.isOwner = false,
  });

  String get _initials {
    if (name == null || name!.isEmpty) return '?';
    final parts = name!.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name![0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius ?? 20,
      backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
      backgroundColor: isOwner
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.secondary,
      child: avatarUrl == null
          ? Text(
              _initials,
              style: TextStyle(
                color: Colors.white,
                fontSize: radius != null ? radius! * 0.6 : 12,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    );
  }
}
