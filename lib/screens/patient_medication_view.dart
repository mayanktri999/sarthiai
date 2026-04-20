import 'package:flutter/material.dart';
import 'add_medicine.dart';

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
  // Mock medications data - will be replaced with API data
  final List<Map<String, dynamic>> _todaysMedications = [
    {
      'icon': Icons.close,
      'iconColor': const Color(0xFFD32F2F),
      'medicine': 'Metformin 500mg',
      'time': '2:00 PM',
      'status': 'Missed',
      'statusColor': const Color(0xFFFFCDD2),
    },
    {
      'icon': Icons.check,
      'iconColor': const Color(0xFF388E3C),
      'medicine': 'Aspirin 75mg',
      'time': '9:00 AM',
      'status': 'Taken',
      'statusColor': const Color(0xFFC8E6C9),
    },
    {
      'icon': Icons.schedule,
      'iconColor': const Color(0xFFF6B800),
      'medicine': 'Atorvastatin 10mg',
      'time': '8:00 PM',
      'status': 'Pending',
      'statusColor': const Color(0xFFFFF9C4),
    },
    {
      'icon': Icons.check,
      'iconColor': const Color(0xFF388E3C),
      'medicine': 'Vitamin D3',
      'time': '8:00 AM',
      'status': 'Taken',
      'statusColor': const Color(0xFFC8E6C9),
    },
  ];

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
                Wrap(
                  spacing: 8,
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Diabetes Type 2',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'Hypertension',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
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
                    child: ListView.separated(
                      itemCount: _todaysMedications.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final med = _todaysMedications[index];
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border(
                              left: BorderSide(
                                color: med['iconColor'],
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
                                  color: med['statusColor'],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  med['icon'],
                                  color: med['iconColor'],
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      med['medicine'],
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: Color(0xFF1A3A5C),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      med['time'],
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
                                med['status'],
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  color: med['iconColor'],
                                ),
                              ),
                            ],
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
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddMedicineScreen(
                              patientName: widget.patientName,
                              patientAge: widget.patientAge.toString(),
                              patientRelation: '',
                              patientCondition: '',
                            ),
                          ),
                        );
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

