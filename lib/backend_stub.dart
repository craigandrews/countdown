class BackendStub {
  static Future<Map<String, dynamic>?> validateCode(String code) async {
    // Stub implementation: validate if code is exactly 8 alphanumeric characters
    if (RegExp(r'^[a-zA-Z0-9]{8}$').hasMatch(code)) {
      // Simulate backend delay
      await Future.delayed(const Duration(seconds: 1));
      // Return sample data
      return {
        'location': 'New York',
        'date': '2024-12-31',
      };
    } else {
      // Invalid code
      return null;
    }
  }
}