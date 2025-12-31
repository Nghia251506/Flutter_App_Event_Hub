import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Để gửi dữ liệu lên Strapi
import 'dart:convert'; // Để chuyển dữ liệu thành JSON

class RegistrationForm extends StatefulWidget {
  final int eventId; // ID của sự kiện mà người dùng muốn đăng ký
  const RegistrationForm({super.key, required this.eventId});

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  // Key để kiểm soát form và validate
  final _formKey = GlobalKey<FormState>();

  // Các controller để lấy giá trị người dùng nhập
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  // Hàm xử lý khi nhấn nút Gửi
  Future<void> _submitForm() async {
    // Kiểm tra validate trước khi gửi
    if (_formKey.currentState!.validate()) {
      // Chuẩn bị dữ liệu gửi lên Strapi
      // Thay URL này bằng URL Strapi của bạn (ví dụ: http://10.0.2.2:1337 nếu chạy emulator)
      final url = Uri.parse('http://192.168.1.76:1337/api/registrations');

      try {
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'data': {
              'name': _nameController.text.trim(),
              'email': _emailController.text.trim(),
              'phone': _phoneController.text.trim(),
              'event': widget.eventId, // Liên kết với sự kiện
            }
          }),
        );

        // Kiểm tra kết quả từ server
        if (response.statusCode == 200 || response.statusCode == 201) {
          // Thành công
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng ký thành công! Cảm ơn bạn đã tham gia.'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context); // Quay lại màn hình danh sách sự kiện
        } else {
          // Lỗi từ server
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng ký thất bại. Vui lòng thử lại.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        // Lỗi mạng hoặc kết nối
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lỗi kết nối. Kiểm tra mạng và thử lại.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đăng Ký Tham Gia Sự Kiện'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Trường Họ Tên
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập họ và tên';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Trường Email
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập email';
                  }
                  // Kiểm tra định dạng email cơ bản
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Email không hợp lệ (ví dụ: abc@gmail.com)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Trường Số Điện Thoại
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập số điện thoại';
                  }
                  if (!RegExp(r'^\d{10,11}$').hasMatch(value.trim())) {
                    return 'Số điện thoại phải có 10 hoặc 11 chữ số';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 40),

              // Nút Gửi
              Center(
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                  child: const Text('GỬI ĐĂNG KÝ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Giải phóng bộ nhớ khi không dùng nữa
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}