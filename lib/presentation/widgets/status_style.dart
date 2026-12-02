import 'package:flutter/material.dart';

import '../../core/theme/glass_palette.dart';
import '../../domain/expiry_status.dart';
import '../../domain/storage_location.dart';

/// How each status looks: Expired red, Soon amber, OK green — always with an
/// icon and a word as well, so colour is never the only signal.
extension ExpiryStatusStyle on ExpiryStatus {
  Color color(GlassPalette palette) => switch (this) {
    ExpiryStatus.expired => palette.expired,
    ExpiryStatus.soon => palette.soon,
    ExpiryStatus.ok => palette.ok,
  };

  IconData get icon => switch (this) {
    ExpiryStatus.expired => Icons.error_rounded,
    ExpiryStatus.soon => Icons.schedule_rounded,
    ExpiryStatus.ok => Icons.check_circle_rounded,
  };
}

extension StorageLocationStyle on StorageLocation {
  IconData get icon => switch (this) {
    StorageLocation.fridge => Icons.kitchen_rounded,
    StorageLocation.freezer => Icons.ac_unit_rounded,
    StorageLocation.pantry => Icons.shelves,
  };
}

/// "Expires in 3 days", "Expires today", "Expired 2 days ago".
String expirySentence(int daysLeft) => daysLeft < 0
    ? 'Expired ${daysLeftText(daysLeft)}'
    : 'Expires ${daysLeftText(daysLeft)}';
