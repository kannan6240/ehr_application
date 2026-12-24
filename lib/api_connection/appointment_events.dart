import 'package:flutter/foundation.dart';

class AppointmentEvents {
  AppointmentEvents._();

  static final ValueNotifier<int> refreshTrigger = ValueNotifier<int>(0);

  static void notifyChanged() {
    refreshTrigger.value++;
  }
}
