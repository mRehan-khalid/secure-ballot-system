import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'new_voter_Request.dart'; // Import new pages
import '../overseas_voter_registration_page.dart';

class VoterRegistrationDialog extends StatelessWidget {
  const VoterRegistrationDialog({super.key});

  void _navigateTo(BuildContext context, Widget page) {
    Navigator.of(context).pop(); // Close the dialog
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.close,),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const Text(
                  'Voter Services',
                  style: TextStyle(
                    fontSize: 24, 
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildDialogOption(
                  context,
                  'New Voter Registration',
                  NewVoterRegistrationPage(),
                  fontSize: 14, 
                ),
                _buildDialogOption(
                  context,
                  'Track my Application Status',
                  const TrackApplicationStatus(),
                  fontSize: 14, 
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogOption(BuildContext context, String text, Widget page, {double fontSize = 16}) {
    return InkWell(
      onTap: () => _navigateTo(context, page),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Text(
            text,
            style: TextStyle(fontSize: fontSize), // Use the specified font size
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}













class TrackApplicationStatus extends StatefulWidget {
  const TrackApplicationStatus({Key? key}) : super(key: key);

  @override
  _TrackApplicationStatusState createState() => _TrackApplicationStatusState();
}

class _TrackApplicationStatusState extends State<TrackApplicationStatus> {
  final TextEditingController _inputController = TextEditingController();
  Map<String, dynamic>? _voterData;
  String? _status;

  String? submissionDate;
  String? submissionTime;
  String? approvedDate;
  String? approvedTime;
  String? rejectedDate;
  String? rejectedTime;
Future<void> _fetchVoterDetails(String input) async {
  try {
    // Convert email to lowercase if input is an email
    final formattedInput = input.contains('@') ? input.toLowerCase() : input;

    // Fetch from pending_voters
    QuerySnapshot pendingSnapshot = await FirebaseFirestore.instance
        .collection('pending_voters')
        .where(input.contains('@') ? 'email' : 'cnic', isEqualTo: formattedInput)
        .get();

    if (pendingSnapshot.docs.isNotEmpty) {
      setState(() {
        _voterData = pendingSnapshot.docs.first.data() as Map<String, dynamic>;
        _status = 'PENDING';
        submissionDate = _voterData?['submissionDate'] ?? 'N/A';
        submissionTime = _voterData?['submissionTime'] ?? 'N/A';
      });
      return;
    }

    // Fetch from approved_voters
    QuerySnapshot approvedSnapshot = await FirebaseFirestore.instance
        .collection('approved_voters')
        .where(input.contains('@') ? 'email' : 'cnic', isEqualTo: formattedInput)
        .get();

    if (approvedSnapshot.docs.isNotEmpty) {
      setState(() {
        _voterData = approvedSnapshot.docs.first.data() as Map<String, dynamic>;
        _status = 'APPROVED';
        submissionDate = _voterData?['submissionDate'] ?? 'N/A';
        submissionTime = _voterData?['submissionTime'] ?? 'N/A';
        approvedDate = _voterData?['approvalDate'] ?? 'N/A';
        approvedTime = _voterData?['approvalTime'] ?? 'N/A';
      });
      return;
    }

    // Fetch from rejected_voters
    QuerySnapshot rejectedSnapshot = await FirebaseFirestore.instance
        .collection('rejected_voters')
        .where(input.contains('@') ? 'email' : 'cnic', isEqualTo: formattedInput)
        .get();

    if (rejectedSnapshot.docs.isNotEmpty) {
      setState(() {
        _voterData = rejectedSnapshot.docs.first.data() as Map<String, dynamic>;
        _status = 'REJECTED';
        submissionDate = _voterData?['submissionDate'] ?? 'N/A';
        submissionTime = _voterData?['submissionTime'] ?? 'N/A';
        rejectedDate = _voterData?['rejectionDate'] ?? 'N/A';
        rejectedTime = _voterData?['rejectionTime'] ?? 'N/A';
      });
      return;
    }

    setState(() {
      _voterData = null;
      _status = 'NotFound';
    });
  } catch (e) {
    setState(() {
      _voterData = null;
      _status = 'Error';
    });
  }
}

  Widget _buildDetailBox() {
    return Container(
      padding: const EdgeInsets.all(6),
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailItem('First Name', _voterData?['firstName'] ?? 'N/A'),
          _buildDetailItem('Last Name', _voterData?['lastName'] ?? 'N/A'),
          _buildDetailItem('Province', _voterData?['province'] ?? 'N/A'),
          _buildDetailItem('City', _voterData?['city'] ?? 'N/A'),
          _buildDetailItem('Form Type', 'form6'),
        ],
      ),
    );
  }

 Widget _buildDetailItem(String label, String? value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0), // Padding between rows
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 1, 
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis, 
          ),
        ),
        const SizedBox(width: 4), 
        Expanded(
          flex: 2, 
          child: Text(
            value ?? 'N/A',
            style: const TextStyle(fontSize: 14,  fontWeight: FontWeight.w700),
            textAlign: TextAlign.left, 
            overflow: TextOverflow.ellipsis, 
          ),
        ),
      ],
    ),
  );
}



  Widget _buildTimelineItem({
    required String title,
    required bool isChecked,
    String? date,
    String? time,
    bool isLast = false,
    bool isRejected = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              isChecked
                  ? (isRejected ? Icons.close : Icons.check_circle)
                  : Icons.radio_button_unchecked,
              color: isChecked
                  ? (isRejected ? Colors.red : Colors.green)
                  : Colors.grey,
              size: 30,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: isChecked ? (isRejected ? Colors.red : Colors.green) : Colors.grey,
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isChecked ? FontWeight.bold : FontWeight.normal,
                  color: Colors.black,
                ),
              ),
              if (date != null && time != null)
                Text(
                  '$date  $time',
                  style: const TextStyle(fontSize: 12, color: Color.fromARGB(255, 0, 0, 0)),
                ),
            ],
          ),
        ),
                   const SizedBox(width: 60),
      ],
    );
  }

  Widget _buildStatusTimeline() {
    final isPending = _status == 'PENDING';
    final isApproved = _status == 'APPROVED';
    final isRejected = _status == 'REJECTED';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTimelineItem(
          title: 'Submitted', 
          isChecked: isPending || isApproved || isRejected,
          date: submissionDate,
          time: submissionTime,
        ),
        _buildTimelineItem(
          title: 'Fields Verified',
          isChecked: isApproved || isRejected,
        ),
        _buildTimelineItem(
          title: 'Halqas Alloted',
          isChecked: isApproved || isRejected,
        ),
        _buildTimelineItem(
          title: isApproved ? 'Approved' : isRejected ? 'Rejected' : 'Accepted/Rejected',
          isChecked: isApproved || isRejected,
          date: isApproved ? approvedDate : isRejected ? rejectedDate : null,
          time: isApproved ? approvedTime : isRejected ? rejectedTime : null,
          isLast: true,
          isRejected: isRejected,
        ),
      ],
    );
  }


  @override
  Widget build(BuildContext context) {
    final currentDate = DateTime.now().toLocal();

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Track Application Status',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300, width: 1),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 3,
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Label and TextField
              const Text(
                'Enter Reference ID',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Container(
                margin: const EdgeInsets.all(0),
                child: TextField(
                  controller: _inputController,
                  style: const TextStyle(
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter email or CNIC',
                    hintStyle: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(6)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 4,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              // Customizable Button
              Center(
                child: CustomButton(
                  label: "Track Status",
                  onPressed: () => _fetchVoterDetails(_inputController.text),
                  backgroundColor: const Color.fromARGB(255, 73, 97, 123),
                  height: 50,
                  width: 140,
                  borderRadius: 6,
                ),
              ),
              const SizedBox(height: 10),
              // Tracking Status
              Text(
                'Tracking status as on  ${currentDate.toString().split(' ')[0]}  is:',
                style: const TextStyle(fontSize: 14,fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                _status ?? 'N/A',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green),
              ),
              const SizedBox(height: 0),
              // Details Box
              _buildDetailBox(),
              const SizedBox(height: 0),
              // Timeline
              _buildStatusTimeline(),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final double height;
  final double width;
  final Color textColor;
  final double borderRadius;

  const CustomButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = const Color.fromARGB(255, 94, 124, 148),
    this.height = 50,
    this.textColor = Colors.white,
    this.width = double.infinity,
    this.borderRadius = 8,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
