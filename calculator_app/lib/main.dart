import 'package:flutter/material.dart';

// App yahan se shuru hoti hai
void main() {
  runApp(const CalculatorApp());
}

// Poori app ka main widget (Material 3 theme ke sath)
class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Simple Calculator',
      // Material 3 design aur jamni (deepPurple) color theme
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const CalculatorScreen(),
    );
  }
}

// Calculator ki main screen (StatefulWidget kyunki screen ka text badalta rahega)
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // Display par nazar aane wala text (shuru me '0' hoga)
  String _displayText = '0';

  // Check karta hai ke character koi operator hai ya nahi
  bool _isOperator(String ch) {
    return ch == '+' || ch == '-' || ch == 'x' || ch == '/';
  }

  // Aakhri number nikalta hai taake decimal point (.) check kar sakein
  String _getCurrentNumber() {
    int lastOpIndex = -1;
    for (int i = 0; i < _displayText.length; i++) {
      if (_isOperator(_displayText[i])) {
        lastOpIndex = i;
      }
    }
    return _displayText.substring(lastOpIndex + 1);
  }

  // Result ko saaf format me dikhane ke liye (jaise 4.0 ko 4 banana)
  String _formatResult(double value) {
    if (value.isNaN || value.isInfinite) {
      return 'Error';
    }
    String text = value.toStringAsFixed(10);
    // Aakhir ke faltu zeros aur decimal point hatao
    if (text.contains('.')) {
      text = text.replaceAll(RegExp(r'0+$'), '');
      text = text.replaceAll(RegExp(r'\.$'), '');
    }
    return text == '-0' ? '0' : text;
  }

  // Expression ko solve karne ka khud likha hua logic (pehle x aur /, phir + aur -)
  String _evaluateExpression(String expression) {
    final List<double> numbers = [];
    final List<String> operators = [];

    String currentNum = '';
    for (int i = 0; i < expression.length; i++) {
      final String ch = expression[i];
      // Agar shuru me '-' ho to usay negative number ka hissa maano
      if (ch == '-' && currentNum.isEmpty && numbers.isEmpty) {
        currentNum += ch;
      } else if (_isOperator(ch)) {
        if (currentNum.isEmpty || currentNum == '-') {
          return 'Error';
        }
        numbers.add(double.parse(currentNum));
        operators.add(ch);
        currentNum = '';
      } else {
        currentNum += ch;
      }
    }

    if (currentNum.isEmpty || currentNum == '-') {
      return 'Error';
    }
    numbers.add(double.parse(currentNum));

    // Pehla marhala: 'x' aur '/' ko pehle solve karo
    int i = 0;
    while (i < operators.length) {
      final String op = operators[i];
      if (op == 'x' || op == '/') {
        final double left = numbers[i];
        final double right = numbers[i + 1];
        if (op == '/' && right == 0) {
          return 'Error'; // Zero se divide karne par Error
        }
        final double res = op == 'x' ? left * right : left / right;
        numbers[i] = res;
        numbers.removeAt(i + 1);
        operators.removeAt(i);
      } else {
        i++;
      }
    }

    // Doosra marhala: ab '+' aur '-' solve karo
    double result = numbers[0];
    for (int j = 0; j < operators.length; j++) {
      if (operators[j] == '+') {
        result += numbers[j + 1];
      } else {
        result -= numbers[j + 1];
      }
    }

    return _formatResult(result);
  }

  // Button dabane par chalne wala function
  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        // 'C' dabane par sab clear ho kar '0' ho jayega
        _displayText = '0';
        return;
      }

      // Agar screen par 'Error' likha ho aur koi naya button dabaye
      if (_displayText == 'Error') {
        if (_isOperator(value) || value == '=') {
          _displayText = '0';
        } else if (value == '.') {
          _displayText = '0.';
        } else {
          _displayText = value;
        }
        return;
      }

      if (value == '=') {
        // Agar expression ke aakhir me operator hai to usay hata kar calculate karo
        String expr = _displayText;
        if (expr.isNotEmpty && _isOperator(expr[expr.length - 1])) {
          expr = expr.substring(0, expr.length - 1);
        }
        if (expr.isNotEmpty) {
          _displayText = _evaluateExpression(expr);
        }
      } else if (value == '.') {
        // Ek number me do decimal point na lagne dein
        final String currentNum = _getCurrentNumber();
        if (currentNum.contains('.')) {
          return;
        }
        if (_isOperator(_displayText[_displayText.length - 1])) {
          _displayText += '0.';
        } else {
          _displayText += '.';
        }
      } else if (_isOperator(value)) {
        // Agar pehle se aakhir me operator hai to naye operator se badal do
        final String lastChar = _displayText[_displayText.length - 1];
        if (_isOperator(lastChar)) {
          _displayText =
              _displayText.substring(0, _displayText.length - 1) + value;
        } else {
          _displayText += value;
        }
      } else {
        // Number (0-9) dabane par
        if (_displayText == '0') {
          _displayText = value;
        } else {
          _displayText += value;
        }
      }
    });
  }

  // Har button ko ek jaisa gol konon wala design dene ke liye helper function
  Widget _buildButton(
    String label, {
    Color? backgroundColor,
    Color? textColor,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: SizedBox.expand(
          child: ElevatedButton(
            onPressed: () => _onButtonPressed(label),
            style: ElevatedButton.styleFrom(
              // Button ka background color (agar alag na diya ho to halka grey)
              backgroundColor:
                  backgroundColor ??
                  Theme.of(context).colorScheme.surfaceContainerHighest,
              // Button ke text ka color
              foregroundColor:
                  textColor ?? Theme.of(context).colorScheme.onSurface,
              // Gol kone (rounded corners)
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 1,
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Operators ke liye jamni (purple) rang aur 'C' ke liye red rang
    const Color operatorColor = Colors.deepPurple;
    const Color clearColor = Colors.red;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // 1. Upar wala bara Display Area (number aur result dikhane ke liye)
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 24,
                  ),
                  alignment: Alignment.bottomRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      _displayText,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              const Divider(height: 1),
              const SizedBox(height: 12),

              // 2. Neeche Buttons ka Grid (4 columns aur sab se neeche bara '=' button)
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    // Pehli row: 7 8 9 /
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton('7'),
                          _buildButton('8'),
                          _buildButton('9'),
                          _buildButton(
                            '/',
                            backgroundColor: operatorColor,
                            textColor: Colors.white,
                          ),
                        ],
                      ),
                    ),

                    // Doosri row: 4 5 6 x
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton('4'),
                          _buildButton('5'),
                          _buildButton('6'),
                          _buildButton(
                            'x',
                            backgroundColor: operatorColor,
                            textColor: Colors.white,
                          ),
                        ],
                      ),
                    ),

                    // Teesri row: 1 2 3 -
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton('1'),
                          _buildButton('2'),
                          _buildButton('3'),
                          _buildButton(
                            '-',
                            backgroundColor: operatorColor,
                            textColor: Colors.white,
                          ),
                        ],
                      ),
                    ),

                    // Chauthi row: C 0 . +
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton(
                            'C',
                            backgroundColor: clearColor,
                            textColor: Colors.white,
                          ),
                          _buildButton('0'),
                          _buildButton('.'),
                          _buildButton(
                            '+',
                            backgroundColor: operatorColor,
                            textColor: Colors.white,
                          ),
                        ],
                      ),
                    ),

                    // Sab se neeche wali row: Poori chaudai ka bara '=' button
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton(
                            '=',
                            backgroundColor: operatorColor,
                            textColor: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
