import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/selek_button.dart';
import '../../../../shared/widgets/selek_text_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
          AuthSendOtpRequested(_phoneController.text.trim()),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpSent) {
          context.push('/auth/otp', extra: state.phone);
        }
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.red,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 56),

                  // Brand
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Text(
                            'S',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text('SELEKCash', style: AppTypography.headingMd),
                    ],
                  ),

                  const SizedBox(height: 40),

                  Text('Bon retour 👋', style: AppTypography.displayMd),
                  const SizedBox(height: 6),
                  Text(
                    'Connectez-vous à votre portefeuille',
                    style: AppTypography.bodyMd
                        .copyWith(color: AppColors.textSecond),
                  ),

                  const SizedBox(height: 36),

                  // Phone field with +213 prefix
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TÉLÉPHONE', style: AppTypography.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        style: AppTypography.bodyLg,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Champ requis';
                          if (v.length < 9) return 'Numéro incomplet';
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: '0XX XX XX XX',
                          hintStyle: AppTypography.bodyLg
                              .copyWith(color: AppColors.textDim),
                          prefixIcon: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 16),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '+213',
                                  style: AppTypography.bodyLg.copyWith(
                                    color: AppColors.textSecond,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  width: 1,
                                  height: 20,
                                  color: AppColors.border,
                                ),
                              ],
                            ),
                          ),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 0),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Submit
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) => SelekButton(
                      label: 'Envoyer le code',
                      isLoading: state is AuthLoading,
                      onPressed: _submit,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Divider
                  Row(
                    children: [
                      const Expanded(child: Divider(color: AppColors.border)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'ou',
                          style: AppTypography.bodySm,
                        ),
                      ),
                      const Expanded(child: Divider(color: AppColors.border)),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Biometric (placeholder)
                  SelekButton(
                    label: 'Connexion biométrique',
                    variant: SelekButtonVariant.ghost,
                    leadingIcon: const Icon(
                      Icons.fingerprint,
                      color: AppColors.green,
                      size: 20,
                    ),
                    onPressed: () {}, // TODO: local_auth
                  ),

                  const SizedBox(height: 32),

                  // Sign-up link
                  Center(
                    child: RichText(
                      text: TextSpan(
                        style: AppTypography.bodyMd
                            .copyWith(color: AppColors.textSecond),
                        children: [
                          const TextSpan(text: 'Pas encore de compte ? '),
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () => context.push('/auth/login'),
                              child: Text(
                                'Créer un compte',
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
