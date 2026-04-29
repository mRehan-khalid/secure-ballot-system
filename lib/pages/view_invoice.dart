import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class ViewInvoice extends StatelessWidget {
  const ViewInvoice({Key? key}) : super(key: key);

  Future<String?> _getUserEmail() async {
    final user = FirebaseAuth.instance.currentUser;
    return user?.email;
  }

  Future<Uint8List?> _fetchPdfData(String userEmail) async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('invoice')
          .doc(userEmail)
          .get();

      if (doc.exists) {
        final String base64Pdf = doc['pdfData'];
        return base64Decode(base64Pdf);
      } else {
        return null;
      }
    } catch (e) {
      print('Error fetching PDF data: $e');
      return null;
    }
  }

  Future<void> _handleDownloadInvoice(BuildContext context, Uint8List pdfData) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: LinearProgressIndicator(
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        ),
      ),
    );

    try {
      await Printing.sharePdf(
        bytes: pdfData,
        filename: 'Ballot_Invoice.pdf',
      );
    } finally {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('View Invoice'),
        centerTitle: true,
        automaticallyImplyLeading: true,
      ),
      body: FutureBuilder<String?>(
        future: _getUserEmail(),
        builder: (context, emailSnapshot) {
          if (emailSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (emailSnapshot.hasError || emailSnapshot.data == null) {
            return const Center(child: Text('Failed to fetch user email.'));
          }

          final userEmail = emailSnapshot.data!;
          return FutureBuilder<Uint8List?>(
            future: _fetchPdfData(userEmail),
            builder: (context, pdfSnapshot) {
              if (pdfSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (pdfSnapshot.hasError || pdfSnapshot.data == null) {
                return const Center(child: Text('No invoice found.'));
              }

              final pdfData = pdfSnapshot.data!;
              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 320,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: PdfPreview(
                      build: (format) => pdfData,
                      useActions: false,
                      canChangePageFormat: false,
                      allowPrinting: false,
                      allowSharing: false,
                      initialPageFormat: PdfPageFormat.a5,
                      scrollViewDecoration: BoxDecoration(
                        color: Colors.transparent, // Remove gray area
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => _handleDownloadInvoice(context, pdfData),
                    icon: const Icon(Icons.download),
                    label: const Text("Download Invoice"),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
