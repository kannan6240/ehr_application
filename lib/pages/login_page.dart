import 'dart:convert';

import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/elements/ui_components/checkbox.dart';
import 'package:ehr_application/main.dart';
import 'package:ehr_application/users/user_model.dart';
import 'package:ehr_application/users/user_preferences.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:http/http.dart' as http;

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
  final _emailFocusNode = FocusNode();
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
    passwordController.dispose();
    super.dispose();
  }

  void updateIconState() {
    setState(() {});
  }

  loginUserNow() async {
    try {
      var res = await http.post(
        Uri.parse(API.login),
        /* headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        }, */
        body: {
          "user_email": emailController.text.trim(),
          "user_password": passwordController.text.trim(),
        },
      );

      if (res.statusCode == 200) {
        var resBodyOfLogin = jsonDecode(res.body);
        if (resBodyOfLogin['success'] == true) {
          Fluttertoast.showToast(
            msg: "Welcome back!",
            backgroundColor: AppColor.tertiaryColor,
            webBgColor: "linear-gradient(to right, #1B3F69, #1B3F69",
            textColor: Colors.white,
            timeInSecForIosWeb: 2,
          );
          User userInfo = User.fromJson(resBodyOfLogin["userData"]);

          // Save userInfo to local storage using Shared Preferences
          await RememberUserPrefs.saveRememberUser(userInfo);

          Future.delayed(Duration(milliseconds: 2000), () {
            Get.to(YourDrsScaffold(),
                routeName: 'dashboard', transition: Transition.noTransition);
          });
        } else {
          Fluttertoast.showToast(
            msg: "Something went wrong, try again.",
            backgroundColor: AppColor.tertiaryColor,
            webBgColor: "linear-gradient(to right, #1B3F69, #1B3F69",
            textColor: Colors.white,
            timeInSecForIosWeb: 2,
          );
        }
      } else {
        Fluttertoast.showToast(msg: "Server error: ${res.statusCode}");
      }
    } catch (errorMsg) {
      debugPrint("Error :: " + errorMsg.toString());
      Fluttertoast.showToast(msg: "Failed to connect to server.");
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
                    Container(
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
                          SizedBox(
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
                          SizedBox(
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
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter an email address';
                                      } else if (!value.contains('@')) {
                                        return 'Please enter a valid email address';
                                      } else {
                                        return null;
                                      }
                                    },
                                    onFieldSubmitted: (_) {
                                      FocusScope.of(context)
                                          .requestFocus(_passwordFocusNode);
                                    },
                                    decoration: InputDecoration(
                                      alignLabelWithHint: true,
                                      contentPadding: EdgeInsets.only(left: 16),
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
                                        borderSide: BorderSide(
                                          color: Colors.red,
                                        ),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          formBorderRadius,
                                        ),
                                        borderSide: BorderSide(
                                          color: Colors.red,
                                        ),
                                      ),
                                      fillColor: Colors.grey.shade100,
                                      filled: true,
                                      label: Text(
                                        'Email',
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ),
                                  Obx(
                                    () => TextFormField(
                                      obscureText: isObscure.value,
                                      controller: passwordController,
                                      validator: (value) => value == ""
                                          ? "Please enter your password"
                                          : null,
                                      onFieldSubmitted: (_) {
                                        if (formKey.currentState!.validate()) {
                                          loginUserNow();
                                        }
                                      },
                                      decoration: InputDecoration(
                                        suffixIcon: passwordController
                                                .text.isNotEmpty
                                            ? IconButton(
                                                icon: Icon(
                                                  isObscure.value
                                                      ? IconsaxPlusLinear.eye
                                                      : IconsaxPlusLinear
                                                          .eye_slash,
                                                ),
                                                onPressed: _togglePasswordView,
                                              )
                                            : null,
                                        alignLabelWithHint: true,
                                        contentPadding:
                                            EdgeInsets.only(left: 16),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                              formBorderRadius),
                                          borderSide: BorderSide(
                                              color: AppColor.formFieldColor),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                              formBorderRadius),
                                          borderSide: BorderSide(
                                            color: AppColor.brandColor,
                                          ),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            formBorderRadius,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.red,
                                          ),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            formBorderRadius,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.red,
                                          ),
                                        ),
                                        fillColor: Colors.grey.shade100,
                                        filled: true,
                                        label: Text(
                                          'Password',
                                          style: TextStyle(fontSize: 14),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      YourDRSCheckboxWithText(
                                          labelText: 'Remember me'),
                                      TextButton(
                                          onPressed: () {},
                                          child: Text('Forgot Password?'))
                                    ],
                                  ),
                                  FilledButton(
                                    style: ButtonStyle(
                                      fixedSize: WidgetStatePropertyAll(
                                          Size.fromWidth(450)),
                                      backgroundColor:
                                          WidgetStateProperty.resolveWith(
                                        (states) {
                                          if (states
                                              .contains(WidgetState.hovered)) {
                                            return AppColor.brandSecondaryColor;
                                          }
                                          return AppColor.primaryColor;
                                        },
                                      ),
                                      padding: WidgetStatePropertyAll(
                                        EdgeInsets.symmetric(
                                          horizontal: 48,
                                          vertical: 20,
                                        ),
                                      ),
                                    ),
                                    onPressed: () {
                                      if (formKey.currentState!.validate()) {
                                        loginUserNow();
                                      }
                                    },
                                    child: Text('Sign in'),
                                  ),
                                  SizedBox(
                                    height: 100,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    spacing: 20,
                                    children: [
                                      Text('Terms of Use'),
                                      Text('Privacy Policy'),
                                      Text('Cookies'),
                                      Text('Help Center'),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.formBorderRadius,
  });

  final double formBorderRadius;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  final TextEditingController _passwordController = TextEditingController();
  bool _isObscured = true;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_updateIconState);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_updateIconState);
    _passwordController.dispose();
    super.dispose();
  }

  void _updateIconState() {
    setState(() {});
  }

  void _togglePasswordView() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: _isObscured,
      controller: _passwordController,
      decoration: InputDecoration(
        suffixIcon: _passwordController.text.isNotEmpty
            ? IconButton(
                icon: Icon(
                  _isObscured
                      ? IconsaxPlusLinear.eye
                      : IconsaxPlusLinear.eye_slash,
                ),
                onPressed: _togglePasswordView,
              )
            : null,
        alignLabelWithHint: true,
        contentPadding: EdgeInsets.only(left: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.formBorderRadius),
          borderSide: BorderSide(color: AppColor.formFieldColor),
        ),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.formBorderRadius),
            borderSide: BorderSide(color: AppColor.brandColor)),
        fillColor: Colors.grey.shade100,
        filled: true,
        label: Text(
          'Password',
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}
