import 'package:flutter/material.dart';

class Disaster extends StatefulWidget {
  const Disaster({super.key});

  @override
  State<Disaster> createState() => _DisasterState();
}

class _DisasterState extends State<Disaster> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:Text("Disaster Alert"),
    );
  }
}