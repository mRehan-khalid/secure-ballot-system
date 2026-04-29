import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ManageElectionsPage extends StatefulWidget {
  final double labelFontSize;
  final double valueFontSize;
  final double buttonTextSize;

  ManageElectionsPage({
    this.labelFontSize = 16.0,
    this.valueFontSize = 16.0,
    this.buttonTextSize = 18.0,
  });

  @override
  _ManageElectionsPageState createState() => _ManageElectionsPageState();
}

class _ManageElectionsPageState extends State<ManageElectionsPage> {
  DateTime? _electionStartDate;
  DateTime? _electionEndDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool isSubmitting = false;

  // Function to pick a date (start or end)
  Future<void> _pickDate(BuildContext context, bool isStartDate) async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        if (isStartDate) {
          _electionStartDate = date;
        } else {
          _electionEndDate = date;
        }
      });
    }
  }

  // Function to pick time in AM/PM format
  Future<void> _pickTime(BuildContext context, bool isStartTime) async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() {
        if (isStartTime) {
          _startTime = time;
        } else {
          _endTime = time;
        }
      });
    }
  }

  // Submit election details to Firestore
  Future<void> _submitElectionDetails() async {
    if (_electionStartDate != null &&
        _electionEndDate != null &&
        _startTime != null &&
        _endTime != null) {
      
      setState(() {
        isSubmitting = true;
      });

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('roles')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .get();

      String role = userDoc['role'];

      if (role == 'admin') {
        // Combine date and time for start and end
        DateTime electionStartDateTime = DateTime(
          _electionStartDate!.year,
          _electionStartDate!.month,
          _electionStartDate!.day,
          _startTime!.hour,
          _startTime!.minute,
        );

        DateTime electionEndDateTime = DateTime(
          _electionEndDate!.year,
          _electionEndDate!.month,
          _electionEndDate!.day,
          _endTime!.hour,
          _endTime!.minute,
        );

        await FirebaseFirestore.instance
            .collection('elections')
            .doc('currentElection')
            .set({
          'electionStartDateTime': electionStartDateTime.toIso8601String(),
          'electionEndDateTime': electionEndDateTime.toIso8601String(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Election schedule submitted successfully!")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("You do not have permission to set elections.")),
        );
      }

      setState(() {
        isSubmitting = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select all fields.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Manage Elections",
          style: TextStyle(color: Colors.white, fontSize: widget.labelFontSize),
        ),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildHoverableTile(
              label: "Select Election Start Date",
              value: _electionStartDate != null
                  ? "${_electionStartDate!.day}-${_electionStartDate!.month}-${_electionStartDate!.year}"
                  : "Not Selected",
              icon: Icons.calendar_today,
              onPressed: () => _pickDate(context, true),
            ),
            const SizedBox(height: 20),
            _buildHoverableTile(
              label: "Select Election End Date",
              value: _electionEndDate != null
                  ? "${_electionEndDate!.day}-${_electionEndDate!.month}-${_electionEndDate!.year}"
                  : "Not Selected",
              icon: Icons.calendar_today,
              onPressed: () => _pickDate(context, false),
            ),
            const SizedBox(height: 20),
            _buildHoverableTile(
              label: "Select Start Time",
              value: _startTime != null ? _startTime!.format(context) : "Not Selected",
              icon: Icons.access_time,
              onPressed: () => _pickTime(context, true),
            ),
            const SizedBox(height: 20),
            _buildHoverableTile(
              label: "Select End Time",
              value: _endTime != null ? _endTime!.format(context) : "Not Selected",
              icon: Icons.access_time,
              onPressed: () => _pickTime(context, false),
            ),
            const SizedBox(height: 30),
            isSubmitting
                ? LinearProgressIndicator(
                    minHeight: 6,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color.fromARGB(255, 0, 0, 81),
                    ),
                  )
                : _buildHoverButton(
                    label: "Schedule Election",
                    onPressed: _submitElectionDetails,
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildHoverableTile({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 5,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: widget.labelFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                value,
                style: TextStyle(
                  fontSize: widget.valueFontSize,
                  color: value == "Not Selected" ? Colors.red : Colors.black,
                ),
              ),
              const SizedBox(width: 16),
              Icon(icon, color: const Color.fromARGB(255, 0, 0, 81)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHoverButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 0, 0, 81),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: TextStyle(fontSize: widget.buttonTextSize, color: Colors.white),
        ),
      ),
    );
  }
}
