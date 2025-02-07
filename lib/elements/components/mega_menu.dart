import 'package:ehr_application/elements/ui_components/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:ehr_application/elements/components/menu_data.dart';

class MegaMenuScreen extends StatefulWidget {
  final Function(Widget) onNavigate; // Callback for navigation

  const MegaMenuScreen({super.key, required this.onNavigate});

  @override
  MegaMenuScreenState createState() => MegaMenuScreenState();
}

class MegaMenuScreenState extends State<MegaMenuScreen> {
  // Current selected main menu index
  int _selectedMainMenuIndex = 0;

  // Data for main menu and corresponding submenus
  final List<String> mainMenuItems = [
    'EHR',
    'Communications',
    'Reports',
    'Settings',
  ];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.secondaryColor,
      body: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
        ),
        width: 900,
        height: 474,
        child: Row(
          children: [
            SizedBox(
              width: 250,
              child: ListView.builder(
                itemCount: mainMenuItems.length,
                itemBuilder: (context, index) {
                  return ListTileTheme(
                    selectedColor: AppColor.textColorDark,
                    selectedTileColor: Colors.white,
                    tileColor: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Material(
                        elevation: _selectedMainMenuIndex == index ? 3 : 0,
                        shadowColor: Colors.black54,
                        borderRadius: BorderRadius.circular(10),
                        child: ListTile(
                          isThreeLine: true,
                          title: Text(
                            mainMenuItems[index],
                            style: TextStyle(
                              fontSize: 14,
                              color: _selectedMainMenuIndex == index
                                  ? AppColor.textColorDark
                                  : AppColor.textColorGrey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          tileColor: _selectedMainMenuIndex == index
                              ? Colors.white
                              : AppColor.secondaryColor, // Default tile color
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          subtitle: Text(getMainMenuDescription(index)),
                          subtitleTextStyle: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            fontWeight: FontWeight.w300,
                            color: AppColor.textColorGrey,
                          ),
                          selected: _selectedMainMenuIndex == index,
                          hoverColor: Colors.white54,
                          onTap: () {
                            setState(() {
                              _selectedMainMenuIndex = index;
                            });
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: 10,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: GridView.builder(
                    padding: EdgeInsets.all(12),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // Maximum width of each grid item
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 0,
                      childAspectRatio:
                          4.5, // Change this value for different results
                    ),
                    itemCount: subMenuItems[_selectedMainMenuIndex].length,
                    itemBuilder: (context, index) {
                      if (index < subMenuItems[_selectedMainMenuIndex].length) {
                        final submenuItem =
                            subMenuItems[_selectedMainMenuIndex][index];
                        return Container(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextButton(
                            style: TextButton.styleFrom(
                              overlayColor: AppColor.brandColor,
                              padding: EdgeInsets.all(12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context);

                              // Dynamically get the selected item based on the index
                              final selectedItem =
                                  subMenuItems[_selectedMainMenuIndex][index];
                              AppState.of(context)!
                                  .updateTitle(selectedItem['title']);
                              if (selectedItem.containsKey('page') &&
                                  selectedItem['page'] != null) {
                                widget.onNavigate(selectedItem[
                                    'page']); // Navigate to the selected page
                              } else {
                                // Handle cases where 'page' is not defined
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        '${selectedItem['title']} page is not implemented yet.'),
                                  ),
                                );
                              }
                            },
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  submenuItem['icon']!,
                                  width: 28,
                                  height: 28,
                                  colorFilter: ColorFilter.mode(
                                      AppColor.menuIconColor, BlendMode.srcIn),
                                ),
                                SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    softWrap: true,
                                    overflow: TextOverflow.visible,
                                    submenuItem['title']!,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.textColorDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      } else {
                        // Return an empty container or handle the invalid index gracefully
                        return Container();
                      }
                    },
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
