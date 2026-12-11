import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class WaitingDbProcessScreen extends ConsumerStatefulWidget {
  const WaitingDbProcessScreen({super.key});

  @override
  ConsumerState<WaitingDbProcessScreen> createState() =>
      _WaitingDbProcessScreenState();
}

class _WaitingDbProcessScreenState
    extends ConsumerState<WaitingDbProcessScreen> {
  Timer? _messageTimer;
  int _currentMessage = 0;

  final List<String> messages = [
    'waitingList01'.tr(),
    'waitingList02'.tr(),
    'waitingList03'.tr(),
    'waitingList04'.tr(),
    'waitingList05'.tr(),
    'waitingList06'.tr(),
    'waitingList07'.tr(),
  ];
  @override
  void initState() {
    super.initState();
    _startMessageRotation();
    _initialize();
  }

  void _startMessageRotation() {
    _messageTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (!mounted) return;
      setState(() {
        _currentMessage = (_currentMessage + 1) % messages.length;
      });
    });
  }

  Future<void> _initialize() async {
    try {
      final minimumDuration = Future.delayed(Duration(milliseconds: 1700));
      Future.delayed(Duration(milliseconds: 500));
      await minimumDuration;
      if (mounted) {
        context.pushReplacement('/');
      } else {
        _initialize();
      }
    } catch (e) {
      print('Error inicializando usuarui: $e');
    }
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 28),
            AnimatedSwitcher(
              duration: const Duration(microseconds: 400),
              child: Text(
                messages[_currentMessage],
                key: ValueKey(_currentMessage),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
