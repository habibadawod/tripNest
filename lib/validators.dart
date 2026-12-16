// Lab 3 + Lab 5 (validatePassword)
class Validators {
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) return 'Name is required';
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty || !value.contains('@')) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Phone number is required';
    return null;
  }

  static String? validateTravelStyle(String? value) {
    if (value == null || value.isEmpty) return 'Tell us your travel style';
    return null;
  }

  // Lab 5 Task 2.2 - Firebase needs at least 6 characters
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'At least 6 characters';
    return null;
  }
}
