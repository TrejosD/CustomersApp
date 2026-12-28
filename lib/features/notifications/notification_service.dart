import 'dart:async';

import 'package:clientes_app/config/local_notifications/local_notifications.dart';
import 'package:clientes_app/infrastructure/datasources/notifications_db_datasource.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  StreamSubscription<RemoteMessage>? _onMessageSubcription;
  final LocalNotifications localNotifications = LocalNotifications();
  int pushId = 0;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final NotificationsDbDatasource notificationDataSource =
      NotificationsDbDatasource();

  Future<void> initializeAndGetToken(
    String id,
    String deviceId,
    String platform,
  ) async {
    //* este es un listener que se encarga de escuchar cuando se envia una notificacion al dispositivo
    onForegroundMessage();
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    await localNotifications.requestLocalNotificationPermissions();
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) {
        print('Permiso otorgado por el usuario');
      }
      String? token = await _messaging.getToken();

      if (token != null) {
        if (kDebugMode) {
          notificationDataSource.postUserFCMToken(
            id,
            token,
            deviceId,
            platform,
          );
        }
        //*enviar el token al service
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        if (kDebugMode) {
          print('Permiso provisional concedido (IOS)');
        }
      } else {
        if (kDebugMode) {
          print('Permiso no fue consedido');
        }
      }
    }
  }

  void handleRemoteMessage(RemoteMessage message) async {
    if (message.notification != null) {
      localNotifications.showLocalNotification(
        id: ++pushId,
        title: message.notification!.title,
        body: message.notification!.body,
        data: message.data.toString(),
      );
    }
  }

  //*metodo sertear notificacion para evaluar servicio
  void setNotificationRateBusiness(
    String appointmentId,
    String bussId,
    String bussName,
    String serviceName,
    DateTime fechaHora,
  ) {
    localNotifications.setNotificationRateBusiness(
      ++pushId,
      appointmentId,
      bussId,
      bussName,
      serviceName,
      fechaHora,
    );
  }

  void onForegroundMessage() {
    _onMessageSubcription?.cancel();
    _onMessageSubcription = FirebaseMessaging.onMessage.listen(
      handleRemoteMessage,
    );
  }
}
