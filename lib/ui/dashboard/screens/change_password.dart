import 'package:adheris/core/network/api_exception.dart';
import 'package:adheris/ui/auth/viewmodels/auth_view_model.dart';
import 'package:adheris/utils/Widgets/buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_safe/keyboard_safe.dart';

import '../../auth/widgets/input_field.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmationController =
      TextEditingController();

  bool _isSubmitting = false;
  bool _obscureCurrentPassword = true;
  bool _obscurePassword = true;
  bool _obscurePasswordConfirmation = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF8),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.go('/dashboard/setting'),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: Text(
          'Modifier mon mot de passe',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: KeyboardSafe(
        scroll: true,
        dismissOnTapOutside: true,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFEFE3DB)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF1E8),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.lock_person_outlined,
                                color: Colors.deepOrange,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Securisez votre acces',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF2A1B14),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Saisissez votre mot de passe actuel, puis definissez un nouveau mot de passe confirme.',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      height: 1.5,
                                      color: const Color(0xFF6F6059),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        InputFields(
                          label: 'Mot de passe actuel',
                          controller: _currentPasswordController,
                          obscureText: _obscureCurrentPassword,
                          textInputAction: TextInputAction.next,
                          validator: _requiredValidator,
                          icon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscureCurrentPassword =
                                    !_obscureCurrentPassword;
                              });
                            },
                            icon: Icon(
                              _obscureCurrentPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        InputFields(
                          label: 'Nouveau mot de passe',
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          validator: _passwordValidator,
                          icon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        InputFields(
                          label: 'Confirmation du mot de passe',
                          controller: _passwordConfirmationController,
                          obscureText: _obscurePasswordConfirmation,
                          textInputAction: TextInputAction.done,
                          validator: _passwordConfirmationValidator,
                          icon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePasswordConfirmation =
                                    !_obscurePasswordConfirmation;
                              });
                            },
                            icon: Icon(
                              _obscurePasswordConfirmation
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: Buttons(
                            buttonLabel: 'Mettre a jour',
                            icon: Icons.save_outlined,
                            isLoading: _isSubmitting,
                            onPressed: _submit,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .updatePassword(
            currentPassword: _currentPasswordController.text.trim(),
            password: _passwordController.text.trim(),
            passwordConfirmation: _passwordConfirmationController.text.trim(),
          );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Votre mot de passe a ete mis a jour.')),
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
          content: Text('Impossible de mettre a jour votre mot de passe.'),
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

  String? _passwordValidator(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Ce champ est obligatoire.';
    }

    if (trimmed.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caracteres.';
    }

    if (trimmed == _currentPasswordController.text.trim()) {
      return 'Le nouveau mot de passe doit etre different de l ancien.';
    }

    return null;
  }

  String? _passwordConfirmationValidator(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Ce champ est obligatoire.';
    }

    if (trimmed != _passwordController.text.trim()) {
      return 'La confirmation du mot de passe ne correspond pas.';
    }

    return null;
  }
}
