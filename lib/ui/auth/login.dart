import 'dart:ui';
import "package:flutter/gestures.dart";
import "package:google_fonts/google_fonts.dart";
import 'package:flutter/material.dart';
import "../../utils/constant.dart";
import "package:flutter_svg/flutter_svg.dart";
import "widgets/input_field.dart";
import 'package:keyboard_safe/keyboard_safe.dart';
import "../../utils/Widgets/buttons.dart";

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: KeyboardSafe(
          scroll: true,
          dismissOnTapOutside: true,
          safeArea: true,
          child: Column(
          children: [
            SizedBox(
              height: 220,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(
                        sigmaX: 40,
                        sigmaY: 40,
                      ),
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFA366),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(30),
                            bottomRight: Radius.circular(30)
                          ),
                        ),
                      ),
                    ),
                  ),
                  SvgPicture.asset("assets/image/authentication-bg-03.svg")
                ],
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Connexion',
                      style: GoogleFonts.poppins(fontSize: 30, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Veuillez renseigner vos identifiants pour vous connecter",
                      style: regular,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsGeometry.all(20),
              child: Column(
                children: [
                  InputFields(label: "Adresse e-mail", icon: Icon(Icons.mail),),
                  SizedBox(height: 30,),
                  InputFields(label: "Mot de passe", icon: Icon(Icons.remove_red_eye),),
                  SizedBox(height: 30,),
                  Column(
                    children: [
                      Buttons(buttonLabel: "Se connecter", routing: '/dashboard',icon: Icons.arrow_forward,),
                      SizedBox(height: 10,),
                      RichText(
                        text: TextSpan(
                          text: 'Mot de passe Oublié ?',
                          style: GoogleFonts.poppins(color: Colors.blue, fontSize: 10),
                          recognizer: TapGestureRecognizer()..onTap=()=>{}
                        ),
                      )
                    ],
                  )
                ],
              ),
            )
          ],
                ),
        ),
    ),
    );
  }
}
