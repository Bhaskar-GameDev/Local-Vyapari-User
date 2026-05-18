import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'app/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bootstrapState = await AppBootstrap.initialize();

  runApp(
    ProviderScope(
      overrides: [
        bootstrapStateProvider.overrideWithValue(bootstrapState),
      ],
      child: const LocalVyapariApp(),
    ),
  );
}

