import 'package:ehr_application/elements/components/main_menu_button.dart';
import 'package:ehr_application/elements/components/page_header_title.dart';
import 'package:ehr_application/elements/ui_components/app_state.dart';
import 'package:ehr_application/elements/components/profile_side_sheet.dart';
import 'package:ehr_application/pages/home.dart';
import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ehr_application/users/user_preferences.dart';
import 'package:get/get.dart';

const List<String> list = <String>['HEMA', 'HEASC'];

class LocationDropdown extends StatefulWidget {
  const LocationDropdown({super.key});

  @override
  State<LocationDropdown> createState() => _LocationDropdownState();
}

class _LocationDropdownState extends State<LocationDropdown> {
  String dropdownValue = 'HEMA';

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      tooltip: 'Select Location',
      menuPadding: EdgeInsets.symmetric(vertical: 0),
      offset: Offset(40, 28),
      elevation: 8,
      onSelected: (int value) {
        setState(() {
          if (value == 1) {
            dropdownValue = 'HEMA';
          } else if (value == 2) {
            dropdownValue = 'HEASC';
          }
        });
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 1,
          child: Text('HEMA'),
        ),
        PopupMenuItem(
          value: 2,
          child: Text('HEASC'),
        ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          Text(
            dropdownValue,
            style: TextStyle(color: Colors.white),
          ),
          Icon(
            Icons.keyboard_arrow_down_outlined,
            size: 14,
            color: Colors.white,
          )
        ],
      ),
    );
  }
}

class YourDrsHeader extends StatelessWidget implements PreferredSizeWidget {
  const YourDrsHeader({
    super.key,
    required this.scaffoldKey,
    required this.onNavigate,
    this.mainIndex = 0,
    this.subIndex = 0,
  });

  final GlobalKey<ScaffoldState> scaffoldKey;
  final Function(Widget) onNavigate;

  final int mainIndex;
  final int subIndex;

// Method to show Mega Menu as a modal
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    String imageAsset;

    if (screenWidth < 1150) {
      imageAsset = 'assets/images/yourdrs-logo-only.png';
    } /* else if (screenWidth < 1200) {
      imageAsset = 'assets/images/medium_image.png';
    } */
    else {
      imageAsset = 'assets/images/yourdrs-logo.png';
    }

    return Container(
      width: double.infinity,
      height: AppSize.headerHeight,
      decoration: BoxDecoration(
        color: AppColor.primaryColor,
        /* boxShadow: const [
          BoxShadow(
            blurRadius: 20,
            color: Color(0x54000000),
            offset: Offset(0, 5),
          ),
        ], */
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(
              child: Row(
                children: [
                  MainMenuButton(
                    onNavigate: onNavigate,
                  ),
                  SizedBox(width: 20),
                  Animate(
                    effects: [
                      SlideEffect(
                          delay: Duration(milliseconds: 500),
                          duration: Duration(milliseconds: 300),
                          begin: Offset(.5, 0),
                          end: Offset(0, 0),
                          curve: Curves.easeInOutQuart),
                      FadeEffect(delay: Duration(milliseconds: 500), duration: Duration(milliseconds: 300), begin: 0, end: 1, curve: Curves.easeInOutQuart)
                    ],
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          AppState.of(context)!.updateTitle('');
                          onNavigate(YourDrsHome());
                        },
                        child: Image.asset(
                          imageAsset,
                          //width: 142,
                          height: 20,
                          fit: BoxFit.fitWidth,
                        ),
                      ),
                    ),
                  ),
                  const Flexible(child: PageHeaderTitle()),
                ],
              ),
            ),
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * .3,
                    height: 36,
                    child: TextSelectionTheme(
                      data: const TextSelectionThemeData(
                        cursorColor: Colors.white,
                        selectionColor: Color(0x66315278),
                        selectionHandleColor: Colors.white,
                      ),
                      child: SearchBar(
                        onSubmitted: (query) {
                          final q = query.trim();
                          if (q.isEmpty) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Searching for "$q"...'),
                            ),
                          );
                        },
                        leading: SvgPicture.asset(
                          'assets/icons/search.svg',
                          width: 14,
                          height: 14,
                          colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                        ),
                        side: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.focused)) {
                            return BorderSide(color: Color.fromARGB(124, 255, 255, 255), width: 4, strokeAlign: BorderSide.strokeAlignOutside);
                          }
                          if (states.contains(WidgetState.hovered)) {
                            return const BorderSide(color: Color(0xffD1D9E1), strokeAlign: BorderSide.strokeAlignOutside);
                          }
                          return const BorderSide(color: Color(0xff8D9FB4));
                        }),
                        backgroundColor: WidgetStateProperty.all(
                          Color(0xff5F7896),
                        ),
                        overlayColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.focused)) {
                            return Color(0xff315278);
                          }
                          return Color(0xff5F7896);
                        }),
                        textStyle: WidgetStateProperty.all(TextStyle(color: Colors.white, fontSize: 14)),
                        hintText: 'Search',
                        hintStyle: WidgetStateProperty.all(TextStyle(color: Colors.white)),
                        elevation: WidgetStateProperty.all(0),
                        padding: WidgetStateProperty.all(EdgeInsets.symmetric(
                          horizontal: 16,
                        )),
                      ),
                    ),
                  )
                ],
              ),
            ),
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      SizedBox(width: 63, child: LocationDropdown()),
                      SizedBox(
                        width: 16,
                      ),
                      IconButton(
                        /* icon: Icon(
                                Icons.style_outlined,
                                size: 20,
                              ), */
                        icon: SvgPicture.asset(
                          'assets/icons/tags.svg',
                          width: 18,
                          height: 18,
                          colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                        ),
                        color: Colors.white,
                        tooltip: 'Tags',
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No patient tags selected.'),
                            ),
                          );
                        },
                      ),
                      SizedBox(
                        width: 8,
                      ),
                      IconButton(
                        icon: SvgPicture.asset(
                          'assets/icons/notification.svg',
                          width: 18,
                          height: 18,
                          colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                        ),
                        color: Colors.white,
                        tooltip: 'Notifications',
                        onPressed: () {
                          scaffoldKey.currentState?.openEndDrawer();
                        },
                      ),
                      SizedBox(
                        width: 12,
                      ),
                      PopupMenuButton<int>(
                        offset: Offset(-8, 36),
                        tooltip: 'Profile Menu',
                        menuPadding: EdgeInsets.symmetric(
                          vertical: 0,
                        ),
                        elevation: 8,
                        icon: CircleAvatar(
                          radius: 16,
                          backgroundImage: AssetImage('assets/images/avatar.png'),
                        ),
                        onSelected: (int result) async {
                          // PROFILE
                          if (result == 1) {
                            final user = await RememberUserPrefs.readUserInfo();

                            if (user == null || !context.mounted) {
                              return;
                            }

                            showProfileSideSheet(
                              context,
                              userName: user.user_name,
                              userEmail: user.user_email,
                            );
                          }

                          // SETTINGS
                          else if (result == 2) {
                            if (!context.mounted) return;
                            showDialog<void>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Settings'),
                                content: const Text(
                                  'Workspace preferences and notifications are managed by your clinic administrator.',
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
                          }

                          // LOGOUT
                          else if (result == 3) {
                            showDialog(
                              context: context,
                              builder: (BuildContext dialogContext) {
                                return AlertDialog(
                                  title: const Text('Log out'),
                                  content: const Text(
                                    'Are you sure you want to log out?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(dialogContext).pop();
                                      },
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () async {
                                        Navigator.of(dialogContext).pop();

                                        await RememberUserPrefs.removeUserInfo();
                                        if (context.mounted) {
                                          AppState.of(context)?.updateTitle('');
                                        }

                                        Get.offAllNamed(
                                          '/login',
                                        );
                                      },
                                      child: const Text('Log out'),
                                    ),
                                  ],
                                );
                              },
                            );
                          }
                        },
                        itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
                          PopupMenuItem<int>(
                            value: 1,
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/icons/circle-user.svg',
                                  width: 14,
                                  height: 14,
                                  colorFilter: ColorFilter.mode(Color(0xff0C0C0C), BlendMode.srcIn),
                                ),
                                SizedBox(
                                  width: 8,
                                ),
                                Text('Profile'),
                              ],
                            ),
                          ),
                          PopupMenuItem<int>(
                            value: 2,
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/icons/settings.svg',
                                  width: 14,
                                  height: 14,
                                  colorFilter: ColorFilter.mode(Color(0xff0C0C0C), BlendMode.srcIn),
                                ),
                                SizedBox(
                                  width: 8,
                                ),
                                Text('Settings'),
                              ],
                            ),
                          ),
                          PopupMenuItem<int>(
                            value: 3,
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/icons/exit.svg',
                                  width: 14,
                                  height: 14,
                                  colorFilter: ColorFilter.mode(Color(0xff0C0C0C), BlendMode.srcIn),
                                ),
                                SizedBox(
                                  width: 8,
                                ),
                                Text('Log out'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(AppSize.headerHeight);
}
