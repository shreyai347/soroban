import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/abacus_model.dart';

class CalculatorControls extends StatelessWidget {
  const CalculatorControls({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AbacusModel>(
      builder: (context, model, _) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Current operation display
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (model.currentOperation.isNotEmpty && model.storedValue != null)
                      Text(
                        '${model.storedValue} ${model.currentOperation}',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    Text(
                      'Value: ${model.valueString}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo[700],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Decimal point controls
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Decimal Point:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: model.moveDecimalLeft,
                    icon: Icon(Icons.arrow_back, color: Colors.indigo[600]),
                    tooltip: 'Move decimal point left',
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text(
                      '${model.decimalPointPosition}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo[700],
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: model.moveDecimalRight,
                    icon: Icon(Icons.arrow_forward, color: Colors.indigo[600]),
                    tooltip: 'Move decimal point right',
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Mathematical operation buttons
              Row(
                children: [
                  Expanded(
                    child: _OperationButton(
                      label: '+',
                      onPressed: model.add,
                      color: Colors.green[600]!,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OperationButton(
                      label: '−',
                      onPressed: model.subtract,
                      color: Colors.orange[600]!,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OperationButton(
                      label: '×',
                      onPressed: model.multiply,
                      color: Colors.blue[600]!,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OperationButton(
                      label: '÷',
                      onPressed: model.divide,
                      color: Colors.red[600]!,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Calculate and clear buttons
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: model.calculate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        '=',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: model.clearOperation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[500],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'C',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Quick number examples
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => model.setNumber(123.45),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text('123.45'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => model.setNumber(9876),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text('9876'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => model.setNumber(0.001),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text('0.001'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OperationButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color color;

  const _OperationButton({
    required this.label,
    required this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
