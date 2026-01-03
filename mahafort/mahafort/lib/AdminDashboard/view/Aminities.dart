import 'package:flutter/material.dart';

class Aminities extends StatefulWidget {
  const Aminities({super.key});

  @override
  State<Aminities> createState() => _AminitiesState();
}

class _AminitiesState extends State<Aminities> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text("Aminites"),
      ),
    );
  }
}