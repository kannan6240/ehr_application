import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class DatePickerField extends StatefulWidget {
  final String labelText;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool requiredField;
  final TextEditingController controller;

  const DatePickerField({
    super.key,
    required this.labelText,
    required this.firstDate,
    required this.lastDate,
    required this.controller,
    this.requiredField = false,
  });

  @override
  DatePickerFieldState createState() => DatePickerFieldState();
}

class DatePickerFieldState extends State<DatePickerField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _controller.text = ''; // Make the field initially empty
  }

   TextEditingController get controller => _controller; // Add this getter

  Future<void> _pickDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
    );

    if (pickedDate != null) {
      setState(() {
        _controller.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _pickDate(context);
        },
        child: TextField(
          keyboardType:TextInputType.datetime,
          controller: _controller,
          readOnly: false, // Allow typing
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
            _DateInputFormatter(),
          ],
          decoration: InputDecoration(
            suffixIcon: IconButton(
              onPressed: () {
                _pickDate(context);
              },
              icon: const Icon(Icons.calendar_month),
            ),
            alignLabelWithHint: true,
            contentPadding: const EdgeInsets.only(left: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColor.formFieldColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.blue),
            ),
            fillColor: Colors.grey.shade100,
            filled: true,
            label: RichText(
              text: TextSpan(
                text: widget.labelText,
                style: const TextStyle(color: Colors.black, fontSize: 14),
                children: widget.requiredField
                    ? const [
                        TextSpan(
                            text: ' *', style: TextStyle(color: Colors.red)),
                      ]
                    : [],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Extract only digits
    String newText = newValue.text.replaceAll(RegExp(r'\D'), '');

    // Add dashes based on the length of the input
    if (newText.length > 2 && newText.length <= 4) {
      newText = '${newText.substring(0, 2)}-${newText.substring(2)}';
    } else if (newText.length > 4) {
      newText =
          '${newText.substring(0, 2)}-${newText.substring(2, 4)}-${newText.substring(4)}';
    }

    // Clamp the day (dd)
    if (newText.length >= 2) {
      String day = newText.substring(0, 2);
      int clampedDay = int.parse(day).clamp(1, 30);
      newText = clampedDay.toString().padLeft(2, '0') + newText.substring(2);
    }

    // Clamp the month (MM)
    if (newText.length >= 5) {
      String month = newText.substring(3, 5);
      int clampedMonth = int.parse(month).clamp(1, 12);
      newText = newText.substring(0, 3) +
          clampedMonth.toString().padLeft(2, '0') +
          newText.substring(5);
    }

    // Clamp the year (yyyy) only when it's fully entered
    if (newText.length == 10) {
      String year = newText.substring(6);
      int clampedYear = int.parse(year).clamp(1900, DateTime.now().year);
      newText = newText.substring(0, 6) + clampedYear.toString();
    }

    // Limit the text length to 10 characters (dd-MM-yyyy)
    if (newText.length > 10) {
      newText = newText.substring(0, 10);
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
