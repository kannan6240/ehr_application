import 'package:ehr_application/elements/dashboards/eas_body.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

void main() {
  runApp(EpisodeActivityStatement());
}

class EpisodeActivityStatement extends StatelessWidget {
  const EpisodeActivityStatement({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorSchemeSeed: AppColor.primaryColor,
        textTheme: GoogleFonts.dmSansTextTheme(Theme.of(context).textTheme),
      ),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: EASAppBar(),
        body: EASbody(),
      ),
    );
  }
}

class EASAppBar extends StatefulWidget implements PreferredSizeWidget {
  const EASAppBar({super.key});

  @override
  EASAppBarState createState() => EASAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(AppSize.headerHeight);
}

//HEADER
class EASAppBarState extends State<EASAppBar>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: AppSize.headerHeight,
      color: AppColor.primaryColor,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Row(
                spacing: AppSpacing.eight,
                children: [
                  IconButton(
                    color: Colors.white,
                    onPressed: () {},
                    icon: Icon(
                      IconsaxPlusLinear.arrow_left,
                    ),
                  ),
                  CircleAvatar(
                    backgroundImage:
                        AssetImage('assets/images/profile-image-10.jpg'),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Transform.translate(
                        offset: Offset(0, 2),
                        child: Text(
                          'Geory',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 1,
                            wordSpacing: 2,
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: Offset(0, -2),
                        child: Text(
                          'Male, 58 years',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
            Expanded(
              child: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey.shade400,
                dividerHeight: 0,
                tabs: [
                  Tab(text: 'Case Details'),
                  Tab(text: 'Demographics'),
                  Tab(text: 'Surgery'),
                  Tab(text: 'Documents'),
                  Tab(text: 'Case Notes'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
