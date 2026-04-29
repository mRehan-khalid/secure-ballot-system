// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:fyp_project/auth/login_or_register.dart';
import 'package:fyp_project/pages/admin_page.dart';

class ChooseProfilePage extends StatelessWidget {
  const ChooseProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 40, // Adjust the top position as needed
            left: 280, // Adjust the left position as needed
            child: Image.asset(
              'assets/logo2.png', // Replace with your logo asset
              height: 120,
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 80), // Adjust the height to create space for the image
                  const Text(
                    'Choose your Profile',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 40),
                  _buildProfileOption(
                    context,
                    icon: Icons.person,
                    label: 'Voter',
                    onTap: () {
                      // Navigate to the voter page
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginOrRegister()));
                    },
                  ),
                  const SizedBox(height: 40),
                  _buildProfileOption(
                    context,
                    icon: Icons.admin_panel_settings,
                    label: 'Admin',
                    onTap: () {
                      // Navigate to the admin page
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminPage())); // Replace SplashScreen with the actual admin page class
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOption(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: Column(
          children: [
            Material(
              color: Colors.transparent,
              child: Ink(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(90.0), // More rounded shape
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3), // Changes position of shadow
                    ),
                  ],
                ),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(90.0), // Make the ripple effect rounded
                  splashColor: Colors.blueAccent.withOpacity(0.5), // Custom splash color for touch effect
                  highlightColor: Colors.blueAccent.withOpacity(0.2), // Custom highlight color for touch effect
                  child: Container(
                    width: 124, // Fixed width for the buttons
                    height: 124, // Fixed height for the buttons to make it circular
                    alignment: Alignment.center,
                    child: Icon(icon, size: 80, color:Colors.cyan), // Increased icon size
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.black,
                fontWeight: FontWeight.w500, // Adjusted font weight
              ),
            ),
          ],
        ),
      ),
    );
  }
}
