import 'dart:io';

import 'package:expense/models/expense.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

class PdfGenerator {
  static Future<void> exportPDF(List<Expense> expenses, String currency) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Expense Report',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(DateFormat.yMMMEd().format(DateTime.now())),
                ],
              ),
              pw.Divider(),
              pw.SizedBox(height: 16),
              pw.Expanded(
                child: pw.Table.fromTextArray(
                  headers: ["Category", "Amount", "Date", "Note"],
                  data:
                      expenses
                          .map(
                            (e) => [
                              e.category,
                              "$currency${e.amount.toStringAsFixed(2)}",
                              DateFormat.yMMMEd().format(e.dateTime),
                              e.note,
                            ],
                          )
                          .toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
    final output = await getTemporaryDirectory();
    final file = File("${output.path}/expenses_report.pdf");
    await file.writeAsBytes(await pdf.save());
    // Open PDF preview or share
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
    // await Printing.sharePdf(
    //   bytes: await pdf.save(),
    //   filename: 'expenses_report.pdf',
    // );
  }
}
