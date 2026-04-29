import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminReviewPanel extends StatefulWidget {
  @override
  _AdminReviewPanelState createState() => _AdminReviewPanelState();
}

class _AdminReviewPanelState extends State<AdminReviewPanel> {
  String selectedFilter = 'Newest'; // Default filter

  // Fetch reviews from Firebase based on the selected filter
  Stream<QuerySnapshot> _fetchReviews() {
    final reviews = FirebaseFirestore.instance.collection('Feedback');
    switch (selectedFilter) {
      case 'Top reviews':
        return reviews
            .orderBy('rating', descending: true)
            .orderBy('exploreNext', descending: true)
            .snapshots();
      case 'Highest rating':
        return reviews.orderBy('rating', descending: true).snapshots();
      case 'Lowest rating':
        return reviews.orderBy('rating').snapshots(); // Ascending by default
      case 'Newest':
      default:
        return reviews.orderBy('timestamp', descending: true).snapshots();
    }
  }

  // Format the timestamp for display
  String _formatTimestamp(Timestamp timestamp) {
    final DateTime date = timestamp.toDate();
    return DateFormat.yMMMd().format(date); // Example: Oct 28, 2024
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ratings & Reviews', style: TextStyle(fontSize: 18.0)),
        backgroundColor: Colors.blueAccent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Scrollable filter categories
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  'Top reviews',
                  'Newest',
                  'Highest rating',
                  'Lowest rating'
                ].map((filter) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: selectedFilter == filter,
                      onSelected: (selected) {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _fetchReviews(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(child: Text('No reviews found.'));
                  }

                  final reviews = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: reviews.length,
                    itemBuilder: (context, index) {
                      final review = reviews[index];
                      final email = review['documentId'] ?? 'Unknown';
                      final stars = review['rating'] ?? 0;
                      final comment = review['exploreNext'] ?? '';
                      final timestamp = review['timestamp'] as Timestamp;

                      return Card(
                        margin: const EdgeInsets.all(8.0),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    email,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.0,
                                    ),
                                  ),
                                  Text(
                                    _formatTimestamp(timestamp),
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.0),
                              Row(
                                children: List.generate(
                                  stars,
                                  (index) => Icon(Icons.star,
                                      color: Colors.amber, size: 20),
                                ),
                              ),
                              if (comment.isNotEmpty) ...[
                                SizedBox(height: 8.0),
                                Text(
                                  comment,
                                  style: TextStyle(fontSize: 14.0),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
