import 'package:flutter/material.dart';
import '../services/patient_service.dart';
import '../models/patient_models.dart';

class AddMedicineScreen extends StatefulWidget {
  final String patientName;
  final String patientAge;
  final String patientRelation;
  final String patientCondition;
  final String patientPhone;
  final int? patientId; // Add this

  const AddMedicineScreen({
    super.key,
    required this.patientName,
    required this.patientAge,
    required this.patientRelation,
    required this.patientCondition,
    required this.patientPhone,
    this.patientId, // Add this
  });

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final TextEditingController _medicineNameController = TextEditingController();
  final TextEditingController _dosageController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();
  List<TimeOfDay> _timeSlots = [];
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
          _timeSlots.add(time);
        });
      }
    });
  }

  void _removeTimeSlot(int index) {
    setState(() {
      _timeSlots.removeAt(index);
    });
  }

  bool _isSaving = false;

  void _handleSaveMedicine() async {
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

    setState(() {
      _isSaving = true;
    });

    try {
      int currentPatientId = widget.patientId ?? 0;

      // 1. Create Patient only if we don't have an existing ID
      if (currentPatientId == 0) {
        final newPatient = await PatientService.addPatient(Patient(
          id: 0,
          name: widget.patientName,
          age: int.tryParse(widget.patientAge) ?? 0,
          relationship: widget.patientRelation,
          conditions: widget.patientCondition,
          phoneNumber: widget.patientPhone,
          medicines: [],
        ));
        currentPatientId = newPatient.id;
      }

      // 2. Create Medicine
      final newMed = await PatientService.addMedicine(
        currentPatientId,
        Medicine(
          id: 0,
          medicineName: _medicineNameController.text,
          dosage: _dosageController.text,
          notes: _instructionsController.text,
          schedules: [],
        ),
      );

      // 3. Create Schedules
      for (var timeObj in _timeSlots) {
        // timeObj is TimeOfDay, e.g. 14:30
        // We need "HH:mm:ss" for Django.
        final formattedTime = '${timeObj.hour.toString().padLeft(2, '0')}:${timeObj.minute.toString().padLeft(2, '0')}:00';

        // simple date string yyyy-MM-dd
        final now = DateTime.now();
        final startDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

        await PatientService.addSchedule(
          currentPatientId,
          newMed.id,
          Schedule(
            id: 0,
            time: formattedTime,
            frequency: 'daily',
            startDate: startDate,
            isActive: true,
          ),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medicine saved successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
        Navigator.of(context).pop(); // Also pop PatientDetailsScreen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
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
                        e.value.format(context),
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
                  onPressed: _isSaving ? null : _handleSaveMedicine,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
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

