import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:lottie/lottie.dart';
import '../blockchain_service.dart';
import 'invoice_page.dart';

class ConfirmationPage extends StatefulWidget {
  final String userEmail;
  final Map<String, dynamic> naCandidate;
  final Map<String, dynamic> paCandidate;
  final String paHalqa;
  final String naHalqa;
  

  ConfirmationPage({super.key, 
    required this.userEmail,
    required this.naCandidate,
    required this.paCandidate,
     required this.naHalqa,
    required this.paHalqa,
  });

  @override
  _ConfirmationPageState createState() => _ConfirmationPageState();
}

class _ConfirmationPageState extends State<ConfirmationPage> {
  Map<String, dynamic>? voterDetails;
  DateTime? electionEndDateTime;
  Duration? timeRemaining;
  Timer? countdownTimer;
  bool isVoterLoading = true;
  bool isCountdownLoading = true;
  bool isTimeOver = false;
  bool isSaving = false;

  late final BlockchainService _blockchainService;

  @override
  void initState() {
    super.initState();
    _blockchainService = BlockchainService(widget.userEmail);
    fetchVoterDetails();
    fetchElectionEndTime();
  }

  Future<void> fetchVoterDetails() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('approved_voters')
          .doc(widget.userEmail)
          .get();

      if (snapshot.exists) {
        setState(() {
          voterDetails = snapshot.data();
          isVoterLoading = false;
        });
      } else {
        setState(() => isVoterLoading = false);
        print('Voter details not found.');
      }
    } catch (e) {
      setState(() => isVoterLoading = false);
      print('Error fetching voter details: $e');
    }
  }

  Future<void> fetchElectionEndTime() async {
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
        startCountdown();
      } else {
        print('Election end time not found.');
      }
    } catch (e) {
      print('Error fetching election end time: $e');
    }
  }

  void startCountdown() {
    if (electionEndDateTime == null) return;

    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final remaining = electionEndDateTime!.difference(now);

      if (remaining.isNegative) {
        timer.cancel();
        setState(() => isTimeOver = true);
        showTimeOverDialog();
      } else {
        setState(() {
          timeRemaining = remaining;
          isCountdownLoading = false;
        });
      }
    });
  }

  Future<void> saveDataToFirebase() async {
    try {
      await FirebaseFirestore.instance.collection('votes').add({
        'voterName': '${voterDetails?['firstName']} ${voterDetails?['lastName']}',
        'cnic': voterDetails?['cnic'] ?? '',
        'email': voterDetails?['email'] ?? '',
        'country': voterDetails?['country'] ?? 'N/A',
        'votingDate': DateFormat.yMd().format(DateTime.now()),
        'votingTime': DateFormat.jm().format(DateTime.now()),
        'naHalqa': widget.naHalqa,
        'naCandidate': widget.naCandidate['candidateName'] ?? '',
        'naParty': widget.naCandidate['partyName'] ?? '',
        'naSymbol': widget.naCandidate['partySymbol'] ?? '',
        'paHalqa': widget.paHalqa,
        'paCandidate': widget.paCandidate['candidateName'] ?? '',
        'paParty': widget.paCandidate['partyName'] ?? '',
        'paSymbol': widget.paCandidate['partySymbol'] ?? '',
      });
    } catch (e) {
      print('Error saving data to Firebase: $e');
    }
  }

  Future<void> checkDuplicateVote() async {
    final cnic = voterDetails?['cnic'] ?? '';
    final duplicateSnapshot = await FirebaseFirestore.instance
        .collection('votes')
        .where('cnic', isEqualTo: cnic)
        .get();

    if (duplicateSnapshot.docs.isNotEmpty) {
      showDuplicateDialog();
    } else {
      await saveDataToBlockchain();
    }
  }

  Future<void> saveDataToBlockchain() async {
    setState(() => isSaving = true);

    showLottieAnimation();

    try {
      final String privateKey = voterDetails?['private_key'] ?? '';

      if (privateKey.isEmpty) {
        throw Exception("Private key is missing for the voter.");
      }

      final List<String> naCandidateDetails = [
        widget.naCandidate['candidateName'] ?? '',
        widget.naCandidate['partyName'] ?? '',
        widget.naCandidate['partySymbol'] ?? '',
      ];

      final List<String> paCandidateDetails = [
        widget.paCandidate['candidateName'] ?? '',
        widget.paCandidate['partyName'] ?? '',
        widget.paCandidate['partySymbol'] ?? '',

      ];

      await _blockchainService.castVote(
        '${voterDetails?['firstName']} ${voterDetails?['lastName']}',
        voterDetails?['cnic'] ?? '',
        voterDetails?['email'] ?? '',
        voterDetails?['country'] ?? 'N/A',
        DateFormat.yMd().format(DateTime.now()),
        DateFormat.jm().format(DateTime.now()),
        widget.naHalqa,
        naCandidateDetails,
        widget.paHalqa,
        paCandidateDetails,
      );

      await saveDataToFirebase();

      Navigator.pop(context); // Close the Lottie animation dialog
      showSuccessDialog();
    } catch (e) {
      Navigator.pop(context); // Close the Lottie animation dialog on error
      print('Error saving data to blockchain: $e');
    } finally {
      setState(() => isSaving = false);
    }
  }

  void showLottieAnimation() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset(
                'assets/animations/Election-box.json',
                width: 150,
                height: 150,
                repeat: true,
              ),
              const SizedBox(height: 10),
              MessageWidget(),
            ],
          ),
        );
      },
    );
  }

  void showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 50, color: Colors.green),
            SizedBox(height: 10),
            Text('Your vote has been successfully recorded!'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => InvoicePage(
                    voterDetails: voterDetails ?? {},
                    naCandidate: widget.naCandidate,
                    naHalqa: widget.naHalqa,
                    paHalqa: widget.paHalqa,
                    paCandidate: widget.paCandidate,
                    electionEndDateTime: electionEndDateTime,
                  ),
                ),
              );
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void showDuplicateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Duplicate CNIC'),
        content: const Text('You cannot cast more than 1 vote with the same CNIC.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void showTimeOverDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sentiment_dissatisfied, size: 50, color: Colors.red),
            SizedBox(height: 10),
            Text(
              'Oops... Time\'s up!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('You missed the voting window!'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              Navigator.pop(context);
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }

String getFormattedTime() {
  if (timeRemaining == null) return '00:00:00';

  final hours = timeRemaining!.inHours.remainder(24); // Hours within a day
  final minutes = timeRemaining!.inMinutes.remainder(60); // Minutes within an hour
  final seconds = timeRemaining!.inSeconds.remainder(60); // Seconds within a minute

  return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}


  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Your Vote'),
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                isCountdownLoading
                  ? const Center(child: CircularProgressIndicator())
                  : buildCountdownTimer(),

              const SizedBox(height: 20),
              isVoterLoading
                  ? const Center(child: CircularProgressIndicator())
                  : buildVoterDetails(),
              const Divider(),
              buildVoteBox('Vote 1: National Assembly', widget.naCandidate,
                  Colors.lightGreen[100]!, widget.naHalqa,),
              const Divider(),
              buildVoteBox('Vote 2: Provincial Assembly', widget.paCandidate,
                  Colors.grey[300]!, widget.paHalqa,),

                  
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isTimeOver ? null : checkDuplicateVote,
                child: isSaving
                    ? const CircularProgressIndicator()
                    : const Text('Confirm and Cast Vote'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildVoterDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildLabelValueRow('Name:',
            '${voterDetails?['firstName']} ${voterDetails?['lastName']}'),
        buildLabelValueRow('CNIC:', voterDetails?['cnic']),
        buildLabelValueRow('Email:', voterDetails?['email']),
        buildLabelValueRow('Country:', voterDetails?['country'] ?? 'N/A'),
        buildLabelValueRow(
            'Voting Date:', DateFormat.yMd().format(DateTime.now())),
        buildLabelValueRow(
            'Voting Time:', DateFormat.jm().format(DateTime.now())),
      ],
    );
  }

  Widget buildLabelValueRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value ?? 'N/A'),
        ],
      ),
    );
  }

  Widget buildVoteBox(String title, Map<String, dynamic> candidate, Color color, String halqa) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          buildLabelValueRow('Candidate:', candidate['candidateName']),
          buildLabelValueRow('Party:', candidate['partyName']),
          buildLabelValueRow('Symbol:', candidate['partySymbol']),
          buildLabelValueRow('Halqa:', halqa),
        ],
      ),
    );
  }

  Widget buildCountdownTimer() {
  return Stack(
    children: [
      // Main Container for Countdown Timer
      Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.pinkAccent, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 16.0), // Space for legend
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildTimeUnit(getHours(), 'HRS'),
              _buildColon(),
              _buildTimeUnit(getMinutes(), 'MIN'),
              _buildColon(),
              _buildTimeUnit(getSeconds(), 'SEC'),
            ],
          ),
        ),
      ),

      Positioned(
        top: -6,
        left: 0,
        right: 0,
        child: Align(
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            color: Colors.white, 
            child: const Text(
              'Voring ends in',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

// Helper method to build time units (hours, minutes, seconds)
Widget _buildTimeUnit(String value, String label) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        value,
        style: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.pinkAccent,
        ),
      ),
      Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Colors.grey,
        ),
      ),
    ],
  );
}

// Helper method to build the colon between time units
Widget _buildColon() {
  return const Padding(
    padding: EdgeInsets.symmetric(horizontal: 4.0),
    child: Text(
      ':',
      style: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.pinkAccent,
      ),
      textAlign: TextAlign.center,
    ),
  );
}

// Methods to fetch formatted time values (hours, minutes, seconds)
String getHours() {
  return timeRemaining != null
      ? timeRemaining!.inHours.remainder(24).toString().padLeft(2, '0')
      : '00';
}

String getMinutes() {
  return timeRemaining != null
      ? timeRemaining!.inMinutes.remainder(60).toString().padLeft(2, '0')
      : '00';
}

String getSeconds() {
  return timeRemaining != null
      ? timeRemaining!.inSeconds.remainder(60).toString().padLeft(2, '0')
      : '00';
}

}



class MessageWidget extends StatefulWidget {
  const MessageWidget({super.key});

  @override
  _MessageWidgetState createState() => _MessageWidgetState();
}

class _MessageWidgetState extends State<MessageWidget> {
  String currentMessage = "Casting Your Votes...";

  @override
  void initState() {
    super.initState();
    _startMessageSequence();
  }

  void _startMessageSequence() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        currentMessage = "Securing your ballot...";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      currentMessage,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      textAlign: TextAlign.center,
    );
  }
}
