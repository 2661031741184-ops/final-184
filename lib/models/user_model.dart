class AppUser {
  final String uid;
  final String email;
  final String role;

  AppUser({
    required this.uid,
    required this.email,
    required this.role,
  });

  // Factory constructor สำหรับแปลงข้อมูลจาก Firestore (Map) มาเป็น AppUser object
  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      email: data['email'] ?? 'No Email',
      role: data['role'] ?? 'user',
    );
  }
}