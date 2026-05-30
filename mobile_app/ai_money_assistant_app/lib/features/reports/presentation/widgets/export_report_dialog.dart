import 'package:flutter/material.dart';

class ExportReportDialog extends StatefulWidget {
  const ExportReportDialog({
    super.key,
    required this.currentFromDate,
    required this.currentToDate,
    required this.onExportPdf,
    required this.onExportExcel,
  });

  final String? currentFromDate;
  final String? currentToDate;
  final Future<void> Function({
  required String preset,
  String? fromDate,
  String? toDate,
  }) onExportPdf;

  final Future<void> Function({
  required String preset,
  String? fromDate,
  String? toDate,
  }) onExportExcel;

  @override
  State<ExportReportDialog> createState() => _ExportReportDialogState();
}

class _ExportReportDialogState extends State<ExportReportDialog> {
  String selectedMode = 'current';
  String selectedPreset = 'this_month';

  DateTime? customFromDate;
  DateTime? customToDate;

  String _two(int n) => n.toString().padLeft(2, '0');

  String _toBackendDate(DateTime date) {
    return '${date.year}-${_two(date.month)}-${_two(date.day)}';
  }

  String _formatDisplay(String? raw) {
    if (raw == null) return 'Chưa chọn';
    final date = DateTime.tryParse(raw);
    if (date == null) return raw;
    return '${_two(date.day)}/${_two(date.month)}/${date.year}';
  }

  Future<void> _pickCustomFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: customFromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: customToDate ?? DateTime(2100),
    );

    if (picked == null) return;

    if (customToDate != null && picked.isAfter(customToDate!)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ngày bắt đầu không được lớn hơn ngày kết thúc'),
        ),
      );
      return;
    }

    setState(() {
      customFromDate = picked;
    });
  }

  Future<void> _pickCustomToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: customToDate ?? customFromDate ?? DateTime.now(),
      firstDate: customFromDate ?? DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    if (customFromDate != null && picked.isBefore(customFromDate!)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ngày kết thúc không được nhỏ hơn ngày bắt đầu'),
        ),
      );
      return;
    }

    setState(() {
      customToDate = picked;
    });
  }

  ({String preset, String? fromDate, String? toDate}) _buildExportParams() {
    if (selectedMode == 'current') {
      return (
      preset: 'current',
      fromDate: widget.currentFromDate,
      toDate: widget.currentToDate,
      );
    }

    if (selectedMode == 'custom') {
      return (
      preset: 'custom',
      fromDate: customFromDate != null ? _toBackendDate(customFromDate!) : null,
      toDate: customToDate != null ? _toBackendDate(customToDate!) : null,
      );
    }

    return (
    preset: selectedPreset,
    fromDate: null,
    toDate: null,
    );
  }

  Future<void> _handleExportPdf() async {
    final params = _buildExportParams();

    if ((params.preset == 'current' || params.preset == 'custom') &&
        (params.fromDate == null || params.toDate == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn đủ từ ngày và đến ngày'),
        ),
      );
      return;
    }

    Navigator.pop(context);

    await widget.onExportPdf(
      preset: params.preset,
      fromDate: params.fromDate,
      toDate: params.toDate,
    );
  }

  Future<void> _handleExportExcel() async {
    final params = _buildExportParams();

    if ((params.preset == 'current' || params.preset == 'custom') &&
        (params.fromDate == null || params.toDate == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn đủ từ ngày và đến ngày'),
        ),
      );
      return;
    }

    Navigator.pop(context);

    await widget.onExportExcel(
      preset: params.preset,
      fromDate: params.fromDate,
      toDate: params.toDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final customFromText =
    customFromDate == null ? 'Từ ngày' : _formatDisplay(_toBackendDate(customFromDate!));

    final customToText =
    customToDate == null ? 'Đến ngày' : _formatDisplay(_toBackendDate(customToDate!));

    return AlertDialog(
      title: const Text('Xuất báo cáo'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              value: 'current',
              groupValue: selectedMode,
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  selectedMode = value;
                });
              },
              title: const Text('Theo ngày đang chọn'),
              subtitle: Text(
                '${_formatDisplay(widget.currentFromDate)} → ${_formatDisplay(widget.currentToDate)}',
              ),
            ),
            RadioListTile<String>(
              value: 'preset',
              groupValue: selectedMode,
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  selectedMode = value;
                });
              },
              title: const Text('Theo gợi ý nhanh'),
            ),
            if (selectedMode == 'preset')
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                child: DropdownButtonFormField<String>(
                  value: selectedPreset,
                  decoration: const InputDecoration(
                    labelText: 'Khoảng thời gian',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'this_week',
                      child: Text('Tuần này'),
                    ),
                    DropdownMenuItem(
                      value: 'this_month',
                      child: Text('Tháng này'),
                    ),
                    DropdownMenuItem(
                      value: 'last_month',
                      child: Text('Tháng trước'),
                    ),
                    DropdownMenuItem(
                      value: 'last_3_months',
                      child: Text('3 tháng gần nhất'),
                    ),
                    DropdownMenuItem(
                      value: 'this_year',
                      child: Text('Năm nay'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      selectedPreset = value;
                    });
                  },
                ),
              ),
            RadioListTile<String>(
              value: 'custom',
              groupValue: selectedMode,
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  selectedMode = value;
                });
              },
              title: const Text('Chọn khoảng ngày khác'),
            ),
            if (selectedMode == 'custom')
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickCustomFromDate,
                        icon: const Icon(Icons.date_range),
                        label: Text(customFromText),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickCustomToDate,
                        icon: const Icon(Icons.event),
                        label: Text(customToText),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        OutlinedButton(
          onPressed: _handleExportExcel,
          child: const Text('Excel'),
        ),
        FilledButton(
          onPressed: _handleExportPdf,
          child: const Text('PDF'),
        ),
      ],
    );
  }
}