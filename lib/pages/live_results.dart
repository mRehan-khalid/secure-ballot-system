// ignore_for_file: avoid_print, library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dart:async';

class LiveResultsPage extends StatefulWidget {
  const LiveResultsPage({super.key});

  @override
  _LiveResultsPageState createState() => _LiveResultsPageState();
}

class _LiveResultsPageState extends State<LiveResultsPage> {
  String selectedAssembly = 'National Assembly';
  List<String> halqaNumbers = [];
  String? selectedHalqa;
  List<Map<String, dynamic>> candidates = [];
  bool _loading = true;
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final ScrollController _scrollController = ScrollController();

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
      _loading = false; // Halqas loaded
    });

    _resetCandidatesList();
  }

  void _resetCandidatesList() {
    if (_listKey.currentState != null) {
      for (int i = candidates.length - 1; i >= 0; i--) {
        _listKey.currentState?.removeItem(
          i,
          (context, animation) => const SizedBox.shrink(),
        );
      }
    }
    candidates.clear();
  }

  Future<void> _fetchCandidates() async {
    if (selectedHalqa == null) return;

    setState(() {
      _resetCandidatesList(); // Ensure list is cleared
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('votes')
          .where(selectedAssembly == 'National Assembly'
              ? 'naHalqa'
              : 'paHalqa', isEqualTo: selectedHalqa)
          .get();

      final fetchedCandidates = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'candidateName': selectedAssembly == 'National Assembly'
              ? data['naCandidate']
              : data['paCandidate'],
          'partyName': selectedAssembly == 'National Assembly'
              ? data['naParty']
              : data['paParty'],
          'votingTime': _parseTime(data['votingTime']),
        };
      }).toList();

      setState(() {
        candidates = fetchedCandidates;
      });

      _syncAnimatedList();
    } catch (e) {
      print("Error fetching candidates: $e");
    } finally {
      setState(() {
      });
    }
  }

  void _syncAnimatedList() {
    for (int i = 0; i < candidates.length; i++) {
      Future.delayed(Duration(milliseconds: i * 300), () {
        _listKey.currentState?.insertItem(i);
        if (i == candidates.length - 1) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
          });
        }
      });
    }
  }

  DateTime _parseTime(String timeString) {
    try {
      String cleanedTime = timeString.replaceAll(' ', ' ').trim();
      return DateFormat('hh:mm a').parse(cleanedTime);
    } catch (e) {
      print("Error parsing time: $e");
      return DateTime.now();
    }
  }

  String _formatTime(DateTime time) {
    return DateFormat('hh:mm a').format(time);
  }

  Widget _buildCandidateCard(Map<String, dynamic> candidate, int index) {
    return Card(
      color: index % 2 == 0 ? Colors.blue[100] : Colors.green[100],
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        candidate['candidateName'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(candidate['partyName']),
                    ],
                  ),
                ),
                const Text(
                  "+1",
                  style: TextStyle(fontWeight: FontWeight.w500, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatTime(candidate['votingTime']),
                  style: const TextStyle(fontSize: 10),
                ),
                Text(
                  "Votes: ${index + 1}",
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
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
        title: const Text('Live Results'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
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
                                  child: Text(assembly,
                                      style: const TextStyle(fontSize: 12)),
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
                                  child: Text(halqa,
                                      style: const TextStyle(fontSize: 12)),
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
                        onPressed: _fetchCandidates,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedList(
                    key: _listKey,
                    controller: _scrollController,
                    initialItemCount: candidates.length,
                    itemBuilder: (context, index, animation) {
                      return SlideTransition(
                        position: animation.drive(
                          Tween<Offset>(
                            begin: const Offset(1, 0), // Slide from right
                            end: const Offset(0, -0.1), // Slight upward motion
                          ).chain(CurveTween(curve: Curves.easeOut)),
                        ),
                        child: _buildCandidateCard(candidates[index], index),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
