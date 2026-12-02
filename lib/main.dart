import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/barcode_lookup_service.dart';
import 'data/local_pantry_repository.dart';
import 'presentation/pantry_controller.dart';

/// Opens the saved pantry before the first frame, so the list never flashes
/// empty, then starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final controller = PantryController(repository: LocalPantryRepository(prefs));
  await controller.load();

  runApp(
    PocketPantryApp(
      controller: controller,
      lookupService: BarcodeLookupService(),
    ),
  );
}
