import 'package:flutter_bloc/flutter_bloc.dart';
import 'calculator_state.dart';

class CalculatorCubit extends Cubit<CalculatorState> {
  CalculatorCubit() : super(CalculatorState());

  void input(String value) {
    if (isOperator(value) && state.expression.isNotEmpty) {
      if (isOperator(state.expression[state.expression.length - 1])) {
        emit(state.copyWith(error: "Operator tidak boleh berurutan"));
        return;
      }
    }
  
    emit(state.copyWith(
      expression: state.expression + value,
      error: null, 
    ));
  }

  bool isOperator(String v) {
    return v == "+" || v == "-" || v == "x" || v == "/";
  }

  void backspace() {
    if (state.expression.isNotEmpty) {
      emit(state.copyWith(
        expression: state.expression.substring(0, state.expression.length - 1),
        error: null,
      ));
    }
  }

  void clear() {
    emit(CalculatorState()); 
  }

  void clearHistory() {
    emit(state.copyWith(history: []));
  }

  void calculate() {
    String exp = state.expression;

    if (exp.isEmpty) {
      emit(state.copyWith(error: "Ekspresi kosong"));
      return;
    }

    if (isOperator(exp[exp.length - 1])) {
      emit(state.copyWith(error: "Ekspresi tidak lengkap"));
      return;
    }

    String converted = exp.replaceAll("x", "*").replaceAll(":", "/");

    try {
      double result = _parseExpression(converted);
      String hasilFormatted = _formatResult(result);

      List<String> newHistory = List.from(state.history)
        ..add("$exp = $hasilFormatted");

      emit(state.copyWith(
        expression: "",     
        result: hasilFormatted,
        history: newHistory,
        error: null,
      ));
    } catch (e) {
      emit(state.copyWith(error: "Kesalahan perhitungan"));
    }
  }

  String _formatResult(double result) {
    if (result == result.toInt()) {
      return result.toInt().toString();
    }
    return result.toStringAsFixed(6).replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
  }

  
  double _parseExpression(String expression) {
    expression = expression.replaceAll(' ', '');
    
    for (int i = expression.length - 1; i >= 0; i--) {
      String char = expression[i];
      
      if (char == '+' && i > 0) {
        double left = _parseExpression(expression.substring(0, i));
        double right = _parseExpression(expression.substring(i + 1));
        return left + right;
      }
      
      if (char == '-' && i > 0) {
        if (isOperator(expression[i-1]) == false) { 
           double left = _parseExpression(expression.substring(0, i));
           double right = _parseExpression(expression.substring(i + 1));
           return left - right;
        }
      }
    }

    for (int i = expression.length - 1; i >= 0; i--) {
       String char = expression[i];

       if (char == '*' && i > 0) {
         double left = _parseExpression(expression.substring(0, i));
         double right = _parseExpression(expression.substring(i + 1));
         return left * right;
       }

       if (char == '/' && i > 0) {
         double left = _parseExpression(expression.substring(0, i));
         double right = _parseExpression(expression.substring(i + 1));
         if (right == 0) throw Exception("Division by zero");
         return left / right;
       }
    }

    if (expression.startsWith('-')) {
      return -_parseExpression(expression.substring(1));
    }

    return double.parse(expression);
  }
}