import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0D0F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6),
          secondary: Color(0xFF1F2430),
        ),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  String _expression = '';
  double? _firstOperand;
  String? _operator;
  bool _shouldResetDisplay = false;

  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        _display = '0';
        _expression = '';
        _firstOperand = null;
        _operator = null;
        _shouldResetDisplay = false;
        return;
      }

      if (value == '⌫') {
        if (_display == 'Error') {
          _display = '0';
          return;
        }
        if (_display.length > 1) {
          _display = _display.substring(0, _display.length - 1);
        } else {
          _display = '0';
        }
        return;
      }

      if (_isOperator(value)) {
        final currentVal = double.tryParse(_display);
        if (currentVal == null) return;

        if (_firstOperand != null && _operator != null && !_shouldResetDisplay) {
          final result = _calculate(_firstOperand!, currentVal, _operator!);
          if (result == null) {
            _display = 'Error';
            _expression = '';
            _firstOperand = null;
            _operator = null;
            _shouldResetDisplay = true;
            return;
          }
          _firstOperand = result;
          _display = _formatNumber(result);
        } else {
          _firstOperand = currentVal;
        }

        _operator = value;
        _expression = '${_formatNumber(_firstOperand!)} $_operator';
        _shouldResetDisplay = true;
        return;
      }

      if (value == '=') {
        if (_firstOperand == null || _operator == null) return;
        final secondOperand = double.tryParse(_display);
        if (secondOperand == null) return;

        final result = _calculate(_firstOperand!, secondOperand, _operator!);
        _expression =
            '${_formatNumber(_firstOperand!)} $_operator ${_formatNumber(secondOperand)} =';

        if (result == null) {
          _display = 'Error';
        } else {
          _display = _formatNumber(result);
        }

        _firstOperand = null;
        _operator = null;
        _shouldResetDisplay = true;
        return;
      }

      if (_shouldResetDisplay || _display == 'Error') {
        _display = value == '.' ? '0.' : value;
        _shouldResetDisplay = false;
        return;
      }

      if (value == '.') {
        if (!_display.contains('.')) {
          _display += '.';
        }
        return;
      }

      if (_display == '0') {
        _display = value;
      } else {
        _display += value;
      }
    });
  }

  bool _isOperator(String value) {
    return value == '+' || value == '-' || value == '×' || value == '÷';
  }

  double? _calculate(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        if (b == 0) return null;
        return a / b;
      default:
        return null;
    }
  }

  String _formatNumber(double number) {
    if (number % 1 == 0) {
      return number.toInt().toString();
    }
    return number
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  Color _getButtonColor(String label) {
    if (label == 'C' || label == '⌫') return const Color(0xFF2A2E39);
    if (label == '=') return const Color(0xFF2563EB);
    if (_isOperator(label)) return const Color(0xFF1E3A8A);
    return const Color(0xFF17191F);
  }

  Color _getTextColor(String label) {
    if (label == 'C') return const Color(0xFFF87171);
    if (label == '⌫' || _isOperator(label) || label == '=') {
      return Colors.white;
    }
    return const Color(0xFFE5E7EB);
  }

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['C', '⌫', '÷'],
      ['7', '8', '9'],
      ['4', '5', '6'],
      ['1', '2', '3'],
      ['0', '.', '='],
    ];

    const sideOperators = ['×', '-', '+'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
        backgroundColor: const Color(0xFF0D0D0F),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14161C),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF232732)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _expression,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _display,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: rows.map((row) {
                          return Expanded(
                            child: Row(
                              children: row.map((label) {
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: ElevatedButton(
                                      onPressed: () => _onButtonPressed(label),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _getButtonColor(label),
                                        foregroundColor: _getTextColor(label),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        padding: EdgeInsets.zero,
                                      ),
                                      child: Text(
                                        label,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Column(
                        children: sideOperators.map((op) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: ElevatedButton(
                                onPressed: () => _onButtonPressed(op),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _getButtonColor(op),
                                  foregroundColor: _getTextColor(op),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  padding: EdgeInsets.zero,
                                ),
                                child: Text(
                                  op,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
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