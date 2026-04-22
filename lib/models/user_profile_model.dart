/// 👤 User Profile Model - Represents a user's data from MongoDB
class UserProfile {
  final String uid;
  final String email;
  final String barangay;
  final String firstName;
  final String lastName;
  final String username;
  final String phone;
  final String address;
  final DateTime createdAt;

  UserProfile({
    required this.uid,
    required this.email,
    required this.barangay,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.phone,
    required this.address,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    dynamic createdAtData = json['created_at'];
    String dateString = '';

    if (createdAtData is Map && createdAtData.containsKey('\$date')) {
      dateString = createdAtData['\$date'];
    } else if (createdAtData is String) {
      dateString = createdAtData;
    }

    return UserProfile(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      barangay: json['barangay'] ?? 'Unknown',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      username: json['username'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      createdAt: DateTime.tryParse(dateString) ?? DateTime.now(),
    );
  }
}
