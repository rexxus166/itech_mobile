// lib/pages/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:iTech/constants/colors.dart';
import 'package:iTech/services/api_service.dart';
import 'package:iTech/services/auth_service.dart';
import 'package:iTech/services/user_session.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  // Fungsi pengecekan status login
  _checkLoginStatus() async {
    // Tunggu sebentar biar logo terlihat (estetika)
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // 1. Cek apakah ada token tersimpan
    final hasToken = await ApiService().hasToken();

    if (hasToken) {
      print('🔐 Token found, checking validity...');

      // 2. Coba ambil data user terbaru menggunakan token tersebut
      // Ini sekaligus memvalidasi apakah token masih berlaku atau sudah expired
      final authService = AuthService();
      final response = await authService.getCurrentUser();

      if (response.success && response.data != null) {
        print('✅ Token valid, Auto Login to Home');

        // 3. Simpan data user ke session
        UserSession().login(response.data!);

        if (mounted) {
          // 4. Langsung ke Dashboard (Ganti '/home' sesuai route dashboard kamu)
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        print('❌ Token expired or invalid, redirect to Login');
        // Token ada tapi tidak valid (expired), hapus dan ke login
        await ApiService().removeAuthToken();
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    } else {
      print('❌ No token found, redirect to Login');
      // Tidak ada token, ke halaman login
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🖼️ Logo Container
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.code, size: 80, color: AppColors.primary);
                },
              ),
            ),
            const SizedBox(height: 20),
            // Text Nama Aplikasi
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'iTech',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Welcome to our application',
              style: TextStyle(
                color: AppColors.text.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 40),
            // Loading indicator kecil di bawah biar user tau lagi loading
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
