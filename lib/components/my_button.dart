import 'package:flutter/material.dart';

class MyButton extends StatelessWidget {
  String buttonText;
  final Function()? onTap;

  MyButton({super.key, required this.buttonText, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: SizedBox(
        width: double.infinity, // <-- full width, like TextField
        height: 60, // match TextField height
        child: ElevatedButton(
          onPressed: () {
            onTap!();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.purple,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15), // same roundness
            ),
          ),
          child: Text(
            buttonText,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
