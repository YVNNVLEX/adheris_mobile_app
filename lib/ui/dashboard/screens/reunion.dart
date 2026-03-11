import 'package:adheris/ui/dashboard/widgets/meeting_card.dart';
import 'package:adheris/ui/dashboard/widgets/search_badge.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:customizable_space_bar/customizable_space_bar.dart';

class ReunionScreen extends StatelessWidget {
  const ReunionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              leading: IconButton(
                onPressed: () => context.pop(),
                icon: Icon(Icons.arrow_back_ios_sharp),
              ),
              backgroundColor: Colors.white,

              /// This is the part you use this package
              flexibleSpace: CustomizableSpaceBar(
                builder: (context, scrollingRate) {
                  /// Example content
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: 13,
                      left: 12 + 40 * scrollingRate,
                      right: 20,
                    ),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Column(
                        children: [
                          TextField(
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderSide: BorderSide(
                                  width: 1,
                                  color: Colors.grey,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              prefixIcon: Icon(Icons.search),
                              hintText: "Rechercher une reunion",
                              hintStyle: GoogleFonts.poppins(),
                            ),
                          ),
                          SearchBadge(label: "Annulé", badgeIcon: Icons.not_accessible)
                        ],
                      ),
                    ),
                  );
                },
              ),

              /// End of the part
              expandedHeight: 150,
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                return Padding(
                  padding: const EdgeInsets.all(10),
                  child: MeetingTiles(
                    status: "Annulé",
                    dateMeet: "12-01-2026",
                    titleMeet: "Ouverture date d'anniversaire séphora",
                    hourMeet: "12h00",
                    lieu: "Bingerville",
                  ),
                );
              }, childCount: 10),
            ),
          ],
        ),
      ),
    );
  }
}
