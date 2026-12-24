import 'package:ehr_application/users/current_user.dart';
import 'package:ehr_application/users/user_preferences.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class ProfileSideSheet extends StatefulWidget {
  final String userName;
  final String userEmail;
  final String? profileImage;

  const ProfileSideSheet({
    super.key,
    required this.userName,
    required this.userEmail,
    this.profileImage,
  });

  @override
  State<ProfileSideSheet> createState() =>
      _ProfileSideSheetState();
}

class _ProfileSideSheetState extends State<ProfileSideSheet> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.userName,
    );

    _emailController = TextEditingController(
      text: widget.userEmail,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sheetWidth = MediaQuery.of(context).size.width.clamp(300.0, 480.0);

    return Material(
      color: Colors.white,
      child: SafeArea(
        child: SizedBox(
          width: sheetWidth,
          height: double.infinity,
          child: Column(
            children: [
              // HEADER
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.shade200,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'My Profile',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    IconButton(
                      tooltip: 'Close',
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.close,
                      ),
                    ),
                  ],
                ),
              ),

              // CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // PROFILE PHOTO
                      Center(
                        child: Column(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 55,
                                  backgroundColor:
                                      Colors.grey.shade200,
                                  backgroundImage:
                                      widget.profileImage != null
                                          ? AssetImage(
                                              widget.profileImage!,
                                            )
                                          : null,
                                  child:
                                      widget.profileImage == null
                                          ? Text(
                                              _getInitials(
                                                _nameController.text,
                                              ),
                                              style: const TextStyle(
                                                fontSize: 32,
                                                fontWeight:
                                                    FontWeight.w600,
                                              ),
                                            )
                                          : null,
                                ),

                                Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: Material(
                                    color: Colors.black,
                                    shape:
                                        const CircleBorder(),
                                    child: IconButton(
                                      tooltip:
                                          'Change photo',
                                      iconSize: 18,
                                      color: Colors.white,
                                      onPressed: () {
                                        _changeProfilePhoto();
                                      },
                                      icon: const Icon(
                                        IconsaxPlusLinear
                                            .camera,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                              height: 16,
                            ),

                            Text(
                              _nameController.text,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),

                            const SizedBox(
                              height: 4,
                            ),

                            Text(
                              _emailController.text,
                              style: TextStyle(
                                fontSize: 13,
                                color:
                                    Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 40,
                      ),

                      const Text(
                        'Personal Information',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      // NAME
                      TextFormField(
                        controller: _nameController,
                        onChanged: (_) {
                          setState(() {});
                        },
                        decoration: _inputDecoration(
                          label: 'Full Name',
                          icon:
                              IconsaxPlusLinear.user,
                        ),
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      // EMAIL
                      TextFormField(
                        controller: _emailController,
                        keyboardType:
                            TextInputType.emailAddress,
                        decoration: _inputDecoration(
                          label: 'Email Address',
                          icon:
                              IconsaxPlusLinear.sms,
                        ),
                      ),

                      const SizedBox(
                        height: 32,
                      ),

                      Divider(
                        color: Colors.grey.shade200,
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      const Text(
                        'Account',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(
                        height: 16,
                      ),

                      OutlinedButton.icon(
                        onPressed: () {
                          showDialog<void>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Change Password'),
                              content: const Text(
                                'Please contact your clinic administrator to update your account password.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(
                          IconsaxPlusLinear.lock,
                        ),
                        label: const Text(
                          'Change Password',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // FOOTER
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.grey.shade200,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Padding(
                          padding:
                              EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          child: Text('Cancel'),
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 12,
                    ),

                    Expanded(
                      child: FilledButton(
                        onPressed:
                            _isSaving
                                ? null
                                : _saveProfile,
                        child: Padding(
                          padding:
                              const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          child:
                              _isSaving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Save Changes',
                                    ),
                        ),
                      ),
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

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.black,
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) {
      return 'U';
    }

    final parts = name
        .trim()
        .split(' ')
        .where((item) => item.isNotEmpty)
        .toList();

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'
        .toUpperCase();
  }

  void _changeProfilePhoto() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile photo upload is not configured yet.'),
      ),
    );
  }

  Future<void> _saveProfile() async {
    final trimmedName = _nameController.text.trim();
    final trimmedEmail = _emailController.text.trim();

    if (trimmedName.isEmpty || !trimmedEmail.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid name and email address.'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    await RememberUserPrefs.updateStoredUserProfile(
      userName: trimmedName,
      userEmail: trimmedEmail,
    );

    if (Get.isRegistered<CurrentUser>()) {
      await Get.find<CurrentUser>().getUserInfo();
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile changes saved.'),
      ),
    );

    Navigator.pop(context);
  }
}

void showProfileSideSheet(
  BuildContext context, {
  required String userName,
  required String userEmail,
}) {
  showGeneralDialog(
    context: context,

    barrierDismissible: true,
    barrierLabel: 'Profile',

    barrierColor: Colors.black.withValues(
      alpha: 0.35,
    ),

    transitionDuration:
        const Duration(milliseconds: 250),

    pageBuilder: (
      context,
      animation,
      secondaryAnimation,
    ) {
      return Align(
        alignment: Alignment.centerRight,
        child: ProfileSideSheet(
          userName: userName,
          userEmail: userEmail,
          profileImage:
              'assets/images/avatar.png',
        ),
      );
    },

    transitionBuilder: (
      context,
      animation,
      secondaryAnimation,
      child,
    ) {
      final slideAnimation =
          Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ),
      );

      return SlideTransition(
        position: slideAnimation,
        child: child,
      );
    },
  );
}