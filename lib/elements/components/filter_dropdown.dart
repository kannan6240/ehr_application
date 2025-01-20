import 'package:ehr_application/elements/ui_components/custom_datepicker_field.dart';
import 'package:ehr_application/elements/ui_components/custom_dropdown.dart';
import 'package:ehr_application/elements/ui_components/section_divider.dart';
import 'package:ehr_application/variables/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax/iconsax.dart';
import 'package:popover/popover.dart';

class FilterDropdownButton extends StatelessWidget {
  final String label; // Button label
  final Widget icon; // Icon for the button
  final List<String> dropdownItems; // Items for the dropdown
  final String dropdownTitle; // Dropdown title
  final Function(String?) onItemSelected; // Callback when item selected
  final Function(Widget) onApply; // Action to navigate on Apply

  const FilterDropdownButton({
    super.key,
    required this.label,
    required this.icon,
    required this.dropdownItems,
    required this.dropdownTitle,
    required this.onItemSelected,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      label: Text(label),
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
      ),
      onPressed: () => showPopover(
        context: context,
        bodyBuilder: (context) => FilterDropdown(
          title: dropdownTitle,
          onChanged: onItemSelected,
          onApply: onApply,
        ),
        direction: PopoverDirection.bottom,
        width: 900,
        height: 250,
        transition: PopoverTransition.scale,
        transitionDuration: Duration(milliseconds: 150),
        backgroundColor: Colors.white,
        arrowHeight: 8,
        arrowWidth: 16,
        radius: 20,
        barrierColor: Colors.black45,
        shadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 50,
            offset: Offset(0, 30),
          ),
        ],
      ),
      icon: icon,
    );
  }
}

class FilterDropdown extends StatefulWidget {
  final String title; // Dropdown title
  final String? initialValue; // Default value
  final Function(String?) onChanged; // Callback when item is selected
  final Function(Widget)? onApply; // Action when 'Apply' is clicked

  const FilterDropdown({
    super.key,
    required this.title,
    required this.onChanged,
    this.initialValue,
    this.onApply,
  });

  @override
  State<FilterDropdown> createState() => _FilterDropdownState();
}

class _FilterDropdownState extends State<FilterDropdown> {
  String? _selectedItem;
  String? _selectedProviderType;
  String? _selectedLocationType;
  String? _selectedFavoriteType;

  bool isDefaultChecked = false;

  final List<String> providerOptions = [
    'Abhishek Kumar',
    'Anson Moise',
    'Thomas Scilaris',
    'Hossam Mohammed',
    'Jason Baynes',
    'Kirill Ilalov',
    'Vipul Patel',
  ];

  final List<String> locationOptions = [
    'HEASC @ 54 Dean',
    'Bronx Cabatu',
    'West New York',
    'Staten Island',
    'HEMA Astoria',
  ];

  final List<String> favoriteOptions = [
    'HEASC @ 54 Dean',
    'HEMA Astoria',
  ];

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionDivider(
              sectionTitle: widget.title,
            ),
            Row(
              children: [
                Expanded(
                  child: CustomDropdownWidget(
                    items: providerOptions,
                    hintText: 'Provider',
                    onChanged: (value) {
                      setState(
                        () {
                          _selectedProviderType = value;
                        },
                      );
                    },
                  ),
                ),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: CustomDropdownWidget(
                    items: locationOptions,
                    hintText: 'Location',
                    onChanged: (value) {
                      setState(
                        () {
                          _selectedLocationType = value;
                        },
                      );
                    },
                  ),
                ),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: DatePickerField(
                    labelText: 'Date Range',
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  ),
                )
              ],
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: CustomDropdownWidget(
                    items: favoriteOptions,
                    hintText: 'Favorite Filter',
                    onChanged: (value) {
                      setState(
                        () {
                          _selectedFavoriteType = value;
                        },
                      );
                    },
                  ),
                ),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: Spacer(),
                ),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (widget.onApply != null) {
                        widget.onApply!(
                          Container(
                            child: Text('Selected: $_selectedItem'),
                          ),
                        );
                      }
                    },
                    child: Text('Apply Filter'),
                  ),
                ),
              ],
            ),
            SizedBox(
              width: 270,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    child: Row(
                      children: [
                        Checkbox(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6)),
                          side: BorderSide(
                              color: AppColor.tertiaryColor,
                              width: 2,
                              style: BorderStyle.solid),
                          value: isDefaultChecked,
                          onChanged: (bool? value) {
                            setState(() {
                              isDefaultChecked = value!;
                            });
                          },
                        ),
                        SizedBox(
                          width: 4,
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: SvgPicture.asset(
                            'assets/icons/save.svg',
                            width: 20,
                            height: 20,
                            colorFilter:
                                ColorFilter.mode(Colors.black, BlendMode.srcIn),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                      color: Colors.redAccent,
                      onPressed: () {},
                      icon: SvgPicture.asset(
                        'assets/icons/delete.svg',
                        width: 20,
                        height: 20,
                        colorFilter:
                            ColorFilter.mode(Colors.black, BlendMode.srcIn),
                      ))
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
