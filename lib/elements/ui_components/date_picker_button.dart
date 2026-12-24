import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

class DatePickerButton extends StatefulWidget {
  final DateTime initialDate;
  final ValueChanged<DateTime> onDateChanged;

  const DatePickerButton({
    super.key,
    required this.initialDate,
    required this.onDateChanged,
  });

  @override
  DatePickerButtonState createState() => DatePickerButtonState();
}

class DatePickerButtonState extends State<DatePickerButton> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
  }

  @override
  void didUpdateWidget(covariant DatePickerButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialDate != widget.initialDate) {
      _selectedDate = widget.initialDate;
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  void _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2050),
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
      widget.onDateChanged(_selectedDate);
    }
  }

  void _incrementDate() {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: 1));
    });
    widget.onDateChanged(_selectedDate);
  }

  void _decrementDate() {
    setState(() {
      _selectedDate = _selectedDate.subtract(Duration(days: 1));
    });
    widget.onDateChanged(_selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          constraints: BoxConstraints(
            maxHeight: 32,
            maxWidth: 32,
          ),
          icon: SvgPicture.asset(
            'assets/icons/left-arrow.svg',
            width: 20,
            height: 20,
            colorFilter:
                ColorFilter.mode(AppColor.textColorDark, BlendMode.srcIn),
          ),
          onPressed: _decrementDate,
        ),
        TextButton(
          onPressed: _pickDate,
          child: Text(
            _formatDate(_selectedDate),
            style: TextStyle(fontSize: 14),
          ),
        ),
        IconButton(
          constraints: BoxConstraints(
            maxHeight: 32,
            maxWidth: 32,
          ),
          icon: SvgPicture.asset(
            'assets/icons/right-arrow.svg',
            width: 24,
            height: 24,
            colorFilter:
                ColorFilter.mode(AppColor.textColorDark, BlendMode.srcIn),
          ),
          onPressed: _incrementDate,
        ),
      ],
    );
  }
}
