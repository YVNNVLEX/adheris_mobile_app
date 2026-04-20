import 'package:adheris/core/network/api_exception.dart';
import 'package:adheris/ui/auth/viewmodels/auth_view_model.dart';
import 'package:adheris/ui/dashboard/models/member_profile.dart';
import 'package:adheris/ui/dashboard/viewmodels/member_profile_provider.dart';
import 'package:adheris/utils/Widgets/buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:keyboard_safe/keyboard_safe.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../auth/widgets/input_field.dart';

class UpdateScreen extends ConsumerStatefulWidget {
  const UpdateScreen({super.key});

  @override
  ConsumerState<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends ConsumerState<UpdateScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _birthDateController = TextEditingController();
  final TextEditingController _professionController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _emergencyContactNameController =
      TextEditingController();
  final TextEditingController _emergencyContactPhoneController =
      TextEditingController();

  bool _didPopulateForm = false;
  bool _isSubmitting = false;
  DateTime? _selectedBirthDate;

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _birthDateController.dispose();
    _professionController.dispose();
    _addressController.dispose();
    _emergencyContactNameController.dispose();
    _emergencyContactPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<MemberProfile> profileAsync = ref.watch(
      memberProfileProvider,
    );
    final MemberProfile? profile = profileAsync.valueOrNull;

    if (profile != null && !_didPopulateForm) {
      _populateForm(profile);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF8),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.go('/dashboard/setting'),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: Text(
          'Modifier mes informations',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: KeyboardSafe(
        scroll: true,
        dismissOnTapOutside: true,
        child: SafeArea(
          child: profileAsync.when(
            data: (MemberProfile loadedProfile) =>
                _buildForm(context, profile: loadedProfile),
            loading: () => const _UpdateStateView(
              icon: Icons.person_outline_rounded,
              title: 'Chargement du profil',
              message:
                  'Les informations a modifier sont en cours de recuperation.',
              showLoader: true,
            ),
            error: (Object error, StackTrace stackTrace) => _UpdateStateView(
              icon: Icons.wifi_off_rounded,
              title: 'Impossible de charger le profil',
              message: error.toString(),
              actionLabel: 'Reessayer',
              onPressed: () => ref.invalidate(memberProfileProvider),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, {required MemberProfile profile}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Mettez a jour les informations de votre fiche adherent.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF6F6059),
              ),
            ),
            const SizedBox(height: 16),
            InputFields(
              label: 'Nom',
              controller: _lastNameController,
              textInputAction: TextInputAction.next,
              validator: _requiredValidator,
            ),
            const SizedBox(height: 12),
            InputFields(
              label: 'Prenom',
              controller: _firstNameController,
              textInputAction: TextInputAction.next,
              validator: _requiredValidator,
            ),
            const SizedBox(height: 12),
            InputFields(
              label: 'Telephone',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            InputFields(
              label: 'Email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: _emailValidator,
            ),
            const SizedBox(height: 12),
            InputFields(
              label: 'Date de naissance',
              controller: _birthDateController,
              readOnly: true,
              onTap: _pickBirthDate,
              icon: const Icon(Icons.calendar_today_rounded),
            ),
            const SizedBox(height: 12),
            InputFields(
              label: 'Profession',
              controller: _professionController,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            InputFields(
              label: 'Adresse',
              controller: _addressController,
              textInputAction: TextInputAction.next,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            InputFields(
              label: 'Nom du contact urgence',
              controller: _emergencyContactNameController,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            InputFields(
              label: 'Telephone urgence',
              controller: _emergencyContactPhoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 24),
            Buttons(
              buttonLabel: 'Modifier',
              icon: Icons.save_outlined,
              isLoading: _isSubmitting,
              onPressed: () => _submit(profile),
            ),
          ],
        ),
      ),
    );
  }

  void _populateForm(MemberProfile profile) {
    _lastNameController.text = profile.lastName;
    _firstNameController.text = profile.firstName;
    _phoneController.text = profile.phone ?? '';
    _emailController.text = profile.email ?? '';
    _professionController.text = profile.profession ?? '';
    _addressController.text = profile.address ?? '';
    _emergencyContactNameController.text = profile.emergencyContactName ?? '';
    _emergencyContactPhoneController.text = profile.emergencyContactPhone ?? '';
    _selectedBirthDate = profile.birthDate;
    _birthDateController.text = profile.birthDate != null
        ? _formatDisplayDate(profile.birthDate!)
        : '';
    _didPopulateForm = true;
  }

  Future<void> _pickBirthDate() async {
    final DateTime now = DateTime.now();
    final DateTime initialDate =
        _selectedBirthDate ?? DateTime(now.year - 18, now.month, now.day);

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year, now.month, now.day),
    );

    if (pickedDate == null) {
      return;
    }

    setState(() {
      _selectedBirthDate = pickedDate;
      _birthDateController.text = _formatDisplayDate(pickedDate);
    });
  }

  Future<void> _submit(MemberProfile profile) async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
    });

    try {
      final Map<String, dynamic> payload = <String, dynamic>{
        'last_name': _lastNameController.text.trim(),
        'first_name': _firstNameController.text.trim(),
        'phone': _nullableValue(_phoneController.text),
        'email': _nullableValue(_emailController.text),
        'birth_date': _selectedBirthDate != null
            ? _formatApiDate(_selectedBirthDate!)
            : null,
        'profession': _nullableValue(_professionController.text),
        'address': _nullableValue(_addressController.text),
        'emergency_contact_name': _nullableValue(
          _emergencyContactNameController.text,
        ),
        'emergency_contact_phone': _nullableValue(
          _emergencyContactPhoneController.text,
        ),
      };

      await ref
          .read(memberProfileRepositoryProvider)
          .updateProfile(adherentId: profile.id, payload: payload);

      ref.invalidate(memberProfileProvider);
      await ref.read(authViewModelProvider.notifier).refreshSessionSilently();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vos informations ont ete mises a jour.')),
      );
      context.go('/dashboard/setting');
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de mettre a jour vos informations.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  String? _requiredValidator(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Ce champ est obligatoire.';
    }

    return null;
  }

  String? _emailValidator(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final RegExp emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(trimmed)) {
      return 'Adresse e-mail invalide.';
    }

    return null;
  }
}

class _UpdateStateView extends StatelessWidget {
  const _UpdateStateView({
    required this.icon,
    required this.title,
    required this.message,
    this.showLoader = false,
    this.actionLabel,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool showLoader;
  final String? actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFEFE3DB)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E8),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: showLoader
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : Icon(icon, color: Colors.deepOrange),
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
              if (actionLabel != null && onPressed != null) ...<Widget>[
                const SizedBox(height: 16),
                OutlinedButton(onPressed: onPressed, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String? _nullableValue(String value) {
  final String trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String _formatApiDate(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String _formatDisplayDate(DateTime date) {
  final String day = date.day.toString().padLeft(2, '0');
  final String month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
