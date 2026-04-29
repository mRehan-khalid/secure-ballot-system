import 'package:flutter/material.dart';
import 'otp_verification_dialog.dart'; // Import the OTP verification dialog
import 'voting_request_page.dart'; 


class NewVoterRegistrationPage extends StatelessWidget {
  void _navigateToVoterDetailsPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VotingRequestPage(), // Replace with your next page
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, // This ensures the layout adjusts when the keyboard appears
      appBar: AppBar(
        title: Text('New Voter Registration'),
        backgroundColor: Color.fromARGB(255, 0, 0, 81), // Dark purple color
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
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
            Center(
              child: Container(
                width: double.infinity, // Make the container cover the full width
                padding: EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Color.fromARGB(255, 230, 230, 250), // Light purple color
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/logo.png', // Replace with your logo asset
                      height: 130,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Voter Registration',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Color.fromARGB(255, 0, 0, 81),
                        fontFamily: 'Roboto',
                      ),
                    ),
                    Text(
                      'Election Commission of Pakistan',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color.fromARGB(255, 0, 0, 81),
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 28),
            Text(
              'Hello',
              style: TextStyle(
                fontSize: 20,
                color: const Color.fromARGB(255, 46, 114, 48),
                fontFamily: 'Roboto',
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'My name is Voter Rehan\n',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontFamily: 'Roboto',
                    ),
                  ),
                  TextSpan(
                    text: 'I am your personal digital assistant',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color.fromARGB(255, 112, 110, 110),
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Divider(color: Colors.black, thickness: 2),
            Text(
              "I'll assist you and explain each step during the process of new voter registration",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontFamily: 'Roboto',
              ),
            ),
            Divider(color: Colors.black, thickness: 2),
            SizedBox(height: 8),
            Text(
              'Your form will be submitted to the\nElectoral Registration officer\n\nYou will get reference number to\ntrack your application.',
              style: TextStyle(
                fontSize: 16,
                color: Color.fromARGB(255, 112, 110, 110),
                fontWeight: FontWeight.w500,
                fontFamily: 'Roboto',
              ),
            ),
            Spacer(),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  // Show the OTP dialog on the same screen
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return OTPVerificationDialog(
                        onVerified: () => _navigateToVoterDetailsPage(context),
                      );
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 0, 0, 81), // Button color
                  padding: EdgeInsets.symmetric(horizontal: 33, vertical: 16), // Bigger button
                  shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "Let's Start",
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Roboto',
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
