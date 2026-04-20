import 'package:flutter/material.dart';

class AddMedicineScreen extends StatefulWidget {
  final String patientName;
  final String patientAge;
  final String patientRelation;
  final String patientCondition;

  const AddMedicineScreen({
    super.key,
    required this.patientName,
    required this.patientAge,
    required this.patientRelation,
    required this.patientCondition,
  });

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final TextEditingController _medicineNameController = TextEditingController();
  final TextEditingController _dosageController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();
  List<String> _timeSlots = [];
  bool _aiCallReminder = false;

  @override
  void dispose() {
    _medicineNameController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _addTimeSlot() {
    _showTimePickerDialog();
  }

  void _showTimePickerDialog() {
    showDialog(
      context: context,
      builder: (context) => TimePickerDialog(
        initialTime: TimeOfDay.now(),
      ),
    ).then((time) {
      if (time != null) {
        setState(() {
          _timeSlots.add(time.format(context));
        });
      }
    });
  }

  void _removeTimeSlot(int index) {
    setState(() {
      _timeSlots.removeAt(index);
    });
  }

  void _handleSaveMedicine() {
    if (_medicineNameController.text.isEmpty ||
        _dosageController.text.isEmpty ||
        _timeSlots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // TODO: Save medicine to API
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Medicine saved successfully'),
        backgroundColor: Colors.green,
      ),
    );

    Future.delayed(const Duration(seconds: 1), () {
      Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF5FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A3A5C)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Medicine',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Color(0xFF1A3A5C),
              ),
            ),
            Text(
              'for ${widget.patientName}',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.normal,
                fontSize: 12,
                color: Color(0xFF6B7A8D),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Medicine Name',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF1A3A5C),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _medicineNameController,
                decoration: InputDecoration(
                  hintText: 'e.g., Metformin 500mg',
                  hintStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Dosage',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF1A3A5C),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _dosageController,
                decoration: InputDecoration(
                  hintText: 'e.g., 1 tablet',
                  hintStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Instructions',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF1A3A5C),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _instructionsController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'e.g., Take after meals',
                  hintStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Time Slots',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF1A3A5C),
                ),
              ),
              const SizedBox(height: 12),
              if (_timeSlots.isNotEmpty)
                Wrap(
                  spacing: 8,
                  children: _timeSlots.asMap().entries.map((e) {
                    return Chip(
                      label: Text(
                        e.value,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: Color(0xFF1A73C7),
                        ),
                      ),
                      deleteIcon: const Icon(Icons.close,
                          size: 16, color: Color(0xFF1A73C7)),
                      onDeleted: () => _removeTimeSlot(e.key),
                      side: const BorderSide(color: Color(0xFF1A73C7)),
                      backgroundColor: Colors.white,
                    );
                  }).toList(),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: 120,
                child: OutlinedButton.icon(
                  onPressed: _addTimeSlot,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add time'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1A73C7)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'AI Call Reminder',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Color(0xFF1A3A5C),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Automated voice calls for reminders',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.normal,
                          fontSize: 12,
                          color: Color(0xFF6B7A8D),
                        ),
                      ),
                    ],
                  ),
                  Switch(
                    value: _aiCallReminder,
                    onChanged: (value) {
                      setState(() {
                        _aiCallReminder = value;
                      });
                    },
                    activeColor: const Color(0xFF1A73C7),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1A73C7)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {},
                  child: const Text(
                    '+ Add more',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Color(0xFF1A73C7),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A73C7),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _handleSaveMedicine,
                  child: const Text(
                    'Save Medicine',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

