import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fyp_project/pages/Request%20E-vote/voting_reg_form.dart';
import 'package:fyp_project/pages/User_home_page.dart';

class VoterRegistrationInfoPage extends StatefulWidget {
  const VoterRegistrationInfoPage({super.key});

  @override
  _VoterRegistrationInfoPageState createState() =>
      _VoterRegistrationInfoPageState();
}

class _VoterRegistrationInfoPageState extends State<VoterRegistrationInfoPage> {
  int _selectedOption = -1;

  void _navigateToHomePage() {
    Navigator.pop(context);
  }

  void _navigateToCitizenPage() {
    if (_selectedOption == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an option to proceed')),
      );
    } else {
      _saveFirstPageData(_selectedOption == 0 ? "Yes" : "No").then((_) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CitizenSelectionPage()),
        );
      }).catchError((error) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Failed to save registration. Try again later.')),
        );
      });
    }
  }

  Future<void> _saveFirstPageData(String voteType) async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      CollectionReference voters =
          FirebaseFirestore.instance.collection('voter_registration');

      await voters.doc(user.email).set({
        'first_voter': voteType,
      }, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(260.0),
        child: AppBar(
          backgroundColor: const Color.fromARGB(255, 52, 0, 148),
          flexibleSpace: Column(
            children: [
              const Text(
                '\nNew Voter Registration',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.yellow[700], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Things you should know!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.yellow[700],
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white, thickness: 1, indent: 20, endIndent: 20),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'It indicates that you have not applied for voting across the country nor you have submitted any request for inclusion of your name in the electoral roll.',
                            style: TextStyle(fontSize: 11, color: Colors.white),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'It indicates that you have a CNIC card and you are above 18 years old.',
                            style: TextStyle(fontSize: 11, color: Colors.white),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'It indicates that you are applying at least 15 days before for your inclusion in the electoral roll.',
                            style: TextStyle(fontSize: 11, color: Colors.white),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Are you applying for the voter ID first time?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            _buildOption(0, 'Yes', 'I am voting for the first time'),
            const SizedBox(height: 14),
            _buildOption(1, 'No', 'It’s not my first vote'),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: screenWidth * 0.2,
                  child: ElevatedButton(
                    onPressed: _navigateToHomePage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white, size: 28),
                  ),
                ),
                const SizedBox(width: 5),
                SizedBox(
                  width: screenWidth * 0.7,
                  child: ElevatedButton(
                    onPressed: _navigateToCitizenPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 52, 0, 148),
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(int value, String title, String subtitle) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOption = value;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: _selectedOption == value
                ? const Color.fromARGB(255, 52, 0, 148)
                : Colors.grey,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: RadioListTile(
          value: value,
          groupValue: _selectedOption,
          onChanged: (int? newValue) {
            setState(() {
              _selectedOption = newValue!;
            });
          },
          title: Text(title),
          subtitle: Text(subtitle),
          activeColor: const Color.fromARGB(255, 52, 0, 148),
        ),
      ),
    );
  }
}

class CitizenSelectionPage extends StatefulWidget {
  const CitizenSelectionPage({super.key});

  @override
  _CitizenSelectionPageState createState() => _CitizenSelectionPageState();
}

class _CitizenSelectionPageState extends State<CitizenSelectionPage> {
  int _selectedOption = -1;

  void _navigateToNextOrHome() {
    if (_selectedOption == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an option to proceed')),
      );
    } else {
      if (_selectedOption == 2) {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('We’re extremely sorry'),
              content: const Text(
                'According to Section-27 of Elections Act, 2017 "Only individuals who are citizens of Pakistan are entitled to register as voters". However, you can enjoy the facility of seeing the results once the elections are over!',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => ElectionCommissionPage()),
                    );
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      } else {
        _saveCitizenData(_selectedOption == 0
                ? "Residing in Pakistan"
                : "Residing Outside Pakistan")
            .then((_) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => GeneralInformationPage()),
          );
        });
      }
    }
  }

  Future<void> _saveCitizenData(String citizenStatus) async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      CollectionReference voters =
          FirebaseFirestore.instance.collection('voter_registration');

      await voters.doc(user.email).set({
        'citizen_status': citizenStatus,
      }, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(210.0),
        child: AppBar(
          backgroundColor: const Color.fromARGB(255, 52, 0, 148),
          flexibleSpace: Column(
            children: [
              const Text(
                '\nNew Voter Registration',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.yellow[700], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Things you should know!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.yellow[700],
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white, thickness: 1, indent: 20, endIndent: 20),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'It indicates that your voting application is valid only if you are a citizen of Pakistan.',
                            style: TextStyle(fontSize: 11, color: Colors.white),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'You can either reside in Pakistan or abroad but must have valid citizenship.',
                            style: TextStyle(fontSize: 11, color: Colors.white),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Are you a citizen of Pakistan?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            _buildOption(0, 'Yes', 'a Pakistani citizen (Residing in Pakistan)'),
            const SizedBox(height: 14),
            _buildOption(
                1, 'Yes', 'a Pakistani citizen (Residing Outside Pakistan)'),
            const SizedBox(height: 14),
            _buildOption(2, 'No', 'Not a Pakistani Citizen'),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: screenWidth * 0.2,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white, size: 28),
                  ),
                ),
                const SizedBox(width: 5),
                SizedBox(
                  width: screenWidth * 0.7,
                  child: ElevatedButton(
                    onPressed: _navigateToNextOrHome,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 52, 0, 148),
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(int value, String title, String subtitle) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOption = value;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: _selectedOption == value
                ? const Color.fromARGB(255, 52, 0, 148)
                : Colors.grey,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: RadioListTile(
          value: value,
          groupValue: _selectedOption,
          onChanged: (int? newValue) {
            setState(() {
              _selectedOption = newValue!;
            });
          },
          title: Text(title),
          subtitle: Text(subtitle),
          activeColor: const Color.fromARGB(255, 52, 0, 148),
        ),
      ),
    );
  }
}

void main() {
  runApp(const MaterialApp(
    home: VoterRegistrationInfoPage(),
  ));
}
