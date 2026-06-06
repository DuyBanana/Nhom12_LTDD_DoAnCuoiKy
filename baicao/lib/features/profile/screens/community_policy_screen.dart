import 'package:flutter/material.dart';

class CommunityPolicyScreen extends StatelessWidget {
  const CommunityPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chính sách cộng đồng')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          _PolicySection(
            title: '1. Nguyên tắc chung',
            content: 'Cộng đồng mượn sách được xây dựng dựa trên sự tôn trọng và tinh thần chia sẻ tri thức. Vui lòng giao tiếp lịch sự và trung thực trong mọi giao dịch.',
          ),
          _PolicySection(
            title: '2. Trách nhiệm người mượn',
            content: '- Hoàn trả sách đúng thời hạn đã thỏa thuận.\n- Giữ gìn sách cẩn thận: Không viết vẽ bậy, làm rách, hoặc làm ướt sách.\n- Đền bù 100% giá trị cuốn sách hoặc mua sách mới đền lại nếu làm hỏng hoặc mất sách.',
          ),
          _PolicySection(
            title: '3. Trách nhiệm người cho mượn',
            content: '- Đảm bảo sách thật, đúng như thông tin và hình ảnh mô tả.\n- Giao nhận sách đúng thời gian và địa điểm đã thống nhất.\n- Xác nhận đúng trạng thái mượn/trả trên hệ thống.',
          ),
          _PolicySection(
            title: '4. Đánh giá uy tín',
            content: '- Mỗi giao dịch mượn/trả thành công, hai bên sẽ được đánh giá (Rating) lẫn nhau.\n- Người dùng có điểm đánh giá quá thấp (dưới 2 sao) hoặc có nhiều lượt báo cáo xấu sẽ bị hạn chế hoặc khóa tài khoản vĩnh viễn.',
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(fontSize: 15, color: Color(0xFF475569), height: 1.5),
          ),
        ],
      ),
    );
  }
}
