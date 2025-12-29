import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/calculator_cubit.dart';
import '../bloc/calculator_state.dart';
import 'history_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CalculatorCubit, CalculatorState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error!),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              duration: const Duration(seconds: 1),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F3F6), // Background abu-abu sangat muda
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          title: const Text(
            "Calculator",
            style: TextStyle(color: Color(0xFF2D3250), fontWeight: FontWeight.bold),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.history_rounded, color: Color(0xFF7077A1)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HistoryPage()),
                  );
                },
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            _buildDisplay(),
            _buildNumpad(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplay() {
    return Expanded(
      child: BlocBuilder<CalculatorCubit, CalculatorState>(
        builder: (context, state) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: Text(
                    state.expression.isEmpty ? "0" : state.expression,
                    style: TextStyle(fontSize: 28, color: Colors.blueGrey[300], letterSpacing: 1.2),
                  ),
                ),
                const SizedBox(height: 10),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    state.result.isEmpty ? "0" : state.result,
                    style: const TextStyle(
                      fontSize: 70,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3250),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNumpad(BuildContext context) {
    final List<String> buttons = [
      "C", "BS", "%", "/",
      "7", "8", "9", "x",
      "4", "5", "6", "-",
      "1", "2", "3", "+",
      "0", ".", "=",
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5)),
        ],
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1,
        ),
        itemCount: buttons.length,
        itemBuilder: (context, index) {
          final button = buttons[index];
          return _buildButton(context, button);
        },
      ),
    );
  }

  Widget _buildButton(BuildContext context, String text) {
    final cubit = context.read<CalculatorCubit>();
    
    // Logika Warna
    bool isOperator = ["/", "x", "-", "+", "%"].contains(text);
    bool isSpecial = ["C", "BS"].contains(text);
    bool isEqual = text == "=";

    Color bgColor = const Color(0xFFF8F9FE);
    Color textColor = const Color(0xFF2D3250);

    if (isEqual) {
      bgColor = const Color(0xFF7077A1);
      textColor = Colors.white;
    } else if (isOperator) {
      textColor = const Color(0xFFF6B17A);
    } else if (isSpecial) {
      textColor = Colors.redAccent;
    }

    return InkWell(
      onTap: () {
        HapticFeedback.mediumImpact();
        if (text == "=") cubit.calculate();
        else if (text == "C") cubit.clear();
        else if (text == "BS") cubit.backspace();
        else if (text == "%") cubit.input("/100");
        else cubit.input(text);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!isEqual)
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(2, 5),
              ),
          ],
        ),
        child: Center(
          child: text == "BS" 
            ? Icon(Icons.backspace_outlined, color: textColor, size: 22)
            : Text(
                text,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
        ),
      ),
    );
  }
}