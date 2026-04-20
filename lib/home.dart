import 'package:flutter/material.dart';
import 'dart:async';
import '../services/api_service.dart';
import '../screens/medicines.dart';
import '../screens/alerts.dart';
import '../screens/profile.dart';
import '../screens/patient_details.dart';
import '../screens/voicebot_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  String _userName = 'User';
  String _greeting = 'Good morning';
  int _currentAlertIndex = 0;
  Timer? _alertTimer;
  
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;
  late AnimationController _blinkController;
  late Animation<double> _blinkAnimation;
  
  // Mock patient data - will be replaced with API data
  List<Map<String, dynamic>> _patients = [
    {
      'name': 'Ramesh Ji',
      'age': 68,
      'medicine': 'Metformin 500mg',
      'nextDose': '2:00 PM',
      'status': 'Missed',
      'statusColor': const Color(0xFFFFBDBD),
      'statusTextColor': const Color(0xFFD32F2F),
    },
    {
      'name': 'Geeta Devi',
      'age': 22,
      'medicine': 'Aspirin 75mg',
      'nextDose': '3:30 PM',
      'status': 'Pending',
      'statusColor': const Color(0xFFFFF6B0),
      'statusTextColor': const Color(0xFFF6B800),
    },
    {
      'name': 'Suresh Kumar',
      'age': 50,
      'medicine': 'Atorvastatin 10mg',
      'nextDose': '1:00 PM',
      'status': 'Taken',
      'statusColor': const Color(0xFFBDFCC9),
      'statusTextColor': const Color(0xFF388E3C),
    },
  ];

  @override
  void initState() {
    super.initState();
    _setGreeting();
    _loadUserName();
    _startAlertRotation();
    
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _bounceController,
        curve: Curves.easeInOut,
      ),
    );
    
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
    _blinkAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _blinkController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _alertTimer?.cancel();
    _bounceController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  void _setGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      _greeting = 'Good morning';
    } else if (hour < 17) {
      _greeting = 'Good afternoon';
    } else {
      _greeting = 'Good evening';
    }
  }

  Future<void> _loadUserName() async {
    final name = await ApiService.getUserName();
    if (name != null && name.isNotEmpty) {
      setState(() {
        _userName = name;
      });
    }
  }

  void _startAlertRotation() {
    _alertTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      setState(() {
        _currentAlertIndex = (_currentAlertIndex + 1) % _patients.length;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> _screens = [
      _buildHomeScreen(),
      const MedicinesScreen(),
      const AlertsScreen(),
      const VoicebotScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFEAF5FF),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1A73C7),
        unselectedItemColor: const Color(0xFF6B7A8D),
        showUnselectedLabels: true,
        items: [
          BottomNavigationBarItem(
            icon: ImageIcon(AssetImage('assets/icons/🏠.png')),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: ImageIcon(AssetImage('assets/icons/💊.png')),
            label: 'Medicines',
          ),
          BottomNavigationBarItem(
            icon: ImageIcon(AssetImage('assets/icons/⚠️.png')),
            label: 'Alerts',
          ),

          BottomNavigationBarItem(
            icon: _buildAnimatedVoicebotIcon(),
            label: 'Voicebot',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeScreen() {
    final currentPatient = _patients[_currentAlertIndex];
    
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_greeting,',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.normal,
                        fontSize: 16,
                        color: Color(0xFF6B7A8D),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _userName,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Color(0xFF1A3A5C),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF6E0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              color: Color(0xFFF6B800), size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${currentPatient['status']} dose · ${currentPatient['name']}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                color: Color(0xFFB88A00),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 8, // shifted lower
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Image.asset('assets/icons/👤.png', width: 24, height: 24),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF5F8FC),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Your Patients (${_patients.length})',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Color(0xFF1A3A5C),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        itemCount: _patients.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final patient = _patients[index];
                          return _buildPatientCard(
                            name: patient['name'],
                            medicine: patient['medicine'],
                            nextDose: patient['nextDose'],
                            status: patient['status'],
                            statusColor: patient['statusColor'],
                            statusTextColor: patient['statusTextColor'],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF1A73C7)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PatientDetailsScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          '+ Add Patient',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: Color(0xFF1A73C7),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientCard({
    required String name,
    required String medicine,
    required String nextDose,
    required String status,
    required Color statusColor,
    required Color statusTextColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(0xFF1A3A5C),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: statusTextColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            medicine,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.normal,
              fontSize: 14,
              color: Color(0xFF6B7A8D),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'Next dose: ',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.normal,
                  fontSize: 13,
                  color: Color(0xFF6B7A8D),
                ),
              ),
              Text(
                nextDose,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xFF1A3A5C),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedVoicebotIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedBuilder(
          animation: _bounceAnimation,
          child: const Icon(Icons.smart_toy, color: Colors.blue),
          builder: (context, child) {
            return Transform.scale(
              scale: _bounceAnimation.value,
              child: child,
            );
          },
        ),
        Positioned(
          top: 2,
          left: 10,
          child: AnimatedBuilder(
            animation: _blinkAnimation,
            builder: (context, child) {
              return Opacity(
                opacity: _blinkAnimation.value,
                child: Container(
                  width: 3,
                  height: 3,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
