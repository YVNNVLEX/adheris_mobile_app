import 'package:adheris/ui/dashboard/widgets/card.dart';
import 'package:adheris/ui/dashboard/widgets/menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_custom_carousel/flutter_custom_carousel.dart';
// import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:fl_chart/fl_chart.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: SvgPicture.asset(
          'assets/image/adheris.svg',
          semanticsLabel: 'Logo Adheris',
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.go('/dashboard/setting'), 
            icon: Icon(Icons.notifications),
          ),
          IconButton(
            onPressed: () => context.go('/dashboard/setting'), 
            icon: Icon(Icons.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 40,
              children: <Widget>[
                SizedBox(
                  height: 220,
                  child: CustomCarousel(
                    scrollDirection: Axis.horizontal,
                    children:[
                      CardInfo(
                        couleur: Color.fromARGB(134, 252, 81, 2),
                        // content: PieChart(
                        //       PieChartData(
                        //         sections: 
                        //       ),
                        //       duration: Duration(milliseconds: 150), // Optional
                        //       curve: Curves.linear, // Optional
                        //     ),
                        ),
                      CardInfo(couleur: Colors.red),
                      CardInfo(couleur: Colors.amber),
                    ],
                    effectsBuilder: (index, scrollRatio, child) =>
                        Transform.translate(
                      offset: Offset(scrollRatio * 700, 0),
                      child: child,
                    ),
                  ),
                ),
                // SmoothPageIndicator(    
                //   controller: controller,  // PageController    
                //   count:  6,    
                //   effect:  WormEffect(),  // your preferred effect    
                //   onDotClicked: (index){    
                //   }
                // ),
                Row(
                  spacing: 20,
                  children: const <Widget>[
                    Expanded(
                      child: Menu(
                        labelMenu: 'Cotisation',
                        iconMenu: Icon(Icons.access_alarm),
                        routing: '/dashboard/cotisation',
                      ),
                    ),
                    Expanded(
                      child: Menu(
                        labelMenu: 'Reunions',
                        iconMenu: Icon(Icons.access_alarm),
                        routing: '/dashboard/reunion',
                      ),
                    ),
                    Expanded(
                      child: Menu(
                        labelMenu: 'don',
                        iconMenu: Icon(Icons.access_alarm),
                        routing: '/dashboard/don',
                      ),
                    ),
                  ],
                ),
                Text(
                  'Dernieres Transactions',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
