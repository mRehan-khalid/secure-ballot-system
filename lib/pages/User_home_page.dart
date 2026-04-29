// ignore_for_file: unused_import, file_names

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp_project/auth/login_or_register.dart';
import 'package:fyp_project/components/drawer.dart';
import 'package:fyp_project/pages/User_Settings.dart';
import 'package:fyp_project/pages/form47.dart';
import 'package:fyp_project/pages/live_results.dart';
import 'package:fyp_project/pages/candidate_info/Candidate_Info.dart';
import 'package:fyp_project/pages/results_graph.dart';
import 'package:fyp_project/pages/view_invoice.dart';
import 'profile_page.dart';
import 'Request E-vote/voter_services.dart';
import 'B_complaint_page.dart';
import 'booth_navigator_page.dart'; 
import 'voter_info_page.dart'; 
import 'feedback_page.dart';
import 'results_page.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final double height;
  final Widget child;

  CustomAppBar({super.key, required this.child, this.height = kToolbarHeight});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: preferredSize.height,
      child: child,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(180.0);
}

class ElectionCommissionPage extends StatefulWidget {
  const ElectionCommissionPage({super.key});

  @override
  _ElectionCommissionPageState createState() => _ElectionCommissionPageState();
}

class _ElectionCommissionPageState extends State<ElectionCommissionPage> {
  int _selectedIndex = 0;
  final currentUser = FirebaseAuth.instance.currentUser!;
  final textController = TextEditingController();


void _onItemTapped(int index) {
  Widget page;
  if (index == 0) {
    page = const ElectionCommissionPage();
  } else if (index == 1) {
    page = SettingsPage();
  } else {
    return; // No action if index does not match
  }

  Navigator.pushReplacement(
    context,
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0); // Start from right
        const end = Offset.zero; // End at current position
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
    ),
  );
}



  void _onGridItemTapped(String label) {
    if (label == 'Request for \nE-Vote') {
      _showVoterRegistrationDialog();
    } else if (label == 'Track Application') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) =>  TrackApplicationStatus()),
      );
    } else if (label == 'Cast E-Vote') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => BoothNavigatorPage()),
      );
    } else if (label == 'Candidate Information') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => CandidateInfoPage()),
      );
    } else if (label == 'Voter Information') {
     
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => VoterDetailsPage(), // Pass the correct voterId
      ),);
    } else if (label == 'Results') {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TopCandidatesPage( )), // Pass Web3Client and contractAddress
    );
  }else if (label == 'Feedback') {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FeedbackPage()), // Pass Web3Client and contractAddress
    );
  } else if (label == 'Form 47') {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) =>  HalqaSelectionPage()), // Pass Web3Client and contractAddress
    );
  } else if (label == 'Contact Us') {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) =>  ComplaintScreen()), // Pass Web3Client and contractAddress
    );
  }  else {
      print('Tapped on $label');
    }
  }

  void _showVoterRegistrationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const VoterRegistrationDialog();
      },
    );
  }

  // Sign user out
  void signOut() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => const LoginOrRegister()),
        );
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: Text(e.toString()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        height: 200,
        child: AppBar(
          backgroundColor: const Color.fromARGB(255, 52, 0, 148),
          title: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/votinglogo.png',
                height: 80,
              ),
              const SizedBox(height: 6),
              const Text(
                'Secure-Ballot Voting',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ],
          ),
          centerTitle: true,
          toolbarHeight: 150,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              onPressed: signOut,
              icon: const Icon(Icons.logout),
              color: Colors.white,
            ),
          ],
        ),
      ),
      drawer: MyDrawer(
        onProfileTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfilePage()),
          );
        },
        onSignOut: signOut,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 100,
            width: 400,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search Your Name In Electoral Roll',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 125, 125, 125)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(
                        color: Color.fromARGB(207, 47, 0, 176)),
                  ),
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
        type: BottomNavigationBarType.fixed,
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),

        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromARGB(255, 52, 0, 148),
        unselectedItemColor: const Color.fromARGB(255, 60, 60, 60),
        selectedIconTheme: const IconThemeData(size: 30),
        unselectedIconTheme: const IconThemeData(size: 24),
        onTap: _onItemTapped,
      ),
      resizeToAvoidBottomInset: false, // Prevent the background from being pushed up
    );
  }

  Widget _buildRow(int rowIndex,
      {bool isTopRow = false, bool isBottomRow = false}) {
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
            padding: const EdgeInsets.all(8.0),
            child: _buildGridItem(
              _getIconForIndex(rowIndex * 3 + i), 
              _getLabelForIndex(rowIndex * 3 + i),
            ),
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
      height: 2,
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

  Widget _buildSolidVerticalDivider() {
    return Container(
      width: 2,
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
        return Icons.location_on;
      case 2:
        return Icons.info;
      case 3:
        return Icons.how_to_vote;
      case 4:
        return Icons.bar_chart;
      case 5:
        return Icons.person;
      case 6:
        return Icons.download ;
      case 7:
        return Icons.headset_mic;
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
        return 'Track Application';
      case 2:
        return 'Voter Information';
      case 3:
        return 'Cast E-Vote';
      case 4:
        return 'Results';
      case 5:
        return 'Candidate Information';
      case 6:
        return 'Form 47';
      case 7:
        return 'Contact Us';
      case 8:
        return 'Feedback';
      default:
        return 'Unknown';
    }
  }

  Widget _buildGridItem(IconData icon, String label) {
    return SingleChildScrollView( // Wrap each box in SingleChildScrollView
      child: InkWell(
        onTap: () => _onGridItemTapped(label),
        highlightColor: Colors.blue.shade900,
        splashColor: Colors.blue.shade700,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40),
            const SizedBox(height: 15),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
