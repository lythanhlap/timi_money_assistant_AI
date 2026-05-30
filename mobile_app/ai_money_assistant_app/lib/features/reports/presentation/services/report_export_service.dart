import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/utils/currency_helper.dart';
import '../../data/models/report_by_category_item_model.dart';
import '../../data/models/report_cash_flow_item_model.dart';
import '../../data/models/report_overview_model.dart';
import 'package:file_saver/file_saver.dart';

class ReportExportService {
  // pdf export
  Future<void> exportPdf({
    required String title,
    required String periodLabel,
    required ReportOverviewModel? overview,
    required List<ReportByCategoryItemModel> byCategoryItems,
    required List<ReportCashFlowItemModel> cashFlowItems,
    Uint8List? overviewChartImage,
    Uint8List? categoryChartImage,
    Uint8List? cashFlowChartImage,
  }) async {
    // tinh tong
    final totalCategoryAmount = byCategoryItems.fold<double>(
      0,
          (sum, item) => sum + item.totalAmount,
    );
    final totalIncome = cashFlowItems.fold<double>(
      0,
          (sum, item) => sum + item.totalIncome,
    );
    final totalExpense = cashFlowItems.fold<double>(
      0,
          (sum, item) => sum + item.totalExpense,
    );
    final finalBalance = cashFlowItems.isNotEmpty ? totalIncome-totalExpense : 0;

    final regularFont = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final boldFont = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: regularFont,
        bold: boldFont,
      ),
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text(periodLabel),
          pw.SizedBox(height: 20),

          if (overview != null) ...[
            _sectionTitle('Tổng quan'),
            pw.Table.fromTextArray(
              headers: const ['Chỉ số', 'Giá trị'],
              data: [
                ['Tổng thu', CurrencyHelper.formatVnd(overview.totalIncome)],
                ['Tổng chi', CurrencyHelper.formatVnd(overview.totalExpense)],
                ['Số dư', CurrencyHelper.formatVnd(overview.balance)],
              ],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
              cellPadding: const pw.EdgeInsets.all(8),
            ),
            pw.SizedBox(height: 14),
          ],

          if (overviewChartImage != null) ...[
            _sectionTitle('Biểu đồ tổng quan'),
            pw.Image(pw.MemoryImage(overviewChartImage), height: 210, fit: pw.BoxFit.contain),
            pw.SizedBox(height: 18),
          ],
          if (categoryChartImage != null) ...[
            _sectionTitle('Biểu đồ danh mục'),
            pw.Image(
              pw.MemoryImage(categoryChartImage),
              height: 230,
              fit: pw.BoxFit.contain,
            ),
            pw.SizedBox(height: 18),
          ],

          _sectionTitle('Chi tiết theo danh mục'),
          pw.Table.fromTextArray(
            headers: const ['Danh mục', 'Số tiền'],
            data: [
              ...byCategoryItems.map((e) {
                return [
                  e.categoryName ?? 'Không xác định',
                  CurrencyHelper.formatVnd(e.totalAmount),
                ];
              }),
              [
                'Tổng',
                CurrencyHelper.formatVnd(totalCategoryAmount),
              ],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellPadding: const pw.EdgeInsets.all(8),
          ),
          pw.SizedBox(height: 18),

          _sectionTitle('Chi tiết dòng tiền'),
          pw.Table.fromTextArray(
            headers: const ['Ngày', 'Thu', 'Chi', 'Số dư'],
            data: [
              ...cashFlowItems.map((e) {
                return [
                  e.date,
                  CurrencyHelper.formatVnd(e.totalIncome),
                  CurrencyHelper.formatVnd(e.totalExpense),
                  CurrencyHelper.formatVnd(e.balance),
                ];
              }),
              [
                'Tổng',
                CurrencyHelper.formatVnd(totalIncome),
                CurrencyHelper.formatVnd(totalExpense),
                CurrencyHelper.formatVnd(finalBalance),
              ],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellPadding: const pw.EdgeInsets.all(8),
          ),
        ],
      ),
    );

    await _saveAndOpen(await pdf.save(), 'pdf');
  }

  // excel export
  Future<void> exportExcel({
    required String periodLabel,
    required ReportOverviewModel? overview,
    required List<ReportByCategoryItemModel> byCategoryItems,
    required List<ReportCashFlowItemModel> cashFlowItems,
  }) async {
    // tinh tong
    final totalCategoryAmount = byCategoryItems.fold<double>(
      0,
          (sum, item) => sum + item.totalAmount,
    );
    final totalIncome = cashFlowItems.fold<double>(
      0,
          (sum, item) => sum + item.totalIncome,
    );
    final totalExpense = cashFlowItems.fold<double>(
      0,
          (sum, item) => sum + item.totalExpense,
    );
    final finalBalance = cashFlowItems.isNotEmpty ? cashFlowItems.last.balance : 0;
    final excel = Excel.createExcel();
    final overviewSheet = excel['TongQuan'];
    final categorySheet = excel['DanhMuc'];
    final cashFlowSheet = excel['DongTien'];
    excel.delete('Sheet1');

    // Overview Sheet
    overviewSheet.appendRow([TextCellValue('Báo cáo tài chính')]);
    overviewSheet.appendRow([TextCellValue('Khoảng thời gian'), TextCellValue(periodLabel)]);
    overviewSheet.appendRow([TextCellValue('')]);
    overviewSheet.appendRow([TextCellValue('Chỉ số'), TextCellValue('Giá trị')]);

    if (overview != null) {
      overviewSheet.appendRow([TextCellValue('Tổng thu'), TextCellValue(CurrencyHelper.formatVnd(overview.totalIncome))]);
      overviewSheet.appendRow([TextCellValue('Tổng chi'), TextCellValue(CurrencyHelper.formatVnd(overview.totalExpense))]);
      overviewSheet.appendRow([TextCellValue('Số dư'), TextCellValue(CurrencyHelper.formatVnd(overview.balance))]);
    }

    // Category Sheet
    categorySheet.appendRow([TextCellValue('Báo cáo theo danh mục')]);
    categorySheet.appendRow([TextCellValue('Khoảng thời gian'), TextCellValue(periodLabel)]);
    categorySheet.appendRow([TextCellValue('')]);
    categorySheet.appendRow([TextCellValue('Danh mục'), TextCellValue('Số tiền')]);
    for (var item in byCategoryItems) {
      categorySheet.appendRow([
        TextCellValue(item.categoryName ?? 'Không xác định'),
        TextCellValue(CurrencyHelper.formatVnd(item.totalAmount)),
      ]);
    }
    categorySheet.appendRow([TextCellValue('')]);
    categorySheet.appendRow([
      TextCellValue('Tổng'),
      TextCellValue(CurrencyHelper.formatVnd(totalCategoryAmount)),
    ]);

    // CashFlow Sheet
    cashFlowSheet.appendRow([TextCellValue('Báo cáo dòng tiền'), TextCellValue(periodLabel)]);
    cashFlowSheet.appendRow([TextCellValue('Ngày'), TextCellValue('Thu'), TextCellValue('Chi'), TextCellValue('Số dư')]);
    for (var item in cashFlowItems) {
      cashFlowSheet.appendRow([
        TextCellValue(item.date),
        TextCellValue(CurrencyHelper.formatVnd(item.totalIncome)),
        TextCellValue(CurrencyHelper.formatVnd(item.totalExpense)),
        TextCellValue(CurrencyHelper.formatVnd(item.balance)),
      ]);
    }
    cashFlowSheet.appendRow([TextCellValue('')]);
    cashFlowSheet.appendRow([
      TextCellValue('Tổng'),
      TextCellValue(CurrencyHelper.formatVnd(totalIncome)),
      TextCellValue(CurrencyHelper.formatVnd(totalExpense)),
      TextCellValue(CurrencyHelper.formatVnd(finalBalance)),
    ]);

    // Set Column Widths
    overviewSheet.setColumnWidth(0, 26.0);
    overviewSheet.setColumnWidth(1, 32.0);
    categorySheet.setColumnWidth(0, 32.0);
    categorySheet.setColumnWidth(1, 24.0);
    cashFlowSheet.setColumnWidth(0, 18.0);
    cashFlowSheet.setColumnWidth(1, 24.0);
    cashFlowSheet.setColumnWidth(2, 24.0);
    cashFlowSheet.setColumnWidth(3, 24.0);

    final bytes = excel.encode();
    if (bytes != null) {
      await _saveAndOpen(Uint8List.fromList(bytes), 'xlsx');
    }
  }

  // hepler method
  // Future<void> _saveAndOpen(Uint8List bytes, String extension) async {
  //   final dir = await getApplicationDocumentsDirectory();
  //   final file = File('${dir.path}/bao_cao_${DateTime.now().millisecondsSinceEpoch}.$extension');
  //   await file.writeAsBytes(bytes);
  //   await OpenFile.open(file.path);
  // }

  // Future<void> _saveAndOpen(Uint8List bytes, String extension) async {
  //   final fileName = 'bao_cao_${DateTime.now().millisecondsSinceEpoch}';
  //
  //   final path = await FileSaver.instance.saveFile(
  //     name: fileName,
  //     bytes: bytes,
  //     ext: extension,
  //     mimeType: extension == 'pdf'
  //         ? MimeType.pdf
  //         : MimeType.microsoftExcel,
  //   );
  //
  //   await OpenFile.open(path);
  // }

  //

  Future<void> _saveAndOpen(Uint8List bytes, String extension) async {
    Directory? dir;

    if (Platform.isAndroid) {
      dir = Directory('/storage/emulated/0/Download');
    } else {
      dir = await getApplicationDocumentsDirectory();
    }

    final fileName =
        'bao_cao_${DateTime.now().millisecondsSinceEpoch}.$extension';

    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);

    await OpenFile.open(file.path);
  }

  pw.Widget _sectionTitle(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8, top: 12),
      child: pw.Text(text, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
    );
  }
}