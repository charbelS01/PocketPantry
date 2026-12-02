import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// The three possible answers of a barcode lookup.
sealed class LookupResult {
  const LookupResult();
}

/// The product exists and has a name.
final class LookupFound extends LookupResult {
  const LookupFound(this.productName);
  final String productName;
}

/// The service answered, but there is no such product (status 0 or no name).
final class LookupNotFound extends LookupResult {
  const LookupNotFound();
}

/// No internet, timeout, server error or unreadable answer.
final class LookupFailed extends LookupResult {
  const LookupFailed();
}

/// Required feature 4 — barcode lookup with the Open Food Facts web service.
class BarcodeLookupService {
  BarcodeLookupService({http.Client? client, this.timeout = _defaultTimeout})
    : _client = client ?? http.Client();

  static const Duration _defaultTimeout = Duration(seconds: 10);

  final http.Client _client;
  final Duration timeout;

  /// `https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name`
  static Uri urlFor(String barcode) => Uri.https(
    'world.openfoodfacts.org',
    '/api/v2/product/$barcode.json',
    {'fields': 'product_name'},
  );

  Future<LookupResult> lookUp(String barcode) async {
    try {
      final response = await _client
          .get(
            urlFor(barcode.trim()),
            // Open Food Facts asks apps to identify themselves. Browsers do
            // not allow scripts to set this header, so skip it on the web.
            headers: kIsWeb
                ? null
                : const {'User-Agent': 'PocketPantry/1.0 (student project)'},
          )
          .timeout(timeout);

      // Unknown products come back as 404 with {"status": 0}.
      if (response.statusCode != 200 && response.statusCode != 404) {
        return const LookupFailed();
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final product = body['product'];
      final name = product is Map<String, dynamic>
          ? (product['product_name'] as String?)?.trim()
          : null;

      if (body['status'] == 0 || name == null || name.isEmpty) {
        return const LookupNotFound();
      }
      return LookupFound(name);
    } on Object {
      // SocketException, ClientException, TimeoutException, FormatException…
      return const LookupFailed();
    }
  }

  void dispose() => _client.close();
}
