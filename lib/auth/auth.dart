// ignore_for_file: prefer_const_constructors

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp_project/auth/login_or_register.dart';
import 'package:fyp_project/pages/User_home_page.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
         builder: (context, snapshot){
          //user is logged in
          if (snapshot.hasData){
            return  ElectionCommissionPage();
          }
         
          //user is not logged in
          else {
            return const LoginOrRegister();
          }
         }
         )

    );
  }
}