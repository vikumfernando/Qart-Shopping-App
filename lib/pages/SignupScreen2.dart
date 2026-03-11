import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qart_app/models/TempUserModel.dart';
import 'package:qart_app/pages/SigninScreen.dart';
import 'package:qart_app/services/AuthService.dart';
import 'package:qart_app/services/LocationService.dart';

class SignupScreen2 extends StatefulWidget {
  final TempUserModel screendata1;
  SignupScreen2({required this.screendata1});
  @override
  State<SignupScreen2> createState() => _SignUpScreenState2();
}

//In here also add a back button so user can edit information in the form
class _SignUpScreenState2 extends State<SignupScreen2> {
  final Locationservice locationservice = Locationservice();
  AuthService _authService = AuthService();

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

  //Getting location from user
  Future<Position?> getCurrentLocation() async {
    var status = await Permission.location.request();

    if (status.isGranted) {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } else {
      print("Location permission denied");
      return null;
    }
  }

  //Getting location cordinates
  void currentLocationData() async {
    Position? position = await getCurrentLocation();

    if (position != null) {
      double lat = position.latitude;
      double lon = position.longitude;

      final location = await locationservice.getLocationString(lat, lon);
      print("Location String: $location");
      widget.screendata1.location = location ?? "Location not found";
      setState(() {});

      final user = await _authService.signup(
        fName: widget.screendata1.firstName,
        lName: widget.screendata1.lastName,
        address: widget.screendata1.location,
        email: widget.screendata1.email,
        password: widget.screendata1.password,
        phone: widget.screendata1.phone,
        profilePicture: null,
      );

      if (user != null) {
        Fluttertoast.showToast(
          msg: "Account created successfully!",
          backgroundColor: Colors.green,
        );

        // Navigate to home
      } else {
        Fluttertoast.showToast(
          msg: "Registration failed. Try again!",
          backgroundColor: Colors.red,
        );
      }
    } else {
      _showToast("Location permission is required to proceed.");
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
        profilePicture: null,
      );
      if (user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User registered successfully!')),
        );

        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => Signinscreen()),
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.07,
              child: Image.asset('assets/images/mapsBG.jpg', fit: BoxFit.cover),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: 80,
              right: 35,
              left: 35,
              bottom: 30,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Almost there!",
                  style: GoogleFonts.poppins(
                    fontSize: 40,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),

                Text(
                  textAlign: TextAlign.left,
                  "Let us know where to deliver your goodies",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 13,
            left: 13,
            right: 13,
            child: Container(
              padding: EdgeInsets.only(top: 5, right: 20, left: 20),
              height: 350,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(40)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: Offset(0, -8),
                    spreadRadius: 1,
                  ),
                ],
              ),

              //Bottom popup div
              child: Column(
                children: [
                  SizedBox(height: 30),
                  Icon(Icons.location_on, size: 80, color: Color(0xFFD0EF67)),
                  SizedBox(height: 10),
                  Text(
                    "Location Permission",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF013033),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    "To proceed with the registration, enable location access in your phone",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF013033),
                    ),
                  ),

                  SizedBox(height: 25),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: Size(double.infinity, 55),
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: currentLocationData,
                    child: Text(
                      "Get Location",
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
