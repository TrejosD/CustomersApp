import 'package:clientes_app/config/local_notifications/local_notifications.dart';
import 'package:clientes_app/config/router/app_router.dart';
import 'package:clientes_app/config/tools/human_formats.dart';
import 'package:clientes_app/domain/entities/cancelation.dart';
import 'package:clientes_app/domain/entities/service_rate.dart';
import 'package:clientes_app/features/shared/infrastructure/services/key_value_storage_service_impl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp();
  LocalNotifications.initializeTimeZone();
  await KeyValueStorageServiceImpl.getSharedPreferences();
  HumanFormats.initLocale();
  final prefs = KeyValueStorageServiceImpl();

  final String? savedLocale = await prefs.getKeyValue<String>('locale');
  runApp(
    EasyLocalization(
      supportedLocales: [
        Locale('en', 'US'),
        Locale('es', 'ES'),
        Locale('pt', 'BR'),
        Locale('de', 'DE'),
        Locale('fr', 'FR'),
        Locale('it', 'IT'),
        Locale('ja', 'JP'),
        Locale('ko', 'KR'),
        Locale('zh', 'CN'),
      ],
      fallbackLocale: Locale('en', 'US'),
      path: 'assets/translations',
      startLocale: savedLocale != null ? Locale(savedLocale) : null,
      child: const ProviderScope(child: MyApp()),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appRouter = ref.watch(appRouterProvider);
    return MaterialApp.router(
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          HandleNotificationsInteractions(appRouter: appRouter, child: child!),
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlueAccent),
      ),
    );
  }
}

//*este stateFullWidget, nos permite interactuar con las notificaciones
class HandleNotificationsInteractions extends StatefulWidget {
  final Widget child;
  final GoRouter appRouter;
  const HandleNotificationsInteractions({
    super.key,
    required this.appRouter,
    required this.child,
  });

  @override
  State<HandleNotificationsInteractions> createState() =>
      _HandleNotificationsInteractions();
}

class _HandleNotificationsInteractions
    extends State<HandleNotificationsInteractions> {
  // In this example, suppose that all messages contain a data field with the key 'type'.
  Future setupInteractedMessage() async {
    // Get any messages which caused the application to open from
    // a terminated state.
    RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();

    // If the message also contains a data property with a "type" of "chat",
    // navigate to a chat screen
    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }

    // Also handle any interaction when the app is in the background using a
    // Stream listener
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
  }

  void _handleMessage(RemoteMessage message) {
    WidgetsFlutterBinding.ensureInitialized();
    if (message.data['type'] == 'cancelation') {
      widget.appRouter.go(
        '/cancelation',
        extra: Cancelation(
          busName: message.data['busName'],
          info: message.data['info'],
          service: message.data['service'],
          time: message.data['time'],
        ),
      );
    }
    //todo revisar si puedo enviar el data completo, o debo crear un objeto como en la cancelacion
    if (message.data['type'] == 'rate_service') {
      widget.appRouter.go(
        '/rate',
        extra: ServiceRate(
          appointmentId: message.data['appointmentId'],
          bussId: message.data['busId'],
          bussName: message.data['busName'],
          serviceName: message.data['serviceName'],
        ),
      );
    }
    //* aca llamo al metodo handleRemoteMessage
    //todo aca si puedo hacer la navegacion con GO_Router
    //* voy a necesitar un State, para guardar los datos de la navegacion,  ** intentar, enviar un Objeto en arguments.

    //ejemplo de como se identifica una notificacion de un nuevo mensaje de chat. Como whatsapp o cualquier chat
    // if (message.data['type'] == 'chat') {
    //   Navigator.pushNamed(context, '/chat', arguments: ChatArguments(message));
    // }
  }

  @override
  void initState() {
    super.initState();

    // Run code required to handle interacted messages in an async function
    // as initState() must not be async
    setupInteractedMessage();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
