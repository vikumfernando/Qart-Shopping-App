import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qart_app/pages/HomeScreen.dart';
import 'package:qart_app/pages/SignupScreen1.dart';
import 'package:qart_app/services/AuthService.dart';
import 'package:flutter_signin_button/flutter_signin_button.dart';

class Signinscreen extends StatefulWidget {
  const Signinscreen({super.key});
  @override
  State<Signinscreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<Signinscreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  //Colors
  static const Color _defaultBorderColor = Color(0xFF9E9E9E);
  static const Color _errorBorderColor = Color(0xFFE53935);
  static const Color _successBorderColor = Color(0xFF2E7D32);

  Color _emailBorderColor = _defaultBorderColor;
  Color _passwordBorderColor = _defaultBorderColor;

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black54,
      textColor: Colors.white,
      fontSize: 17.0,
    );
  }

  Future<void> _signIn() async {
    setState(() {
      _emailBorderColor = _defaultBorderColor;
      _passwordBorderColor = _defaultBorderColor;
    });

    try {
      final user = await _authService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (user is UserCredential) {
        setState(() {
          _emailBorderColor = _successBorderColor;
          _passwordBorderColor = _successBorderColor;
        });
        _showToast("Sign-in successful!");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      } else if (user is String) {
        setState(() {
          _emailBorderColor = _errorBorderColor;
          _passwordBorderColor = _errorBorderColor;
        });
        _showToast(user);
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _emailBorderColor = _errorBorderColor;
        _passwordBorderColor = _errorBorderColor;
      });
      _showToast("${e.code}: ${e.message ?? 'Sign-in failed'}");
    } catch (e) {
      setState(() {
        _emailBorderColor = _errorBorderColor;
        _passwordBorderColor = _errorBorderColor;
      });
      _showToast("An error occurred during sign-in $e");
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      final userCredential = await _authService.signInWithGoogle();

      if (!mounted) return;

      if (userCredential != null && userCredential.user != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      } else {
        _showToast("Google sign-in cancelled.");
      }
    } catch (e) {
      _showToast("Google sign-in failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.07,
              child: Image.asset('assets/images/mapsBG.jpg', fit: BoxFit.cover),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height,
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  top: 55,
                  right: 35,
                  left: 35,
                  bottom: 35,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title and subtitle
                    Text(
                      "Welcome Back",
                      textAlign: TextAlign.left,
                      style: GoogleFonts.poppins(
                        fontSize: 40,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),

                    Text(
                      "Sign in to continue shopping.",
                      textAlign: TextAlign.left,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                    ),

                    // Sign Up / Log In toggle
                    Container(
                      padding: EdgeInsets.all(3),
                      margin: EdgeInsets.only(top: 30),
                      height: 60,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                            spreadRadius: 2,
                          ),
                        ],
                        color: Color(0xFFF4F6F6),
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(150, double.infinity),
                                foregroundColor: Colors.black,
                                backgroundColor: Color(0xFFF4F6F6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(40),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SignupScreen1(),
                                  ),
                                );
                              },
                              child: Text(
                                'Sign Up',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(width: 5),

                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                minimumSize: Size(150, double.infinity),
                                foregroundColor: Colors.black,
                                backgroundColor: Color(0xFFD0EF67),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(40),
                                ),
                              ),
                              onPressed: () {},
                              child: Text(
                                'Log In',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 35),

                    // Email input
                    Text(
                      "Email",
                      textAlign: TextAlign.start,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        hintText: "user@gmail.com",
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: _emailBorderColor,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: _emailBorderColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 18),

                    // Password input
                    Text(
                      "Password",
                      textAlign: TextAlign.start,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        hintText: "••••••••",
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: _passwordBorderColor,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: _passwordBorderColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 35),

                    // Sign In button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        elevation: 3,
                        minimumSize: Size(double.infinity, 55),
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: _signIn,
                      child: Text(
                        "Sign In",
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    SizedBox(height: 25),

                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        "Or sign in with",
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    SizedBox(height: 25),

                    // Social sign in buttons
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: SignInButton(
                        Buttons.Google,
                        elevation: 3,
                        text: "Sign in with Google",
                        onPressed: _signInWithGoogle,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),

                    SizedBox(height: 20), // ← height not padding wrapper

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: SignInButton(
                        Buttons.Apple,
                        elevation: 3,
                        text: "Sign in with Apple",
                        onPressed: () {},
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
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
