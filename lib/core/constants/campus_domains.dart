class CampusDomains {
  CampusDomains._();

  static const List<String> allowed = [
    'undiksha.ac.id',
    'student.undiksha.ac.id',
  ];

  static bool isAllowedEmail(String email) {
    final parts = email.trim().toLowerCase().split('@');
    if (parts.length != 2) {
      return false;
    }
    return allowed.contains(parts[1]);
  }
}
