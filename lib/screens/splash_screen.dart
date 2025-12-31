// Ghi chú: Màn hình chào (Splash Screen) hiển thị logo khi mở app.

import 'package:flutter/material.dart'; // Import cơ bản
import 'package:tech_events_hub/screens/home_screen.dart'; // Import màn hình chính

class SplashScreen extends StatefulWidget { // Widget có trạng thái (thay đổi theo thời gian)
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState(); // Tạo state
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() { // Khởi tạo state
    super.initState();
    Future.delayed(const Duration(seconds: 2), () { // Chờ 2 giây
      Navigator.pushReplacement( // Chuyển màn hình
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()), // Sang HomeScreen
      );
    });
  }

  @override
  Widget build(BuildContext context) { // Xây dựng giao diện
    return const Scaffold( // Khung màn hình cơ bản
      body: Center( // Căn giữa
        child: Column( // Cột dọc
          mainAxisAlignment: MainAxisAlignment.center, // Căn giữa cột
          children: [
            // Thay bằng logo thực tế (thêm asset vào pubspec.yaml)
            Icon(Icons.code, size: 100, color: Colors.blue), // Icon tạm
            SizedBox(height: 20), // Khoảng cách
            Text(
              'Global Tech Solutions', // Tên công ty
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold), // Style chữ
            ),
          ],
        ),
      ),
    );
  }
}