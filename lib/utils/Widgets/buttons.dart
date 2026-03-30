import 'package:go_router/go_router.dart';
import "package:adheris/utils/constant.dart";
import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";

class Buttons extends StatelessWidget {
  const Buttons({
    super.key,
    required this.buttonLabel,
    this.icon,
    this.routing,
    this.onPressed,
    this.isLoading = false,
  });

  final String buttonLabel;
  final String? routing;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    void handlePress() {
      if (onPressed != null) {
        onPressed!.call();
        return;
      }

      if (routing != null && routing!.isNotEmpty) {
        context.go(routing!);
      }
    }

    return FilledButton(
      onPressed: isLoading ? null : handlePress,
      style: FilledButton.styleFrom(
        minimumSize: const Size(140, 60),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        backgroundColor: primaryColor,
      ),
      child: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white, backgroundColor: primaryColor,),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: [
                Text(buttonLabel, style: GoogleFonts.poppins()),
                if (icon != null) Icon(icon),
              ],
            ),
    );
  }
}
