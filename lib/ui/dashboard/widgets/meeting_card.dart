import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class MeetingTiles extends StatelessWidget {
  const MeetingTiles({
    super.key, 
    required this.status, 
    required this.dateMeet, 
    required this.titleMeet, 
    required this.hourMeet, 
    required this.lieu
    });

  final String status;
  final String titleMeet;
  final String dateMeet;
  final String hourMeet;
  final String lieu;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: ()=>context.go(''),
      child: Container(
        decoration: BoxDecoration(
          color: Color.fromARGB(201, 224, 227, 227),
          borderRadius: BorderRadius.circular(10)
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Text(
                titleMeet,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 5,
                    children: [
                      
                      Text(
                        '$dateMeet - $hourMeet',
                        style: GoogleFonts.poppins(
                          color: Colors.grey
                        ),
                      ),
                      Text(lieu, style: GoogleFonts.poppins(),),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: switch (status) {
                            "Annulé" => const Color.fromARGB(128, 244, 67, 54),
                            "Prévu" => Colors.blue,
                            "Terminé" => const Color.fromARGB(141, 76, 175, 79),
                            _ => Colors.grey,
                          },
                          borderRadius: BorderRadius.circular(15)
                        ),
                        width: 100,
                        height: 30,
                        child:Center(
                          child: Text(
                            status,
                            style: GoogleFonts.poppins(
                              color: switch (status) {
                                "Annulé" => const Color.fromARGB(255, 244, 67, 54),
                                "Prévu" => Colors.blue,
                                "Terminé" => Colors.green,
                                _ => Colors.grey,
                                
                                }),
                          )
                        )
                      ),
                      Icon(Icons.arrow_right, color: Colors.grey,)
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}