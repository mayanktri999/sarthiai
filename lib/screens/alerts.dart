import 'package:flutter/material.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  // Mock alerts data - will be replaced with API data
  final List<Map<String, dynamic>> _alerts = [
    {
      'patientName': 'Ramesh Ji',
      'time': '2:00 PM',
      'medicine': 'Metformin 500mg',
      'scheduled': 'Scheduled 2:00 PM',
      'status': 'Missed dose',
      'statusBgColor': const Color(0xFFFFCDD2),
      'iconColor': const Color(0xFFD32F2F),
    },
    {
      'patientName': 'Geeta Devi',
      'time': '1:30 PM',
      'medicine': 'Aspirin 75mg',
      'scheduled': 'Scheduled 1:30 PM',
      'status': 'No response to AI call',
      'statusBgColor': const Color(0xFFFFF9C4),
      'iconColor': const Color(0xFFF6B800),
    },
    {
      'patientName': 'Suresh Kumar',
      'time': '1:00 PM',
      'medicine': 'Atorvastatin 10mg',
      'scheduled': 'Scheduled 1:00 PM',
      'status': 'All medications taken',
      'statusBgColor': const Color(0xFFC8E6C9),
      'iconColor': const Color(0xFF388E3C),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF5FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEAF5FF),
        elevation: 0,
        title: const Text(
          'Alerts',
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Color(0xFF1A3A5C),
          ),
        ),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Track medication reminders',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.normal,
                fontSize: 14,
                color: Color(0xFF6B7A8D),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${_alerts.length} alerts today',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF1A3A5C),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: _alerts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final alert = _alerts[index];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: alert['statusBgColor'],
                      borderRadius: BorderRadius.circular(12),
                      border: Border(
                        left: BorderSide(
                          color: alert['iconColor'],
                          width: 4,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              alert['patientName'],
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: Color(0xFF1A3A5C),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                alert['time'],
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  color: Color(0xFF1A3A5C),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          alert['medicine'],
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.normal,
                            fontSize: 14,
                            color: Color(0xFF6B7A8D),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          alert['scheduled'],
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.normal,
                            fontSize: 12,
                            color: Color(0xFF6B7A8D),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          alert['status'],
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: alert['iconColor'],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: alert['iconColor']),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Calling ${alert['patientName']}...'),
                                  backgroundColor: alert['iconColor'],
                                ),
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.phone,
                                    size: 16, color: alert['iconColor']),
                                const SizedBox(width: 8),
                                Text(
                                  'Call Patient',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color: alert['iconColor'],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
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

