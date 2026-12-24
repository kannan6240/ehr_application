import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class ChoiceChips extends StatefulWidget {
  final List<String> options;
  final String initialChoice;
  final String title;
  final ValueChanged<String> onSelected;

  const ChoiceChips({
    super.key,
    required this.options,
    required this.initialChoice,
    required this.title,
    required this.onSelected
  });

  @override
  State<ChoiceChips> createState() => _ChoiceChipsState();
}

class _ChoiceChipsState extends State<ChoiceChips> {
  late String selectedChoice;

  @override
  void initState() {
    super.initState();
    selectedChoice = widget.initialChoice;
  }

  @override
  void didUpdateWidget(covariant ChoiceChips oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialChoice != widget.initialChoice) {
      selectedChoice = widget.initialChoice;
    }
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
              selected: selectedChoice == option,
              selectedColor: AppColor.primaryColor,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: selectedChoice == option ? Colors.white : Colors.black,
              ),
              onSelected: (bool selected) {
                setState(() {
                  selectedChoice = selected ? option : widget.initialChoice;
                });
                widget.onSelected(selectedChoice);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
  String get selectedValue => selectedChoice;
}