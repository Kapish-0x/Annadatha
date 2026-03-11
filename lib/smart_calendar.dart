import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';

class SmartCalendarPage extends StatefulWidget {
  const SmartCalendarPage({super.key});

  @override
  State<SmartCalendarPage> createState() => _SmartCalendarPageState();
}

class _SmartCalendarPageState extends State<SmartCalendarPage> {
  DateTime? _selectedDate;
  String _selectedCrop = 'Wheat';

  // --- CROP DATABASE
  final Map<String, List<Map<String, dynamic>>> _cropSchedules = {
    'Wheat': [
      {'day': 0, 'task': 'wheat_task1', 'desc': 'wheat_desc1'},
      {'day': 21, 'task': 'wheat_task2', 'desc': 'wheat_desc2'},
      {'day': 45, 'task': 'wheat_task3', 'desc': 'wheat_desc3'},
      {'day': 120, 'task': 'wheat_task4', 'desc': 'wheat_desc4'},
    ],
    'Rice': [
      {'day': 0, 'task': 'rice_task1', 'desc': 'rice_desc1'},
      {'day': 25, 'task': 'rice_task2', 'desc': 'rice_desc2'},
      {'day': 60, 'task': 'rice_task3', 'desc': 'rice_desc3'},
      {'day': 115, 'task': 'rice_task4', 'desc': 'rice_desc4'},
    ],
    'Cotton': [
      {'day': 0, 'task': 'cotton_task1', 'desc': 'cotton_desc1'},
      {'day': 45, 'task': 'cotton_task2', 'desc': 'cotton_desc2'},
      {'day': 90, 'task': 'cotton_task3', 'desc': 'cotton_desc3'},
      {'day': 160, 'task': 'cotton_task4', 'desc': 'cotton_desc4'},
    ],
  };

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2027),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF1B5E20)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("calendar_appbar_title".tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          _buildSelectionHeader(),
          Expanded(
            child: _selectedDate == null 
              ? _buildPlaceholder() 
              : _buildTimeline(),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Text("calendar_header_sub".tr(), 
            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.shade100)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCrop,
                      isExpanded: true,
                      items: _cropSchedules.keys.map((String value) {
                        return DropdownMenuItem<String>(value: value, child: Text(value.toLowerCase().tr()));
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedCrop = val!),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _selectDate(context),
                child: const Icon(Icons.calendar_today, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.spa_outlined, size: 80, color: Colors.grey[200]),
          const SizedBox(height: 16),
          Text("select_date_title".tr(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
          Text("select_date_sub".tr(), style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final schedule = _cropSchedules[_selectedCrop]!;
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: schedule.length,
      itemBuilder: (context, index) {
        final task = schedule[index];
        final taskDate = _selectedDate!.add(Duration(days: task['day']));
        final isDone = taskDate.isBefore(DateTime.now());

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 14, height: 14,
                  decoration: BoxDecoration(
                    color: isDone ? Colors.green : Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                ),
                if (index != schedule.length - 1)
                  Container(width: 2, height: 70, color: Colors.grey[100]),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DateFormat('MMMM dd, yyyy', context.locale.languageCode).format(taskDate), 
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                  Text(task['task'].toString().tr(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(task['desc'].toString().tr(), style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}