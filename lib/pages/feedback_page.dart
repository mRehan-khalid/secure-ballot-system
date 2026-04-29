import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FeedbackPage extends StatefulWidget {
  @override
  _FeedbackPageState createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  double _rating = 4.0; // Default star rating
  String _selectedFeature = "";
  TextEditingController _exploreNextController = TextEditingController();

  // Feedback options relevant to Evote
  final List<String> features = [
    "Easy and secure voting",
    "Real-time results tracking",
    "Transparent vote recording",
    "User-friendly interface",
  ];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Method to submit feedback using the user's email as the document ID
  Future<void> _submitFeedback() async {
    User? user = _auth.currentUser;

    if (user == null) {
      _showMessage("User not logged in.");
      return;
    }

    String email = user.email!;
    String exploreNext = _exploreNextController.text;

    if (_selectedFeature.isEmpty) {
      _showMessage("Please select a feature you liked the most.");
      return;
    }

    try {
      // Save feedback to Firebase with the user's email as the document ID
      await _firestore.collection('Feedback').doc(email).set({
        'rating': _rating,
        'feature': _selectedFeature,
        'exploreNext': exploreNext,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Show success dialog
      _showSuccessDialog();
    } catch (e) {
      _showMessage("Failed to submit feedback. Please try again.");
    }
  }

  // Success dialog on submission
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent closing by tapping outside or back button
      builder: (context) {
        return AlertDialog(
          title: const Text("Feedback Submitted"),
          content: const Text("Thank you for your valuable feedback!"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
                _resetForm(); // Reset the form on "OK"
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  // Reset the form and refresh the page
  void _resetForm() {
    setState(() {
      _rating = 4.0; // Reset rating
      _selectedFeature = ""; // Clear selected feature
      _exploreNextController.clear(); // Clear text field
    });
  }

  // Display a message in case of errors or validations
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Feedback", style: TextStyle(fontSize: 18.0)),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  "How is your experience with Evote?",
                  style: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: RatingBar.builder(
                    initialRating: _rating,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 6.0),
                    itemBuilder: (context, _) => const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 50, // Large stars
                    ),
                    onRatingUpdate: (rating) {
                      setState(() {
                        _rating = rating;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                "What did you like the most?",
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 5),
              Column(
                children: features.map((feature) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                    child: RadioListTile(
                      title: Text(
                        feature,
                        style: const TextStyle(fontSize: 14.0),
                      ),
                      value: feature,
                      groupValue: _selectedFeature,
                      onChanged: (value) {
                        setState(() {
                          _selectedFeature = value!;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text(
                "What would you like to explore next?",
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _exploreNextController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: "We'd love to give you the full experience :)",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  contentPadding: const EdgeInsets.all(12.0),
                ),
                style: const TextStyle(fontSize: 14.0),
              ),
              const SizedBox(height: 30),
              Center(
                child: ElevatedButton(
                  onPressed: _submitFeedback,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 50.0,
                      vertical: 15.0,
                    ),
                    textStyle: const TextStyle(fontSize: 16.0),
                  ),
                  child: const Text("Send Feedback"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
