import 'package:clientes_app/domain/entities/index.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppoinmentCanceledScreen extends StatelessWidget {
  final Cancelation arguments;
  const AppoinmentCanceledScreen({super.key, required this.arguments});

  @override
  Widget build(BuildContext context) {
    final colorSchema = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: colorSchema.primaryContainer,

      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 50),
            Row(
              children: [
                IconButton(
                  onPressed: () => context.go('/'),
                  icon: Icon(Icons.arrow_back_ios),
                ),
              ],
            ),
            SizedBox(height: 14),
            Text('Lo sentimos!', style: TextStyle(fontSize: 20)),
            SizedBox(height: 10),
            Text(
              'Tu servicio: ${arguments.service}',
              style: TextStyle(fontSize: 24),
            ),
            Text('fue cancelado', style: TextStyle(fontSize: 24)),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(arguments.busName),
                SizedBox(width: 8),
                Text(arguments.time),
              ],
            ),
            SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              height: 200,
              width: (size.width * 0.8),
              child: Center(child: Text(arguments.info)),
            ),
            //*colocar un cantainer dar estilo
            SizedBox(height: 80),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}
