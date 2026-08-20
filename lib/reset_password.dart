import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'login.dart';

class ResetPasswordPage extends StatefulWidget {
  final String email;
  const ResetPasswordPage({super.key, required this.email});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final TextEditingController passController = TextEditingController();
  final TextEditingController confirmPassController = TextEditingController();
  String? passError;
  String? confirmPassError;
  bool isLoading = false;
  bool isPasswordVisible = false;

  Future<void> updatePassword() async {
    setState(() {
      passError = null;
      confirmPassError = null;
    });

    if (passController.text.length < 8) {
      setState(() {
        passError = "Password must be at least 8 characters";
      });
      return;
    }

    if (passController.text != confirmPassController.text) {
      setState(() {
        confirmPassError = "Passwords do not match";
      });
      return;
    }

    setState(() => isLoading = true);

    var url = Uri.parse(
        "http://mynewnotes.atwebpages.com/backend/reset_password.php");

    try {
      var response = await http.post(url,
          body: {"email": widget.email, "password": passController.text});

      var data = json.decode(response.body);

      if (data['status'] == 'success') {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password updated successfully')),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => LoginPage()),
          (route) => false,
        );
      } else {
        setState(() {
          passError = data['message'] ?? "An error occurred";
        });
      }
    } catch (e) {
      setState(() {
        passError = "Connection error";
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
              top: -50,
              left: -50,
              child: Container(
                  width: 200,
                  height: 200,
                  decoration: const BoxDecoration(
                      color: Color(0xFF2A9D8F), shape: BoxShape.circle))),
          Positioned(
              top: -80,
              left: 50,
              child: Container(
                  width: 180,
                  height: 180,
                  decoration: const BoxDecoration(
                      color: Color(0xFF264653), shape: BoxShape.circle))),
          Positioned(
              bottom: -50,
              left: -50,
              child: Container(
                  width: 150,
                  height: 150,
                  decoration: const BoxDecoration(
                      color: Color(0xFF2A9D8F), shape: BoxShape.circle))),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    const Text('Set New Password',
                        style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF264653))),
                    const SizedBox(height: 40),
                    TextFormField(
                      controller: passController,
                      obscureText: !isPasswordVisible,
                      decoration: InputDecoration(
                        hintText: 'New Password',
                        errorText: passError,
                        prefixIcon: const Icon(Icons.lock_outline, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                              isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              size: 20),
                          onPressed: () => setState(
                              () => isPasswordVisible = !isPasswordVisible),
                        ),
                        enabledBorder: const UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.grey, width: 0.5)),
                        focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xFF2A9D8F), width: 1.5)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: confirmPassController,
                      obscureText: !isPasswordVisible,
                      decoration: InputDecoration(
                        hintText: 'Confirm Password',
                        errorText: confirmPassError,
                        prefixIcon: const Icon(Icons.lock_outline, size: 20),
                        enabledBorder: const UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.grey, width: 0.5)),
                        focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xFF2A9D8F), width: 1.5)),
                      ),
                    ),
                    const SizedBox(height: 40),
                    isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFF2A9D8F)))
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: updatePassword,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2A9D8F),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30)),
                              ),
                              child: const Text('UPDATE PASSWORD',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1)),
                            ),
                          ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
