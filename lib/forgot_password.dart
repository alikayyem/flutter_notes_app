import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'reset_password.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController emailController = TextEditingController();
  String? emailError;
  bool isLoading = false;

  Future<void> sendResetEmail() async {
    setState(() {
      emailError = null;
    });

    if (emailController.text.isEmpty || !emailController.text.contains('@')) {
      setState(() {
        emailError = "Please enter a valid email address";
      });
      return;
    }

    setState(() => isLoading = true);

    var url = Uri.parse(
        "http://mynewnotes.atwebpages.com/backend/forgot_password.php");

    try {
      var response =
          await http.post(url, body: {"email": emailController.text.trim()});
      var data = json.decode(response.body);

      if (data['status'] == 'success') {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ResetPasswordPage(email: emailController.text.trim()),
          ),
        );
      } else {
        setState(() {
          emailError = data['message'] ?? "An unexpected error occurred";
        });
      }
    } catch (e) {
      setState(() {
        emailError = "Connection error";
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
                    IconButton(
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                      icon: const Icon(Icons.arrow_back,
                          color: Color(0xFF264653)),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(height: 20),
                    const Text('Forgot Password',
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF264653))),
                    const SizedBox(height: 10),
                    const Text(
                        'Enter your email and we will send you instructions to reset your password',
                        style: TextStyle(color: Colors.black54, fontSize: 14)),
                    const SizedBox(height: 40),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'Email Address',
                        errorText: emailError,
                        prefixIcon: const Icon(Icons.email_outlined, size: 20),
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
                              onPressed: sendResetEmail,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4A9D8F),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30)),
                              ),
                              child: const Text('SEND INSTRUCTIONS',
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
