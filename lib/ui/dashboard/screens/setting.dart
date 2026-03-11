import 'package:adheris/ui/dashboard/widgets/profile_card_user.dart';
import 'package:adheris/ui/dashboard/widgets/setting_menu.dart';
import 'package:adheris/utils/constant.dart';
import 'package:flutter/material.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30)
                )
              ),
              child: CardUser(
                username: "N'Guessan Kouakou Yann Alex",
                labelProfil: "N", 
                groupe: "Groupe 1", 
                dateEntry: "02/03/2026", 
                adhNumber: "ADH-2026-000001"
              ),
            ),
            Column(
              children: [
                SettingMenu(
                  routing: "/dashboard/setting/user_update_info/",
                  settingLabel: "Modifier mes informations", 
                  settingIcon: Icons.info
                ),
                SettingMenu(
                  routing: "/",
                  settingLabel: "Se deconnecter", 
                  settingIcon: Icons.logout,
                  iconColor: Colors.redAccent,
                  labelColor: Colors.red,
                ),
              ],
            ),
          ],
        ),
    );
  }
}