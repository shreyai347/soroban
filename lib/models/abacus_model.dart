import 'package:flutter/material.dart';

/// Represents the state of one rod:
/// - heavenActive: true if the upper bead (value 5) is moved toward the beam (active)
/// - earthActiveCount: number of lower beads (0..4) moved toward the beam
class RodState {
  bool heavenActive;
  int earthActiveCount;

  RodState({this.heavenActive = false, this.earthActiveCount = 0});

  int value() => (heavenActive ? 5 : 0) + earthActiveCount;
  
  void reset() {
    heavenActive = false;
    earthActiveCount = 0;
  }
}

class AbacusModel extends ChangeNotifier {
  List<RodState> rods;
  int decimalPointPosition; // 0 = rightmost rod, 1 = second from right, etc.
  List<String> operationHistory;
  String currentOperation;
  double? storedValue;
  bool isNewNumber;

  AbacusModel({int initialRods = 13})
      : rods = List.generate(initialRods, (_) => RodState()),
        decimalPointPosition = 0,
        operationHistory = [],
        currentOperation = '',
        storedValue = null,
        isNewNumber = true;

  int get rodCount => rods.length;

  /// Get the current value as a double (supports decimals)
  double get value {
    double total = 0.0;
    
    for (int i = 0; i < rods.length; i++) {
      // For traditional abacus: rightmost rod = ones place (power 0)
      // decimalPointPosition: 0 = rightmost (ones), 1 = second from right (ones), etc.
      // FIX: Use right-to-left power calculation to get reasonable numbers
      int power = i - (rods.length - 1 - decimalPointPosition);
      double rodValue = rods[i].value().toDouble();
      total += rodValue * pow10(power);
    }
    
    return total;
  }

  /// Get the current value as a formatted string
  String get valueString {
    double val = value;
    if (val == val.toInt()) {
      return val.toInt().toString();
    }
    // Show decimal places based on decimal point position
    int decimalPlaces = max(0, decimalPointPosition);
    return val.toStringAsFixed(decimalPlaces);
  }

  /// Set decimal point position (0 = rightmost rod)
  void setDecimalPointPosition(int position) {
    if (position >= 0 && position < rods.length) {
      decimalPointPosition = position;
      notifyListeners();
    }
  }

  /// Move decimal point left (increase decimal places)
  void moveDecimalLeft() {
    if (decimalPointPosition < rods.length - 1) {
      decimalPointPosition++;
      notifyListeners();
    }
  }

  /// Move decimal point right (decrease decimal places)
  void moveDecimalRight() {
    if (decimalPointPosition > 0) {
      decimalPointPosition--;
      notifyListeners();
    }
  }

  /// Check if a rod is at a decimal point position
  bool isDecimalPointRod(int index) {
    // decimalPointPosition: 0 = rightmost (ones), 1 = second from right (ones), etc.
    // FIX: Match the new power calculation
    return index == (rods.length - 1) - decimalPointPosition;
  }

  /// convenience: set number of rods
  void setRodCount(int newCount) {
    if (newCount <= 0) return;
    if (newCount == rods.length) return;
    
    // Adjust decimal point position if needed
    if (decimalPointPosition >= newCount) {
      decimalPointPosition = newCount - 1;
    }
    
    if (newCount > rods.length) {
      rods.addAll(List.generate(newCount - rods.length, (_) => RodState()));
    } else {
      rods = rods.sublist(0, newCount);
    }
    notifyListeners();
  }

  void toggleHeaven(int index) {
    rods[index].heavenActive = !rods[index].heavenActive;
    notifyListeners();
  }

  void setEarthCount(int index, int count) {
    if (count < 0) count = 0;
    if (count > 4) count = 4;
    rods[index].earthActiveCount = count;
    notifyListeners();
  }

  void incrementEarth(int index) {
    if (rods[index].earthActiveCount < 4) {
      rods[index].earthActiveCount++;
      notifyListeners();
    }
  }

  void decrementEarth(int index) {
    if (rods[index].earthActiveCount > 0) {
      rods[index].earthActiveCount--;
      notifyListeners();
    }
  }

  void resetAll() {
    for (var r in rods) {
      r.reset();
    }
    currentOperation = '';
    storedValue = null;
    isNewNumber = true;
    notifyListeners();
  }

  /// Set rod to represent a digit (0..9)
  void setDigitAtIndex(int index, int digit) {
    if (index < 0 || index >= rods.length) return;
    final heaven = digit >= 5;
    final earth = digit % 5;
    rods[index].heavenActive = heaven;
    rods[index].earthActiveCount = earth;
    notifyListeners();
  }

  /// Set the entire abacus to represent a number
  void setNumber(double number) {
    resetAll();
    
    // Convert to string to handle decimal places
    String numStr = number.toString();
    
    if (numStr.contains('.')) {
      List<String> parts = numStr.split('.');
      String wholePart = parts[0];
      String decimalPart = parts[1];
      
      // Set decimal point position
      decimalPointPosition = decimalPart.length;
      
      // Combine whole and decimal parts
      String fullNumber = wholePart + decimalPart;
      
      // Set rods from left to right
      for (int i = 0; i < fullNumber.length && i < rods.length; i++) {
        int digit = int.parse(fullNumber[i]);
        setDigitAtIndex(i, digit);
      }
    } else {
      // Integer number
      String numStr = number.toInt().toString();
      
      for (int i = 0; i < numStr.length && i < rods.length; i++) {
        int digit = int.parse(numStr[i]);
        setDigitAtIndex(i, digit);
      }
    }
    
    notifyListeners();
  }

  /// Basic addition operation
  void add() {
    if (currentOperation.isNotEmpty && storedValue != null) {
      // Complete previous operation
      double result = storedValue! + value;
      _addToHistory('$storedValue + $value = $result');
      storedValue = result;
      setNumber(result);
    } else {
      // Start new operation
      storedValue = value;
      currentOperation = '+';
      isNewNumber = true;
    }
    notifyListeners();
  }

  /// Basic subtraction operation
  void subtract() {
    if (currentOperation.isNotEmpty && storedValue != null) {
      // Complete previous operation
      double result = storedValue! - value;
      _addToHistory('$storedValue - $value = $result');
      storedValue = result;
      setNumber(result);
    } else {
      // Start new operation
      storedValue = value;
      currentOperation = '-';
      isNewNumber = true;
    }
    notifyListeners();
  }

  /// Basic multiplication operation
  void multiply() {
    if (currentOperation.isNotEmpty && storedValue != null) {
      // Complete previous operation
      double result = storedValue! * value;
      _addToHistory('$storedValue × $value = $result');
      storedValue = result;
      setNumber(result);
    } else {
      // Start new operation
      storedValue = value;
      currentOperation = '×';
      isNewNumber = true;
    }
    notifyListeners();
  }

  /// Basic division operation
  void divide() {
    if (currentOperation.isNotEmpty && storedValue != null) {
      // Complete previous operation
      if (value == 0) {
        _addToHistory('$storedValue ÷ $value = Error (Division by zero)');
        return;
      }
      double result = storedValue! / value;
      _addToHistory('$storedValue ÷ $value = $result');
      storedValue = result;
      setNumber(result);
    } else {
      // Start new operation
      storedValue = value;
      currentOperation = '÷';
      isNewNumber = true;
    }
    notifyListeners();
  }

  /// Calculate result of current operation
  void calculate() {
    if (currentOperation.isEmpty || storedValue == null) return;
    
    double result;
    switch (currentOperation) {
      case '+':
        result = storedValue! + value;
        break;
      case '-':
        result = storedValue! - value;
        break;
      case '×':
        result = storedValue! * value;
        break;
      case '÷':
        if (value == 0) {
          _addToHistory('$storedValue ÷ $value = Error (Division by zero)');
          return;
        }
        result = storedValue! / value;
        break;
      default:
        return;
    }
    
    _addToHistory('$storedValue $currentOperation $value = $result');
    storedValue = result;
    setNumber(result);
    currentOperation = '';
    isNewNumber = true;
    notifyListeners();
  }

  /// Clear current operation
  void clearOperation() {
    currentOperation = '';
    storedValue = null;
    isNewNumber = true;
    notifyListeners();
  }

  /// Add operation to history
  void _addToHistory(String operation) {
    operationHistory.add(operation);
    if (operationHistory.length > 10) {
      operationHistory.removeAt(0);
    }
  }

  /// Clear operation history
  void clearHistory() {
    operationHistory.clear();
    notifyListeners();
  }

  static double pow10(int p) {
    if (p < 0) {
      double res = 1.0;
      for (int i = 0; i < -p; i++) {
        res /= 10.0;
      }
      return res;
    }
    double res = 1.0;
    for (int i = 0; i < p; i++) {
      res *= 10.0;
    }
    return res;
  }

  static int max(int a, int b) => a > b ? a : b;
}
