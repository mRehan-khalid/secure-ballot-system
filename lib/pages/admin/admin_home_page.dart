import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp_project/2_Choose_Profile.dart';
import 'package:fyp_project/components/drawer.dart';
import 'package:fyp_project/pages/admin/manage_candidate_details.dart';
import 'package:fyp_project/pages/admin/manage_voter_details.dart';
import 'package:fyp_project/pages/admin/review_feedback.dart';
import 'package:fyp_project/pages/admin_page.dart';
import 'manage_elections.dart';

class AdminHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(color: Colors.white, fontFamily: 'Roboto'),
        ),
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        actions: [
          IconButton(
            onPressed: () {
              FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AdminPage()),
              );
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      drawer: MyDrawer(
        onProfileTap: () {},
        onSignOut: () {
          FirebaseAuth.instance.signOut();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ChooseProfilePage()),
          );
        },
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buildInteractiveTile(
              context: context,
              iconData: Icons.how_to_vote,
              title: "Manage Elections",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ManageElectionsPage()),
              ),
            ),
            const SizedBox(height: 20),
            buildInteractiveTile(
              context: context,
              iconData: Icons.person,
              title: "Manage Candidate Detail",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ManageCandidatesPage()),
              ),
            ),
            const SizedBox(height: 20),
            buildInteractiveTile(
              context: context,
              iconData: Icons.group,
              title: "Manage Voter Details",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ManageVoterDetailsPage()),
              ),
            ),
            const SizedBox(height: 20),
            buildInteractiveTile(
              context: context,
              iconData: Icons.group,
              title: "Review Feedback",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AdminReviewPanel()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInteractiveTile({
    required BuildContext context,
    required IconData iconData,
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: MouseRegion(
        cursor: SystemMouseCursors.click, // Change cursor on hover
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 5,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              leading: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.withOpacity(0.1),
                ),
                child: Icon(
                  iconData,
                  size: 40,
                  color: const Color.fromARGB(255, 52, 0, 148),
                ),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Lobster',
                ),
              ),
              onTap: onTap,
            ),
          ),
        ),
      ),
    );
  }
}
