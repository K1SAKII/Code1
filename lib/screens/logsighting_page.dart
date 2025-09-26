import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LogSightingPage extends StatefulWidget {
  const LogSightingPage({super.key});

  @override
  State<LogSightingPage> createState() => _LogSightingPageState();
}

class _LogSightingPageState extends State<LogSightingPage> {
  final _speciesController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime selectedDateTime = DateTime.now();

  void _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
    );

    if (pickedTime != null && mounted) {
      setState(() {
        selectedDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
      });
    }
  }

  Widget _buildInputBox({required Widget child}) {
    return Container(
      width: 324,
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMMM d, yyyy, h:mm a').format(selectedDateTime);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text(
          'Log Sighting',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 10),
              const Align(alignment: Alignment.centerLeft, child: Text('Species Name')),
              const SizedBox(height: 6),
              _buildInputBox(
                child: TextField(
                  controller: _speciesController,
                  decoration: const InputDecoration.collapsed(hintText: 'Enter Species Name'),
                ),
              ),

              const SizedBox(height: 20),
              const Align(alignment: Alignment.centerLeft, child: Text('Location')),
              const SizedBox(height: 6),
              _buildInputBox(
                child: Row(
                  children: const [
                    Icon(Icons.location_on_outlined),
                    SizedBox(width: 8),
                    Text('Add Location'),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const Align(alignment: Alignment.centerLeft, child: Text('Upload Photo')),
              const SizedBox(height: 6),
              _buildInputBox(
                child: Row(
                  children: const [
                    Icon(Icons.photo_camera_outlined),
                    SizedBox(width: 8),
                    Text('Upload Photo'),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const Align(alignment: Alignment.centerLeft, child: Text('Notes/Description')),
              const SizedBox(height: 6),
              _buildInputBox(
                child: TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration.collapsed(hintText: 'Enter any additional details'),
                ),
              ),

              const SizedBox(height: 20),
              const Align(alignment: Alignment.centerLeft, child: Text('Date and Time')),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickDateTime,
                child: _buildInputBox(
                  child: Text(dateStr),
                ),
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: 324,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo[900],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('Submit Sighting'),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        height: 60,
        color: const Color.fromARGB(255, 232, 236, 245),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            Icon(Icons.home_outlined),
            Icon(Icons.chat_bubble_outline),
            Icon(Icons.center_focus_strong_outlined),
            Icon(Icons.bar_chart_outlined),
            Icon(Icons.person_outline),
          ],
        ),
      ),
    );
  }
}
