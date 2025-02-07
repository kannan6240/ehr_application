import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';

class ChoiceChips extends StatefulWidget {
  final List<String> options;
  final String? initialChoice;
  final String title;

  const ChoiceChips({
    super.key,
    required this.options,
    this.initialChoice,
    required this.title,
  });

  @override
  State<ChoiceChips> createState() => _ChoiceChipsState();
}

class _ChoiceChipsState extends State<ChoiceChips> {
  String? _selectedChoice;

  @override
  void initState() {
    super.initState();
    _selectedChoice = widget.initialChoice ?? widget.options[0]; // Default to the first option if no initial choice is provided
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(widget.title, style: textTheme.labelLarge),
        const SizedBox(height: 10.0),
        Wrap(runSpacing: 8,
          spacing: 8.0,
          children: widget.options.map((option) {
            return ChoiceChip(
              label: Text(option),
              selected: _selectedChoice == option,
              selectedColor: AppColor.primaryColor,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: _selectedChoice == option ? Colors.white : Colors.black,
              ),
              onSelected: (bool selected) {
                setState(() {
                  _selectedChoice = selected ? option : null;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}