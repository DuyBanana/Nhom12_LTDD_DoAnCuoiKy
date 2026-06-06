import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../data/repositories/auth_repository.dart';

const _dummyData = {
  'Hà Nội': {
    'Ba Đình': ['Phúc Xá', 'Trúc Bạch', 'Quán Thánh'],
    'Hoàn Kiếm': ['Phúc Tân', 'Đồng Xuân', 'Hàng Mã'],
    'Cầu Giấy': ['Nghĩa Đô', 'Quan Hoa', 'Dịch Vọng'],
  },
  'TP.Hồ Chí Minh': {
    'Quận 1': ['Bến Nghé', 'Bến Thành', 'Đa Kao'],
    'Quận 3': ['Phường 1', 'Phường 2', 'Phường 3'],
    'Thủ Đức': ['Linh Chiểu', 'Bình Thọ', 'Trường Thọ'],
  },
  'Đà Nẵng': {
    'Hải Châu': ['Hải Châu I', 'Hải Châu II', 'Thạch Thang'],
    'Thanh Khê': ['Vĩnh Trung', 'Tân Chính', 'Thạc Gián'],
  }
};

class ManageAreaScreen extends StatefulWidget {
  const ManageAreaScreen({super.key});

  @override
  State<ManageAreaScreen> createState() => _ManageAreaScreenState();
}

class _ManageAreaScreenState extends State<ManageAreaScreen> {
  String? _selectedProvince;
  String? _selectedDistrict;
  String? _selectedWard;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final area = context.read<AuthRepository>().currentUser?.area;
      if (area != null && area.isNotEmpty) {
        final parts = area.split(',').map((e) => e.trim()).toList();
        if (parts.length == 3) {
          final p = parts[2];
          final d = parts[1];
          final w = parts[0];
          
          if (_dummyData.containsKey(p)) {
            _selectedProvince = p;
            if (_dummyData[p]!.containsKey(d)) {
              _selectedDistrict = d;
              if (_dummyData[p]![d]!.contains(w)) {
                _selectedWard = w;
              }
            }
          }
          setState(() {});
        }
      }
    });
  }

  List<String> get _provinces => _dummyData.keys.toList();
  List<String> get _districts => _selectedProvince == null ? [] : _dummyData[_selectedProvince!]!.keys.toList();
  List<String> get _wards => _selectedDistrict == null || _selectedProvince == null 
      ? [] 
      : _dummyData[_selectedProvince!]![_selectedDistrict!]!;

  Future<void> _saveArea() async {
    if (_selectedProvince == null || _selectedDistrict == null || _selectedWard == null) {
      showAppMessage(context, 'Vui lòng chọn đầy đủ địa chỉ');
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final areaString = '$_selectedWard, $_selectedDistrict, $_selectedProvince';
      await context.read<AuthRepository>().updateProfile(area: areaString);
      
      if (mounted) {
        showAppMessage(context, 'Cập nhật địa chỉ thành công');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        showAppMessage(context, 'Lỗi cập nhật địa chỉ: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý khu vực')),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Chọn khu vực của bạn để tìm kiếm và chia sẻ sách dễ dàng hơn.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 24),
          _buildDropdown(
            label: 'Tỉnh/Thành phố',
            value: _selectedProvince,
            items: _provinces,
            onChanged: (val) {
              setState(() {
                _selectedProvince = val;
                _selectedDistrict = null;
                _selectedWard = null;
              });
            },
          ),
          const SizedBox(height: 16),
          _buildDropdown(
            label: 'Quận/Huyện',
            value: _selectedDistrict,
            items: _districts,
            onChanged: (val) {
              setState(() {
                _selectedDistrict = val;
                _selectedWard = null;
              });
            },
          ),
          const SizedBox(height: 16),
          _buildDropdown(
            label: 'Phường/Xã',
            value: _selectedWard,
            items: _wards,
            onChanged: (val) {
              setState(() => _selectedWard = val);
            },
          ),
          const SizedBox(height: 32),
          CustomButton(
            label: 'Lưu thay đổi',
            onPressed: _saveArea,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              hint: Text('Chọn $label'),
              value: value,
              items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: items.isEmpty ? null : onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
