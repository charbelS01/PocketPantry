import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket_pantry/app.dart';
import 'package:pocket_pantry/core/glass/glass_dialog.dart';
import 'package:pocket_pantry/data/barcode_lookup_service.dart';
import 'package:pocket_pantry/data/local_pantry_repository.dart';
import 'package:pocket_pantry/domain/expiry_status.dart';
import 'package:pocket_pantry/domain/pantry_item.dart';
import 'package:pocket_pantry/domain/storage_location.dart';
import 'package:pocket_pantry/presentation/pantry_controller.dart';
import 'package:pocket_pantry/presentation/widgets/status_pill.dart';
import 'package:shared_preferences/shared_preferences.dart';

final today = DateTime(2026, 12, 2);

PantryItem item(String name, int daysFromToday) => PantryItem(
  id: name,
  name: name,
  expiryDate: DateTime(today.year, today.month, today.day + daysFromToday),
  location: StorageLocation.fridge,
  createdAt: today,
);

/// A fake Open Food Facts server.
MockClient fakeServer({String? productName, bool offline = false}) =>
    MockClient((request) async {
      if (offline) throw const SocketException('offline');
      if (productName == null) {
        return http.Response(jsonEncode({'status': 0}), 404);
      }
      return http.Response(
        jsonEncode({
          'status': 1,
          'product': {'product_name': productName},
        }),
        200,
      );
    });

/// Starts the app on a phone-sized screen, with a frozen "today",
/// fake storage and a fake web service.
Future<PantryController> startApp(
  WidgetTester tester, {
  List<PantryItem> items = const [],
  http.Client? server,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // "Reduce motion" keeps the animated background still, so tests settle.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repository = LocalPantryRepository(prefs);
  await repository.saveItems(items);

  final controller = PantryController(
    repository: repository,
    clock: () => today,
  );
  await controller.load();

  await tester.pumpWidget(
    PocketPantryApp(
      controller: controller,
      lookupService: BarcodeLookupService(client: server ?? fakeServer()),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

/// Lets the 4-second toast finish so no timer is left running.
Future<void> finishToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Finder get barcodeField => find.byType(TextField).at(0);
Finder get nameField => find.byType(TextField).at(1);

void main() {
  testWidgets('empty pantry: title count and empty message', (tester) async {
    await startApp(tester);

    expect(find.text('PocketPantry (0)'), findsOneWidget);
    expect(find.text('Your pantry is empty'), findsOneWidget);
  });

  testWidgets('list: count, Rule B order and the three statuses', (
    tester,
  ) async {
    await startApp(
      tester,
      items: [
        item('Rice', 30), // OK
        item('Milk', 2), // Soon
        item('Bread', -1), // Expired
        item('Apples', 2), // Soon, same day as Milk → A–Z first
      ],
    );

    expect(find.text('PocketPantry (4)'), findsOneWidget);

    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Bread'), lessThan(top('Apples')));
    expect(top('Apples'), lessThan(top('Milk')));
    expect(top('Milk'), lessThan(top('Rice')));

    expect(find.text('1 day ago'), findsOneWidget);
    expect(find.text('in 2 days'), findsNWidgets(2));
    expect(find.text('in 30 days'), findsOneWidget);
    Finder pill(ExpiryStatus status) => find.byWidgetPredicate(
      (widget) => widget is StatusPill && widget.status == status,
    );
    expect(pill(ExpiryStatus.expired), findsOneWidget);
    expect(pill(ExpiryStatus.soon), findsNWidgets(2));
    expect(pill(ExpiryStatus.ok), findsOneWidget);
  });

  testWidgets('saving an empty form shows every error and saves nothing', (
    tester,
  ) async {
    final controller = await startApp(tester);

    await tester.tap(find.text('Add your first item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Choose an expiry date'), findsOneWidget);
    expect(find.text('Choose where it is stored'), findsOneWidget);
    expect(controller.count, 0);
  });

  testWidgets('a name longer than 40 characters is rejected', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Add your first item'));
    await tester.pumpAndSettle();

    await tester.enterText(nameField, 'a' * 41);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('at most 40 characters'), findsOneWidget);
  });

  testWidgets('add an item: it appears in the list and is saved', (
    tester,
  ) async {
    final controller = await startApp(tester);

    await tester.tap(find.text('Add your first item'));
    await tester.pumpAndSettle();
    await tester.enterText(nameField, 'Yogurt');
    await tester.tap(find.text('+3 days'));
    await tester.tap(find.text('Fridge'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('PocketPantry (1)'), findsOneWidget);
    expect(find.text('Yogurt'), findsOneWidget);
    expect(find.text('in 3 days'), findsOneWidget);

    final saved = await controller.repository.loadItems();
    expect(saved.single.name, 'Yogurt');
    expect(saved.single.location, StorageLocation.fridge);
    await finishToast(tester);
  });

  group('barcode lookup', () {
    Future<void> lookUp(WidgetTester tester, http.Client server) async {
      await startApp(tester, server: server);
      await tester.tap(find.text('Add your first item'));
      await tester.pumpAndSettle();
      await tester.enterText(barcodeField, '3017624010701');
      await tester.tap(find.text('Look up'));
      await tester.pumpAndSettle();
    }

    testWidgets('found → fills the name', (tester) async {
      await lookUp(tester, fakeServer(productName: 'Nutella'));
      expect(find.text('Nutella'), findsOneWidget); // inside the name field
      expect(find.textContaining('Name filled in'), findsOneWidget);
    });

    testWidgets('not found → "Product not found"', (tester) async {
      await lookUp(tester, fakeServer());
      expect(find.text('Product not found'), findsOneWidget);
    });

    testWidgets('offline → "No connection, try again"', (tester) async {
      await lookUp(tester, fakeServer(offline: true));
      expect(find.text('No connection, try again'), findsOneWidget);
    });
  });

  testWidgets('delete: Cancel keeps the item, Delete removes it', (
    tester,
  ) async {
    final controller = await startApp(tester, items: [item('Milk', 2)]);

    await tester.tap(find.text('Milk'));
    await tester.pumpAndSettle();

    // Cancel: nothing happens.
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Milk?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(controller.count, 1);

    // Delete: the item is removed and we are back on the empty list.
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(GlassAlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.count, 0);
    expect(find.text('Your pantry is empty'), findsOneWidget);
    await finishToast(tester);
  });
}
