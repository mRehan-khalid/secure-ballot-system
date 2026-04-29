import 'package:flutter/material.dart';
import 'new_voter_registration_page.dart'; // Import new pages
import 'overseas_voter_registration_page.dart';

class VoterRegistrationDialog extends StatelessWidget {
  void _navigateTo(BuildContext context, Widget page) {
    Navigator.of(context).pop(); // Close the dialog
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)), 
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: Icon(Icons.close),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  'Voter Services',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                _buildDialogOption(
                  context,
                  'New Voter Registration, Residing in Pakistan',
                  NewVoterRegistrationPage(),
                ),
                _buildDialogOption(
                  context,
                  'Overseas Voter Registration',
                  OverseasVoterRegistrationPage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogOption(BuildContext context, String text, Widget page) {
    return InkWell(
      onTap: () => _navigateTo(context, page),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Text(
            text,
            style: TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
