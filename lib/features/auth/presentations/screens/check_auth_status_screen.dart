import 'package:clientes_app/presentation/providers/logged_user_id_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CheckAuthStatusScreen extends ConsumerWidget {
  const CheckAuthStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.invalidate(userIdProvider);
    return Scaffold(body: Center(child: CircularProgressIndicator.adaptive()));
  }
}
