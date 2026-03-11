class UserModel {
  final String uid;
  final String fName;
  final String lName;
  final String address;
  final String email;
  final String phone;
  final String profilePicture;

  UserModel({
    required this.uid,
    required this.fName,
    required this.lName,
    required this.address,
    required this.email,
    required this.phone,
    required this.profilePicture,
  });

  factory UserModel.fromFireStore(Map<String, dynamic> data, String id) {
    return UserModel(
      uid: id,
      fName: data['fName'] ?? '',
      lName: data['lName'] ?? '',
      address: data['address'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      profilePicture: data['profilePicture'] ?? '',
      
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fName': fName,
      'lName': lName,
      'address': address,
      'email': email,
      'phone': phone,
      'profilePicture': profilePicture,
    };
  }
}
