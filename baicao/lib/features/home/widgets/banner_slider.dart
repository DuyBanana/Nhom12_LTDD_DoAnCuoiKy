import 'package:flutter/material.dart';

class BannerSlider extends StatelessWidget {
  const BannerSlider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Tuần lễ chia sẻ giáo trình',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 8),
                Text('Đăng sách cũ, nhận điểm uy tín cộng đồng.', style: TextStyle(color: Color(0xFFCCFBF1))),
              ],
            ),
          ),
          Icon(Icons.auto_stories_rounded, color: Colors.white, size: 54),
        ],
      ),
    );
  }
}
