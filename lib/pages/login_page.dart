import 'dart:convert';

import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/elements/ui_components/app_state.dart';
import 'package:ehr_application/elements/ui_components/checkbox.dart';
import 'package:ehr_application/users/user_model.dart';
import 'package:ehr_application/users/user_preferences.dart';
import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:toastification/toastification.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordFocusNode = FocusNode();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isObscure = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  static final _emailRegex = RegExp(
    r'^[\w\.\+\-]+@[\w\-]+\.[a-zA-Z]{2,}$',
  );

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _togglePasswordView() {
    setState(() {
      _isObscure = !_isObscure;
    });
  }

  void _submitForm() {
    if (_isLoading) return;
    if (_formKey.currentState?.validate() ?? false) {
      loginUserNow();
    }
  }

  void _showToast({
    required ToastificationType type,
    required String title,
    required String description,
    bool applyBlur = false,
  }) {
    toastification.show(
      context: context,
      type: type,
      style: ToastificationStyle.flatColored,
      title: Text(title),
      description: Text(description),
      alignment: Alignment.topRight,
      autoCloseDuration: const Duration(seconds: 4),
      animationBuilder: (context, animation, alignment, child) {
        return ScaleTransition(
          scale: animation,
          child: child,
        );
      },
      boxShadow: highModeShadow,
      showProgressBar: true,
      applyBlurEffect: applyBlur,
    );
  }

  void _showForgotPasswordDialog() {
    final resetEmailController = TextEditingController(
      text: _emailController.text.trim(),
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset Password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter your account email or contact your clinic administrator to reset your password.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: resetEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final email = resetEmailController.text.trim();
                Navigator.of(dialogContext).pop();
                if (!mounted) return;
                _showToast(
                  type: email.isNotEmpty
                      ? ToastificationType.info
                      : ToastificationType.warning,
                  title: 'Password Reset',
                  description: email.isNotEmpty
                      ? 'Please contact your administrator to reset access for $email.'
                      : 'Please enter a valid email address.',
                );
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    ).whenComplete(resetEmailController.dispose);
  }

  Future<void> loginUserNow() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final res = await http.post(
        Uri.parse(API.login),
        body: {
          "user_email": _emailController.text.trim(),
          "user_password": _passwordController.text.trim(),
        },
      );

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is! Map) {
          throw const FormatException('Invalid login response format');
        }
        final resBodyOfLogin = Map<String, dynamic>.from(decoded);

        if (resBodyOfLogin['success'] == true &&
            resBodyOfLogin['userData'] is Map) {
          final userInfo = User.fromJson(
            Map<String, dynamic>.from(resBodyOfLogin["userData"] as Map),
          );

          await RememberUserPrefs.storeUserInfo(
            userInfo,
            rememberMe: _rememberMe,
          );

          if (!mounted) return;

          _showToast(
            type: ToastificationType.success,
            title: "Welcome Back, ${userInfo.user_name}!",
            description: "Let's go to your Dashboard.",
            applyBlur: true,
          );

          Future.delayed(
            const Duration(milliseconds: 1200),
            () {
              if (!mounted) return;
              AppState.of(context)?.updateTitle('');
              Get.offAllNamed('/dashboard');
            },
          );
          return;
        } else {
          if (!mounted) return;
          _showToast(
            type: ToastificationType.warning,
            title: "Check your credentials.",
            description: "Either your email or password is wrong.",
          );
        }
      } else {
        if (!mounted) return;
        _showToast(
          type: ToastificationType.error,
          title: "Server Error",
          description: '${res.statusCode}',
        );
      }
    } on http.ClientException catch (e) {
      debugPrint("Client Error: $e");
      if (!mounted) return;
      _showToast(
        type: ToastificationType.error,
        title: "Network Error",
        description: "Unable to connect to the server. Please try again later.",
      );
    } catch (e) {
      debugPrint("Unexpected Error: $e");
      if (!mounted) return;
      _showToast(
        type: ToastificationType.error,
        title: "Error",
        description: "Something went wrong. Please try again.",
      );
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showFooterInfoDialog(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterLink(String label, String message) {
    return TextButton(
      onPressed: () => _showFooterInfoDialog(label, message),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double formBorderRadius = 12;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool showHeroImage = constraints.maxWidth >= 900;

          return Row(
            children: [
              if (showHeroImage)
                Expanded(
                  flex: 3,
                  child: SizedBox.expand(
                    child: Image.asset(
                      'assets/images/login-page-image.webp',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              Expanded(
                flex: 2,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 32,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 450),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/yourdrs-logo.png',
                            width: 250,
                            color: AppColor.brandColor,
                            colorBlendMode: BlendMode.srcIn,
                          ),
                          const SizedBox(height: 56),
                          Text(
                            'Sign in to your account',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColor.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Form(
                            key: _formKey,
                            child: Column(
                              spacing: 16,
                              children: [
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  autovalidateMode: AutovalidateMode.onUnfocus,
                                  validator: (value) {
                                    final email = value?.trim() ?? '';
                                    if (email.isEmpty) {
                                      return 'Please enter an email address';
                                    }
                                    if (!_emailRegex.hasMatch(email)) {
                                      return 'Please enter a valid email address';
                                    }
                                    return null;
                                  },
                                  onFieldSubmitted: (_) {
                                    FocusScope.of(context).requestFocus(
                                      _passwordFocusNode,
                                    );
                                  },
                                  decoration: InputDecoration(
                                    alignLabelWithHint: true,
                                    contentPadding:
                                        const EdgeInsets.only(left: 16),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        formBorderRadius,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColor.formFieldColor,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        formBorderRadius,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColor.brandColor,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        formBorderRadius,
                                      ),
                                      borderSide: const BorderSide(
                                        color: Colors.red,
                                      ),
                                    ),
                                    focusedErrorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        formBorderRadius,
                                      ),
                                      borderSide: const BorderSide(
                                        color: Colors.red,
                                      ),
                                    ),
                                    fillColor: Colors.grey.shade100,
                                    filled: true,
                                    label: const Text(
                                      'Email',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ),
                                ValueListenableBuilder<TextEditingValue>(
                                  valueListenable: _passwordController,
                                  builder: (context, value, _) {
                                    return TextFormField(
                                      focusNode: _passwordFocusNode,
                                      obscureText: _isObscure,
                                      controller: _passwordController,
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) {
                                          return 'Please enter your password';
                                        }
                                        return null;
                                      },
                                      onFieldSubmitted: (_) => _submitForm(),
                                      decoration: InputDecoration(
                                        suffixIcon: value.text.isNotEmpty
                                            ? IconButton(
                                                icon: Icon(
                                                  _isObscure
                                                      ? IconsaxPlusLinear.eye
                                                      : IconsaxPlusLinear
                                                          .eye_slash,
                                                ),
                                                onPressed: _togglePasswordView,
                                              )
                                            : null,
                                        alignLabelWithHint: true,
                                        contentPadding:
                                            const EdgeInsets.only(left: 16),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            formBorderRadius,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColor.formFieldColor,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            formBorderRadius,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColor.brandColor,
                                          ),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            formBorderRadius,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Colors.red,
                                          ),
                                        ),
                                        focusedErrorBorder:
                                            OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            formBorderRadius,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Colors.red,
                                          ),
                                        ),
                                        fillColor: Colors.grey.shade100,
                                        filled: true,
                                        label: const Text(
                                          'Password',
                                          style: TextStyle(fontSize: 14),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    YourDRSCheckboxWithText(
                                      labelText: 'Remember me',
                                      value: _rememberMe,
                                      onChanged: (checked) {
                                        setState(() {
                                          _rememberMe = checked;
                                        });
                                      },
                                    ),
                                    TextButton(
                                      onPressed: _showForgotPasswordDialog,
                                      child: const Text('Forgot Password?'),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    style: ButtonStyle(
                                      backgroundColor:
                                          WidgetStateProperty.resolveWith(
                                        (states) {
                                          if (states.contains(
                                            WidgetState.hovered,
                                          )) {
                                            return AppColor.brandSecondaryColor;
                                          }
                                          return AppColor.primaryColor;
                                        },
                                      ),
                                      padding: const WidgetStatePropertyAll(
                                        EdgeInsets.symmetric(
                                          horizontal: 48,
                                          vertical: 20,
                                        ),
                                      ),
                                    ),
                                    onPressed: _isLoading ? null : _submitForm,
                                    child: _isLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text('Sign in'),
                                  ),
                                ),
                                const SizedBox(height: 48),
                                SizedBox(
                                  width: double.infinity,
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    spacing: 16,
                                    runSpacing: 8,
                                    children: [
                                      _buildFooterLink(
                                        'Terms of Use',
                                        'Access to YourDrs EHR is restricted to authorized healthcare personnel.',
                                      ),
                                      _buildFooterLink(
                                        'Privacy Policy',
                                        'Patient and user records are handled in accordance with clinic privacy policies.',
                                      ),
                                      _buildFooterLink(
                                        'Cookies',
                                        'Local storage is only used when "Remember me" is enabled.',
                                      ),
                                      _buildFooterLink(
                                        'Help Center',
                                        'Contact your clinic IT administrator for login or account support.',
                                      ),
                                    ],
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
            ],
          );
        },
      ),
    );
  }
}
