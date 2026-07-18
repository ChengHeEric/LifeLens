import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/photo_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'router/app_router.dart';

class LifeLensApp extends ConsumerStatefulWidget {
  const LifeLensApp({super.key});

  @override
  ConsumerState<LifeLensApp> createState() => _LifeLensAppState();
}

class _LifeLensAppState extends ConsumerState<LifeLensApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(photosProvider).valueOrNull == null) {
        ref.read(photosProvider.notifier).scanPhotos();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'LifeLens',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
