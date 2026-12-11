import 'package:clientes_app/domain/entities/bussiness_entity.dart';
import 'package:clientes_app/features/auth/presentations/providers/index.dart';
import 'package:clientes_app/features/deviceInfo/device_data.dart';
import 'package:clientes_app/features/notifications/notification_service.dart';
import 'package:clientes_app/features/shared/infrastructure/services/key_value_storage_service_impl.dart';
import 'package:clientes_app/presentation/providers/bussiness_list_provider.dart';
import 'package:clientes_app/presentation/providers/current_user_appointment_provider.dart';
import 'package:clientes_app/presentation/providers/logged_user_id_provider.dart';
import 'package:clientes_app/presentation/widgets/bussiness_card.dart';
import 'package:clientes_app/presentation/widgets/side_option_tile.dart';
import 'package:clientes_app/presentation/widgets/user_appointment_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:restart_app/restart_app.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late Future<List> contentResponse;
  final TextEditingController controller = TextEditingController();
  String term = '';
  @override
  void initState() {
    super.initState();
    controller.addListener(clearBussinessSearch);
    submitBussinessSearch(term);
    ref.invalidate(currentUserAppointmentProvider);
    ref.invalidate(userIdProvider);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void submitBussinessSearch(String terms) {
    term = terms;
    ref.invalidate(bussinessListProvider);
  }

  final notificationService = NotificationService();

  Future<void> initializeNotificationService(
    String id,
    String deviceId,
    String platform,
  ) async {
    await notificationService.initializeAndGetToken(id, deviceId, platform);
  }

  void clearBussinessSearch() {
    if (controller.text == '') {
      submitBussinessSearch('');
    }
  }

  @override
  Widget build(BuildContext context) {
    term = controller.text;
    final appointmentList = ref.watch(currentUserAppointmentProvider);
    final prefs = KeyValueStorageServiceImpl.prefs;
    AsyncValue<List<Bussiness>> bussinessList = ref.watch(
      bussinessListProvider(term),
    );
    final userState = ref.watch(userIdProvider);
    final deviceState = ref.watch(deviceDataProvider);
    if (userState.id.length > 1) {
      initializeNotificationService(
        userState.id,
        deviceState.deviceId,
        deviceState.platform,
      );
    }

    final localeList = [
      {'value': 'auto', 'label': 'Auto'},
      {'value': 'en', 'label': 'English'},
      {'value': 'es', 'label': 'Español'},
      {'value': 'de', 'label': 'Deutsch'},
      {'value': 'pt', 'label': 'Português'},
      {'value': 'fr', 'label': 'Français'},
      {'value': 'it', 'label': 'Italiano'},
      {'value': 'ja', 'label': '日本語'},
      {'value': 'ko', 'label': '한국어'},
      {'value': 'zh', 'label': '简体中文'},
    ];
    final savedLocale = prefs.getString('locale');

    String? getLocaleLabel(savedLocale) {
      if (savedLocale != '' && savedLocale != null) {
        final match = localeList.firstWhere(
          (item) => item['value'] == savedLocale,
        );
        return match['label'];
      }
      return null;
    }

    void onLanguajeSelected(locale) async {
      if (locale == 'Automatico') {
        await prefs.remove('locale');
        Restart.restartApp();
      } else {
        await prefs.setString('locale', locale.toString());
        Restart.restartApp();
      }
    }

    final colorSchema = Theme.of(context).colorScheme;
    final TextStyle style = TextStyle(fontWeight: FontWeight.bold);

    final border = OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.transparent),
      borderRadius: BorderRadius.circular(8),
    );

    const borderRadius = Radius.circular(15);

    return Scaffold(
      backgroundColor: Colors.blueGrey.shade100,
      appBar: AppBar(
        leading: Builder(
          builder: (context) {
            return IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: Icon(Icons.menu),
            );
          },
        ),
        title: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: borderRadius,
              bottomLeft: borderRadius,
              bottomRight: borderRadius,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: TextFormField(
            decoration: InputDecoration(
              enabledBorder: border,
              focusedBorder: border,
              errorBorder: border.copyWith(
                borderSide: BorderSide(color: Colors.red.shade800),
              ),
              focusedErrorBorder: border.copyWith(
                borderSide: BorderSide(color: Colors.red.shade800),
              ),
              isDense: true,
              hintText: 'searchNameDescription'.tr(),
            ),
            controller: controller,
            onFieldSubmitted: (value) => submitBussinessSearch(value),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              submitBussinessSearch(controller.text);
            },
            icon: Icon(Icons.search_rounded),
          ),
        ],
      ),
      // *arriba del drawer seria una tarjeta de usuario, y abajo las opciones de settings
      // abajo van las opciones lenguaje, thema, politicas.
      drawer: Drawer(
        child: ListView(
          children: [
            Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromARGB(255, 22, 27, 32),
                    offset: Offset(0.1, 0.7),
                    blurRadius: 0.3,
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(6),
                    child: CircleAvatar(
                      radius: 40,
                      foregroundImage: AssetImage('./assets/img/user.png'),
                    ),
                  ),
                  Text(userState.name, style: TextStyle(color: Colors.white)),
                  Text(userState.email, style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
              child: Column(
                children: [
                  SideOptionTile(
                    textStyle: TextStyle(fontSize: 18),
                    hintText: getLocaleLabel(savedLocale) ?? 'Auto',
                    initialSelection:
                        getLocaleLabel(savedLocale) ?? 'Automatico',
                    dropDownMenuExtries: localeList,
                    title: 'languageTitle'.tr(),
                    icon: Icons.language,
                    onSelected: (locale) async => onLanguajeSelected(locale),
                  ),
                  SizedBox(height: 60),
                  GestureDetector(
                    onTap: () => context.go('/profile'),
                    child: ListTile(
                      leading: Icon(Icons.person, color: colorSchema.primary),
                      title: Text('Profile'.tr(), style: style),
                    ),
                  ),
                  SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => context.go('/policy'),
                    child: ListTile(
                      leading: Icon(
                        Icons.privacy_tip,
                        color: colorSchema.primary,
                      ),
                      title: Text('Politica de Privacidad'.tr(), style: style),
                    ),
                  ),
                  SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => ref.read(authProvider.notifier).logOut(),
                    child: ListTile(
                      leading: Icon(
                        Icons.logout_sharp,
                        color: colorSchema.primary,
                      ),
                      title: Text('Log Out'.tr(), style: style),
                    ),
                  ),
                  SizedBox(height: 110),
                  Divider(),
                  SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {},
                    child: ListTile(
                      leading: Icon(Icons.share, color: colorSchema.primary),
                      title: Text('Tell a Friend'.tr(), style: style),
                    ),
                  ),
                  SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {},
                    child: ListTile(
                      leading: Icon(
                        Icons.logout_sharp,
                        color: colorSchema.primary,
                      ),
                      title: Text('Help and FeedBack'.tr(), style: style),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        children: [
          appointmentList.when(
            skipLoadingOnReload: true,
            data: (data) {
              if (data.isEmpty) {
                return SizedBox();
              }
              return SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final app = data[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 1,
                        horizontal: 6,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        height: 150,
                        width: 220,
                        child: UserAppointmentCard(app: app),
                      ),
                    );
                  },
                ),
              );
            },
            error: (error, stackTrace) {
              print(error);
              return SizedBox();
            },
            loading: () {
              return SizedBox();
            },
          ), // *aca se debe crear la lista de NegociosFavoritos.
          bussinessList.when(
            error: (error, stackTrace) {
              print(error);
              return SizedBox();
            },
            loading: () => Center(child: CircularProgressIndicator()),
            data: (data) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: ListView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final buss = data[index];
                    return GestureDetector(
                      onTap: () => context.push('/bussiness/ava/${buss.id}'),
                      child: BussinessCard(buss: buss),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
