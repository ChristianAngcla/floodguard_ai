import 'package:flutter/material.dart';

// This file is obsolete and has been replaced by /screens/barangay_details_sheet.dart
// It is being cleared to prevent import conflicts and should be deleted.
class BarangayDetailsSheet extends StatelessWidget {
  const BarangayDetailsSheet(
      {super.key,
      required String barangayName,
      required int riskLevel,
      required bool isTaglish});
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
