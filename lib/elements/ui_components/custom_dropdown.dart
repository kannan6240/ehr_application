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
  final bool requiredField;
  final String? Function(String?)? validator;

  const CustomDropdownWidget({
    super.key,
    required this.items,
    required this.hintText,
    this.initialValue,
    required this.onChanged,
    this.borderRadius = 12.0,
    this.requiredField = false,
    this.validator,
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
    final effectiveHint =
        widget.requiredField ? '${widget.hintText} *' : widget.hintText;

    return FormField<String>(
      initialValue: _selectedItem,
      validator: widget.validator ??
          (widget.requiredField
              ? (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '${widget.hintText} is required';
                  }
                  return null;
                }
              : null),
      builder: (field) {
        final borderColor =
            field.hasError ? Colors.red : AppColor.formFieldColor;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            MouseRegion(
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
                    items: widget.items,
                    decoration: CustomDropdownDecoration(
                      closedBorderRadius:
                          BorderRadius.circular(widget.borderRadius),
                      expandedBorderRadius:
                          BorderRadius.circular(widget.borderRadius),
                      expandedShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 20,
                        ),
                      ],
                      closedFillColor: _isHovered
                          ? Colors.grey.shade200
                          : Colors.grey.shade100,
                      closedBorder: Border.fromBorderSide(
                        BorderSide(
                          color: borderColor,
                          width: 1,
                        ),
                      ),
                      expandedBorder: const Border.fromBorderSide(
                        BorderSide(
                          color: AppColor.brandColor,
                          width: 1,
                        ),
                      ),
                      hintStyle: const TextStyle(fontSize: 14),
                      headerStyle: const TextStyle(fontSize: 14),
                      listItemStyle: const TextStyle(fontSize: 14),
                      searchFieldDecoration: const SearchFieldDecoration(
                        hintStyle: TextStyle(fontSize: 14),
                      ),
                    ),
                    closeDropDownOnClearFilterSearch: true,
                    searchHintText: 'Search',
                    hintText: effectiveHint,
                    closedHeaderPadding:
                        const EdgeInsets.fromLTRB(16, 13, 12, 13),
                    expandedHeaderPadding:
                        const EdgeInsets.fromLTRB(16, 13, 12, 13),
                    initialItem: _selectedItem,
                    onChanged: (newValue) {
                      setState(() {
                        _selectedItem = newValue;
                      });
                      field.didChange(newValue);
                      widget.onChanged(newValue);
                    },
                  ),
                  Positioned(
                    left: 12,
                    top: _selectedItem == null || _selectedItem!.isEmpty
                        ? 18
                        : -8,
                    child: AnimatedOpacity(
                      opacity: _selectedItem == null || _selectedItem!.isEmpty
                          ? 0.0
                          : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              _isHovered
                                  ? Colors.grey.shade200
                                  : Colors.grey.shade100,
                            ],
                            stops: const [0.5, 0.5],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: RichText(
                          text: TextSpan(
                            text: widget.hintText,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontFamily: 'DMSans',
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
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (field.hasError && field.errorText != null)
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 6),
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
}
