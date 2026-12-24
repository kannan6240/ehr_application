import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class ChoiceChips extends StatefulWidget {
  final List<String> options;
  final String initialChoice;
  final String title;
  final ValueChanged<String> onSelected;
  final bool requiredField;
  final String? errorLabel;

  const ChoiceChips({
    super.key,
    required this.options,
    required this.initialChoice,
    required this.title,
    required this.onSelected,
    this.requiredField = false,
    this.errorLabel,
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

    return FormField<String>(
      initialValue: selectedChoice,
      validator: widget.requiredField
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return '${widget.errorLabel ?? widget.title} is required';
              }
              return null;
            }
          : null,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            RichText(
              text: TextSpan(
                text: widget.title,
                style: textTheme.labelLarge?.copyWith(
                      color: AppColor.textColorDark,
                    ) ??
                    const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColor.textColorDark,
                    ),
                children: widget.requiredField
                    ? const [
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: Colors.red),
                        ),
                      ]
                    : [],
              ),
            ),
            const SizedBox(height: 10.0),
            Wrap(
              runSpacing: 8,
              spacing: 8.0,
              children: widget.options.map((option) {
                return ChoiceChip(
                  label: Text(option),
                  selected: selectedChoice == option,
                  selectedColor: AppColor.primaryColor,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color:
                        selectedChoice == option ? Colors.white : Colors.black,
                  ),
                  onSelected: (bool selected) {
                    setState(() {
                      selectedChoice = selected ? option : widget.initialChoice;
                    });
                    field.didChange(selectedChoice);
                    widget.onSelected(selectedChoice);
                  },
                );
              }).toList(),
            ),
            if (field.hasError && field.errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  field.errorText!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  String get selectedValue => selectedChoice;
}
