import 'package:ehr_application/elements/ui_components/custom_datepicker_field.dart';
import 'package:ehr_application/elements/ui_components/custom_dropdown.dart';
import 'package:ehr_application/elements/ui_components/section_divider.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
        height: 243,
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
                          widget.onChanged(_selectedProviderType);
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
                          widget.onChanged(_selectedLocationType);
                          
                        },
                      );
                    },
                  ),
                ),
                SizedBox(
                  width: 20,
                ),
                /* Expanded(
                  child: DatePickerField(
                    labelText: 'Date Range',
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  ),
                ) */
              ],
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      CustomDropdownWidget(
                        items: favoriteOptions,
                        hintText: 'Favorite Filter',
                        onChanged: (value) {
                          setState(
                            () {
                              _selectedFavoriteType = value;
                              widget.onChanged(_selectedFavoriteType);
                            },
                          );
                        },
                      ),
                      Row(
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
                                Text('Default Filter')
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () {},
                                icon: SvgPicture.asset(
                                  'assets/icons/save.svg',
                                  width: 18,
                                  height: 18,
                                  colorFilter: ColorFilter.mode(
                                      Colors.black, BlendMode.srcIn),
                                ),
                              ),
                              SizedBox(
                                width: 8,
                              ),
                              IconButton(
                                color: Colors.redAccent,
                                onPressed: () {},
                                icon: SvgPicture.asset(
                                  'assets/icons/delete.svg',
                                  width: 18,
                                  height: 18,
                                  colorFilter: ColorFilter.mode(
                                      Colors.red.shade300, BlendMode.srcIn),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Container(
                            // optional
                            padding: const EdgeInsets.only(bottom: 1.0),
                            decoration: BoxDecoration(
                                border: Border(
                                    bottom: BorderSide(
                                        width: 1.0, color: Colors.black87))),
                            child: Text('Clear'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: FilledButton(
                    style: ButtonStyle(
                        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(
                            horizontal: 32, vertical: 20))),
                    onPressed: () {
                      if (widget.onApply != null) {
                        widget.onApply!(
                          SizedBox(
                            height: 30,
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
          ],
        ),
      ),
    );
  }
}
