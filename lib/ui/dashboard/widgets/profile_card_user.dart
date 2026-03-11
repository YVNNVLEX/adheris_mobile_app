import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CardUser extends StatelessWidget {
  const CardUser({
    super.key, 
    required this.username,
    required this.labelProfil, 
    this.pictureProfil, 
    required this.groupe,
    required this.dateEntry,
    required this.adhNumber
    });

  final String labelProfil;
  final String username;
  final String? pictureProfil;
  final String groupe;
  final String dateEntry;
  final String adhNumber;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 5,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle
              ),
            ),
            Center(
              child: Text(
                labelProfil,
                style: GoogleFonts.poppins(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white
                ),
              ),
            )
          ],
        ),
        Text(username, style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white
        ),),
        Text(adhNumber, style: GoogleFonts.poppins(
          color: Colors.white
        ),),
        Text(groupe, style: GoogleFonts.poppins(
          color: Colors.white
        ),),
        Text(dateEntry, style: GoogleFonts.poppins(
          color: Colors.white
        ),),
      ],
    );
  }
}