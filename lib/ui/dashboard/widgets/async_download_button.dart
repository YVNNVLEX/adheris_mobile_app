import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:open_filex/open_filex.dart';

import '../../../utils/constant.dart';

class AsyncDownloadButton extends StatefulWidget {
  const AsyncDownloadButton({
    super.key,
    required this.onDownload,
    this.label = 'Telecharger',
    this.icon = Icons.download_rounded,
    this.compact = false,
  });

  final Future<String> Function() onDownload;
  final String label;
  final IconData icon;
  final bool compact;

  @override
  State<AsyncDownloadButton> createState() => _AsyncDownloadButtonState();
}

class _AsyncDownloadButtonState extends State<AsyncDownloadButton> {
  bool _isLoading = false;

  Future<void> _handlePressed() async {
    if (_isLoading) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final String filePath = await widget.onDownload();
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Telechargement termine.',
              style: GoogleFonts.poppins(),
            ),
            action: SnackBarAction(
              label: 'Ouvrir',
              onPressed: () {
                OpenFilex.open(filePath);
              },
            ),
          ),
        );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(_errorMessage(error), style: GoogleFonts.poppins()),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget icon = _isLoading
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(widget.icon, size: 18);

    if (widget.compact) {
      return OutlinedButton.icon(
        onPressed: _isLoading ? null : _handlePressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: Color(0xFFE5CFC2)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          textStyle: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        icon: icon,
        label: Text(widget.label),
      );
    }

    return FilledButton.icon(
      onPressed: _isLoading ? null : _handlePressed,
      style: FilledButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      icon: icon,
      label: Text(widget.label),
    );
  }

  String _errorMessage(Object error) {
    final String raw = error.toString().trim();
    if (raw.isEmpty) {
      return 'Impossible de telecharger le fichier.';
    }

    return raw.startsWith('Exception: ') ? raw.substring(11) : raw;
  }
}
