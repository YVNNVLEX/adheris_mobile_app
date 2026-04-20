import "package:flutter/material.dart";
import "package:go_router/go_router.dart";
import "package:google_fonts/google_fonts.dart";

class SettingMenu extends StatelessWidget {
  const SettingMenu({
    super.key,
    required this.settingLabel,
    required this.settingIcon,
    this.iconColor = Colors.grey,
    this.labelColor = Colors.black,
    this.routing,
    this.onTap,
  });

  final String settingLabel;
  final IconData settingIcon;
  final Color iconColor;
  final Color labelColor;
  final String? routing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: () {
          if (onTap != null) {
            onTap!.call();
            return;
          }

          final String? target = routing;
          if (target != null && target.isNotEmpty) {
            context.go(target);
          }
        },
        child: Container(
          height: 50,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color.fromARGB(201, 224, 227, 227),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const SizedBox(width: 10),
              Icon(settingIcon, color: iconColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  settingLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(color: labelColor),
                ),
              ),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }
}
