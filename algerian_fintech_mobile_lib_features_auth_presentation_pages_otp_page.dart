import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/selek_button.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({super.key, required this.phone});
  final String phone;

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final _controller = TextEditingController();
  Timer? _timer;
  int _countdown = 60;
  bool _canResend = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startCountdown() {
    setState(() {
      _countdown = 60;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown == 0) {
        t.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _countdown--);
      }
    });
  }

  void _resend() {
    context.read<AuthBloc>().add(AuthSendOtpRequested(widget.phone));
    _startCountdown();
  }

  void _onCompleted(String code) {
    setState(() => _errorText = null);
    context.read<AuthBloc>().add(
          AuthVerifyOtpRequested(phone: widget.phone, code: code),
        );
  }

  String get _maskedPhone {
    final digits = widget.phone.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.length >= 6) {
      return '+213 ${digits.substring(3, 5)} XX XX ${digits.substring(digits.length - 2)}';
    }
    return widget.phone;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          setState(() => _errorText = state.message);
          _controller.clear();
        }
        if (state is AuthAuthenticated) {
          // GoRouter redirect handles navigation — nothing to do here
        }
        if (state is AuthOtpSent) {
          // Resend confirmed
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Nouveau code envoyé'),
              backgroundColor: AppColors.surface2,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.bg,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
            onPressed: () => context.pop(),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                Text('Vérification', style: AppTypography.displayMd),
                const SizedBox(height: 10),
                RichText(
                  text: TextSpan(
                    style: AppTypography.bodyMd
                        .copyWith(color: AppColors.textSecond, height: 1.6),
                    children: [
                      const TextSpan(text: 'Entrez le code envoyé au\n'),
                      TextSpan(
                        text: _maskedPhone,
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // OTP field
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) => PinCodeTextField(
                    appContext: context,
                    length: 6,
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    animationType: AnimationType.fade,
                    autoFocus: true,
                    enabled: state is! AuthLoading,
                    onCompleted: _onCompleted,
                    onChanged: (_) {
                      if (_errorText != null) {
                        setState(() => _errorText = null);
                      }
                    },
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      borderRadius: BorderRadius.circular(14),
                      fieldHeight: 58,
                      fieldWidth: 46,
                      activeFillColor: AppColors.surface1,
                      inactiveFillColor: AppColors.surface1,
                      selectedFillColor: AppColors.surface2,
                      activeColor: AppColors.greenBorder,
                      inactiveColor: AppColors.border,
                      selectedColor: AppColors.green,
                      errorBorderColor: AppColors.redBorder,
                    ),
                    enableActiveFill: true,
                    errorAnimationController: null,
                    textStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    cursorColor: AppColors.green,
                  ),
                ),

                // Error message
                if (_errorText != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.red,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _errorText!,
                          style: AppTypography.bodySm
                              .copyWith(color: AppColors.red),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 28),

                // Resend / countdown
                Center(
                  child: _canResend
                      ? GestureDetector(
                          onTap: _resend,
                          child: Text(
                            'Renvoyer le code',
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : RichText(
                          text: TextSpan(
                            style: AppTypography.bodySm,
                            children: [
                              const TextSpan(text: 'Renvoyer le code dans '),
                              TextSpan(
                                text:
                                    '0:${_countdown.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  color: AppColors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),

                const Spacer(),

                // Loading indicator / confirm button
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    if (state is AuthLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(AppColors.green),
                          strokeWidth: 2,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
