import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

//Services
import 'package:qart_app/services/AuthService.dart';
import 'package:qart_app/services/ImageService.dart';

//Widgets
import 'package:fluttertoast/fluttertoast.dart';

//Models and Screens
import 'package:qart_app/models/TempUserModel.dart';
import 'package:qart_app/pages/SignupScreen2.dart';

class SignupScreen1 extends StatefulWidget {
  const SignupScreen1({super.key});

  @override
  State<SignupScreen1> createState() => _SignUpScreenState1();
}

class _SignUpScreenState1 extends State<SignupScreen1> {
  static const Color _defaultBorderColor = Color(0xFF9E9E9E);
  static const Color _errorBorderColor = Color(0xFFE53935);
  static const Color _successBorderColor = Color(0xFF2E7D32);

  AuthService _authService = AuthService();
  ImageService _imageService = ImageService();

  //Controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  //Color variables
  Color _passwordBorderColor = _defaultBorderColor;
  Color _reEnterPasswordBorderColor = _defaultBorderColor;

  File? _selectedImage;

  @override
  void initState() {
    super.initState();

    _passwordController.addListener(() {
      if (_passwordBorderColor == _errorBorderColor) {
        setState(() {
          _passwordBorderColor = _defaultBorderColor;
        });
      }
    });

    _confirmPasswordController.addListener(() {
      if (_reEnterPasswordBorderColor == _errorBorderColor) {
        setState(() {
          _reEnterPasswordBorderColor = _defaultBorderColor;
        });
      }
    });
  }

  bool _validatePasswords() {
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (password.length < 6) {
      _changeBorderColor(
        passwordColor: _errorBorderColor,
        reEnterPasswordColor: _defaultBorderColor,
      );
      _showToast("Password must be at least 6 characters.");
      return false;
    }

    if (password != confirmPassword) {
      _changeBorderColor(
        passwordColor: _errorBorderColor,
        reEnterPasswordColor: _errorBorderColor,
      );
      _showToast("Passwords do not match.");
      return false;
    }

    _changeBorderColor(
      passwordColor: _successBorderColor,
      reEnterPasswordColor: _successBorderColor,
    );
    return true;
  }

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

  //Creating temp user and navigating to screen 2
  void gotoNextPage() {
    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty ||
        _phoneController.text.isEmpty) {
      _showToast("Please fill in all fields.");
      return;
    }

    if (!_validatePasswords()) {
      return;
    }

    final tempData = TempUserModel(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      phone: _phoneController.text.trim(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SignupScreen2(screendata1: tempData),
      ),
    );
  }

  //Changing border color
  void _changeBorderColor({Color? passwordColor, Color? reEnterPasswordColor}) {
    setState(() {
      if (passwordColor != null) _passwordBorderColor = passwordColor;
      if (reEnterPasswordColor != null) {
        _reEnterPasswordBorderColor = reEnterPasswordColor;
      }
    });
  }

  //Image uploading (Should move to the 2nd page)
  Future<void> pickImage() async {
    final File? image = await _imageService.pickImage();
    if (image != null) {
      setState(() => _selectedImage = image);
    }
  }

  //Registering part (Should move to the 2nd page)
  Future<void> registerUser() async {
    try {
      final user = await _authService.signup(
        fName: 'Test',
        lName: 'User',
        address: '123 Main St',
        email: 'test2@gmail.com',
        password: 'password123',
        phone: '1234567890',
        profilePicture: _selectedImage,
      );
      if (user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User registered successfully!')),
        );
      } else {
        _showToast("Registration failed. Please try again.");
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'invalid-email':
          errorMessage = "The email address is badly formatted.";
          _showToast(errorMessage);
          break;
        case 'email-already-in-use':
          errorMessage = "This email is already in use. Try signing in.";
          _showToast(errorMessage);
          break;
        case 'weak-password':
          errorMessage = "Password is too weak. Use at least 6 characters.";
          _showToast(errorMessage);
          break;
        default:
          errorMessage = "All fields are required and must be valid.";
          _showToast(errorMessage);
      }
      print("Firebase Authentication Error: ${e.code} - ${e.message}");
    } catch (e) {
      print("Unknown error occured: $e");
      _showToast("An unknown error occurred. Please try again.");
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsFlutterBinding.ensureInitialized();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.07,
              child: Image.asset('assets/images/mapsBG.jpg', fit: BoxFit.cover),
            ),
          ),

          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 55,
                right: 35,
                left: 35,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //Get started Title and subtitle
                  Text(
                    textAlign: TextAlign.left,
                    "Get Started",
                    style: GoogleFonts.poppins(
                      fontSize: 40,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  Text(
                    textAlign: TextAlign.left,
                    "Sign up to start shopping with us",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),

                  //Container with 2 buttons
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
                        //First BUtton
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: Size(150, double.infinity),
                              foregroundColor: Colors.black,
                              backgroundColor: Color(0xFFD0EF67),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(40),
                              ),
                            ),
                            onPressed: () {},
                            child: Text(
                              'Sign Up',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 10),
                        //Second Button
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              minimumSize: Size(150, double.infinity),
                              foregroundColor: Colors.black,
                              backgroundColor: Color(0xFFF4F6F6),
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

                  //User input form
                  //First and Last name inputs
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              textAlign: TextAlign.start,
                              "First Name",
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8),
                            TextField(
                              controller: _firstNameController,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 15,
                                ),

                                hintText: "Vikum",
                                hintStyle: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade500,
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide(
                                    color: Color(0xFFD0EF67),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              textAlign: TextAlign.start,
                              "Last Name",
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8),
                            TextField(
                              controller: _lastNameController,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 15,
                                ),
                                hintText: "Fernando",
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade500,
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide(
                                    color: Color(0xFFD0EF67),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 18),

                  //Email input
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        textAlign: TextAlign.start,
                        "Email",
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
                              color: Colors.grey.shade500,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide(
                              color: Color(0xFFD0EF67),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 18),

                  //Password input
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        textAlign: TextAlign.start,
                        "Password",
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
                    ],
                  ),

                  SizedBox(height: 18),

                  //Confirm Password input
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        textAlign: TextAlign.start,
                        "Re-enter Password",
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextField(
                        controller: _confirmPasswordController,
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
                              color: _reEnterPasswordBorderColor,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide(
                              color: _reEnterPasswordBorderColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 18),

                  //Phone number input
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        textAlign: TextAlign.start,
                        "Phone",
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextField(
                        keyboardType: TextInputType.phone,
                        controller: _phoneController,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          hintText: "(+94)76 880 2762",
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide(
                              color: Colors.grey.shade500,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide(
                              color: Color(0xFFD0EF67),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 25),

                  Align(
                    alignment: Alignment.bottomRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.all(18),
                        backgroundColor: Color(0xFFD0EF67),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      onPressed: gotoNextPage,
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 35,
                        color: Colors.black.withOpacity(0.8),
                      ),
                    ),
                  ),

                  SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
