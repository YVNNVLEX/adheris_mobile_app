import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InputFields extends StatelessWidget {
  const InputFields({super.key, required this.label, this.icon});
  final String label;
  final Icon? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins()),
        TextField(
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderSide: BorderSide(width: 1, color: Colors.grey),
            borderRadius: BorderRadius.circular(5)
          ),
          suffixIcon: icon,
          hintText: label,
          hintStyle: GoogleFonts.poppins()
        ),
      ),
      ],
    );
  }
}
