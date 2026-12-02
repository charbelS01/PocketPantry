import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/barcode_lookup_service.dart';
import 'presentation/pantry_controller.dart';
import 'presentation/screens/pantry_list_screen.dart';

/// The root widget: provides the controller and lookup service to every
/// screen, and follows the system light / dark setting.
class PocketPantryApp extends StatefulWidget {
  const PocketPantryApp({
    super.key,
    required this.controller,
    required this.lookupService,
  });

  final PantryController controller;
  final BarcodeLookupService lookupService;

  @override
  State<PocketPantryApp> createState() => _PocketPantryAppState();
}

class _PocketPantryAppState extends State<PocketPantryApp> {
  // When the app comes back to the foreground a new day may have started,
  // so statuses ("Soon", "in 2 days") are recomputed.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: widget.controller.refreshDates,
  );

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.controller),
        Provider.value(value: widget.lookupService),
      ],
      child: MaterialApp(
        title: 'PocketPantry',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const PantryListScreen(),
      ),
    );
  }
}
