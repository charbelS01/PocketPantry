import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket_pantry/data/barcode_lookup_service.dart';

/// A fake web service that always answers [status] with [body].
BarcodeLookupService serviceAnswering(int status, Object body) =>
    BarcodeLookupService(
      client: MockClient(
        (request) async => http.Response(jsonEncode(body), status),
      ),
    );

void main() {
  test('calls the Open Food Facts URL from the brief', () async {
    late Uri calledUrl;
    final service = BarcodeLookupService(
      client: MockClient((request) async {
        calledUrl = request.url;
        return http.Response(
          '{"status":1,"product":{"product_name":"X"}}',
          200,
        );
      }),
    );

    await service.lookUp('3017624010701');

    expect(
      calledUrl.toString(),
      'https://world.openfoodfacts.org/api/v2/product/3017624010701.json'
      '?fields=product_name',
    );
  });

  test('found → returns the product name', () async {
    final service = serviceAnswering(200, {
      'status': 1,
      'product': {'product_name': 'Nutella'},
    });
    final result = await service.lookUp('3017624010701');
    expect(result, isA<LookupFound>());
    expect((result as LookupFound).productName, 'Nutella');
  });

  test('status 0 → not found', () async {
    final service = serviceAnswering(404, {
      'status': 0,
      'status_verbose': 'product not found',
    });
    expect(await service.lookUp('0000000000000'), isA<LookupNotFound>());
  });

  test('product without a name → not found', () async {
    final service = serviceAnswering(200, {
      'status': 1,
      'product': {'product_name': ''},
    });
    expect(await service.lookUp('123'), isA<LookupNotFound>());
  });

  test('no internet → failed (No connection, try again)', () async {
    final service = BarcodeLookupService(
      client: MockClient(
        (request) async => throw const SocketException('offline'),
      ),
    );
    expect(await service.lookUp('3017624010701'), isA<LookupFailed>());
  });

  test('server error → failed', () async {
    final service = serviceAnswering(500, {'error': 'boom'});
    expect(await service.lookUp('3017624010701'), isA<LookupFailed>());
  });

  test('invalid JSON → failed', () async {
    final service = BarcodeLookupService(
      client: MockClient((request) async => http.Response('<html>', 200)),
    );
    expect(await service.lookUp('3017624010701'), isA<LookupFailed>());
  });
}
