import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FirebaseDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> fetchAndStoreCandidateData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      // Fetch NA Candidates
      QuerySnapshot naSnapshot = await _firestore.collection('NA_candidates').get();
      List<Map<String, dynamic>> naCandidates = naSnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
      prefs.setString('na_candidates', json.encode(naCandidates));
      print("NA candidates saved in SharedPreferences: ${naCandidates.length}");

      // Fetch PA Candidates
      QuerySnapshot paSnapshot = await _firestore.collection('PA_candidates').get();
      List<Map<String, dynamic>> paCandidates = paSnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
      prefs.setString('pa_candidates', json.encode(paCandidates));
      print("PA candidates saved in SharedPreferences: ${paCandidates.length}");
    } catch (e) {
      print("Error fetching data from Firebase: $e");
    }
  }
}
