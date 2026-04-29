import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class VotingResultsPage extends StatefulWidget {
  @override
  _VotingResultsPageState createState() => _VotingResultsPageState();
}

class _VotingResultsPageState extends State<VotingResultsPage> {
  String selectedAssembly = 'National Assembly';
  List<String> halqaNumbers = [];
  String? selectedHalqa;
  List<Map<String, dynamic>> candidates = [];
  bool _loading = true;
  bool _electionEnded = false;
  String? _winnerCandidate;

  @override
  void initState() {
    super.initState();
    _initializeHalqas();
  }

  void _initializeHalqas() {
    if (selectedAssembly == 'National Assembly') {
      halqaNumbers = [
        'NA-125 Lahore',
        'NA-123 Lahore',
        'NA-62 Rawalpindi',
        'NA-247 Karachi South',
        'NA-239 Karachi West',
        'NA-31 Peshawar',
        'NA-28 Mardan',
        'NA-264 Quetta',
        'NA-272 Gwadar',
        'NA-53 Islamabad I',
        'NA-54 Islamabad II'
      ];
      selectedHalqa = 'NA-62 Rawalpindi';
    } else {
      halqaNumbers = [
        'PP-1 Rawalpindi',
        'PP-3 Rawalpindi',
        'PS-1 Karachi South',
        'PS-9 Karachi West',
        'PK-31 Peshawar',
        'PK-28 Mardan',
        'PB-28 Quetta',
        'PB-47 Gwadar',
        'PB-1 Islamabad'
      ];
      selectedHalqa = 'PP-1 Rawalpindi';
    }

    setState(() {
      _loading = false;
    });
  }

  Future<void> _fetchElectionEndTime() async {
    try {
      final electionSnapshot = await FirebaseFirestore.instance
          .collection('elections')
          .doc('currentElection') // Adjust to your Firestore structure
          .get();

      if (electionSnapshot.exists) {
        final endTimeString = electionSnapshot.data()?['electionEndDateTime'];

        if (endTimeString != null) {
          // Parse the string to DateTime
          final electionEndTime = DateTime.parse(endTimeString);

          print('Election End Time: $electionEndTime'); // Debugging log

          if (DateTime.now().isAfter(electionEndTime)) {
            setState(() {
              _electionEnded = true;
            });
            print('Election Ended!');
          } else {
            print('Election is still ongoing.');
          }
        } else {
          print('End time is not available.');
        }
      }
    } catch (e) {
      print('Error fetching election end time: $e');
    }
  }

  Future<void> _fetchCandidates() async {
    if (selectedHalqa == null) return;

    print('Fetching Votes Data from Blockchain');

    setState(() {
      _loading = true;
      candidates.clear();
    });

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final votesSnapshot = await FirebaseFirestore.instance
          .collection('votes')
          .where(selectedAssembly == 'National Assembly'
              ? 'naHalqa'
              : 'paHalqa', isEqualTo: selectedHalqa)
          .get();

      final Map<String, int> candidateVotes = {};
      final Map<String, String> candidatePhotos = {};

      for (var doc in votesSnapshot.docs) {
        final data = doc.data();
        final candidateKey = selectedAssembly == 'National Assembly'
            ? "${data['naCandidate']}|${data['naParty']}|${data['naSymbol']}"
            : "${data['paCandidate']}|${data['paParty']}|${data['paSymbol']}";
        candidateVotes[candidateKey] = (candidateVotes[candidateKey] ?? 0) + 1;

        final candidateName = selectedAssembly == 'National Assembly'
            ? data['naCandidate']
            : data['paCandidate'];
        final partyName = selectedAssembly == 'National Assembly'
            ? _getFullPartyName(data['naParty'])
            : _getFullPartyName(data['paParty']);

        final candidateSnapshot = await FirebaseFirestore.instance
            .collection(selectedAssembly == 'National Assembly'
                ? 'candidates_NA'
                : 'candidates_PA')
            .where('candidateName', isEqualTo: candidateName)
            .where('party', isEqualTo: partyName)
            .get();

        if (candidateSnapshot.docs.isNotEmpty) {
          final photoUrl = candidateSnapshot.docs.first.data()['photoUrl'];
          candidatePhotos[candidateKey] = photoUrl ?? '';
        } else {
          candidatePhotos[candidateKey] = '';
        }
      }

      await prefs.setString('candidatePhotos', json.encode(candidatePhotos));

      String? winner;

      if (candidateVotes.length == 1) {
        // Only one candidate
        winner = candidateVotes.keys.first.split('|')[0];
      } else if (_electionEnded) {
        // Compare votes if multiple candidates
        int maxVotes = -1;
        candidateVotes.forEach((key, votes) {
          if (votes > maxVotes) {
            maxVotes = votes;
            winner = key.split('|')[0];
          }
        });
      }

      final fetchedCandidates = candidateVotes.entries.map((entry) {
        final details = entry.key.split('|');
        return {
          'candidateName': details[0],
          'partyName': _getPartyShortName(details[1]),
          'partySymbol': details[2],
          'votes': entry.value,
          'candidatePhotoUrl': candidatePhotos[entry.key],
        };
      }).toList();

      setState(() {
        candidates = fetchedCandidates;
        _winnerCandidate = _electionEnded ? winner : null;
        _loading = false;
      });

      print('Fetched Voting Data Successfully!');
    } catch (e) {
      print('Error fetching data: $e');
      setState(() {
        _loading = false;
      });
    }
  }

  String _getPartyShortName(String fullPartyName) {
    switch (fullPartyName.toLowerCase()) {
      case 'pakistan tehreek-e-insaf (pti)':
        return 'PTI';
      case 'pakistan muslim league-n (pml-n)':
        return 'PML-N';
      case 'pakistan peoples party (ppp)':
        return 'PPP';
      case 'muttahida qaumi movement (mqm)':
        return 'MQM';
      case 'awami national party (anp)':
        return 'ANP';
      case 'jamiat ulema-e-islam (f)':
        return 'JUI-F';
      case 'tehreek-e-labbaik pakistan (tlp)':
        return 'TLP';
      case 'balochistan awami party (bap)':
        return 'BAP';
      case 'jamaat-e-islami (ji)':
        return 'JI';
      default:
        return fullPartyName;
    }
  }

  String _getFullPartyName(String shortPartyName) {
    switch (shortPartyName.toLowerCase()) {
      case 'pti':
        return 'Pakistan Tehreek-e-Insaf (PTI)';
      case 'pml-n':
        return 'Pakistan Muslim League-N (PML-N)';
      case 'ppp':
        return 'Pakistan Peoples Party (PPP)';
      case 'mqm':
        return 'Muttahida Qaumi Movement (MQM)';
      case 'anp':
        return 'Awami National Party (ANP)';
      case 'jui-f':
        return 'Jamiat Ulema-e-Islam (F)';
      case 'tlp':
        return 'Tehreek-e-Labbaik Pakistan (TLP)';
      case 'bap':
        return 'Balochistan Awami Party (BAP)';
      case 'ji':
        return 'Jamaat-e-Islami (JI)';
      default:
        return shortPartyName;
    }
  }

  Widget _buildCandidateCard(Map<String, dynamic> candidate) {
    final isWinner = candidate['candidateName'] == _winnerCandidate;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            if (isWinner && _electionEnded)
              const Text(
                'WINNER!',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: candidate['candidatePhotoUrl'] != null &&
                          candidate['candidatePhotoUrl']!.isNotEmpty
                      ? Image.network(
                          candidate['candidatePhotoUrl']!,
                          height: 60,
                          width: 48,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          height: 60,
                          width: 48,
                          color: Colors.grey[300],
                          child: const Icon(Icons.person, size: 30),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        candidate['candidateName'],
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "Party: ${candidate['partyName']}",
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Symbol: ${candidate['partySymbol']}",
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                          Text(
                            "Votes: ${candidate['votes']}",
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voting Results'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DropdownButton<String>(
                  value: selectedAssembly,
                  items: ['National Assembly', 'Provincial Assembly']
                      .map((assembly) => DropdownMenuItem(
                            value: assembly,
                            child: Text(assembly, style: const TextStyle(fontSize: 12)),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedAssembly = value;
                        _initializeHalqas();
                      });
                    }
                  },
                ),
                DropdownButton<String>(
                  value: selectedHalqa,
                  hint: const Text("Halqa", style: TextStyle(fontSize: 12)),
                  items: halqaNumbers
                      .map((halqa) => DropdownMenuItem(
                            value: halqa,
                            child: Text(halqa, style: const TextStyle(fontSize: 12)),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedHalqa = value;
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () async {
                    await _fetchElectionEndTime();
                    _fetchCandidates();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ListView.builder(
                      itemCount: candidates.length,
                      itemBuilder: (context, index) {
                        return _buildCandidateCard(candidates[index]);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
