
import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/formatters/masked_input_formatter.dart';

class InternationalCodeDropdown extends StatefulWidget {
  final String hintText;
  final String? initialValue;
  final void Function(String?)? onChanged;
  final double borderRadius;

  const InternationalCodeDropdown({
    super.key,
    required this.hintText,
    this.initialValue,
    this.onChanged,
    this.borderRadius = 12.0,
  });

  @override
  State<InternationalCodeDropdown> createState() =>
      _InternationalCodeDropdownState();
}

class _InternationalCodeDropdownState extends State<InternationalCodeDropdown> {
  String? _selectedItem;
  bool _isChecked = false;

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
    _selectedItem = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {

    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Country code dropdown
        SizedBox(
          width: 100,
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
                      borderSide: BorderSide(color: AppColor.brandColor)),
                  fillColor: Colors.grey.shade100,
                  filled: true,
                ),
                // Initial Value
                value: '+1 (USA)',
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
                    _selectedItem = newValue!;
                  });
                },
              ),
              /* CustomDropdown<String>(
                items: _countryCodes,
                decoration: CustomDropdownDecoration(
                  closedBorderRadius: BorderRadius.only(
                    topLeft: Radius.circular(widget.borderRadius),
                    bottomLeft: Radius.circular(widget.borderRadius),
                  ),
                  expandedBorderRadius: BorderRadius.only(
                    topLeft: Radius.circular(widget.borderRadius),
                    bottomLeft: Radius.circular(widget.borderRadius),
                    bottomRight: Radius.circular(widget.borderRadius),
                  ),
                  expandedShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                    ),
                  ],
                  closedFillColor: _isHovered
                      ? Colors.grey.shade200 // Hover color
                      : Colors.grey.shade100,
                  closedBorder: Border.fromBorderSide(
                    BorderSide(
                      color: AppColor.formFieldColor,
                      width: 1,
                    ),
                  ),
                  expandedBorder: Border.fromBorderSide(
                    BorderSide(
                      color: Colors.blue,
                      width: 1,
                    ),
                  ),
                  hintStyle: TextStyle(fontSize: 14),
                  headerStyle: TextStyle(fontSize: 14),
                  listItemStyle: TextStyle(fontSize: 14),
                  searchFieldDecoration: SearchFieldDecoration(
                    hintStyle: TextStyle(fontSize: 14),
                  ),
                ),
                closedHeaderPadding: EdgeInsets.fromLTRB(8, 13, 8, 13),
                expandedHeaderPadding: EdgeInsets.fromLTRB(8, 13, 8, 13),
                initialItem: _countryCodes.first,
                onChanged: (newValue) {
                  setState(() {
                    _selectedItem = newValue;
                  });
                  widget.onChanged?.call(newValue);
                },
              ), */
              // Floating Label
              Positioned(
                left: 12,
                top: _selectedItem == null || _selectedItem!.isEmpty
                    ? 18
                    : -8, // Adjust based on whether item is selected
                child: AnimatedOpacity(
                  opacity: _selectedItem == null || _selectedItem!.isEmpty
                      ? 0.0
                      : 1.0,
                  duration: Duration(milliseconds: 200),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.grey.shade100
                        ], // Top color
                        stops: [
                          0.5,
                          0.5
                        ], // Abrupt stop to make a sharp transition
                        begin: Alignment.topCenter, // Start from the top center
                        end: Alignment.bottomCenter, // End at the bottom center
                      ),
                      borderRadius:
                          BorderRadius.circular(8), // Optional: Rounded corners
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
          child: TextField(
            keyboardType: TextInputType.phone,
            //maxLength: 15,
            autocorrect: false,
            inputFormatters: [MaskedInputFormatter('(###) ###-####')],
            decoration: InputDecoration(
              suffix: SizedBox(
                width: 32,
                height: 10,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Checkbox(
                      value: _isChecked,
                      onChanged: (bool? value) {
                        setState(() {
                          _isChecked = value ?? false;
                        });
                      }),
                ),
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
