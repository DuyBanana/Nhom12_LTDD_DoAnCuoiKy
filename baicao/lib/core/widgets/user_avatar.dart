import 'package:flutter/material.dart';

import '../../data/models/user_model.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.radius = 22});

  final UserModel user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = user.name.trim().isEmpty ? '?' : user.name.characters.first;
    final hasAvatar = user.avatarUrl != null && user.avatarUrl!.trim().isNotEmpty;

    return CircleAvatar(
      radius: radius,
      backgroundColor: user.avatarColor,
      backgroundImage: hasAvatar ? NetworkImage(user.avatarUrl!) : null,
      child: hasAvatar
          ? null
          : Text(
              initial,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
    );
  }
}
