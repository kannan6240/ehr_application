import 'package:ehr_application/variables/colors.dart';
import 'package:flutter/material.dart';


import 'package:animated_custom_dropdown/custom_dropdown.dart';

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
  State<InternationalCodeDropdown> createState() => _InternationalCodeDropdownState();
}

class _InternationalCodeDropdownState extends State<InternationalCodeDropdown> {
  bool _isHovered = false;
  String? _selectedItem;

  final List<String> _countryCodes = [
    '+1 (USA)',
    '+44 (UK)',
    '+91 (India)',
    '+81 (Japan)',
    '+61 (Australia)',
    // Add more international codes as needed
  ];

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onHover: (_) => setState(() {
        _isHovered = true;
      }),
      onExit: (_) => setState(() {
        _isHovered = false;
      }),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.centerLeft,
        children: [
          CustomDropdown<String>(
            items: _countryCodes,
            decoration: CustomDropdownDecoration(
              closedBorderRadius: BorderRadius.only(topLeft: Radius.circular(widget.borderRadius), bottomLeft: Radius.circular(widget.borderRadius)),
              expandedBorderRadius: BorderRadius.only(topLeft: Radius.circular(widget.borderRadius), bottomLeft: Radius.circular(widget.borderRadius), bottomRight: Radius.circular(widget.borderRadius),),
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
            //closeDropDownOnClearFilterSearch: true,
            //searchHintText: 'Search',
            hintText: widget.hintText,
            closedHeaderPadding: EdgeInsets.fromLTRB(16, 13, 12, 13),
            expandedHeaderPadding: EdgeInsets.fromLTRB(16, 13, 12, 13),
            initialItem: _selectedItem,
            onChanged: (newValue) {
              setState(() {
                _selectedItem = newValue;
              });
              widget.onChanged?.call(newValue);
            },
          ),
          // Floating Label
          Positioned(
            left: 12,
            top: _selectedItem == null || _selectedItem!.isEmpty
                ? 18
                : -8, // Adjust based on whether item is selected
            child: AnimatedOpacity(
              opacity:
                  _selectedItem == null || _selectedItem!.isEmpty ? 0.0 : 1.0,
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
                  borderRadius:
                      BorderRadius.circular(8), // Optional: Rounded corners
                ),
                child: Text(
                  widget.hintText,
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
    );
  }
}
