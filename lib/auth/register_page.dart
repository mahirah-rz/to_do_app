import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:to_do_app/auth/login_page.dart';
import 'package:to_do_app/home_page.dart';
import 'package:to_do_app/widgets/input_field.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  final _supabase = Supabase.instance.client;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    String name = _nameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    setState(() => _isLoading = true);

    

    

     try {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      final user = authResponse.user;
      if (user != null) {
        await _supabase.from('profiles').insert({
          'id': user.id,
          'name': name,
          'email': email,
        });
      }

      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Welcome, $name!"),
          backgroundColor: const Color.fromARGB(255, 149, 83, 123),
          duration: const Duration(seconds: 3),
        ),
      );


      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();

      
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 149, 83, 123),
        foregroundColor: const Color.fromARGB(255, 205, 233, 237),
        title: Text(
          "Register",
          style: GoogleFonts.lobster(fontSize: 26),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Container(
          width: 350,
          margin: const EdgeInsets.all(15),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color.fromARGB(255, 117, 31, 67),
                const Color.fromARGB(255, 241, 183, 216),
              ],
            ),
            border: Border.all(
              color: const Color.fromARGB(255, 120, 66, 62),
              width: 3,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Card(
            color: const Color.fromARGB(255, 241, 183, 216),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(
                color: Color.fromARGB(255, 120, 66, 62),
                width: 2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.app_registration,
                        size: 60,
                        color: const Color.fromARGB(255, 149, 83, 123),
                      ),
                      const SizedBox(height: 15),

                      
                      InputField(
                        controller: _nameController,
                        keyboardType: TextInputType.text,
                        label: "Full Name",
                        hint: "Enter your full name",
                        icon: Icons.person,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Name is required";
                          }
                          if (!RegExp(r'^[a-zA-Z\s\.]+$').hasMatch(value)) {
                            return "Name can only contain letters and spaces";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),

                      
                      InputField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        label: "Email",
                        hint: "Enter your email",
                        icon: Icons.email,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Email is required";
                          }
                          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                            return "Please enter a valid email";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),

                      
                      InputField(
                        controller: _passwordController,
                        keyboardType: TextInputType.visiblePassword,
                        label: "Password",
                        hint: "Create a strong password",
                        icon: Icons.lock,
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Password is required";
                          }
                          if (value.length < 8) {
                            return "Password must be at least 8 characters";
                          }
                          if (!RegExp(
                            r'^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*[@#$%^&+=!]).{8,}$',
                          ).hasMatch(value)) {
                            return "Use uppercase, lowercase, number & symbol";
                          }
                          if (value != _confirmPasswordController.text) {
                            return "Passwords do not match";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),

                      
                      InputField(
                        controller: _confirmPasswordController,
                        keyboardType: TextInputType.visiblePassword,
                        label: "Confirm Password",
                        hint: "Re-enter password",
                        icon: Icons.lock,
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please confirm your password";
                          }
                          if (value != _passwordController.text) {
                            return "Passwords do not match";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: _isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color.fromARGB(255, 205, 233, 237),
                                  ),
                                ),
                              )
                            : ElevatedButton(
                                onPressed: _register,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color.fromARGB(255, 149, 83, 123),
                                  foregroundColor:
                                      const Color.fromARGB(255, 205, 233, 237),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    side: const BorderSide(
                                      color: Color.fromARGB(255, 120, 66, 62),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  "Register",
                                  style: GoogleFonts.lobster(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(height: 15),

                      
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LoginPage()),
                          );
                        },
                        child: Text(
                          "Already have an account? Login here",
                          style: TextStyle(
                            color: const Color.fromARGB(255, 149, 83, 123),
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}