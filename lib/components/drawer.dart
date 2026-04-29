// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:fyp_project/components/my_list_tile.dart';

class MyDrawer extends StatelessWidget {
  final void Function()? onProfileTap;
  final void Function()? onSignOut;

  const MyDrawer({
    super.key,
    required this.onProfileTap,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0), // Black background for drawer
      child: Column(
        children: [
          // Header
          DrawerHeader(
            child: Icon(
              Icons.person,
              color: Colors.white,
              size: 64,
            ),
          ),

          // Home list tile
          MyListTile(
            icon: Icons.home,
            text: 'H O M E',
            OnTap: () => Navigator.pop(context),
            iconColor: Colors.white, // Set icon color to white
            textColor: Colors.white, // Set text color to white
          ),

          // Profile list tile
          MyListTile(
            icon: Icons.person,
            text: 'P R O F I L E',
            OnTap: onProfileTap,
            iconColor: Colors.white, // Set icon color to white
            textColor: Colors.white, // Set text color to white
          ),

          // Logout list tile
          MyListTile(
            icon: Icons.logout,
            text: 'L O G O U T',
            OnTap: onSignOut,
            iconColor: Colors.white, // Set icon color to white
            textColor: Colors.white, // Set text color to white
          ),
        ],
      ),
    );
  }
}
