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

  // Button dabane par chalne wala function
  // Abhi sirf button ka number ya symbol display par dikhaya ja raha hai (calculation baad me hogi)
  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        // 'C' dabane par display wapas '0' ho jayega
        _displayText = '0';
      } else if (_displayText == '0' && value != '.') {
        // Agar screen par sirf '0' hai to uski jagah naya button dikhao
        _displayText = value;
      } else {
        // Warna purane text ke aage naya number ya symbol jod do
        _displayText += value;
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
