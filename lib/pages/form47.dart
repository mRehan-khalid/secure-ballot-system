import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';


class HalqaSelectionPage extends StatefulWidget {
  @override
  _HalqaSelectionPageState createState() => _HalqaSelectionPageState();
}

class _HalqaSelectionPageState extends State<HalqaSelectionPage> {
  String selectedAssembly = 'National Assembly'; // Default selection
  List<String> halqaNumbers = [];
  String selectedHalqa = '';

  DateTime? electionEndDateTime;
  Duration? timeRemaining;
  Timer? countdownTimer;
  bool isLoadingTime = true;
  bool isTimeOver = false;

  @override
  void initState() {
    super.initState();
    _fetchElectionEndTime();
    _initializeHalqas(); // Initialize halqa numbers based on the default assembly
  }

  void _initializeHalqas() {
    if (selectedAssembly == 'National Assembly') {
      halqaNumbers = [
        'NA-125 Lahore',
        'NA-123 Lahore',
        'NA-62 Rawalpindi',
        'NA-247 Karachi South',
        'NA-239 Karachi West',
        'NA-31 Peshawar',
        'NA-28 Mardan',
        'NA-264 Quetta',
        'NA-272 Gwadar',
        'NA-53 Islamabad I',
        'NA-54 Islamabad II'
      ];
      selectedHalqa = halqaNumbers.first;
    } else {
      halqaNumbers = [
        'PP-1 Rawalpindi',
        'PP-3 Rawalpindi',
        'PS-1 Karachi South',
        'PS-9 Karachi West',
        'PK-31 Peshawar',
        'PK-28 Mardan',
        'PB-28 Quetta',
        'PB-47 Gwadar',
        'PB-1 Islamabad'
      ];
      selectedHalqa = halqaNumbers.first;
    }
    setState(() {}); // Refresh UI
  }

  Future<void> _fetchElectionEndTime() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('elections')
          .doc('currentElection')
          .get();

      if (snapshot.exists) {
        var endTimeData = snapshot['electionEndDateTime'];
        if (endTimeData is Timestamp) {
          electionEndDateTime = endTimeData.toDate();
        } else if (endTimeData is String) {
          electionEndDateTime = DateTime.parse(endTimeData);
        }
        _startCountdown();
      } else {
        setState(() => isLoadingTime = false);
        print('Election end time not found.');
      }
    } catch (e) {
      setState(() => isLoadingTime = false);
      print('Error fetching election end time: $e');
    }
  }

  void _startCountdown() {
    if (electionEndDateTime == null) return;

    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final remaining = electionEndDateTime!.difference(now);

      if (remaining.isNegative) {
        timer.cancel();
        setState(() {
          isTimeOver = true;
          isLoadingTime = false;
        });
      } else {
        setState(() {
          timeRemaining = remaining;
          isLoadingTime = false;
        });
      }
    });
  }

  String _getFormattedTime() {
    if (timeRemaining == null) return '00:00:00';
    final hours = timeRemaining!.inHours.remainder(24).toString().padLeft(2, '0');
    final minutes = timeRemaining!.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = timeRemaining!.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoadingTime) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Loading Halqa Selection'),
          backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SpinKitFadingCircle(color: Colors.purple, size: 50),
              const SizedBox(height: 20),
              const Text('Please wait...', style: TextStyle(fontSize: 18)),
              if (!isTimeOver && timeRemaining != null)
                Text(
                  _getFormattedTime(),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
      );
    }

    if (isTimeOver) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Time Over'),
          backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        ),
        body: const Center(
          child: Text(
            'Election time is over!',
            style: TextStyle(fontSize: 20, color: Colors.red),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Halqa'),
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedAssembly,
              decoration: const InputDecoration(
                labelText: 'Select Assembly Type',
                border: OutlineInputBorder(),
              ),
              items: ['National Assembly', 'Provincial Assembly']
                  .map((assembly) => DropdownMenuItem(
                        value: assembly,
                        child: Text(assembly),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedAssembly = value!;
                  _initializeHalqas();
                });
              },
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: selectedHalqa,
              decoration: const InputDecoration(
                labelText: 'Select Halqa Number',
                border: OutlineInputBorder(),
              ),
              items: halqaNumbers
                  .map((halqa) => DropdownMenuItem(
                        value: halqa,
                        child: Text(halqa),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedHalqa = value!;
                });
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (selectedHalqa.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GenerateForm47Page(
                        halqaNumber: selectedHalqa,
                        seatType: selectedAssembly,
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a Halqa Number')),
                  );
                }
              },
              child: const Text('Search'),
            ),
          ],
        ),
      ),
    );
  }
}






class GenerateForm47Page extends StatefulWidget {
  final String halqaNumber;
  final String seatType;

  const GenerateForm47Page({Key? key, required this.halqaNumber, required this.seatType}) : super(key: key);

  @override
  _GenerateForm47PageState createState() => _GenerateForm47PageState();
}

class _GenerateForm47PageState extends State<GenerateForm47Page> {
  bool _isGenerating = false;
  bool _isLoading = true;
  bool _isButtonClicked = false;
  bool _showDownArrow = false;
  String _currentMessage = "";
  int _messageIndex = 0;
  Timer? _messageTimer;
  List<Map<String, dynamic>> _candidates = [];

  final ScrollController _scrollController = ScrollController();

  final List<String> _messages = [
    "It can take some time...",
    "Please wait while we generate Form 47...",
    "We're preparing your report, hang tight!",
  ];

  @override
  void initState() {
    super.initState();
    _fetchCandidates();
    _scrollController.addListener(_checkScrollPosition);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchCandidates() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String collectionName = widget.seatType == 'National Assembly' ? 'candidates_NA' : 'candidates_PA';
      QuerySnapshot candidateSnapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('halqa', isEqualTo: widget.halqaNumber)
          .get();

      List<Map<String, dynamic>> candidates = candidateSnapshot.docs.map((doc) {
        return {
          'candidateName': _formatCandidateName(doc['candidateName']),
          'partyName': _getShortPartyName(doc['party']),
          'appVotes': 0,
        };
      }).toList();

      String voteHalqaField = widget.seatType == 'National Assembly' ? 'naHalqa' : 'paHalqa';
      String voteCandidateField = widget.seatType == 'National Assembly' ? 'naCandidate' : 'paCandidate';
      String votePartyField = widget.seatType == 'National Assembly' ? 'naParty' : 'paParty';

      QuerySnapshot votesSnapshot = await FirebaseFirestore.instance
          .collection('votes')
          .where(voteHalqaField, isEqualTo: widget.halqaNumber)
          .get();

      for (var vote in votesSnapshot.docs) {
        String votedCandidate = vote[voteCandidateField];
        String votedParty = vote[votePartyField];

        for (var candidate in candidates) {
          if (candidate['candidateName'] == _formatCandidateName(votedCandidate) &&
              candidate['partyName'] == _getShortPartyName(votedParty)) {
            candidate['appVotes'] += 1;
          }
        }
      }

      setState(() {
        _candidates = candidates;
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching data: $e')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _checkScrollPosition() {
    if (_scrollController.position.pixels < _scrollController.position.maxScrollExtent) {
      setState(() {
        _showDownArrow = true;
      });
    } else {
      setState(() {
        _showDownArrow = false;
      });
    }
  }

  String _getShortPartyName(String fullPartyName) {
    switch (fullPartyName.toLowerCase()) {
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
        return fullPartyName;
    }
  }

  String _formatCandidateName(String name) {
    List<String> words = name.split(' ');
    String formattedName = "";
    for (int i = 0; i < words.length; i++) {
      formattedName += words[i] + " ";
      if ((i + 1) % 2 == 0 && i != words.length - 1) {
        formattedName += "\n";
      }
    }
    return formattedName.trim();
  }

  Future<void> _generatePdf() async {
    setState(() {
      _isGenerating = true;
      _isButtonClicked = true;
    });
    _startMessageAnimation();

    try {
      await Printing.sharePdf(
        bytes: await PDFGenerator(halqaNumber: widget.halqaNumber, seatType: widget.seatType).generatePdfBytes(),
        filename: 'Form_47.pdf',
      );

      _stopMessageAnimation();

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: Colors.green[100],
          title: const Icon(
            Icons.sentiment_very_satisfied ,
            color: Colors.green,
            size: 60,
          ),
          content: const Text(
            'Form 47 generated successfully!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.green),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      _stopMessageAnimation();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating PDF: $e')),
      );
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  void _startMessageAnimation() {
    _currentMessage = _messages[_messageIndex];
    _messageTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      setState(() {
        _messageIndex = (_messageIndex + 1) % _messages.length;
        _currentMessage = _messages[_messageIndex];
      });
    });
  }

  void _stopMessageAnimation() {
    _messageTimer?.cancel();
    _currentMessage = "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        title: const Text(
          'Generate Form 47',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: _isLoading
                    ? Center(
                        child: SpinKitFadingCircle(color: Colors.blue, size: 50.0),
                      )
                    : SingleChildScrollView(
                        controller: _scrollController,
                        scrollDirection: Axis.vertical,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: DataTable(
                              columnSpacing: 20.0,
                              dataRowHeight: 50,
                              headingRowColor: MaterialStateProperty.all(Colors.blueGrey[50]),
                              columns: const [
                                DataColumn(label: Text('Sr')),
                                DataColumn(label: Text('Candidate')),
                                DataColumn(label: Text('Party')),
                                DataColumn(label: Text('Votes')),
                              ],
                              rows: _candidates.asMap().entries.map((entry) {
                                int index = entry.key + 1;
                                var candidate = entry.value;
                                return DataRow(
                                  cells: [
                                    DataCell(Text(index.toString())),
                                    DataCell(Text(candidate['candidateName'])),
                                    DataCell(Text(candidate['partyName'])),
                                    DataCell(Text(candidate['appVotes'].toString())),
                                  ],
                                  color: MaterialStateProperty.resolveWith<Color?>(
                                    (Set<MaterialState> states) =>
                                        index % 2 == 0 ? Colors.grey[200] : Colors.white,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
              ),
              const Divider(thickness: 1, color: Colors.black),
             Container(
              padding: const EdgeInsets.all(16),
              color: _isButtonClicked ? Colors.grey[200] : Colors.white, // Changes background color when button is clicked
              child: Column(
                children: [
                  SizedBox(
                    width: 220, // Standard width for the button
                    height: 50, // Standard height for the button
                    child: ElevatedButton.icon(
                      icon: const Icon(
                        Icons.picture_as_pdf,
                        size: 24, // Icon size
                        color: Colors.white, // Icon color
                      ),
                      label: const Text(
                        'Generate & View Form47',
                        style: TextStyle(
                          fontSize: 14, // Font size for professional appearance
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isGenerating
                            ? Colors.grey // Disabled state color
                            : const Color.fromARGB(255, 52, 0, 148), // Default color
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12), // Rounded corners
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20), // Padding for balance
                        elevation: 4, // Elevation for a clean professional look
                      ),
                      onPressed: _isGenerating ? null : _generatePdf, // Disable button during processing
                    ),
                  ),
                  if (_isButtonClicked && _isGenerating)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        _currentMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.green, fontSize: 14),
                      ),
                    ),
                ],
              ),
            )

            ],
          ),
          if (_showDownArrow)
            Positioned(
              bottom: 70, // Above the divider
              left: MediaQuery.of(context).size.width / 2 - 20,
              child: IconButton(
                icon: const Icon(Icons.arrow_downward, size: 30, color: Colors.black),
                onPressed: () {
                  _scrollController.animateTo(
                    _scrollController.position.maxScrollExtent,
                    duration: const Duration(seconds: 1),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}












class PDFGenerator {
  final String halqaNumber;
  final String seatType;

  PDFGenerator({required this.halqaNumber, required this.seatType});

  Future<Uint8List> generatePdfBytes() async {
    final pdf = pw.Document();

    final List<Map<String, dynamic>> candidates = [];
    int totalAppVotes = 0;
    int totalMaleEvotes = 26; // Fixed number
    int totalFemaleEvotes = 17; // Fixed number
    int totalRegisteredMaleEvotes = 33; // Fixed number
    int totalRegisteredFemaleEvotes = 21; // Fixed number
    double turnoutEvoteRatio = 0;

    try {
      // Fetch Candidates
      String collectionName = seatType == 'National Assembly' ? 'candidates_NA' : 'candidates_PA';
      QuerySnapshot candidateSnapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('halqa', isEqualTo: halqaNumber)
          .get();

      candidates.addAll(candidateSnapshot.docs.map((doc) {
        return {
          'candidateName': doc['candidateName'],
          'partyName': doc['party'],
          'appVotes': 0,
        };
      }).toList());

      // Fetch Votes
      String voteHalqaField = seatType == 'National Assembly' ? 'naHalqa' : 'paHalqa';
      String voteCandidateField = seatType == 'National Assembly' ? 'naCandidate' : 'paCandidate';
      String votePartyField = seatType == 'National Assembly' ? 'naParty' : 'paParty';

      QuerySnapshot votesSnapshot = await FirebaseFirestore.instance
          .collection('votes')
          .where(voteHalqaField, isEqualTo: halqaNumber)
          .get();

      for (var vote in votesSnapshot.docs) {
        String votedCandidate = vote[voteCandidateField];
        String votedParty = vote[votePartyField];

        for (var candidate in candidates) {
          if (candidate['candidateName'] == votedCandidate &&
              candidate['partyName'] == votedParty &&
              vote[voteHalqaField] == halqaNumber) {
            candidate['appVotes'] += 1;
            totalAppVotes++;
          }
        }
      }

      turnoutEvoteRatio = (totalMaleEvotes + totalFemaleEvotes) /
          (totalRegisteredMaleEvotes + totalRegisteredFemaleEvotes) *
          100;

      // PDF Generation
      final currentTime = DateTime.now();
      final formattedDate = DateFormat('dd-MMM-yyyy').format(currentTime);
      final formattedTime = DateFormat('hh:mm:ss a').format(currentTime);

      final image = await imageFromAssetBundle('assets/stamp.png'); // Replace with your stamp image path

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(20),
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header Section
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'FORM-47',
                        style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text('(See Rule 84(1))', style: pw.TextStyle(fontSize: 12)),
                      pw.Text('Compilation of the Unofficial Results', style: pw.TextStyle(fontSize: 16)),
                      pw.Text(seatType, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ),

                // Constituency Name Section
                pw.SizedBox(height: 10),
                pw.Text('Constituency Name: $halqaNumber',
                    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),

                // Add Gap
                pw.SizedBox(height: 20),

                // E-Voting Details Section
                pw.Container(
                  decoration: pw.BoxDecoration(border: pw.Border.all()),
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('E-Voting Details', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                      pw.Text('a) Constituency Name: $halqaNumber'),
                      pw.Text(
                          'b) Total Registered E-Voters: Male: $totalRegisteredMaleEvotes Female: $totalRegisteredFemaleEvotes Total: ${totalRegisteredMaleEvotes + totalRegisteredFemaleEvotes}'),
                      pw.Text(
                          'c) Total E-Votes Casted: Male: $totalMaleEvotes Female: $totalFemaleEvotes Total: ${totalMaleEvotes + totalFemaleEvotes}'),
                      pw.Text('d) Turnout E-Vote Ratio: ${turnoutEvoteRatio.toStringAsFixed(2)}%'),
                      pw.Text('e) Total App Votes: $totalAppVotes'),
                    ],
                  ),
                ),

                // Add Gap Between E-Voting Details and Table
                pw.SizedBox(height: 20),

                // Table Section
                pw.Table.fromTextArray(
                  border: pw.TableBorder.all(),
                  headers: [
                    'Sr. No.',
                    'Candidate Name',
                    'Party Name',
                    'App Votes',
                    'Total Votes',
                  ],
                  data: candidates.asMap().entries.map((entry) {
                    int index = entry.key + 1;
                    var candidate = entry.value;
                    return [
                      index,
                      candidate['candidateName'],
                      candidate['partyName'],
                      candidate['appVotes'],
                      candidate['appVotes'], // Total votes = App votes
                    ];
                  }).toList(),
                ),

                // Footer Section
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Location: Online'),
                        pw.Text('Date: $formattedDate'),
                        pw.Text('Time: $formattedTime'),
                      ],
                    ),
                    pw.Container(
                      width: 120,
                      height: 120,
                      child: pw.Image(image, fit: pw.BoxFit.cover),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );

      return pdf.save();
    } catch (e) {
      throw Exception('Failed to generate PDF: $e');
    }
  }
}
