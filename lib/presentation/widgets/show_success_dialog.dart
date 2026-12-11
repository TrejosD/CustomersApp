import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ShowSuccessDialog extends StatelessWidget {
  final String message;
  const ShowSuccessDialog({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final colorShema = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.check_circle_outline, color: Colors.green),
          SizedBox(width: 10),
          Text(
            'everythingOk'.tr(),
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: Text(message),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: colorShema.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
          child: Text('accept'.tr()),
        ),
      ],
    );
  }
}
