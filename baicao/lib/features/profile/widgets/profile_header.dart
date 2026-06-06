import 'package:flutter/material.dart';

import '../../../core/widgets/user_avatar.dart';
import '../../../data/models/user_model.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final school = user.school.trim().isEmpty ? 'Chưa cập nhật' : user.school;
    final area = user.area.trim().isEmpty ? 'Chưa cập nhật' : user.area;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          UserAvatar(user: user, radius: 42),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF08A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${user.communityPoints} điểm',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFCA8A04),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$school • $area',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_rounded, color: Color(0xFFF59E0B)),
              Text('${user.rating.toStringAsFixed(1)} • giao dịch thành công'),
            ],
          ),
        ],
      ),
    );
  }
}
