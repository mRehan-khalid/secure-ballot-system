// ignore_for_file: avoid_unnecessary_containers

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
 CollectionReference users = FirebaseFirestore.instance.collection('users');
class GetUserName extends StatelessWidget {
  
  final String documentId;

  const GetUserName({super.key, required this.documentId});
  
  @override
  Widget build(BuildContext context) {
    //get COllection
    CollectionReference users = FirebaseFirestore.instance.collection('users');
    
    return GestureDetector(
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserDetailsPage(documentId: documentId),
      ),
    );
  },
  child: Container(
    child: FutureBuilder<DocumentSnapshot>(
      future: users.doc(documentId).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          Map<String, dynamic> data =
              snapshot.data!.data() as Map<String, dynamic>;
          return Row(
            children: [
            const Icon(Icons.person,
            color: Colors.white,),
            Text(' ${data['First Name']} ${data['Last Name']}, ${data['Age']} years old.'
            )
          ],);
        }
        return const Text('Loading...');
      },
    ),
  ),
);

  }
}
class UserDetailsPage extends StatelessWidget {
  final String documentId;

  const UserDetailsPage({super.key, required this.documentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Details'),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: users.doc(documentId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            Map<String, dynamic> data =
                snapshot.data!.data() as Map<String, dynamic>;

            // Display additional details here
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('First Name: '' ${data['First Name']}'),
                Text('Last Name: '' ${data['Last Name']}'),
                Text('Age: '' ${data['Age']}'),
                Text('Email: '' ${data['Email']}'),
                
              ],
            );
          }
          return const Text('Loading...');
        },
      ),
    );
  }
}
