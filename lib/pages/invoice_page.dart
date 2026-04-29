// ignore_for_file: unused_import, deprecated_member_use, prefer_const_constructors_in_immutables

import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InvoicePage extends StatelessWidget {
  final Map<String, dynamic> voterDetails;
  final Map<String, dynamic> naCandidate;
  final Map<String, dynamic> paCandidate;
  final String naHalqa; // Added halqa for National Assembly
  final String paHalqa; // Added halqa for Provincial Assembly
  final DateTime? electionEndDateTime;

  // Customization options
  final Color appBarColor;
  final double buttonWidth;
  final double buttonBorderRadius;
  final double buttonGap;
  final Color buttonColor;
  final double gapBetweenInvoiceAndLiveResults;

  InvoicePage({
    required this.voterDetails,
    required this.naCandidate,
    required this.paCandidate,
    required this.naHalqa,
    required this.paHalqa,
    required this.electionEndDateTime,
    this.appBarColor = const Color.fromARGB(255, 0, 0, 81), 
    this.buttonWidth = 150,
    this.buttonBorderRadius = 8,
    this.buttonGap = 10,
    this.buttonColor = const Color.fromARGB(255, 0, 0, 81), 
    this.gapBetweenInvoiceAndLiveResults = 20,
  });

  @override
  Widget build(BuildContext context) {
    final isElectionOver = electionEndDateTime != null &&
        DateTime.now().isAfter(electionEndDateTime!);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appBarColor,
        title: const Center(
          child: Text(
            "Review Invoice",
            style: TextStyle(color: Colors.white),
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.arrow_back),
                  label: const Text("Back"),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    foregroundColor:Colors.white,
                    fixedSize: Size(buttonWidth, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(buttonBorderRadius),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.download),
                  label: const Text("Download PDF"),
                  onPressed: () => _handlePdfDownload(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    foregroundColor: Colors.white,
                    fixedSize: Size(buttonWidth, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(buttonBorderRadius),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 40),
            Center(
              child: Container(
                width: 280,
                height: 400,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: Text(
                        "INVOICE",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Center(
                      child: Text(
                        "Secure Ballot Voting App",
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    const Divider(thickness: 1.5),
                    _buildRow("INVOICE TO:", "${voterDetails['firstName']} ${voterDetails['lastName']}"),
                    _buildRow("CNIC:", voterDetails['cnic']),
                    _buildRow("Email:", voterDetails['email']),
                    _buildRow("You Voted On:", DateFormat.yMd().format(DateTime.now())),
                    const Divider(),
                    const Text(
                      "Candidate Selection",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    const SizedBox(height: 5),
                    Expanded(child: _buildTable()),
                    const Divider(thickness: 1),
                    const Text(
                      "Total Votes: 2",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Divider(thickness: 1),
                    const Text(
                      "Terms and Conditions",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
                    ),
                    const Text(
                      "This invoice is a digital record of your secure voting. Please keep this for your records.",
                      style: TextStyle(fontSize: 8),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: gapBetweenInvoiceAndLiveResults),
            ElevatedButton(
              onPressed: () {
                // Navigate to live results
              },
              child: const Text("View Live Results"),
              style: ElevatedButton.styleFrom(
                fixedSize: Size(buttonWidth, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(buttonBorderRadius),
                ),
              ),
            ),
            if (isElectionOver)
              ElevatedButton(
                onPressed: () {
                  // Navigate to final results
                },
                child: const Text("View Final Results"),
                style: ElevatedButton.styleFrom(
                  fixedSize: Size(buttonWidth, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(buttonBorderRadius),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePdfDownload(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: LinearProgressIndicator(
          backgroundColor: Colors.grey[300],
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
        ),
      ),
    );

    try {
      final pdf = _buildPdfDocument();
      final pdfBytes = await pdf.save();
      await _savePdfToFirestore(pdfBytes);
      await Printing.sharePdf(bytes: pdfBytes, filename: 'Ballot_Invoice.pdf');
    } finally {
      Navigator.pop(context);
    }
  }

  Future<void> _savePdfToFirestore(Uint8List pdfBytes) async {
    final email = voterDetails['email'];

    await FirebaseFirestore.instance.collection('invoice').doc(email).set({
      'pdfData': base64Encode(pdfBytes), // Store the PDF as Base64
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  pw.Document _buildPdfDocument() {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              color: PdfColors.black,
              padding: const pw.EdgeInsets.all(16),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    "INVOICE",
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                  pw.Text(
                    "Invoice #: REC-${DateTime.now().millisecondsSinceEpoch}",
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              "Secure Ballot Voting App",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18),
            ),
            pw.Divider(),
            pw.Text(
              "INVOICE TO",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
            ),
            pw.Text("Name: ${voterDetails['firstName']} ${voterDetails['lastName']}"),
            pw.Text("CNIC: ${voterDetails['cnic']}"),
            pw.Text("Email: ${voterDetails['email']}"),
            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Text(
                  "You Voted On:",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(width: 5),
                pw.Text(DateFormat.yMd().format(DateTime.now())),
              ],
            ),
            pw.Divider(),
            pw.Text(
              "Candidate Selection",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
            ),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  children: [
                    _buildPdfCell("Candidate Selected"),
                    _buildPdfCell("Seat Type"),
                    _buildPdfCell("Halqa Number"),
                    _buildPdfCell("Party Name"),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _buildPdfCell(naCandidate['candidateName']),
                    _buildPdfCell("National Assembly"),
                    _buildPdfCell(naHalqa), // Use naHalqa directly
                    _buildPdfCell(naCandidate['partyName']),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _buildPdfCell(paCandidate['candidateName']),
                    _buildPdfCell("Provincial Assembly"),
                    _buildPdfCell(paHalqa), // Use paHalqa directly
                    _buildPdfCell(paCandidate['partyName']),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  "Total Votes:",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text("2"),
              ],
            ),
            pw.Divider(),
            pw.Text(
              "Terms and Conditions",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              "This invoice is a digital record of your secure voting. Please keep this for your records.",
            ),
          ],
        ),
      ),
    );
    return pdf;
  }

  Widget _buildRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text("$title", style: const TextStyle(fontSize: 10))),
          Expanded(flex: 5, child: Text(value, style: const TextStyle(fontSize: 10))),
        ],
      ),
    );
  }

  Widget _buildTable() {
    return DataTable(
      columnSpacing: 4,
      headingRowColor: MaterialStateProperty.all(Colors.grey.shade300),
      dataRowHeight: 30,
      
      columns: const [
        DataColumn(label: Text("Candidate", style: TextStyle(fontSize: 10))),
        DataColumn(label: Text("Seat", style: TextStyle(fontSize: 10))),
        DataColumn(label: Text("Halqa", style: TextStyle(fontSize: 10))),
        DataColumn(label: Text("Party", style: TextStyle(fontSize: 10))),
      ],
      rows: [
        DataRow(cells: [
          DataCell(Text(naCandidate['candidateName'], style: const TextStyle(fontSize: 10))),
          const DataCell(Text("NA", style: TextStyle(fontSize: 10))),
          DataCell(Text(naHalqa.substring(0,5), style: const TextStyle(fontSize: 10))), // Use naHalqa directly
          DataCell(Text(_getShortPartyName(naCandidate['partyName']), style: const TextStyle(fontSize: 10))),
        ]),
        DataRow(cells: [
          DataCell(Text(paCandidate['candidateName'], style: const TextStyle(fontSize: 10))),
          const DataCell(Text("PA", style: TextStyle(fontSize: 10))),
          DataCell(Text(paHalqa.substring(0,5), style: const TextStyle(fontSize: 10))), // Use paHalqa directly
          DataCell(Text(_getShortPartyName(paCandidate['partyName']), style: const TextStyle(fontSize: 10))),
        ]),
      ],
    );
  }

  pw.Widget _buildPdfCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
      child: pw.Text(text, textAlign: pw.TextAlign.center),
    );
  }

  String _getShortPartyName(String fullName) {
    switch (fullName.toLowerCase()) {
      case 'pakistan tehreek-e-insaf (pti)':
        return 'PTI';
      case 'pakistan muslim league-n (pml-n)':
        return 'PML-N';
      case 'pakistan peoples party (ppp)':
        return 'PPP';
      case 'muttahida qaumi movement (mqm)':
        return 'MQM';
      case 'awami national party (anp)':
        return 'ANP';
      case 'jamiat ulema-e-islam (f)':
        return 'JUI-F';
      case 'tehreek-e-labbaik pakistan (tlp)':
        return 'TLP';
      case 'balochistan awami party (bap)':
        return 'BAP';
      case 'jamaat-e-islami (ji)':
        return 'JI';
      default:
        return fullName;
    }
  }
}
