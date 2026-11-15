import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../services/threat_engine.dart';
import '../models/threat_level.dart';

class ReportService {
  // Generates a PDF report from scan results and returns the saved file
  static Future<File> generateReport({
    required List<AnalyzedNetwork> networks,
    required DateTime scanTime,
    required double latitude,
    required double longitude,
  }) async {
    final doc = pw.Document();
    final threatsFound = networks.where((n) => n.threatLevel != ThreatLevel.safe).length;

    doc.addPage(
      pw.MultiPage(
        build: (context) => [
          _buildHeader(scanTime, latitude, longitude),
          pw.SizedBox(height: 20),
          _buildSummary(networks.length, threatsFound),
          pw.SizedBox(height: 20),
          _buildNetworkTable(networks),
        ],
      ),
    );

    // Save to device storage
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'threat_report_${DateFormat('yyyyMMdd_HHmmss').format(scanTime)}.pdf';
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(await doc.save());
    return file;
  }

  static pw.Widget _buildHeader(DateTime scanTime, double lat, double lng) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 36,
              height: 36,
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#58A6FF'),
                shape: pw.BoxShape.circle,
              ),
              child: pw.Center(
                child: pw.Text('W', style: pw.TextStyle(color: PdfColors.white, fontSize: 18, fontWeight: pw.FontWeight.bold)),
              ),
            ),
            pw.SizedBox(width: 12),
            pw.Text('Wi-Fi Threat Intelligence Report', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Divider(color: PdfColors.grey400),
        pw.SizedBox(height: 8),
        pw.Text('Scan Date: ${DateFormat('MMMM d, yyyy · h:mm a').format(scanTime)}', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
        pw.Text('Location: ${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
      ],
    );
  }

  static pw.Widget _buildSummary(int total, int threats) {
    return pw.Row(
      children: [
        _summaryBox('Networks Scanned', total.toString(), PdfColors.blue700),
        pw.SizedBox(width: 12),
        _summaryBox('Threats Detected', threats.toString(), threats > 0 ? PdfColors.red700 : PdfColors.green700),
      ],
    );
  }

  static pw.Widget _summaryBox(String label, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(value, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: color)),
            pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildNetworkTable(List<AnalyzedNetwork> networks) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(2.5),
        1: pw.FlexColumnWidth(1.5),
        2: pw.FlexColumnWidth(1),
        3: pw.FlexColumnWidth(1.2),
      },
      children: [
        // Header row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _tableCell('Network (SSID)', isHeader: true),
            _tableCell('Encryption', isHeader: true),
            _tableCell('Signal', isHeader: true),
            _tableCell('Threat Level', isHeader: true),
          ],
        ),
        // Data rows
        ...networks.map((network) {
          return pw.TableRow(
            children: [
              _tableCell(network.ssid),
              _tableCell(network.encryption),
              _tableCell('${network.signalDbm} dBm'),
              _tableCell(network.threatLevel.label, color: _pdfColorForThreat(network.threatLevel)),
            ],
          );
        }),
      ],
    );
  }

  static pw.Widget _tableCell(String text, {bool isHeader = false, PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color ?? PdfColors.black,
        ),
      ),
    );
  }

  static PdfColor _pdfColorForThreat(ThreatLevel level) {
    switch (level) {
      case ThreatLevel.critical:
        return PdfColors.red700;
      case ThreatLevel.high:
        return PdfColors.orange700;
      case ThreatLevel.medium:
        return PdfColors.yellow800;
      case ThreatLevel.safe:
        return PdfColors.green700;
    }
  }
}