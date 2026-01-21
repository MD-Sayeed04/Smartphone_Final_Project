

class GradingSystem {
  static const Map<String, double> gradeThreshold = {
    'A+': 80,
    'A': 75,
    'A-': 70,
    'B+': 65,
    'B': 60,
    'B-': 55,
    'C+': 50,
    'C': 45,
    'D': 40,
  };
  

  static Map<String, dynamic> gradeFromPercent(double percent) {
    if (percent >= 80) return {'grade': 'A+', 'point': 4.0};
    if (percent >= 75) return {'grade': 'A', 'point': 3.75};
    if (percent >= 70) return {'grade': 'A-', 'point': 3.50};
    if (percent >= 65) return {'grade': 'B+', 'point': 3.25};
    if (percent >= 60) return {'grade': 'B', 'point': 3.0};
    if (percent >= 55) return {'grade': 'B-', 'point': 2.75};
    if (percent >= 50) return {'grade': 'C+', 'point': 2.50};
    if (percent >= 45) return {'grade': 'C', 'point': 2.25};
    if (percent >= 40) return {'grade': 'D', 'point': 2.0};
    return {'grade': 'F', 'point': 0.0};
  }
  
  static double requiredMarks({
    required double targetPercent,
    required double courseTotal,
    required double obtained,
  }) {
    final requiredTotal = (targetPercent / 100) * courseTotal;
    return requiredTotal - obtained;
  }
}