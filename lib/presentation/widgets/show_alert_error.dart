import 'package:clientes_app/domain/entities/bussiness_entity.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ShowAlertError extends StatelessWidget {
  final String title;
  final String message;
  final Bussiness buss;
  const ShowAlertError({
    super.key,
    required this.title,
    required this.message,
    required this.buss,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 10),
          Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message.tr()),
          const SizedBox(height: 8),
          Text('pleaseSelectAnotherSpace'.tr()),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => {context.go('/bussiness/ava/${buss.id}')},
          child: Text(
            'understandMessage'.tr(),
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    );
  }
}
