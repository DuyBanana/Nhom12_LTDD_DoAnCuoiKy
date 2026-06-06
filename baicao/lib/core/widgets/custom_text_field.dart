import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.label,
    this.controller,
    this.icon,
    this.maxLines = 1,
    this.obscureText = false,
    this.onChanged,
    this.errorText,
  });

  final String label;
  final TextEditingController? controller;
  final IconData? icon;
  final int maxLines;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      obscureText: obscureText,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon == null ? null : Icon(icon),
        errorText: errorText,
      ),
    );
  }
}
