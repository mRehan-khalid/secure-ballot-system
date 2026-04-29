import 'package:flutter/material.dart';

class DeleButton extends StatelessWidget {
  final void Function()? onTap;
  const DeleButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: const Icon(
        Icons.cancel,
        color:Colors.grey,
      )      
    );
  }
}