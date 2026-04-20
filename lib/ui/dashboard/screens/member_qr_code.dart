import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../utils/constant.dart';
import '../../auth/viewmodels/auth_view_model.dart';
import '../models/member_permanent_qr.dart';
import '../models/member_profile.dart';
import '../viewmodels/member_profile_provider.dart';
import '../viewmodels/member_qr_provider.dart';

class MemberQrCodeScreen extends ConsumerWidget {
  const MemberQrCodeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<MemberPermanentQr> qrAsync = ref.watch(
      memberPermanentQrProvider,
    );
    final AsyncValue<MemberProfile> profileAsync = ref.watch(
      memberProfileProvider,
    );
    final AuthState authState = ref.watch(authViewModelProvider);

    final MemberProfile? profile = profileAsync.valueOrNull;
    final String memberName =
        profile?.fullName ??
        (authState.currentUser?.name.trim().isNotEmpty == true
            ? authState.currentUser!.name
            : 'Utilisateur');

    Future<void> handleRefresh() async {
      final AuthState currentAuthState = ref.read(authViewModelProvider);
      if (currentAuthState.currentUser != null && !currentAuthState.isLoading) {
        await ref.read(authViewModelProvider.notifier).refreshSessionSilently();
      }

      await Future.wait<Object?>(<Future<Object?>>[
        ref.refresh(memberPermanentQrProvider.future),
        ref.refresh(memberProfileProvider.future),
      ]);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.go('/dashboard/setting'),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        titleSpacing: 0,
        title: Text(
          'Mon QR code',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: const Color(0xFF251A14),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: handleRefresh,
          child: qrAsync.when(
            skipLoadingOnRefresh: true,
            data: (MemberPermanentQr qr) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[Color(0xFFFFE8DA), Color(0xFFFFC9A7)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x1AF26522),
                        blurRadius: 24,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Presentez ce QR code pour le pointage de presence.',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          color: const Color(0xFF3A1F10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ce QR est permanent pour votre profil adherent. Gardez-le accessible lors des reunions.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          height: 1.55,
                          color: const Color(0xFF7B4A2B),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: const Color(0xFFF0E2D9)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        memberName,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2B1D16),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        qr.memberNumber?.trim().isNotEmpty == true
                            ? 'Numero adherent: ${qr.memberNumber}'
                            : 'Numero adherent indisponible',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF7B6A61),
                        ),
                      ),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder:
                            (BuildContext context, BoxConstraints constraints) {
                              final double size = math.min(
                                constraints.maxWidth,
                                280,
                              );

                              return Center(
                                child: Container(
                                  width: size,
                                  height: size,
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: const Color(0xFFEAD9CE),
                                    ),
                                    boxShadow: const <BoxShadow>[
                                      BoxShadow(
                                        color: Color(0x0F000000),
                                        blurRadius: 18,
                                        offset: Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: QrImageView(
                                    data: qr.qrPayload,
                                    version: QrVersions.auto,
                                    backgroundColor: Colors.white,
                                    eyeStyle: const QrEyeStyle(
                                      color: Color(0xFF2B1D16),
                                      eyeShape: QrEyeShape.square,
                                    ),
                                    dataModuleStyle: const QrDataModuleStyle(
                                      color: primaryColor,
                                      dataModuleShape: QrDataModuleShape.square,
                                    ),
                                  ),
                                ),
                              );
                            },
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF2E8),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Icon(
                              Icons.verified_user_outlined,
                              size: 18,
                              color: primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Le scan de ce QR permet de vous identifier rapidement pendant les reunions.',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF7F3A18),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            loading: () => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: <Widget>[
                _QrStateCard(
                  icon: Icons.qr_code_rounded,
                  title: 'Chargement du QR code',
                  message: 'Votre QR permanent est en cours de recuperation.',
                  showLoader: true,
                ),
              ],
            ),
            error: (Object error, StackTrace stackTrace) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: <Widget>[
                _QrStateCard(
                  icon: Icons.wifi_off_rounded,
                  title: 'QR code indisponible',
                  message: error.toString(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QrStateCard extends StatelessWidget {
  const _QrStateCard({
    required this.icon,
    required this.title,
    required this.message,
    this.showLoader = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool showLoader;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFF0E4DC)),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: showLoader
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: primaryColor,
                    ),
                  )
                : Icon(icon, color: primaryColor),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2A1B14),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.5,
              color: const Color(0xFF6F6059),
            ),
          ),
        ],
      ),
    );
  }
}
