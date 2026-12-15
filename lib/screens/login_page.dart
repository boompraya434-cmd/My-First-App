import 'dart:math' as math;

import '../database/database_helper.dart';

import 'package:flutter/services.dart' show MissingPluginException;
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart' show DatabaseException;

import 'home_page.dart';

typedef LoginAuthenticator = Future<Map<String, dynamic>?> Function(
  String username,
  String password,
);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.authenticate});

  final LoginAuthenticator? authenticate;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordObscured = true;
  bool _rememberMe = true;
  bool isLoading = false;

  Future<void> login() async {
    if (isLoading) return;

    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (username.isEmpty || password.isEmpty) {
      _showMessage('กรุณากรอก Username และ Password');
      return;
    }

    setState(() => isLoading = true);
    try {
      final authenticate = widget.authenticate ?? DatabaseHelper.instance.login;
      final user = await authenticate(username, password);
      if (!mounted) return;

      if (user == null) {
        _showMessage('Username หรือ Password ไม่ถูกต้อง');
        return;
      }

      final fullname = user['fullname'] as String;
      setState(() => isLoading = false);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => HomePage(fullname: fullname)),
      );
    } on DatabaseException catch (error) {
      debugPrint('Login database error: $error');
      if (mounted) {
        _showMessage('เกิดข้อผิดพลาดในการเชื่อมต่อฐานข้อมูล');
      }
    } on MissingPluginException catch (error) {
      debugPrint('Database plugin unavailable: $error');
      if (mounted) {
        _showMessage('ฐานข้อมูลนี้ไม่รองรับบนแพลตฟอร์มที่กำลังใช้งาน');
      }
    } finally {
      if (mounted && isLoading) {
        setState(() => isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFACFFEC),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final fieldWidth = math.min(width * 0.77, 420.0);
          final logoSize = math.min(width * 0.4, 165.0);
          final panelWidth = math.min(width * 0.815, 440.0);
          final panelLeft = (width - panelWidth) / 2;

          return Stack(
            children: [
              Positioned(
                top: height * 0.331,
                left: panelLeft,
                width: panelWidth,
                height: height * 0.208,
                child: Container(
                  key: const Key('login-panel'),
                  decoration: BoxDecoration(
                    color: const Color(0xFFCEFFB3),
                    border: Border.all(color: const Color(0xFFBFBFBF)),
                  ),
                ),
              ),
              const Positioned.fill(
                child: CustomPaint(painter: _LoginBackgroundPainter()),
              ),
              Positioned(
                top: height * 0.14,
                left: (width - logoSize) / 2,
                child: Image.asset(
                  'assets/login_logo.png',
                  width: logoSize,
                  height: logoSize,
                  fit: BoxFit.contain,
                ),
              ),
              Positioned(
                top: height * 0.343,
                left: panelLeft,
                width: panelWidth,
                child: const Text(
                  'Welcome to MY APP!!!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
              Positioned(
                top: height * 0.395,
                left: (width - fieldWidth) / 2,
                width: fieldWidth,
                height: 39,
                child: _LoginTextField(
                  controller: _usernameController,
                  hintText: 'Username',
                  keyboardType: TextInputType.text,
                  prefixIcon: Icons.person_outline,
                ),
              ),
              Positioned(
                top: height * 0.454,
                left: (width - fieldWidth) / 2,
                width: fieldWidth,
                height: 39,
                child: _LoginTextField(
                  controller: _passwordController,
                  hintText: 'Password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _isPasswordObscured,
                  suffix: IconButton(
                    tooltip: _isPasswordObscured
                        ? 'Show password'
                        : 'Hide password',
                    onPressed: () {
                      setState(() {
                        _isPasswordObscured = !_isPasswordObscured;
                      });
                    },
                    icon: Icon(
                      _isPasswordObscured
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                      color: const Color(0xFFBDBDBD),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: height * 0.502,
                left: panelLeft,
                width: panelWidth,
                height: 32,
                child: Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() => _rememberMe = value ?? false);
                      },
                      fillColor: const WidgetStatePropertyAll<Color>(
                        Colors.white,
                      ),
                      checkColor: const Color(0xFF9E9E9E),
                      side: const BorderSide(color: Color(0xFFBFBFBF)),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _rememberMe = !_rememberMe),
                      child: const Text(
                        'Remember me',
                        style: TextStyle(fontSize: 12, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: height * 0.539,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: math.min(width * 0.425, 220.0),
                    height: 40,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF61B7FD),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        side: const BorderSide(color: Colors.white),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Login', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffix,
  });

  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final IconData? prefixIcon;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: const TextStyle(fontSize: 12, color: Colors.black),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFBDBDBD)),
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: 18, color: const Color(0xFFBDBDBD)),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 32,
          minHeight: 39,
        ),
        suffixIcon: suffix,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 39,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 10,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: const BorderSide(color: Color(0xFFBDBDBD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: const BorderSide(color: Color(0xFF59B2F3)),
        ),
      ),
    );
  }
}

class _LoginBackgroundPainter extends CustomPainter {
  const _LoginBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 402;
    final scaleY = size.height / 874;
    final circles = <({Offset center, double radius, Color color})>[
      (
        center: const Offset(139, -28),
        radius: 114,
        color: const Color(0xFFFFCAF8),
      ),
      (
        center: const Offset(405, 141),
        radius: 82,
        color: const Color(0xFF00336E),
      ),
      (
        center: const Offset(-25, 332),
        radius: 120,
        color: const Color(0xFF3582D9),
      ),
      (
        center: const Offset(386, 475),
        radius: 110,
        color: const Color(0xFF3582D9),
      ),
      (
        center: const Offset(87, 657),
        radius: 125,
        color: const Color(0xFF2C4CEA),
      ),
      (center: const Offset(238, 729), radius: 94, color: Colors.white),
    ];

    for (final circle in circles) {
      canvas.drawCircle(
        Offset(circle.center.dx * scaleX, circle.center.dy * scaleY),
        circle.radius * scaleX,
        Paint()..color = circle.color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LoginBackgroundPainter oldDelegate) => false;
}
