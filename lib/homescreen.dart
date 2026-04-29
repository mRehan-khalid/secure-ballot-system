import 'package:flutter/material.dart';
import 'voter_registration_dialog.dart'; // Import the dialog file
import 'B_complaint_page.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final double height;
  final Widget child;

  CustomAppBar({required this.child, this.height = kToolbarHeight});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height,
      child: child,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(150.0);
}

class ElectionCommissionPage extends StatefulWidget {
  @override
  _ElectionCommissionPageState createState() => _ElectionCommissionPageState();
}

class _ElectionCommissionPageState extends State<ElectionCommissionPage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onGridItemTapped(String label) {
    if (label == 'Request for \nE-Vote') {
      _showVoterRegistrationDialog();
    } else if (label == 'Complaint') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ComplaintScreen()),
      );
    } else {
      // Handle other grid item taps if necessary
      print('Tapped on $label');
    }
  }

  void _showVoterRegistrationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return VoterRegistrationDialog();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        height: 180, // Set the desired height
        child: AppBar(
          backgroundColor: Color.fromARGB(255, 52, 0, 148), // Dark blue color
          title: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/votinglogo.png', // Place your logo in the assets folder and update the path
                height: 70,
              ),
              SizedBox(height: 8), // Add spacing between the logo and text
              Text(
                'Election Commission of Pakistan',
                style: TextStyle(fontSize: 20), // Adjust font size if needed
              ),
            ],
          ),
          centerTitle: true,
          toolbarHeight: 150, // Adjust toolbar height
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search Your Name In Electoral Roll',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide(color: const Color.fromARGB(255, 0, 0, 0)), // Default border color
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide(color: Color.fromARGB(207, 47, 0, 176)), // Color when focused
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(child: _buildRow(0, isTopRow: true)),
                _buildFadingDivider(),
                Expanded(child: _buildRow(1)),
                _buildFadingDivider(),
                Expanded(child: _buildRow(2, isBottomRow: true)),
                _buildFadingDivider(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.explore, color: _selectedIndex == 0 ? Color.fromARGB(255, 52, 0, 148) : const Color.fromARGB(255, 3, 65, 117)),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flash_on, color: _selectedIndex == 1 ? Color.fromARGB(255, 52, 0, 148) : const Color.fromARGB(255, 3, 65, 117)),
            label: 'Current',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lock, color: _selectedIndex == 2 ? Color.fromARGB(255, 52, 0, 148) : const Color.fromARGB(255, 3, 65, 117)),
            label: 'Personal Vault',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo, color: _selectedIndex == 3 ? Color.fromARGB(255, 52, 0, 148) : const Color.fromARGB(255, 3, 65, 117)),
            label: 'Gallery',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.file_download, color: _selectedIndex == 4 ? Color.fromARGB(255, 52, 0, 148) : const Color.fromARGB(255, 3, 65, 117)),
            label: 'Downloads',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromARGB(255, 1, 39, 70),
        unselectedItemColor: Colors.blue,
        selectedLabelStyle: TextStyle(color: Colors.black, fontSize: 16),
        unselectedLabelStyle: TextStyle(color: Colors.black, fontSize: 14),
        selectedIconTheme: IconThemeData(size: 35),
        unselectedIconTheme: IconThemeData(size: 30),
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildRow(int rowIndex, {bool isTopRow = false, bool isBottomRow = false}) {
    List<Widget> rowItems = [];
    for (int i = 0; i < 3; i++) {
      if (i > 0) {
        if (isTopRow) {
          rowItems.add(_buildFadingVerticalDividerTop());
        } else if (isBottomRow) {
          rowItems.add(_buildFadingVerticalDividerBottom());
        } else {
          rowItems.add(_buildSolidVerticalDivider());
        }
      }
      rowItems.add(
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8.0), // Add padding to each block
            child: _buildGridItem(_getIconForIndex(rowIndex * 3 + i), _getLabelForIndex(rowIndex * 3 + i)),
          ),
        ),
      );
    }
    return Row(
      children: rowItems,
    );
  }

  Widget _buildFadingDivider() {
    return Container(
      height: 2, // Thicken the lines slightly
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.grey.withOpacity(0),
            Colors.grey,
            Colors.grey.withOpacity(0),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
    );
  }

  Widget _buildSolidDivider() {
    return Divider(height: 2, color: Colors.grey); // Thicken the lines slightly
  }

  Widget _buildSolidVerticalDivider() {
    return Container(
      width: 2, // Thicken the lines slightly
      color: Colors.grey,
    );
  }

  Widget _buildFadingVerticalDividerTop() {
    return Container(
      width: 2,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.grey.withOpacity(0),
            Colors.grey,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  Widget _buildFadingVerticalDividerBottom() {
    return Container(
      width: 2,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.grey,
            Colors.grey.withOpacity(0),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  IconData _getIconForIndex(int index) {
    switch (index) {
      case 0:
        return Icons.app_registration;
      case 1:
        return Icons.report_problem;
      case 2:
        return Icons.info;
      case 3:
        return Icons.how_to_vote;
      case 4:
        return Icons.bar_chart;
      case 5:
        return Icons.person;
      case 6:
        return Icons.help_outline;
      case 7:
        return Icons.privacy_tip;
      case 8:
        return Icons.feedback;
      default:
        return Icons.help;
    }
  }

  String _getLabelForIndex(int index) {
    switch (index) {
      case 0:
        return 'Request for \nE-Vote';
      case 1:
        return 'Complaint';
      case 2:
        return 'Voter Information';
      case 3:
        return 'Booth Navigator';
      case 4:
        return 'Results';
      case 5:
        return 'Candidate Information';
      case 6:
        return 'Help & Support';
      case 7:
        return 'Privacy Policy';
      case 8:
        return 'Feedback';
      default:
        return 'Unknown';
    }
  }

  Widget _buildGridItem(IconData icon, String label) {
    return InkWell(
      onTap: () => _onGridItemTapped(label),
      highlightColor: Colors.blue.shade900, // Darker highlight color
      splashColor: Colors.blue.shade700, // Darker splash color
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 50),
          SizedBox(height: 15),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
