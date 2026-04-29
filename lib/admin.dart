// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_prjoect/pages/login_page.dart';
// import 'package:flutter_prjoect/selection.dart';

// class AdminView extends StatefulWidget {
//   const AdminView({Key? key}) : super(key: key);

// @override
// State <AdminView> createState() =>_AdminViewState();
// }

// class _AdminViewState extends State<AdminView> {

//   final auth=FirebaseAuth.instance;
//   final ref = FirebaseDatabase.instance.ref('')
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar:  AppBar(
//         title: Text('Admin View'),
//       ),
//         body: Column(
//           children: [
//             Expanded(
//             child: FirebaseAnimatedList(
//             query: ref,
//             itemBuilder: (context, snapshot, animation, index){
//               return ListTile(
//                 title: Text(snapshot.child('title').toString()),
//               );
//             }
//            ),
//           ),
//        ],
//       )
//     );
//   }
// }