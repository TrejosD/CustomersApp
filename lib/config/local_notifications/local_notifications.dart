import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class LocalNotifications {
  Future<void> requestLocalNotificationPermissions() async {
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  String? selectedNotificationPayload;

  static Future<void> initializeLocalNotifications() async {
    final List<DarwinNotificationCategory>
    darwinNotificationCategories = <DarwinNotificationCategory>[
      DarwinNotificationCategory(
        'textCategory',
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.text(
            'text_1',
            'Action 1',
            buttonTitle: 'Send',
            placeholder: 'Placeholder',
          ),
        ],
      ),
      DarwinNotificationCategory(
        'plainCategory',
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.plain('id_1', 'Action 1'),
          DarwinNotificationAction.plain(
            'id_2',
            'Action 2 (destructive)',
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.destructive,
            },
          ),
          DarwinNotificationAction.plain(
            'id_3',
            'Action 3 (foreground)',
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.foreground,
            },
          ),
          DarwinNotificationAction.plain(
            'id_4',
            'Action 4 (auth required)',
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.authenticationRequired,
            },
          ),
        ],
        options: <DarwinNotificationCategoryOption>{
          DarwinNotificationCategoryOption.hiddenPreviewShowTitle,
        },
      ),
      const DarwinNotificationCategory(
        'dismissableCategory',
        // The customDismissAction option is required for iOS/macOS to report
        // when the user dismisses a notification belonging to this category.
        options: <DarwinNotificationCategoryOption>{
          DarwinNotificationCategoryOption.customDismissAction,
        },
      ),
    ];

    // metodo inicializa y configura local notification service
    // todo probar con defaultIcon
    final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    const initializationSettingsAndroid = AndroidInitializationSettings(
      'app_icon',
    );
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    final initializationSettingsIOS = IOSInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      notificationCategories: darwinNotificationCategories,
    );
    // todo IOS config
    final initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    initializeTimeZone();
    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
  }

  static void notificationTapBackground(
    NotificationResponse notificationResponse,
  ) {
    if (notificationResponse.notificationResponseType ==
        NotificationResponseType.notificationDismissed) {
      // ignore: avoid_print
      print(
        'notification(${notificationResponse.id}) dismissed on background isolate'
        ' with payload: ${notificationResponse.payload}',
      );
      return;
    }
    // ignore: avoid_print
    print(
      'notification(${notificationResponse.id}) action tapped: '
      '${notificationResponse.actionId} with'
      ' payload: ${notificationResponse.payload}',
    );
    if (notificationResponse.input?.isNotEmpty ?? false) {
      // ignore: avoid_print
      print(
        'notification action tapped with input: ${notificationResponse.input}',
      );
    }
  }

  //metodo para darle funcionalidad al dar click a la notificacion.
  static void onDidReceiveNotificationResponse(NotificationResponse response) {
    //todo generar la navegacion, ESTE METODO YA NO SERIA NECESARIO.
    //*meta, tener un screen, para mostrar el mensaje de cancelacion del servicio.
  }

  //todo lo que necesito, de las notificaciones, es que cuando lleguen y la app este abierta, se muestren.

  // metodo inicializa time zone service
  static void initializeTimeZone() async {
    final TimezoneInfo currentTimeZone =
        await FlutterTimezone.getLocalTimezone();
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(currentTimeZone.identifier));
  }

  Future<void> cancelNotification() async {
    final flutterNotificationPluggin = FlutterLocalNotificationsPlugin();
    await flutterNotificationPluggin.cancelAll();
  }

  Future<void> setNotificationRateBusiness(
    int id,
    String appointmentId,
    String bussId,
    String bussName,
    String serviceName,
    DateTime fechaHora,
  ) async {
    final localAppointment = tz.TZDateTime(
      tz.local,
      fechaHora.year,
      fechaHora.month,
      fechaHora.day,
      fechaHora.hour,
      fechaHora.minute,
    );
    final FlutterLocalNotificationsPlugin notificationPlugin =
        FlutterLocalNotificationsPlugin();
    final notificationDate = localAppointment.add(const Duration(minutes: 5));
    //*aca se esta saliendo sin continuar al payload, y el set de la notificacion
    if (notificationDate.isBefore(tz.TZDateTime.now(tz.local))) return;
    final payload = jsonEncode({
      'action': 'rate_service',
      'appointmentId': appointmentId,
      'businessId': bussId,
      'businessName': bussName,
      'serviceName': serviceName,
    });
    await notificationPlugin.zonedSchedule(
      id: id,
      title: '¿Qué tal estuvo tu cita en $bussName?',
      body: 'Toca aquí para calificar el servicio recibido.',
      scheduledDate: notificationDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'rating_channel',
          'service_rate',
          importance: Importance.defaultImportance,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }

  // metodo para mostrar las local notification
  void showLocalNotification({
    required int id,
    String? title,
    String? body,
    String? data,
  }) {
    const androidDetails = AndroidNotificationDetails(
      'channelId',
      'channelName',
      playSound: true,
      ongoing: true,
      importance: Importance.high,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      // todo IOSdetails
    );

    final flutterLocalNotificationPlugin = FlutterLocalNotificationsPlugin();
    flutterLocalNotificationPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: data,
    );
  }
}
