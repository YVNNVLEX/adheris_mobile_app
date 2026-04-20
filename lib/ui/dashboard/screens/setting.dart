import 'package:adheris/ui/auth/viewmodels/auth_view_model.dart';
import 'package:adheris/ui/dashboard/models/member_profile.dart';
import 'package:adheris/ui/dashboard/viewmodels/member_profile_provider.dart';
import 'package:adheris/ui/dashboard/widgets/profile_card_user.dart';
import 'package:adheris/ui/dashboard/widgets/setting_menu.dart';
import 'package:adheris/utils/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingScreen extends ConsumerWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AuthState authState = ref.watch(authViewModelProvider);
    final AsyncValue<MemberProfile> profileAsync = ref.watch(
      memberProfileProvider,
    );
    final MemberProfile? profile = profileAsync.valueOrNull;

    final String userName =
        profile?.fullName ??
        (authState.currentUser?.name.trim().isNotEmpty == true
            ? authState.currentUser!.name
            : 'Utilisateur');
    final String memberNumber =
        profile?.memberNumber ??
        authState.currentUser?.adherent?.memberNumber ??
        '-';
    final String profileLabel =
        profile?.initials ?? _initialsFromName(userName);
    final String groupLabel =
        profile?.activeGroupsLabel ?? 'Chargement des groupes...';
    final String entryDate = profile?.entryDateLabel ?? '-';

    Future<void> handleLogout() async {
      await ref.read(authViewModelProvider.notifier).logout();

      if (!context.mounted) {
        return;
      }

      context.go('/login');
    }

    Future<void> handleRefresh() async {
      final AuthState currentAuthState = ref.read(authViewModelProvider);
      if (currentAuthState.currentUser != null && !currentAuthState.isLoading) {
        await ref.read(authViewModelProvider.notifier).refreshSessionSilently();
      }

      final Future<MemberProfile> refreshedProfile = ref.refresh(
        memberProfileProvider.future,
      );
      await refreshedProfile;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF8),
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: handleRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: <Widget>[
              Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                decoration: const BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: CardUser(
                  username: userName,
                  labelProfil: profileLabel,
                  groupe: groupLabel,
                  dateEntry: entryDate,
                  adhNumber: memberNumber,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: profileAsync.when(
                  data: (MemberProfile loadedProfile) =>
                      _ProfileDetailsCard(profile: loadedProfile),
                  loading: () => const _ProfileStateCard(
                    icon: Icons.person_outline_rounded,
                    title: 'Chargement du profil',
                    message:
                        'Les informations de votre compte sont en cours de recuperation.',
                  ),
                  error: (Object error, StackTrace stackTrace) =>
                      _ProfileStateCard(
                        icon: Icons.wifi_off_rounded,
                        title: 'Profil indisponible',
                        message: error.toString(),
                      ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 20, 8, 24),
                child: Column(
                  children: <Widget>[
                    const SettingMenu(
                      routing: '/dashboard/notifications',
                      settingLabel: 'Mes notifications',
                      settingIcon: Icons.notifications_outlined,
                    ),
                    const SettingMenu(
                      routing: '/dashboard/setting/qr-code',
                      settingLabel: 'Afficher mon QR code',
                      settingIcon: Icons.qr_code_rounded,
                    ),
                    const SettingMenu(
                      routing: '/dashboard/setting/change-password',
                      settingLabel: 'Modifier mon mot de passe',
                      settingIcon: Icons.lock_outline_rounded,
                    ),
                    const SettingMenu(
                      routing: '/dashboard/setting/user_update_info',
                      settingLabel: 'Modifier mes informations',
                      settingIcon: Icons.info_outline_rounded,
                    ),
                    SettingMenu(
                      settingLabel: 'Se deconnecter',
                      settingIcon: Icons.logout,
                      iconColor: Colors.redAccent,
                      labelColor: Colors.red,
                      onTap: handleLogout,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileDetailsCard extends StatelessWidget {
  const _ProfileDetailsCard({required this.profile});

  final MemberProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEADCD3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Informations du compte',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF241A15),
            ),
          ),
          const SizedBox(height: 14),
          _DetailRow(
            icon: Icons.mail_outline_rounded,
            label: 'Email',
            value: profile.email ?? '-',
          ),
          const SizedBox(height: 12),
          _DetailRow(
            icon: Icons.phone_outlined,
            label: 'Telephone',
            value: profile.phone ?? '-',
          ),
          const SizedBox(height: 12),
          _DetailRow(
            icon: Icons.work_outline_rounded,
            label: 'Profession',
            value: profile.profession ?? '-',
          ),
          const SizedBox(height: 12),
          _DetailRow(
            icon: Icons.cake_outlined,
            label: 'Date de naissance',
            value: profile.birthDateLabel,
          ),
          const SizedBox(height: 12),
          _DetailRow(
            icon: Icons.shield_outlined,
            label: 'Contact urgence',
            value: _buildEmergencyContact(profile),
          ),
        ],
      ),
    );
  }

  String _buildEmergencyContact(MemberProfile profile) {
    final List<String> values = <String>[
      if (profile.emergencyContactName?.trim().isNotEmpty == true)
        profile.emergencyContactName!.trim(),
      if (profile.emergencyContactPhone?.trim().isNotEmpty == true)
        profile.emergencyContactPhone!.trim(),
    ];

    return values.isEmpty ? '-' : values.join(' - ');
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF2EA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primaryColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF7C6A60),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2B1D16),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileStateCard extends StatelessWidget {
  const _ProfileStateCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEADCD3)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF2EA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF7C6A60),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _initialsFromName(String value) {
  final List<String> tokens = value
      .split(' ')
      .map((String token) => token.trim())
      .where((String token) => token.isNotEmpty)
      .toList(growable: false);

  if (tokens.isEmpty) {
    return 'U';
  }

  return tokens
      .take(2)
      .map((String token) => token.substring(0, 1).toUpperCase())
      .join();
}
