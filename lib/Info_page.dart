import 'package:flutter/material.dart';
import 'new_voter_registration_page.dart'; // Import the NewVoterRegistrationPage

class VoterRegistrationInfoPage extends StatefulWidget {
  @override
  _VoterRegistrationInfoPageState createState() => _VoterRegistrationInfoPageState();
}

class _VoterRegistrationInfoPageState extends State<VoterRegistrationInfoPage> {
  int _selectedOption = -1;

  void _navigateToNextPage() {
    Navigator.of(context).pop();
  }

  void _navigateToPreviousPage() {
    if (_selectedOption != -1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => NewVoterRegistrationPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select an option to proceed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(240.0), // Increase the height of the AppBar
        child: AppBar(
          backgroundColor: Color.fromARGB(255, 52, 0, 148), // Dark purple color
          flexibleSpace: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'New Voter Registration',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.yellow[700], size: 24),
                  SizedBox(width: 8),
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
              Divider(color: Colors.white, thickness: 1, indent: 20, endIndent: 20), // Add a line after "Things you should know!"
              SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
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
                            'It indicates that you have not applied for voter card across the country nor you have submitted any request for inclusion of your name in the electoral roll.',
                            style: TextStyle(fontSize: 14, color: Colors.white),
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
                            'It indicates that you have a voter card or you have submitted a request for inclusion of your name in the electoral roll anywhere in the country.',
                            style: TextStyle(fontSize: 14, color: Colors.white),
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
            SizedBox(height: 16),
            Text(
              'Are you applying for the voter ID first time?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            _buildOption(0, 'Yes', 'I am applying for the first time'),
            SizedBox(height: 16),
            _buildOption(1, 'No', 'I already have voter ID'),
            Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _navigateToPreviousPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red, // Red color for the back button
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Icon(Icons.arrow_back, color: Colors.white, size: 30),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _navigateToNextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 52, 0, 148), // Purple color for the next button
                      padding: EdgeInsets.symmetric(vertical: 20), // Bigger button
                    ),
                    child: Text(
                      'Next',
                      style: TextStyle(fontSize: 18),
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
            color: _selectedOption == value ? Color.fromARGB(255, 52, 0, 148) : Colors.grey,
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
          activeColor: Color.fromARGB(255, 52, 0, 148),
        ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: VoterRegistrationInfoPage(),
  ));
}
