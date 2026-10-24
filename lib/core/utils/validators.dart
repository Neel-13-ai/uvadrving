class Validators {
  static String? requiredField(String? value, [String message = 'This field is required']) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? positiveNumber(String? value, [String message = 'Enter a valid positive number']) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter an amount';
    }
    final num = double.tryParse(value.trim());
    if (num == null || num <= 0) {
      return message;
    }
    return null;
  }

  static String? integerNumber(String? value, [String message = 'Enter a valid number']) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a number';
    }
    final num = int.tryParse(value.trim());
    if (num == null) {
      return message;
    }
    return null;
  }
}
