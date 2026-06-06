class Validators {
  static String? requiredText(String? value) {
    if (value == null || value.trim().isEmpty) return 'Vui lòng nhập thông tin';
    return null;
  }
}
