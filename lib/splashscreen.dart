import 'package:flutter/material.dart';
import 'dart:async';
import 'auth/signup.dart';
import 'services/api_service.dart';
import 'home.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () async {
      final token = await ApiService.getToken();
      print('SplashScreen: token = '
          '[32m' + (token ?? 'null') + '\u001b[0m');
      if (token != null && token.isNotEmpty) {
        print('SplashScreen: Redirecting to HomeScreen');
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } else {
        print('SplashScreen: Redirecting to SignupScreen');
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const SignupScreen()),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(color: Color(0xFFEDF6FF)),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 112,
                height: 202,
                child: Stack(
                  children: [
                    Positioned(
                      left: 6,
                      top: 0,
                      child: Container(
                        width: 100,
                        height: 100,
                        clipBehavior: Clip.antiAlias,
                        decoration: ShapeDecoration(
                          color: const Color(0xFF1A73C7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(74),
                          ),
                        ),
                        child: Stack(),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 112,
                      child: Container(
                        width: 112,
                        height: 90,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 0,
                              top: 0,
                              child: Container(
                                width: 113,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 113,
                                      height: 36,
                                      child: Text(
                                        'Saarthi',
                                        style: TextStyle(
                                          color: const Color(0xFF1A3A5C),
                                          fontSize: 32,
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w600,
                                          height: 1.50,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 113,
                                      child: Text(
                                        'सारथी',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: const Color(0xFF1A73C7),
                                          fontSize: 28,
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w500,
                                          height: 1.50,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 255,
                child: Text(
                  'Your trusted guide for medication care',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF6B7A8D),
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    height: 1.43,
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