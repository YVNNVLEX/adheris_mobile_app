import 'package:flutter/material.dart';

class SearchBadge extends StatefulWidget {
  const SearchBadge({super.key, required this.label, required this.badgeIcon, this.isChecked=false});

  final String label;
  final bool isChecked;
  final IconData badgeIcon;

  @override
  State<SearchBadge> createState() => _SearchBadgeState();
}

class _SearchBadgeState extends State<SearchBadge> {

  bool isChecked = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Row(
        children: [
          // !isChecked ? Icon(widget.badgeIcon) : Icon(Icons.check, color: Colors.blue,),
          // !isChecked ? print('click') : print('unclick),
          Icon(widget.badgeIcon),
          Text(widget.label)
        ],
      ),
    );
  }
}