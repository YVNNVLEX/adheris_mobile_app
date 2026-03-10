import "package:flutter/material.dart";

class CardInfo extends StatelessWidget {
  const CardInfo({super.key, required this.couleur, this.content});

  final Color couleur;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: couleur,
              borderRadius: BorderRadius.circular(20),
            ),
            child: content,
          ),

        ],
      );
  }
}