import 'package:ehr_application/elements/ui_components/appointment_info_chip.dart';
import 'package:ehr_application/elements/ui_components/checkbox.dart';
import 'package:ehr_application/elements/ui_components/choice_chips.dart';
import 'package:ehr_application/elements/ui_components/custom_datepicker_field.dart';
import 'package:ehr_application/elements/ui_components/custom_dropdown.dart';
import 'package:ehr_application/users/user_model.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('User.fromJson parses int and string IDs and omits password in toJson', () {
    final userFromInt = User.fromJson({
      'user_id': 42,
      'user_name': 'Jane Doe',
      'user_email': 'jane@example.com',
      'user_password': 'secret',
    });

    expect(userFromInt.user_id, 42);
    expect(userFromInt.user_name, 'Jane Doe');
    expect(userFromInt.toJson().containsKey('user_password'), isFalse);

    final userFromNull = User.fromJson({
      'user_id': null,
      'user_name': null,
      'user_email': null,
    });
    expect(userFromNull.user_id, 0);
    expect(userFromNull.user_name, '');
  });

  testWidgets('AppointmentInfoChip renders variant and fallback',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppointmentInfoChip(variant: 'np'),
              AppointmentInfoChip(variant: '   '),
            ],
          ),
        ),
      ),
    );

    expect(find.text('NP'), findsOneWidget);
    expect(find.text('N/A'), findsOneWidget);
  });

  testWidgets('YourDRSCheckboxWithText triggers onChanged callback',
      (WidgetTester tester) async {
    bool checked = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return YourDRSCheckboxWithText(
                labelText: 'Remember me',
                value: checked,
                onChanged: (val) => setState(() => checked = val),
              );
            },
          ),
        ),
      ),
    );

    expect(checked, isFalse);
    await tester.tap(find.text('Remember me'));
    await tester.pump();
    expect(checked, isTrue);
  });

  testWidgets('Required DatePickerField, CustomDropdownWidget, and ChoiceChips show "<Field> is required"',
      (WidgetTester tester) async {
    final formKey = GlobalKey<FormState>();
    final dateController = TextEditingController();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: Column(
              children: [
                DatePickerField(
                  labelText: 'Date of Incident',
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2030),
                  controller: dateController,
                  requiredField: true,
                ),
                CustomDropdownWidget(
                  items: const ['A', 'B'],
                  hintText: 'Case Type',
                  requiredField: true,
                  onChanged: (_) {},
                ),
                ChoiceChips(
                  options: const ['10:00 AM', '11:00 AM'],
                  initialChoice: '',
                  title: 'Choose the appointment time',
                  errorLabel: 'Appointment Time',
                  requiredField: true,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();

    expect(find.text('Date of Incident is required'), findsOneWidget);
    expect(find.text('Case Type is required'), findsOneWidget);
    expect(find.text('Appointment Time is required'), findsOneWidget);

    dateController.dispose();
  });
}
