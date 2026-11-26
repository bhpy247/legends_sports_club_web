import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:legends_sports_club/core/constants/app_constants.dart';
import 'package:legends_sports_club/core/router/app_router.dart';
import 'package:legends_sports_club/core/theme/app_theme.dart';
import 'package:legends_sports_club/data/mock/demo_store.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await DemoStore.create();

  runApp(
    ProviderScope(
      overrides: [
        demoStoreProvider.overrideWithValue(store),
      ],
      child: const LegendsSportsClubApp(),
    ),
  );
}

class LegendsSportsClubApp extends ConsumerWidget {
  const LegendsSportsClubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppConstants.clubName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
