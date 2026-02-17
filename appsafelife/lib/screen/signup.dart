import 'package:flutter/material.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // สร้าง Key สำหรับตรวจสอบฟอร์ม (Validation Key)
  final _formKey = GlobalKey<FormState>();

  // ตัวควบคุมช่องกรอกต่างๆ
  final _usernameController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _dobController = TextEditingController(); // ช่องวันเกิด

  DateTime? _selectedDate; // ตัวแปรเก็บวันที่ที่เลือก

  // ฟังก์ชันคำนวณอายุและเลือกวันเกิด
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(), // วันเริ่มต้น
      firstDate: DateTime(1900), // เลือกย้อนหลังได้ถึงปี 1900
      lastDate: DateTime.now(), // ห้ามเลือกวันในอนาคต
      builder: (context, child) {
        // ปรับสีปฏิทินให้เข้ากับธีม
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor, // สีหัวปฏิทิน
              onPrimary: Colors.white,
              onSurface: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black, // สีตัวเลขวันที่
            ),
            dialogBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        // แสดงวันที่ในช่องกรอก (Format: วัน/เดือน/ปี)
        _dobController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  // ฟังก์ชันคำนวณอายุจริง (แม่นยำระดับวัน)
  int _calculateAge(DateTime birthDate) {
    DateTime today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey, // ผูกฟอร์มกับ Key เพื่อสั่งตรวจสอบ
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Create Account",
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Sign up to get started!",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),

                // --- Username ---
                _buildInputFields(
                  controller: _usernameController,
                  label: "Username",
                  icon: Icons.account_circle_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'กรุณาตั้ง Username';
                    if (value.length < 4) return 'Username ต้องยาว 4 ตัวขึ้นไป';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // --- 1. ชื่อ-นามสกุล ---
                _buildInputFields(
                  controller: _nameController,
                  label: "Full Name",
                  icon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'กรุณากรอกชื่อ-นามสกุล';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // --- 2. วันเดือนปีเกิด (เช็คอายุ 7 ปี) ---
                TextFormField(
                  controller: _dobController,
                  readOnly: true, // ห้ามพิมพ์เอง ต้องกดเลือก
                  onTap: () => _selectDate(context),
                  decoration: InputDecoration(
                    labelText: "Date of Birth",
                    prefixIcon: const Icon(Icons.calendar_today_outlined),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    suffixIcon: const Icon(Icons.arrow_drop_down),
                  ),
                  validator: (value) {
                    if (_selectedDate == null) return 'กรุณาเลือกวันเกิด';
                    int age = _calculateAge(_selectedDate!);
                    if (age < 7) {
                      return 'ขออภัย อายุต้อง 7 ปีขึ้นไปจึงจะใช้งานได้ (อายุของคุณ: $age ปี)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // --- 3. เบอร์โทร ---
                _buildInputFields(
                  controller: _phoneController,
                  label: "Phone Number",
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'กรุณากรอกเบอร์โทร';
                    if (value.length < 9) return 'เบอร์โทรไม่ถูกต้อง';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // --- 4. อีเมล ---
                _buildInputFields(
                  controller: _emailController,
                  label: "Email",
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || !value.contains('@')) {
                      return 'รูปแบบอีเมลไม่ถูกต้อง';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // --- 5. รหัสผ่าน (เช็คความปลอดภัย) ---
                _buildInputFields(
                  controller: _passwordController,
                  label: "Password",
                  icon: Icons.lock_outline,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'กรุณาตั้งรหัสผ่าน';
                    if (value.length < 8) return 'รหัสผ่านต้องมีอย่างน้อย 8 ตัวอักษร';
                    if (!RegExp(r'[A-Z]').hasMatch(value)) {
                      return 'ต้องมีตัวพิมพ์ใหญ่ (A-Z) อย่างน้อย 1 ตัว';
                    }
                    if (!RegExp(r'[a-z]').hasMatch(value)) {
                      return 'ต้องมีตัวพิมพ์เล็ก (a-z) อย่างน้อย 1 ตัว';
                    }
                    if (!RegExp(r'[0-9]').hasMatch(value)) {
                      return 'ต้องมีตัวเลข (0-9) อย่างน้อย 1 ตัว';
                    }
                    return null; // ผ่านเงื่อนไขทั้งหมด
                  },
                ),
                const SizedBox(height: 10),
                const Text(
                  "* รหัสผ่านต้องมีความยาว 8 ตัวขึ้นไป ประกอบด้วยตัวพิมพ์ใหญ่ ตัวพิมพ์เล็ก และตัวเลข",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 30),

                // --- ปุ่ม Sign Up ---
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      // สั่งตรวจสอบฟอร์มทั้งหมดตรงนี้!
                      if (_formKey.currentState!.validate()) {
                        
                        // 1. Logic ผ่านแล้ว ทำงานต่างๆ (เช่น ส่ง API)
                        debugPrint("Validation Passed!");
                        debugPrint("Age: ${_calculateAge(_selectedDate!)}");

                        // 2. แสดง Feedback ให้ผู้ใช้เห็น
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('สร้างบัญชีสำเร็จ! (จำลอง)')),
                        );

                        // 3. ส่งค่า Username กลับไปหน้า Login แล้วปิดหน้านี้
                        // (ดีเลย์นิดหน่อยเพื่อให้เห็น SnackBar ทัน ถ้าต้องการ)
                        Future.delayed(const Duration(seconds: 1), () {
                            if (mounted) {
                                Navigator.pop(context, _usernameController.text);
                            }
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Sign Up",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget ช่วยสร้างช่องกรอก (อัปเกรดให้รองรับ Validator)
  Widget _buildInputFields({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator, // รับฟังก์ชันตรวจสอบความถูกต้อง
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: validator, // ผูก logic การตรวจสอบ
    );
  }
}