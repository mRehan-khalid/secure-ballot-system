import 'package:flutter/material.dart';
import 'package:fyp_project/pages/admin/edit_candidate_details.dart';
import 'package:fyp_project/pages/admin/edit_party_details.dart';
import 'package:fyp_project/pages/admin/insert_candidate_details.dart';
import 'package:fyp_project/pages/admin/insert_party_details.dart';

class ManageCandidatesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Candidates'),
        backgroundColor: Color.fromARGB(255, 0, 0, 81),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildButton(context, 'Insert Party Details', Colors.blue, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => InsertPartyDetailsPage()),
              );
            }),
            _buildButton(context, 'View Party Details', Colors.green, () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EditPartyDetailsPage()),
              );
            }),
            _buildButton(context, 'Insert Candidate Details', Colors.orange, () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => InsertCandidateDetailsPage()),
              );
            }),
            _buildButton(context, 'View Candidate Details', Colors.red, () {
                Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HalqaNumbersPage()),
              );


            }),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(BuildContext context, String text, Color color, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: EdgeInsets.symmetric(vertical: 16.0),
        ),
        child: Text(
          text,
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
