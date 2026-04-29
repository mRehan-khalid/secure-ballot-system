import 'package:flutter/material.dart';

class OverseasVoterRegistrationPage extends StatelessWidget {
  const OverseasVoterRegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Overseas Voter Registration'),
        backgroundColor: const Color(0xFF01579B),
      ),
      body: const Center(
        child: Text('Overseas Voter Registration Page'),
      ),
    );
  }
}
