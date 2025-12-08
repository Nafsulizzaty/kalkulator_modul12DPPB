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
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 1),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text("Kalkulator Flutter"),
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.history_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryPage()),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            _buildDisplay(),
            Expanded(flex: 2, child: _buildButtons(context)),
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
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  state.expression.isEmpty ? "0" : state.expression,
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  state.result.isEmpty ? "0" : state.result,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    final cubit = context.read<CalculatorCubit>();
    final List<String> buttons = [
      "C", "BS", "%", "/",
      "7", "8", "9", "x",
      "4", "5", "6", "-",
      "1", "2", "3", "+",
      "0", ".", "=",
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.1,
        ),
        itemCount: buttons.length,
        itemBuilder: (context, index) {
          final button = buttons[index];
          
          return _buildButton(
            button,
            onTap: () => _handleButtonPress(button, cubit, context),
          );
        },
      ),
    );
  }

  Widget _buildButton(String text, {required VoidCallback onTap}) {
    Color getButtonColor() {
      if (text == "=") return Colors.blue[600]!;
      if (["/", "x", "-", "+", "%"].contains(text)) return Colors.orange[400]!;
      if (["C", "BS"].contains(text)) return Colors.red[400]!;
      return Colors.white;
    }

    Color getTextColor() {
      if (text == "=" || ["/", "x", "-", "+", "%", "C", "BS"].contains(text)) {
        return Colors.white;
      }
      return Colors.black87;
    }

    return Material(
      color: getButtonColor(),
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Center(
          child: Text(
            text == "BS" ? "⌫" : text,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: getTextColor(),
            ),
          ),
        ),
      ),
    );
  }

  void _handleButtonPress(String button, CalculatorCubit cubit, BuildContext context) {
    HapticFeedback.lightImpact();
    switch (button) {
      case "=":
        cubit.calculate();
        break;
      case "C":
        cubit.clear();
        break;
      case "BS":
        cubit.backspace();
        break;
      case "%":
        cubit.input("/100"); 
        break;
      default:
        cubit.input(button);
        break;
    }
  }
}