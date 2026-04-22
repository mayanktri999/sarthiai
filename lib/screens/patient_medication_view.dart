import 'package:flutter/material.dart';
import 'add_medicine.dart';
import '../services/patient_service.dart';
import '../models/patient_models.dart';

class PatientMedicationView extends StatefulWidget {
  final int patientId;
  final String patientName;
  final int patientAge;

  const PatientMedicationView({
    super.key,
    required this.patientId,
    required this.patientName,
    required this.patientAge,
  });

  @override
  State<PatientMedicationView> createState() => _PatientMedicationViewState();
}

class _PatientMedicationViewState extends State<PatientMedicationView> {
  Patient? _patient;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPatientData();
  }

  Future<void> _fetchPatientData() async {
    try {
      setState(() => _isLoading = true);
      final patient = await PatientService.getPatientById(widget.patientId);
      if (mounted) {
        setState(() {
          _patient = patient;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading patient details: $e')),
        );
      }
    }
  }

  Future<void> _deleteMedicine(int medicineId) async {
    try {
      setState(() => _isLoading = true);
      await PatientService.deleteMedicine(widget.patientId, medicineId);
      _fetchPatientData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medicine deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting medicine: $e')),
        );
      }
    }
  }

  void _showMedicineDetails(dynamic med) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(med.medicineName, style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dosage: ${med.dosage}', style: const TextStyle(fontFamily: 'Inter', fontSize: 16)),
              const SizedBox(height: 8),
              Text('Doses per day: ${med.schedules.length}', style: const TextStyle(fontFamily: 'Inter', fontSize: 16)),
              const SizedBox(height: 8),
              Text('Instructions: ${med.notes}', style: const TextStyle(fontFamily: 'Inter', fontSize: 16)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(color: Color(0xFF1A73C7))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
              onPressed: () {
                Navigator.pop(context);
                _deleteMedicine(med.id);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF5FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73C7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFF1A73C7),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.patientName,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                  if (_patient?.conditions != null && _patient!.conditions!.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      children: _patient!.conditions!.split(',').map((cond) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            cond.trim(),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Today's Medications",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Color(0xFF1A3A5C),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _patient?.medicines.isEmpty ?? true
                            ? const Center(child: Text('No medications found'))
                            : ListView.separated(
                                itemCount: _patient!.medicines.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final med = _patient!.medicines[index];
                                  final time = med.schedules.isNotEmpty ? med.schedules.first.time : 'No time set';
                                  
                                  return GestureDetector(
                                    onTap: () => _showMedicineDetails(med),
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border(
                                          left: BorderSide(
                                            color: const Color(0xFFF6B800),
                                            width: 4,
                                          ),
                                        ),
                                      ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFF9C4),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Icon(
                                            Icons.schedule,
                                            color: const Color(0xFFF6B800),
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                med.medicineName,
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                  color: Color(0xFF1A3A5C),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                time,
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
                                        Text(
                                          'Pending',
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                            color: const Color(0xFFF6B800),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  );
                                },
                              ),
                  ),
                  const SizedBox(height: 16),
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
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddMedicineScreen(
                              patientName: widget.patientName,
                              patientAge: widget.patientAge.toString(),
                              patientRelation: '',
                              patientCondition: '',
                              patientPhone: '',
                              patientId: widget.patientId,
                            ),
                          ),
                        );
                        _fetchPatientData();
                      },
                      child: const Text(
                        '+ Add Medicine',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Color(0xFF1A73C7),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

