// App Constants and Utilities
class AppConstants {
  static const String appName = 'Campus Connect';
  static const String appVersion = '1.0.0';

  // User Roles
  static const String studentRole = 'student';
  static const String clubAdminRole = 'club_admin';

  // Club Categories
  static const List<String> clubCategories = [
    'Academic',
    'Sports',
    'Cultural',
    'Technical',
    'Social Service',
    'Arts',
    'Music',
    'Drama',
    'Literature',
    'Science',
    'Other'
  ];
}

class AppUtils {
  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '\$difference days ago';
    } else {
      return '\${date.day}/\${date.month}/\${date.year}';
    }
  }

  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}\$').hasMatch(email);
  }
}
