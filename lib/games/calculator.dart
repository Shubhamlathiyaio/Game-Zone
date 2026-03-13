import 'package:flutter/material.dart';

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  String display = '0';
  String expression = '';
  double? firstNum;
  String? operator;
  bool waitingForSecond = false;
  bool justEvaluated = false;

  static const List<List<Map<String, dynamic>>> buttons = [
    [
      {'label': 'C', 'type': 'func'},
      {'label': '+/-', 'type': 'func'},
      {'label': '%', 'type': 'func'},
      {'label': '÷', 'type': 'op'},
    ],
    [
      {'label': '7', 'type': 'num'},
      {'label': '8', 'type': 'num'},
      {'label': '9', 'type': 'num'},
      {'label': '×', 'type': 'op'},
    ],
    [
      {'label': '4', 'type': 'num'},
      {'label': '5', 'type': 'num'},
      {'label': '6', 'type': 'num'},
      {'label': '-', 'type': 'op'},
    ],
    [
      {'label': '1', 'type': 'num'},
      {'label': '2', 'type': 'num'},
      {'label': '3', 'type': 'num'},
      {'label': '+', 'type': 'op'},
    ],
    [
      {'label': '⌫', 'type': 'func'},
      {'label': '0', 'type': 'num'},
      {'label': '.', 'type': 'num'},
      {'label': '=', 'type': 'eq'},
    ],
  ];

  void _press(String label) {
    setState(() {
      if (label == 'C') {
        display = '0';
        expression = '';
        firstNum = null;
        operator = null;
        waitingForSecond = false;
        justEvaluated = false;
      } else if (label == '⌫') {
        if (justEvaluated) {
          display = '0';
          justEvaluated = false;
        } else if (display.length > 1) {
          display = display.substring(0, display.length - 1);
          if (display == '-') display = '0';
        } else {
          display = '0';
        }
      } else if (label == '+/-') {
        if (display != '0') {
          display =
              display.startsWith('-') ? display.substring(1) : '-$display';
        }
      } else if (label == '%') {
        final val = double.tryParse(display) ?? 0;
        display = _fmt(val / 100);
        justEvaluated = true;
      } else if (label == '+' || label == '-' || label == '×' || label == '÷') {
        firstNum = double.tryParse(display);
        operator = label;
        expression = '${_fmt(firstNum!)} $label';
        waitingForSecond = true;
        justEvaluated = false;
      } else if (label == '=') {
        if (firstNum != null && operator != null) {
          final second = double.tryParse(display) ?? 0;
          double result;
          switch (operator) {
            case '+':
              result = firstNum! + second;
              break;
            case '-':
              result = firstNum! - second;
              break;
            case '×':
              result = firstNum! * second;
              break;
            case '÷':
              result = second != 0 ? firstNum! / second : double.nan;
              break;
            default:
              result = second;
          }
          expression = '$expression ${_fmt(second)} =';
          display = result.isNaN ? 'Error' : result.isInfinite ? '∞' : _fmt(result);
          firstNum = null;
          operator = null;
          waitingForSecond = false;
          justEvaluated = true;
        }
      } else if (label == '.') {
        if (waitingForSecond || justEvaluated) {
          display = '0.';
          waitingForSecond = false;
          justEvaluated = false;
        } else if (!display.contains('.')) {
          display += '.';
        }
      } else {
        // digit
        if (waitingForSecond || justEvaluated) {
          display = label;
          waitingForSecond = false;
          justEvaluated = false;
        } else if (display == '0' || display == '-0') {
          display = display.startsWith('-') ? '-$label' : label;
        } else {
          if (display.replaceAll('-', '').replaceAll('.', '').length < 10) {
            display += label;
          }
        }
      }
    });
  }

  String _fmt(double val) {
    if (val.isNaN) return 'Error';
    if (val.isInfinite) return '∞';
    if (val == val.truncateToDouble() && val.abs() < 1e12) {
      return val.toInt().toString();
    }
    // Limit decimal places
    final s = val.toStringAsFixed(8).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return s;
  }

  Color _btnColor(String type) {
    switch (type) {
      case 'op': return const Color(0xFFE65100);
      case 'eq': return const Color(0xFFBF360C);
      case 'func': return const Color(0xFF616161);
      default: return const Color(0xFF212121);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Calculator'),
        backgroundColor: const Color(0xFFE65100),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Display
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              color: Colors.black,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Expression
                  Text(
                    expression,
                    style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 18,
                        letterSpacing: 0.5),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Main display
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      display,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 72,
                        fontWeight: FontWeight.w200,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Buttons
          Expanded(
            flex: 5,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              padding: const EdgeInsets.all(10),
              child: Column(
                children: buttons.map((row) {
                  return Expanded(
                    child: Row(
                      children: row.map((btn) {
                        final label = btn['label'] as String;
                        final type = btn['type'] as String;
                        final isActive = operator == label &&
                            waitingForSecond &&
                            type == 'op';

                        return Expanded(
                          child: GestureDetector(
                            onTap: () => _press(label),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 80),
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? Colors.white
                                    : _btnColor(type),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: label.length > 2 ? 18 : 26,
                                  fontWeight: FontWeight.w400,
                                  color: isActive
                                      ? const Color(0xFFE65100)
                                      : type == 'func'
                                          ? Colors.white
                                          : Colors.white,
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
          ),
        ],
      ),
    );
  }
}
