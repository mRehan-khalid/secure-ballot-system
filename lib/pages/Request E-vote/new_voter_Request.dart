// ignore_for_file: file_names, unnecessary_const

import 'package:flutter/material.dart';
import 'Info_page.dart'; // Make sure this points to the correct file for VoterRegistrationInfoPage

class NewVoterRegistrationPage extends StatelessWidget {
  void _navigateToVoterRegistrationInfoPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VoterRegistrationInfoPage(), // Ensure it navigates to VoterRegistrationInfoPage
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'New Voter Registration',
          style: TextStyle(fontSize: 16),
        ),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81), // Dark purple color
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: double.infinity, // Make the container cover the full width
                        padding: const EdgeInsets.all(10.0),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 230, 230, 250), // Light purple color
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Column(
                          children: [
                            Image.asset(
                              'assets/logo.png', // Replace with your logo asset
                              height: 120,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Voter Registration',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color.fromARGB(255, 0, 0, 81),
                                fontFamily: 'Roboto',
                              ),
                            ),
                            const Text(
                              'Election Commission of Pakistan',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color.fromARGB(255, 0, 0, 81),
                                fontFamily: 'Roboto',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Hello',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color.fromARGB(255, 46, 114, 48),
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: 'My name is ',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              fontFamily: 'Roboto',
                            ),
                          ),
                          TextSpan(
                            text: 'Voter SB\n',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color.fromARGB(255, 28, 17, 187),
                              fontFamily: 'Roboto',
                            ),
                          ),
                          TextSpan(
                            text: 'I am your personal digital assistant',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color.fromARGB(255, 112, 110, 110),
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Roboto',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Divider(color: Colors.black, thickness: 2),
                    const Text(
                      "I'll assist you and explain each step during the process of new voter registration",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Roboto',
                      ),
                    ),
                    const Divider(color: Colors.black, thickness: 2),
                    const SizedBox(height: 8),
                    const Text(
                      'Your form will be submitted to the Electoral Registration officer \n\nYou will get a reference number to track your application.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color.fromARGB(255, 112, 110, 110),
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16), // Space between content and button
            Center(
              child: SizedBox(
                height: 60,
                width: 200,
                child: ElevatedButton(
                  onPressed: () {
                    // Directly navigate to the VoterRegistrationInfoPage
                    _navigateToVoterRegistrationInfoPage(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 0, 0, 81), // Button color
                    padding: const EdgeInsets.symmetric(horizontal: 33, vertical: 12), // Bigger button
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    "Let's Start",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Roboto',
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
