
class Validators {
 static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  static bool isValidPassword(String password) {
    return password.length >= 6;
  }
  
 
  static bool isNotEmpty(String text) {
    return text.trim().isNotEmpty;
  }
  
  static bool isValidMarks(double obtained, double total) {
    return obtained <= total && obtained >= 0 && total > 0;
  }
}