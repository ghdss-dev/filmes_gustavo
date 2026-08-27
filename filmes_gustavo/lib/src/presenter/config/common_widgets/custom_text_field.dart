import 'package:flutter/material.dart';

class Customtextfield extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSecret;
  final TextEditingController controller;

  const Customtextfield({
    super.key,
    required this.icon,
    required this.label,
    this.isSecret = false,
    required this.controller
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: isSecret,
      style: const TextStyle(color: Colors.white), // texto digitado em branco
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white), // ícone branco
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white), // label em branco
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white), // borda branca
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white, width: 2),
        ),
      ),
    );
  }
}
