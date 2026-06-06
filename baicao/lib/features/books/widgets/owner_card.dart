import 'package:flutter/material.dart';

import '../../../core/widgets/user_avatar.dart';
import '../../../data/models/user_model.dart';

class OwnerCard extends StatelessWidget {
  const OwnerCard({super.key, required this.owner});

  final UserModel owner;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          UserAvatar(user: owner),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(owner.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('${owner.school} • ${owner.distance}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.star_rounded, color: Color(0xFFF59E0B)),
          Text(owner.rating.toString()),
        ],
      ),
    );
  }
}
