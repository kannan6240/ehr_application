import 'package:ehr_application/elements/ui_components/checkbox.dart';
import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/formatters/masked_input_formatter.dart';

class InternationalCodeDropdown extends StatefulWidget {
  final String hintText;
  final String? initialValue;
  final void Function(String?)? onChanged;
  final ValueChanged<String>? onNumberChanged;
  final double borderRadius;
  final TextEditingController controller;

  const InternationalCodeDropdown({
    super.key,
    required this.hintText,
    this.initialValue,
    this.onChanged,
    this.onNumberChanged,
    this.borderRadius = 12.0,
    required this.controller,
  });

  @override
  State<InternationalCodeDropdown> createState() => _InternationalCodeDropdownState();
}

class _InternationalCodeDropdownState extends State<InternationalCodeDropdown> {
  String? _selectedItem;

  final List<String> _countryCodes = [
    '+1 (USA)',
    '+44 (UK)',
    '+91 (IND)',
    '+81 (JPN)',
    '+61 (AUS)',
    // Add more international codes as needed
  ];

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.initialValue ?? _countryCodes.first;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Country code dropdown
        SizedBox(
          width: 120,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              DropdownButtonFormField(
                style: TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  alignLabelWithHint: true,
                  contentPadding: EdgeInsets.only(left: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(widget.borderRadius),
                      bottomLeft: Radius.circular(widget.borderRadius),
                    ),
                    borderSide: BorderSide(color: AppColor.formFieldColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(widget.borderRadius),
                      bottomLeft: Radius.circular(widget.borderRadius),
                    ),
                    borderSide: BorderSide(
                      color: AppColor.brandColor,
                    ),
                  ),
                  fillColor: Colors.grey.shade100,
                  filled: true,
                ),
                // Initial Value
                initialValue: _selectedItem,
                // Down Arrow Icon
                icon: const Icon(Icons.keyboard_arrow_down),
                // Array list of items
                items: _countryCodes.map((String items) {
                  return DropdownMenuItem(
                    value: items,
                    child: Text(items),
                  );
                }).toList(),
                // After selecting the desired option, it will
                // change button value to selected value
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedItem = newValue;
                  });
                  widget.onChanged?.call(newValue);
                },
              ),

              // Floating Label
              Positioned(
                left: 12,
                top: _selectedItem == null || _selectedItem!.isEmpty ? 18 : -8, // Adjust based on whether item is selected
                child: AnimatedOpacity(
                  opacity: _selectedItem == null || _selectedItem!.isEmpty ? 0.0 : 1.0,
                  duration: Duration(milliseconds: 200),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.grey.shade100], // Top color
                        stops: [0.5, 0.5], // Abrupt stop to make a sharp transition
                        begin: Alignment.topCenter, // Start from the top center
                        end: Alignment.bottomCenter, // End at the bottom center
                      ),
                      borderRadius: BorderRadius.circular(8), // Optional: Rounded corners
                    ),
                    child: Text(
                      'ISD Code',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Phone number text field
        Expanded(
          child: TextFormField(
            controller: widget.controller,
            onChanged: widget.onNumberChanged,
            keyboardType: TextInputType.phone,
            //maxLength: 15,
            autocorrect: false,
            inputFormatters: [MaskedInputFormatter('(###) ###-####')],
            decoration: InputDecoration(
              suffixIcon: const SizedBox(
                width: 40,
                height: 36,
                child: YourDRSCheckboxOnly(),
              ),
              labelText: widget.hintText,
              labelStyle: TextStyle(
                fontSize: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(widget.borderRadius),
                  bottomRight: Radius.circular(widget.borderRadius),
                ),
                borderSide: BorderSide(color: AppColor.formFieldColor),
              ),
              alignLabelWithHint: true,
              contentPadding: EdgeInsets.only(left: 16, top: 0),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(widget.borderRadius),
                    bottomRight: Radius.circular(widget.borderRadius),
                  ),
                  borderSide: BorderSide(color: AppColor.brandColor)),
              fillColor: Colors.grey.shade100,
              filled: true,
            ),
          ),
        ),
      ],
    );
  }
}
