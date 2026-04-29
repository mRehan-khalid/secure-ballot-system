// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';

class MyListTile extends StatelessWidget {
  final IconData icon;
  final String text;
  final void Function()? OnTap;

   const MyListTile({
    super.key,
    required this.icon,
    required this.text,
    required this.OnTap, required Color iconColor, required Color textColor,
    });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Padding(
        padding: const EdgeInsets.only(left: 10.0),
        child: Icon(
          icon,
          color: Colors.white,
        ),
      ),
      onTap: OnTap,
      title: Text(
        text,
        style: const TextStyle(color: Colors.white),
        ),
    );
  }
}