import 'package:flutter/material.dart';

class TaskSearchField extends StatelessWidget {
  const TaskSearchField({
    required this.controller,
    required this.onChanged,
    required this.onClose,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search tasks...',
        isDense: true,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: 'Close search',
          onPressed: onClose,
          icon: const Icon(Icons.close),
        ),
        border: InputBorder.none,
        filled: false,
      ),
    );
  }
}
