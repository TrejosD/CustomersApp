import 'package:clientes_app/presentation/providers/logged_user_id_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const double alturaHeader = 140.0;
    const double tamanoAvatar = 110.0;
    const double grosorBorde = 4.0;
    final userState = ref.read(userIdProvider);
    final colorSchema = Theme.of(context).colorScheme;
    final TextStyle style = TextStyle(
      fontWeight: FontWeight(400),
      fontSize: 18,
    );
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: AlignmentGeometry.topCenter,
              children: [
                Container(
                  height: alturaHeader,
                  width: double.infinity,
                  color: colorSchema.primary,
                  child: SafeArea(
                    child: Row(
                      children: [
                        IconButton(
                          color: Colors.white,
                          onPressed: () => context.go('/'),
                          icon: Icon(Icons.arrow_back_ios),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: -(tamanoAvatar / 2),
                  child: Container(
                    width: tamanoAvatar,
                    height: tamanoAvatar,
                    padding: EdgeInsets.all(grosorBorde),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        './assets/img/user.png',
                        fit: BoxFit.contain,
                        width: 100,
                        height: 100,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: (tamanoAvatar / 2 + 16)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(50),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Text(
                          userState.name,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(userState.email),
                            SizedBox(width: 4),
                            Icon(
                              Icons.mail_outlined,
                              color: colorSchema.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            SizedBox(width: 50),
                            Icon(
                              Icons.shopping_bag_outlined,
                              color: colorSchema.primary,
                            ),
                            SizedBox(width: 2),
                            Text('Servicios Comprados:', style: style),
                            SizedBox(width: 10),
                            Spacer(),
                            Text('0', style: style),
                            SizedBox(width: 50),
                          ],
                        ),
                        SizedBox(height: 20),
                        Row(
                          children: [
                            SizedBox(width: 50),
                            Icon(Icons.favorite, color: Colors.red),
                            SizedBox(width: 2),
                            Text('Negocios favoritos:', style: style),
                            SizedBox(width: 10),
                            Spacer(),
                            Text('0', style: style),
                            SizedBox(width: 50),
                          ],
                        ),
                        //* aca prodria tener un listView builder con los bussFAV.
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 60),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    side: BorderSide(color: Colors.black26),
                  ),
                  onPressed: () {},
                  child: Text('Eliminar Cuenta'),
                ),
                SizedBox(width: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorSchema.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {},
                  child: Text('Editar Perfil'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
