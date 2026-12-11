import 'package:flutter/material.dart';

class CustomFilledButton extends StatelessWidget {
  final void Function()? onPressed;
  final bool isPosting;
  final String text;
  final Color? buttonColor;
  const CustomFilledButton({
    super.key,
    this.onPressed,
    required this.text,
    this.buttonColor,
    this.isPosting = false,
  });

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(10);
    return FilledButton(
      style: FilledButton.styleFrom(
        foregroundColor: Colors.white,
        overlayColor: Colors.blue,
        elevation: 6,
        backgroundColor: buttonColor,
        disabledBackgroundColor: Colors.black26,
        disabledForegroundColor: Colors.black26,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: radius,
            bottomRight: radius,
            topLeft: radius,
          ),
        ),
      ),
      onPressed: onPressed,
      child: isPosting ? CircularProgressIndicator() : Text(text),
    );
  }
}
