import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

class DashboardTypeToggle extends StatelessWidget {
  const DashboardTypeToggle({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  final String selectedType;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SegmentedButton<String>(
      segments: [
        ButtonSegment(
          value: 'expense',
          label: Text(l10n.expense),
          icon: const Icon(Icons.north_east),
        ),
        ButtonSegment(
          value: 'income',
          label: Text(l10n.income),
          icon: Icon(Icons.south_west),
        ),
      ],
      selected: {selectedType},
      onSelectionChanged: (value) {
        onChanged(value.first);
      },
    );
  }
}