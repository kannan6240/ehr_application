import 'package:flutter/material.dart';

class CaseTypeDropdown extends StatefulWidget {
  const CaseTypeDropdown({super.key});

  @override
  State<CaseTypeDropdown> createState() => _CaseTypeDropdownState();
}

class _CaseTypeDropdownState extends State<CaseTypeDropdown> {
  String? _selectedCaseType =
      'Workers Compensation'; // Default case type selection
  final List<String> caseTypeOptions = [
    'Workers Compensation',
    'Liability',
    'Auto Accident',
    'Group Health',
    'Surgery',
    'Other'
  ];

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DropdownButtonFormField<String>(
        value: _selectedCaseType ??
            caseTypeOptions[0], // Make sure this matches the value in the list
        decoration: InputDecoration(
          labelText: 'Case Type',
          border: OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blueAccent),
          ),
        ),
        onChanged: (String? newValue) {
          setState(() {
            _selectedCaseType = newValue;
          });
        },
        items: caseTypeOptions.map<DropdownMenuItem<String>>((String caseType) {
          return DropdownMenuItem<String>(
            value: caseType,
            child: Text(
              caseType,
              style: TextStyle(
                color:
                    _selectedCaseType == caseType ? Colors.white : Colors.black,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
