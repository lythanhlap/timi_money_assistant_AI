import 'package:flutter/material.dart';

import '../../../../core/utils/date_time_helper.dart';
import '../../data/models/report_query.dart';

class ReportFilterBar extends StatelessWidget {
  const ReportFilterBar({
    super.key,
    required this.query,
    required this.onPickFromDate,
    required this.onPickToDate,
  });

  final ReportQuery query;
  final VoidCallback onPickFromDate;
  final VoidCallback onPickToDate;

  @override
  Widget build(BuildContext context) {
    final parsedFromDate =
    query.fromDate != null ? DateTimeHelper.tryParse(query.fromDate!) : null;

    final parsedToDate =
    query.toDate != null ? DateTimeHelper.tryParse(query.toDate!) : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onPickFromDate,
              icon: const Icon(Icons.date_range),
              label: Text(
                parsedFromDate != null
                    ? DateTimeHelper.formatDateOnly(parsedFromDate)
                    : 'Từ ngày',
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onPickToDate,
              icon: const Icon(Icons.event),
              label: Text(
                parsedToDate != null
                    ? DateTimeHelper.formatDateOnly(parsedToDate)
                    : 'Đến ngày',
              ),
            ),
          ),
        ],
      ),
    );
  }
}