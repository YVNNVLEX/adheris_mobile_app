import "package:flutter/material.dart";
import "package:go_router/go_router.dart";
import "package:google_fonts/google_fonts.dart";

class Menu extends StatelessWidget {
  const Menu({super.key, required this.labelMenu, required this.iconMenu, required this.routing});

  final String labelMenu;
  final Icon iconMenu;
  final String routing;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(
          onPressed: ()=> context.go(routing), 
          icon: iconMenu,
          style: IconButton.styleFrom(
            backgroundColor: Color.fromARGB(134, 252, 81, 2),
            padding: EdgeInsets.all(25)
          )
        ),
        Text(
          labelMenu, 
          style: GoogleFonts.poppins(fontSize: 15,),
          overflow: TextOverflow.ellipsis,
        )
      ],
    );
  }
}