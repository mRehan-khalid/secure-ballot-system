import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'confirmation_page.dart';

class NAVotingPage extends StatefulWidget {
  final String voterCnic;
  final String userEmail;

  NAVotingPage({
    required this.voterCnic,
    required this.userEmail,
    required String seatType,
  });

  @override
  _NAVotingPageState createState() => _NAVotingPageState();
}

class _NAVotingPageState extends State<NAVotingPage> {
  String? selectedCandidateId;
  String halqaNumber = 'Loading...';
  String seatType = 'National Assembly';
  bool isLoading = true;
  List<Map<String, dynamic>> candidates = [];

  @override
  void initState() {
    super.initState();
    fetchHalqaNumber();
  }

  Future<void> fetchHalqaNumber() async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('approved_voters')
          .doc(widget.userEmail)
          .get();

      if (userDoc.exists) {
        setState(() {
          halqaNumber = userDoc['naHalqa'] ?? 'N/A';
        });
        fetchCandidates();
      }
    } catch (e) {
      print('Error fetching halqa number: $e');
      setState(() {
        halqaNumber = 'Error fetching halqa';
        isLoading = false;
      });
    }
  }

  Future<void> fetchCandidates() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('candidates_NA')
          .where('halqa', isEqualTo: halqaNumber)
          .get();

      List<Map<String, dynamic>> fetchedCandidates = [];

      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> candidate = {
          'id': doc.id,
          'candidateName': doc['candidateName'],
          'candidatePhotoUrl': doc['photoUrl'],
          'partyName': doc['party'],
        };

        // Fetch party details
        DocumentSnapshot partyDoc = await FirebaseFirestore.instance
            .collection('Party_details')
            .doc(doc['party'])
            .get();

        if (partyDoc.exists) {
          candidate['partySymbol'] = partyDoc['partySymbol'];
          candidate['symbolUrl'] = partyDoc['symbolUrl'];
          candidate['flagUrl'] = partyDoc['flagUrl']; // Fetching flagUrl from Party_details
        } else {
          candidate['partySymbol'] = 'N/A';
          candidate['symbolUrl'] = '';
          candidate['flagUrl'] = ''; // Default if not found
        }

        fetchedCandidates.add(candidate);
      }

      setState(() {
        candidates = fetchedCandidates;
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching candidates: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  void proceedToPAVoting(Map<String, dynamic> selectedCandidate) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PAVotingPage(
          voterCnic: widget.voterCnic,
          userEmail: widget.userEmail,
          naCandidate: selectedCandidate,
          naHalqa: halqaNumber, // Passing NA Halqa
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NA Voting'),
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12.0, left: 3.0, right: 3.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          width: 190,
                          child: _buildDropdown('Halqa', halqaNumber, fontSize: 11),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          width: 180,
                          child: _buildDropdown('Seat', seatType, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(8.0),
                    children: candidates.map((candidate) {
                      final isSelected = candidate['id'] == selectedCandidateId;
                      return GestureDetector(
                        onTap: () {
                          setState(() => selectedCandidateId = candidate['id']);
                        },
                        child: Card(
                          color: isSelected ? Colors.grey[300] : Colors.white,
                          margin: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 4.0),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 80,
                                  height: 80,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10.0),
                                    child: Image.network(
                                      candidate['candidatePhotoUrl'] ?? '',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Flag Image
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: candidate['flagUrl'] != ''
                                            ? Image.network(
                                                candidate['flagUrl'] ?? '',
                                                fit: BoxFit.contain,
                                              )
                                            : const SizedBox(), // Show nothing if flagUrl is missing
                                      ),
                                      const SizedBox(height: 0),
                                      // Candidate Name
                                      Text(
                                        candidate['candidateName'] ?? 'N/A',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14),
                                      ),
                                      const SizedBox(height: 4),
                                      // Party Symbol
                                      Text(
                                        'Symbol: ${candidate['partySymbol'] ?? 'N/A'}',
                                        style: TextStyle(color: Colors.grey[700]),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10.0),
                                    child: Image.network(
                                      candidate['symbolUrl'] ?? '',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
      floatingActionButton: selectedCandidateId != null
          ? FloatingActionButton(
              child: const Icon(Icons.arrow_forward),
              onPressed: () {
                final selectedCandidate = candidates.firstWhere(
                    (c) => c['id'] == selectedCandidateId);
                proceedToPAVoting(selectedCandidate);
              },
            )
          : null,
    );
  }

  Widget _buildDropdown(String label, String value, {double fontSize = 14}) {
    return DropdownButtonFormField<String>(
      value: value,
      items: [
        DropdownMenuItem(
          value: value,
          child: Text(
            value,
            style: TextStyle(fontSize: fontSize),
          ),
        ),
      ],
      onChanged: null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}









class PAVotingPage extends StatefulWidget {
  final String voterCnic;
  final String userEmail;
  final Map<String, dynamic> naCandidate;
  final String naHalqa;

  PAVotingPage({
    required this.voterCnic,
    required this.userEmail,
    required this.naCandidate,
    required this.naHalqa,
  });

  @override
  _PAVotingPageState createState() => _PAVotingPageState();
}

class _PAVotingPageState extends State<PAVotingPage> {
  String? selectedCandidateId;
  String halqaNumber = 'Loading...';
  String seatType = 'Provincial Assembly';
  bool isLoading = true;
  List<Map<String, dynamic>> candidates = [];

  @override
  void initState() {
    super.initState();
    fetchHalqaNumber();
  }

  Future<void> fetchHalqaNumber() async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('approved_voters')
          .doc(widget.userEmail)
          .get();

      if (userDoc.exists) {
        setState(() {
          halqaNumber = userDoc['paHalqa'] ?? 'N/A';
        });
        fetchCandidates();
      }
    } catch (e) {
      print('Error fetching halqa number: $e');
    }
  }

  Future<void> fetchCandidates() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('candidates_PA')
          .where('halqa', isEqualTo: halqaNumber)
          .get();

      List<Map<String, dynamic>> fetchedCandidates = [];

      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> candidate = {
          'id': doc.id,
          'candidateName': doc['candidateName'],
          'candidatePhotoUrl': doc['photoUrl'],
          'partyName': doc['party'], // Use partyName to fetch details
        };

        // Fetch party details from Party_details using partyName as document ID
        DocumentSnapshot partyDoc = await FirebaseFirestore.instance
            .collection('Party_details')
            .doc(candidate['partyName'])
            .get();

        if (partyDoc.exists) {
          candidate['partySymbol'] = partyDoc['partySymbol'];
          candidate['flagUrl'] = partyDoc['flagUrl'];
          candidate['symbolUrl'] = partyDoc['symbolUrl'];
        }

        fetchedCandidates.add(candidate);
      }

      setState(() {
        candidates = fetchedCandidates;
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching candidates: $e');
    }
  }

  void proceedToConfirmation(Map<String, dynamic> paCandidate) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConfirmationPage(
          userEmail: widget.userEmail,
          naCandidate: widget.naCandidate,
          paCandidate: paCandidate,
          naHalqa: widget.naHalqa,
          paHalqa: halqaNumber,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PA Voting'),
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10.0, left: 2.0, right: 2.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          width: 160,
                          child: _buildDropdown('Halqa', halqaNumber, fontSize: 11),
                          padding: const EdgeInsets.all(1.0),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Container(
                          width: 200,
                          child: _buildDropdown('Seat', seatType, fontSize: 11),
                          padding: const EdgeInsets.all(0.0),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(8.0),
                    children: candidates.map((candidate) {
                      final isSelected = candidate['id'] == selectedCandidateId;
                      return GestureDetector(
                        onTap: () {
                          setState(() => selectedCandidateId = candidate['id']);
                        },
                        child: Card(
                          color: isSelected ? Colors.grey[300] : Colors.white,
                          margin: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 4.0),
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Row(
                              children: [
                                // Candidate Photo
                                SizedBox(
                                  width: 80,
                                  height: 80,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10.0),
                                    child: Image.network(
                                      candidate['candidatePhotoUrl'] ?? '',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                // Candidate Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Party Flag
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: Image.network(
                                          candidate['flagUrl'] ?? '',
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      // Candidate Name
                                      Text(
                                        candidate['candidateName'] ?? 'N/A',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      // Party Symbol Name
                                      Text(
                                        'Symbol: ${candidate['partySymbol'] ?? 'N/A'}',
                                        style: TextStyle(color: Colors.grey[700]),
                                      ),
                                    ],
                                  ),
                                ),
                                // Party Symbol
                                SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10.0),
                                    child: Image.network(
                                      candidate['symbolUrl'] ?? '',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
      floatingActionButton: selectedCandidateId != null
          ? FloatingActionButton(
              child: const Icon(Icons.check),
              onPressed: () {
                final selectedCandidate = candidates.firstWhere(
                    (c) => c['id'] == selectedCandidateId);
                proceedToConfirmation(selectedCandidate);
              },
            )
          : null,
    );
  }

  Widget _buildDropdown(String label, String value, {double fontSize = 14}) {
    return DropdownButtonFormField<String>(
      value: value,
      items: [
        DropdownMenuItem(
          value: value,
          child: Text(
            value,
            style: TextStyle(fontSize: fontSize),
          ),
        ),
      ],
      onChanged: null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
