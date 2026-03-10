import 'package:adheris/utils/Widgets/buttons.dart';
import 'package:flutter/material.dart';
import 'package:keyboard_safe/keyboard_safe.dart';
import '../../auth/widgets/input_field.dart';

class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Modifier mes informations"),
      ),
      body: KeyboardSafe(
        scroll: true,
        dismissOnTapOutside: true,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 10,
              children: [
                InputFields(label: "Nom"),
                InputFields(label: "Prenom"),
                InputFields(label: "Telephone"),
                InputFields(label: "Email"),
                InputFields(label: "Date de Naissance"),
                InputFields(label: "Profession"),
                InputFields(label: "Adresse"),
                InputFields(label: "Contact urgence"),
                Buttons(buttonLabel: "Modifier", routing: '')
              ],
            ),
          ),
        ),
      ),
    );
  }
}