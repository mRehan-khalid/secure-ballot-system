import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fyp_project/pages/cast_vote.dart';
import 'package:lottie/lottie.dart'; 


class BoothNavigatorPage extends StatefulWidget {
  @override
  _BoothNavigatorPageState createState() => _BoothNavigatorPageState();
}

class _BoothNavigatorPageState extends State<BoothNavigatorPage> {
  DateTime? _electionStartDateTime;
  Duration _timeLeft = const Duration();
  bool _canVote = false;
  bool _isFetching = true;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _cnicController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchElectionStartDetails();
  }

  // Fetch the election start details from Firestore
  Future<void> _fetchElectionStartDetails() async {
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('elections')
          .doc('currentElection')
          .get();

      if (snapshot.exists) {
        var data = snapshot.data() as Map<String, dynamic>;

        // Fetching the election start time stored in ISO 8601 format
        String startDateTimeString = data['electionStartDateTime'];

        // Parse the ISO 8601 formatted string into a DateTime object
        _electionStartDateTime = DateTime.parse(startDateTimeString);

        _startCountdown();
      } else {
        _showError("No election schedule available.");
      }
    } catch (e) {
      _showError("Error fetching data: ${e.toString()}");
    } finally {
      setState(() {
        _isFetching = false;
      });
    }
  }

  // Start the countdown
  void _startCountdown() {
    if (_electionStartDateTime != null) {
      setState(() {
        _timeLeft = _electionStartDateTime!.difference(DateTime.now());
        _canVote = _timeLeft.isNegative;
      });

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _startCountdown(); // Recursively update the countdown every second
        }
      });
    }
  }

  // Show error messages
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // CNIC Verification Logic
  Future<void> _verifyCnicAndProceed(BuildContext context) async {
    String inputCnic = _cnicController.text.trim();
    String? userEmail = _auth.currentUser?.email;

    if (userEmail == null) {
      _showError("User is not logged in.");
      return;
    }

    try {
      // Fetch voter data from Firestore
      QuerySnapshot query = await FirebaseFirestore.instance
          .collection('approved_voters')
          .where('email', isEqualTo: userEmail)
          .where('cnic', isEqualTo: inputCnic)
          .get();

      if (query.docs.isNotEmpty) {
        _showVerificationSuccess(userEmail, inputCnic);
      } else {
        _showError("CNIC does not match.");
      }
    } catch (e) {
      _showError("Error verifying CNIC: ${e.toString()}");
    }
  }

  // Show success animation
  void _showVerificationSuccess(String userEmail, String voterCnic) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset(
                'assets/animations/checkmark.json',
                width: 150,
                height: 150,
                repeat: false,
              ),
              const SizedBox(height: 10),
              const Text(
                "CNIC Verified!",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      },
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context); // Close the dialog
      _navigateToVotingPage(userEmail, voterCnic);
    });
  }

  // Navigate to Halqa Voting Page
  void _navigateToVotingPage(String userEmail, String voterCnic) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NAVotingPage(
          seatType: 'National Assembly',
          voterCnic: _cnicController.text.trim(),
          userEmail: _auth.currentUser?.email ?? '',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SecureBallot'),
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        foregroundColor: Colors.white,
      ),
      body: _isFetching
          ? const Center(child: CircularProgressIndicator())
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_electionStartDateTime != null) ...[
                  Text(
                    _canVote ? "Voting is now open!" : "Election starts in:",
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  if (!_canVote)
                    Text(
                      "${_timeLeft.inHours}:${_timeLeft.inMinutes.remainder(60).toString().padLeft(2, '0')}:${_timeLeft.inSeconds.remainder(60).toString().padLeft(2, '0')}",
                      style: const TextStyle(fontSize: 20),
                    ),
                ] else ...[
                  const Text("No election schedule available."),
                ],
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _cnicController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Enter CNIC (without dashes)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _canVote ? () => _verifyCnicAndProceed(context) : null,
                  child: const Text("Cast Vote"),
                ),
              ],
            ),
    );
  }
}
