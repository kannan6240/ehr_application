import 'package:ehr_application/elements/dashboards/eas_body.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ehr_application/api_connection/api_connection.dart';

class EpisodeActivityStatement extends StatefulWidget {
  const EpisodeActivityStatement({super.key});

  @override
  State<EpisodeActivityStatement> createState() => _EpisodeActivityStatementState();
}

class _EpisodeActivityStatementState extends State<EpisodeActivityStatement> {
  Map<String, dynamic>? appointment;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAppointment();
  }

  Future<void> _fetchAppointment() async {
    final id = Uri.base.queryParameters['id'];

    if (id == null) {
      setState(() {
        isLoading = false;
        errorMessage = 'No appointment ID found in URL.';
      });
      return;
    }

    try {
      final response = await http.get(Uri.parse('${API.patientAppointment}?id=$id'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          setState(() {
            appointment = data['appointment'];
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
            errorMessage = data['message'] ?? 'Appointment not found.';
          });
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'Server error: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load appointment: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (errorMessage != null) {
      return Scaffold(body: Center(child: Text(errorMessage!)));
    }

    return Scaffold(
      appBar: EASAppBar(appointment: appointment),
      body: EASbody(appointment: appointment),
    );
  }
}

class EASAppBar extends StatefulWidget implements PreferredSizeWidget {
  final Map<String, dynamic>? appointment;
  const EASAppBar({super.key, required this.appointment});

  @override
  EASAppBarState createState() => EASAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(AppSize.headerHeight);
}

//HEADER
class EASAppBarState extends State<EASAppBar> with SingleTickerProviderStateMixin {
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
    final patientName = '${widget.appointment?['patient_first_name'] ?? ''} ${widget.appointment?['patient_last_name'] ?? ''}'.trim();
    final gender = widget.appointment?['patient_gender'] ?? 'N/A';
    final dob = widget.appointment?['patient_dob'];
    final age = _calculateAge(dob);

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
                    backgroundImage: AssetImage('assets/images/profile-image-10.jpg'),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Transform.translate(
                        offset: Offset(0, 2),
                        child: Text(
                          patientName.isEmpty ? 'N/A' : patientName,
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
                          age != null ? '$gender, $age years' : gender,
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

  int? _calculateAge(String? dobString) {
    if (dobString == null) return null;
    final dob = DateTime.tryParse(dobString);
    if (dob == null) return null;
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }
}
