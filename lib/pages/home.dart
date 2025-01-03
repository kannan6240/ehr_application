import 'package:ehr_application/elements/header_nav.dart';
import 'package:flutter/material.dart';

void main(){
  runApp(YourDrsHome());
}

class YourDrsHome extends StatelessWidget {
  const YourDrsHome({super.key});

  @override
  Widget build(BuildContext context) {
    return YoudrsHeader();
  }
}