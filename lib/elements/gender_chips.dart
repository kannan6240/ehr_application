import 'package:ehr_application/variables/colors.dart';
import 'package:flutter/material.dart';

class GenderChoiceChips extends StatefulWidget {
  const GenderChoiceChips({super.key});

  @override
  State<GenderChoiceChips> createState() => _GenderChoiceChipsState();
}

class _GenderChoiceChipsState extends State<GenderChoiceChips> {
  String? _selectedGender = 'Unknown'; // Default gender selection

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text('Choose Gender', style: textTheme.labelLarge),
        const SizedBox(height: 10.0),
        Wrap(
          spacing: 5.0,
          children: ['Male', 'Female', 'Unknown'].map((gender) {
            return ChoiceChip(
              label: Text(gender),
              selected: _selectedGender == gender,
              selectedColor: AppColor.primaryColor,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(color: _selectedGender == gender ? Colors.white : Colors.black, ),
              onSelected: (bool selected) {
                setState(() {
                  _selectedGender = selected ? gender : null;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
