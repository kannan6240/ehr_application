import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class CustomDropdownWidget extends StatefulWidget {
  final List<String> items;
  final String hintText;
  final String? initialValue;
  final void Function(String?) onChanged;
  final double borderRadius;

  const CustomDropdownWidget({
    super.key,
    required this.items,
    required this.hintText,
    this.initialValue,
    required this.onChanged,
    this.borderRadius = 12.0,
  });

  @override
  State<CustomDropdownWidget> createState() => _CustomDropdownWidgetState();
}

class _CustomDropdownWidgetState extends State<CustomDropdownWidget> {
  bool _isHovered = false;
  String? _selectedItem;

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (!_isHovered) {
          setState(() {
            _isHovered = true;
          });
        }
      },
      onExit: (_) {
        if (_isHovered) {
          setState(() {
            _isHovered = false;
          });
        }
      },
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.centerLeft,
        children: [
          CustomDropdown<String>.search(
            //controller: controller,
            items: widget.items,
            decoration: CustomDropdownDecoration(
              closedBorderRadius: BorderRadius.circular(widget.borderRadius),
              expandedBorderRadius: BorderRadius.circular(widget.borderRadius),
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
            closeDropDownOnClearFilterSearch: true,
            searchHintText: 'Search',
            hintText: widget.hintText,
            closedHeaderPadding: EdgeInsets.fromLTRB(16, 13, 12, 13),
            expandedHeaderPadding: EdgeInsets.fromLTRB(16, 13, 12, 13),
            initialItem: _selectedItem,
            onChanged: (newValue) {
              setState(() {
                _selectedItem = newValue;
              });
              widget.onChanged(newValue);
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
                    colors: [
                      Colors.transparent,
                      _isHovered ? Colors.grey.shade200 : Colors.grey.shade100,
                    ], // Top color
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
