
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_ubicacion/gps_notifier.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GPS Riverpod',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const GpsStatusScreen(),
    );
  }
}

class GpsStatusScreen extends ConsumerWidget {
  const GpsStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gpsState = ref.watch(gpsProvider);
    final gpsNotifier = ref.read(gpsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estado del GPS'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              gpsState.isGpsEnabled ? '✅ GPS HABILITADO' : '❌ GPS DESHABILITADO',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: gpsState.isGpsEnabled ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            if (gpsState.location != null)
              Text(gpsState.location!)
            else
              const Text('Ubicación no disponible'),
            const SizedBox(height: 20),
            if (gpsState.error != null)
              Text(
                gpsState.error!,
                style: const TextStyle(color: Colors.red),
              ),
            ElevatedButton(
              onPressed: () async {
                await gpsNotifier.openLocationSettings();
              },
              child: const Text('Abrir configuración de ubicación'),
            ),
          ],
        ),
      ),
    );
  }
}