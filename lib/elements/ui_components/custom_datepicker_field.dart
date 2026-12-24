import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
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
  Future<void> _pickDate(BuildContext context) async {
    DateTime initialDate =
        DateTime.tryParse(widget.controller.text.trim()) ?? DateTime.now();
    if (initialDate.isBefore(widget.firstDate)) {
      initialDate = widget.firstDate;
    } else if (initialDate.isAfter(widget.lastDate)) {
      initialDate = widget.lastDate;
    }

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
    );

    if (pickedDate != null && mounted) {
      setState(() {
        widget.controller.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: TextInputType.datetime,
      controller: widget.controller,
      readOnly: false,
      validator: widget.requiredField
          ? (value) => (value == null || value.trim().isEmpty)
              ? '${widget.labelText} is required'
              : null
          : null,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
        _DateInputFormatter(
          minYear: widget.firstDate.year,
          maxYear: widget.lastDate.year,
        ),
      ],
      decoration: InputDecoration(
        suffixIcon: IconButton(
          onPressed: () => _pickDate(context),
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
          borderSide: const BorderSide(color: AppColor.brandColor),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        fillColor: Colors.grey.shade100,
        filled: true,
        label: RichText(
          text: TextSpan(
            text: widget.labelText,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontFamily: 'DMSans',
            ),
            children: widget.requiredField
                ? const [
                    TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
                  ]
                : [],
          ),
        ),
      ),
    );
  }
}

class _DateInputFormatter extends TextInputFormatter {
  final int minYear;
  final int maxYear;

  _DateInputFormatter({
    required this.minYear,
    required this.maxYear,
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 8) {
      digits = digits.substring(0, 8);
    }

    if (digits.length >= 4) {
      final year = int.parse(digits.substring(0, 4)).clamp(minYear, maxYear);
      digits = year.toString().padLeft(4, '0') + digits.substring(4);
    }

    if (digits.length >= 6) {
      final month = int.parse(digits.substring(4, 6)).clamp(1, 12);
      digits = digits.substring(0, 4) +
          month.toString().padLeft(2, '0') +
          digits.substring(6);
    }

    if (digits.length == 8) {
      final day = int.parse(digits.substring(6, 8)).clamp(1, 31);
      digits = digits.substring(0, 6) + day.toString().padLeft(2, '0');
    }

    String formatted;
    if (digits.length <= 4) {
      formatted = digits;
    } else if (digits.length <= 6) {
      formatted = '${digits.substring(0, 4)}-${digits.substring(4)}';
    } else {
      formatted =
          '${digits.substring(0, 4)}-${digits.substring(4, 6)}-${digits.substring(6)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
