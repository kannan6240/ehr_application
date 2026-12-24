import 'package:ehr_application/elements/ui_components/custom_dropdown.dart';
import 'package:ehr_application/elements/ui_components/section_divider.dart';
import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:popover/popover.dart';

class FilterDropdownButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final List<String> dropdownItems;
  final String dropdownTitle;

  final Function(
    String? provider,
    String? location,
    String? favorite,
  ) onApply;

  final VoidCallback onClear;

  const FilterDropdownButton({
    super.key,
    required this.label,
    required this.icon,
    required this.dropdownItems,
    required this.dropdownTitle,
    required this.onApply,
    required this.onClear,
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
        bodyBuilder: (context) => Material(
          type: MaterialType.transparency,
          child: FilterDropdown(
            title: dropdownTitle,
            locationItems: dropdownItems,
            onApply: onApply,
            onClear: onClear,
          ),
        ),
        direction: PopoverDirection.bottom,
        width: 900,
        height: 280,
        style: const PopoverStyle(
          transition: PopoverTransition.scale,
          transitionDuration: Duration(
            milliseconds: 150,
          ),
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
      ),
      icon: icon,
    );
  }
}

class FilterDropdown extends StatefulWidget {
  final String title;
  final List<String> locationItems;

  final Function(
    String? provider,
    String? location,
    String? favorite,
  ) onApply;

  final VoidCallback onClear;

  const FilterDropdown({
    super.key,
    required this.title,
    this.locationItems = const [],
    required this.onApply,
    required this.onClear,
  });

  @override
  State<FilterDropdown> createState() =>
      _FilterDropdownState();
}

class _FilterDropdownState
    extends State<FilterDropdown> {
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

  late final List<String> locationOptions = widget.locationItems.isNotEmpty
      ? widget.locationItems
      : [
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

  void _clearFilters() {
    setState(() {
      _selectedProviderType = null;
      _selectedLocationType = null;
      _selectedFavoriteType = null;
      isDefaultChecked = false;
    });

    widget.onClear();

    Navigator.pop(context);
  }

  void _applyFilters() {
    widget.onApply(
      _selectedProviderType,
      _selectedLocationType,
      _selectedFavoriteType,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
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
                      setState(() {
                        _selectedProviderType =
                            value;
                      });
                    },
                  ),
                ),

                const SizedBox(
                  width: 20,
                ),

                Expanded(
                  child: CustomDropdownWidget(
                    items: locationOptions,
                    hintText: 'Location',
                    onChanged: (value) {
                      setState(() {
                        _selectedLocationType =
                            value;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 20,
            ),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              crossAxisAlignment:
                  CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      CustomDropdownWidget(
                        items: favoriteOptions,
                        hintText:
                            'Favorite Filter',
                        onChanged: (value) {
                          setState(() {
                            _selectedFavoriteType =
                                value;
                          });
                        },
                      ),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,
                        children: [
                          SizedBox(
                            child: Row(
                              children: [
                                Checkbox(
                                  shape:
                                      RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      6,
                                    ),
                                  ),
                                  side: BorderSide(
                                    color: AppColor
                                        .tertiaryColor,
                                    width: 2,
                                    style:
                                        BorderStyle
                                            .solid,
                                  ),
                                  value:
                                      isDefaultChecked,
                                  onChanged:
                                      (bool? value) {
                                    setState(() {
                                      isDefaultChecked =
                                          value ??
                                              false;
                                    });
                                  },
                                ),

                                const SizedBox(
                                  width: 4,
                                ),

                                const Text(
                                  'Default Filter',
                                ),
                              ],
                            ),
                          ),

                          Row(
                            children: [
                              IconButton(
                                tooltip: 'Save Favorite Filter',
                                onPressed: () {
                                  final candidate =
                                      _selectedLocationType ?? _selectedProviderType;
                                  if (candidate != null &&
                                      candidate.isNotEmpty &&
                                      !favoriteOptions.contains(candidate)) {
                                    setState(() {
                                      favoriteOptions.add(candidate);
                                      _selectedFavoriteType = candidate;
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Saved "$candidate" to favorite filters.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon:
                                    SvgPicture.asset(
                                  'assets/icons/save.svg',
                                  width: 18,
                                  height: 18,
                                  colorFilter:
                                      const ColorFilter
                                          .mode(
                                    Colors.black,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                width: 8,
                              ),

                              IconButton(
                                tooltip: 'Delete Favorite Filter',
                                color:
                                    Colors.redAccent,
                                onPressed: () {
                                  if (_selectedFavoriteType != null &&
                                      favoriteOptions.contains(_selectedFavoriteType)) {
                                    final removed = _selectedFavoriteType!;
                                    setState(() {
                                      favoriteOptions.remove(removed);
                                      _selectedFavoriteType = null;
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Removed "$removed" from favorite filters.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon:
                                    SvgPicture.asset(
                                  'assets/icons/delete.svg',
                                  width: 18,
                                  height: 18,
                                  colorFilter:
                                      ColorFilter.mode(
                                    Colors
                                        .red.shade300,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  width: 20,
                ),

                Expanded(
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: _clearFilters,
                        child: Padding(
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            vertical: 10,
                          ),
                          child: Container(
                            padding:
                                const EdgeInsets
                                    .only(
                              bottom: 1,
                            ),
                            decoration:
                                const BoxDecoration(
                              border: Border(
                                bottom:
                                    BorderSide(
                                  width: 1,
                                  color:
                                      Colors.black87,
                                ),
                              ),
                            ),
                            child: const Text(
                              'Clear',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  width: 20,
                ),

                Expanded(
                  child: FilledButton(
                    style: const ButtonStyle(
                      padding:
                          WidgetStatePropertyAll(
                        EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 20,
                        ),
                      ),
                    ),
                    onPressed: _applyFilters,
                    child: const Text(
                      'Apply Filter',
                    ),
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