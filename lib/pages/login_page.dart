import 'dart:convert';

import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/elements/ui_components/checkbox.dart';
import 'package:ehr_application/main.dart';
import 'package:ehr_application/users/user_model.dart';
import 'package:ehr_application/users/user_preferences.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:http/http.dart' as http;
import 'package:toastification/toastification.dart';

void main() {
  runApp(LoginPage());
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  var formKey = GlobalKey<FormState>();

  final _passwordFocusNode = FocusNode();

  var emailController = TextEditingController();
  var passwordController = TextEditingController();

  var isObscure = true.obs;

  @override
  void initState() {
    super.initState();

    passwordController.addListener(updateIconState);
  }

  void _togglePasswordView() {
    setState(() {
      isObscure.value = !isObscure.value;
    });
  }

  @override
  void dispose() {
    passwordController.removeListener(updateIconState);

    emailController.dispose();
    passwordController.dispose();
    _passwordFocusNode.dispose();

    super.dispose();
  }

  void updateIconState() {
    setState(() {});
  }

  Future<void> loginUserNow() async {
    try {
      var res = await http.post(
        Uri.parse(API.login),
        body: {
          "user_email": emailController.text.trim(),
          "user_password": passwordController.text.trim(),
        },
      );

      if (res.statusCode == 200) {
        var resBodyOfLogin = jsonDecode(res.body);

        if (resBodyOfLogin['success'] == true) {
          // Get logged-in user information
          User userInfo = User.fromJson(
            resBodyOfLogin["userData"],
          );

          // Save user information
          await RememberUserPrefs.storeUserInfo(userInfo);

          if (!mounted) return;

          // Welcome message with username
          toastification.show(
            context: context,
            type: ToastificationType.success,
            style: ToastificationStyle.flatColored,

            title: Text(
              "Welcome Back, ${userInfo.user_name}!",
            ),

            description: const Text(
              "Let's go to your Dashboard.",
            ),

            alignment: Alignment.topRight,
            autoCloseDuration: const Duration(seconds: 4),

            animationBuilder: (
              context,
              animation,
              alignment,
              child,
            ) {
              return ScaleTransition(
                scale: animation,
                child: child,
              );
            },

            boxShadow: highModeShadow,
            showProgressBar: true,
            applyBlurEffect: true,
          );

          Future.delayed(
            const Duration(milliseconds: 2000),
            () {
              if (!mounted) return;

              Get.to(
                () => YourDrsScaffold(),
                routeName: 'dashboard',
                transition: Transition.noTransition,
              );
            },
          );
        } else {
          if (!mounted) return;

          toastification.show(
            context: context,
            type: ToastificationType.warning,
            style: ToastificationStyle.flatColored,

            title: const Text(
              "Check your credentials.",
            ),

            description: const Text(
              "Either your email or Password is wrong.",
            ),

            alignment: Alignment.topRight,
            autoCloseDuration: const Duration(seconds: 4),

            animationBuilder: (
              context,
              animation,
              alignment,
              child,
            ) {
              return ScaleTransition(
                scale: animation,
                child: child,
              );
            },

            boxShadow: highModeShadow,
            showProgressBar: true,
          );
        }
      } else {
        if (!mounted) return;

        toastification.show(
          context: context,
          type: ToastificationType.error,
          style: ToastificationStyle.flatColored,

          title: const Text(
            "Server Error",
          ),

          description: Text(
            '${res.statusCode}',
          ),

          alignment: Alignment.topRight,
          autoCloseDuration: const Duration(seconds: 4),

          animationBuilder: (
            context,
            animation,
            alignment,
            child,
          ) {
            return ScaleTransition(
              scale: animation,
              child: child,
            );
          },

          boxShadow: highModeShadow,
          showProgressBar: true,
        );
      }
    } on http.ClientException catch (e) {
      debugPrint("Client Error: $e");

      if (!mounted) return;

      toastification.show(
        context: context,
        type: ToastificationType.error,
        style: ToastificationStyle.flatColored,

        title: const Text(
          "Network Error",
        ),

        description: const Text(
          "Unable to connect to the server. Please try again later.",
        ),

        alignment: Alignment.topRight,
        autoCloseDuration: const Duration(seconds: 4),

        animationBuilder: (
          context,
          animation,
          alignment,
          child,
        ) {
          return ScaleTransition(
            scale: animation,
            child: child,
          );
        },

        boxShadow: highModeShadow,
        showProgressBar: true,
      );
    } catch (e) {
      debugPrint("Unexpected Error: $e");

      if (!mounted) return;

      toastification.show(
        context: context,
        type: ToastificationType.error,
        style: ToastificationStyle.flatColored,

        title: const Text(
          "Error",
        ),

        description: const Text(
          "Something went wrong. Please try again.",
        ),

        alignment: Alignment.topRight,
        autoCloseDuration: const Duration(seconds: 4),

        animationBuilder: (
          context,
          animation,
          alignment,
          child,
        ) {
          return ScaleTransition(
            scale: animation,
            child: child,
          );
        },

        boxShadow: highModeShadow,
        showProgressBar: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double formBorderRadius = 12;

    return Scaffold(
      body: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width,
                      height: MediaQuery.of(context).size.height,
                      child: Image.asset(
                        'assets/images/login-page-image.webp',
                        fit: BoxFit.cover,
                      ),
                    )
                  ],
                ),
              ),

              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/images/yourdrs-logo.png',
                            width: 250,
                            color: AppColor.brandColor,
                            colorBlendMode: BlendMode.srcIn,
                          ),

                          const SizedBox(
                            height: 100,
                          ),

                          Text(
                            'Sign in to your account',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColor.primaryColor,
                            ),
                          ),

                          const SizedBox(
                            height: 24,
                          ),

                          SizedBox(
                            width: 450,
                            child: Form(
                              key: formKey,
                              child: Column(
                                spacing: 16,
                                children: [
                                  TextFormField(
                                    controller: emailController,

                                    autovalidateMode:
                                        AutovalidateMode.onUnfocus,

                                    validator: (value) {
                                      if (value == null ||
                                          value.isEmpty) {
                                        return 'Please enter an email address';
                                      } else if (!value.contains('@')) {
                                        return 'Please enter a valid email address';
                                      } else {
                                        return null;
                                      }
                                    },

                                    onFieldSubmitted: (_) {
                                      FocusScope.of(context).requestFocus(
                                        _passwordFocusNode,
                                      );
                                    },

                                    decoration: InputDecoration(
                                      alignLabelWithHint: true,

                                      contentPadding:
                                          const EdgeInsets.only(
                                        left: 16,
                                      ),

                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(
                                          formBorderRadius,
                                        ),
                                        borderSide: BorderSide(
                                          color: AppColor.formFieldColor,
                                        ),
                                      ),

                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(
                                          formBorderRadius,
                                        ),
                                        borderSide: BorderSide(
                                          color: AppColor.brandColor,
                                        ),
                                      ),

                                      errorBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(
                                          formBorderRadius,
                                        ),
                                        borderSide: const BorderSide(
                                          color: Colors.red,
                                        ),
                                      ),

                                      focusedErrorBorder:
                                          OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(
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
                                        style: TextStyle(
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),

                                  Obx(
                                    () => TextFormField(
                                      focusNode: _passwordFocusNode,

                                      obscureText: isObscure.value,

                                      controller:
                                          passwordController,

                                      validator: (value) =>
                                          value == ""
                                              ? "Please enter your password"
                                              : null,

                                      onFieldSubmitted: (_) {
                                        if (formKey.currentState!
                                            .validate()) {
                                          loginUserNow();
                                        }
                                      },

                                      decoration: InputDecoration(
                                        suffixIcon:
                                            passwordController
                                                    .text
                                                    .isNotEmpty
                                                ? IconButton(
                                                    icon: Icon(
                                                      isObscure.value
                                                          ? IconsaxPlusLinear
                                                              .eye
                                                          : IconsaxPlusLinear
                                                              .eye_slash,
                                                    ),
                                                    onPressed:
                                                        _togglePasswordView,
                                                  )
                                                : null,

                                        alignLabelWithHint: true,

                                        contentPadding:
                                            const EdgeInsets.only(
                                          left: 16,
                                        ),

                                        enabledBorder:
                                            OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(
                                            formBorderRadius,
                                          ),
                                          borderSide: BorderSide(
                                            color:
                                                AppColor.formFieldColor,
                                          ),
                                        ),

                                        focusedBorder:
                                            OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(
                                            formBorderRadius,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColor.brandColor,
                                          ),
                                        ),

                                        errorBorder:
                                            OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(
                                            formBorderRadius,
                                          ),
                                          borderSide:
                                              const BorderSide(
                                            color: Colors.red,
                                          ),
                                        ),

                                        focusedErrorBorder:
                                            OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(
                                            formBorderRadius,
                                          ),
                                          borderSide:
                                              const BorderSide(
                                            color: Colors.red,
                                          ),
                                        ),

                                        fillColor:
                                            Colors.grey.shade100,
                                        filled: true,

                                        label: const Text(
                                          'Password',
                                          style: TextStyle(
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment
                                            .spaceBetween,
                                    children: [
                                      YourDRSCheckboxWithText(
                                        labelText: 'Remember me',
                                      ),

                                      TextButton(
                                        onPressed: () {},
                                        child: const Text(
                                          'Forgot Password?',
                                        ),
                                      ),
                                    ],
                                  ),

                                  FilledButton(
                                    style: ButtonStyle(
                                      fixedSize:
                                          const WidgetStatePropertyAll(
                                        Size.fromWidth(450),
                                      ),

                                      backgroundColor:
                                          WidgetStateProperty
                                              .resolveWith(
                                        (states) {
                                          if (states.contains(
                                            WidgetState.hovered,
                                          )) {
                                            return AppColor
                                                .brandSecondaryColor;
                                          }

                                          return AppColor
                                              .primaryColor;
                                        },
                                      ),

                                      padding:
                                          const WidgetStatePropertyAll(
                                        EdgeInsets.symmetric(
                                          horizontal: 48,
                                          vertical: 20,
                                        ),
                                      ),
                                    ),

                                    onPressed: () {
                                      if (formKey.currentState!
                                          .validate()) {
                                        loginUserNow();
                                      }
                                    },

                                    child: const Text(
                                      'Sign in',
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 100,
                                  ),

                                  const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment
                                            .spaceBetween,
                                    children: [
                                      Text('Terms of Use'),
                                      Text('Privacy Policy'),
                                      Text('Cookies'),
                                      Text('Help Center'),
                                    ],
                                  ),
                                ],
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
        ],
      ),
    );
  }
}