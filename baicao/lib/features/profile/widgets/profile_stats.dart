import 'package:flutter/material.dart';

class ProfileStats extends StatelessWidget {
  const ProfileStats({
    super.key,
    required this.postedCount,
    required this.borrowingCount,
    required this.sharedCount,
  });

  final int postedCount;
  final int borrowingCount;
  final int sharedCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _StatBox(value: '$postedCount', label: 'Sách đăng')),
        const SizedBox(width: 10),
        Expanded(child: _StatBox(value: '$borrowingCount', label: 'Đã mượn')),
        const SizedBox(width: 10),
        Expanded(child: _StatBox(value: '$sharedCount', label: 'Đã chia sẻ')),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
