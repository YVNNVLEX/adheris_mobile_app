import 'package:go_router/go_router.dart';
import "package:adheris/utils/constant.dart";
import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";

class Buttons extends StatelessWidget {
  const Buttons({super.key, required this.buttonLabel, this.icon, required this.routing});

  final String buttonLabel;
  final String routing;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: ()=>context.go(routing),
      style: FilledButton.styleFrom(
        fixedSize: Size(200, 60),
        backgroundColor: primaryColor
      ), 
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Text(buttonLabel, style: GoogleFonts.poppins(),),
          Icon(icon)
        ],
      ),
    );
  }
}