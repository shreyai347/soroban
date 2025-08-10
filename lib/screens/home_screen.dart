import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/abacus_model.dart';
import '../widgets/soroban_board.dart';
import '../widgets/calculator_controls.dart';
import '../widgets/calculation_history.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _rodController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final model = context.read<AbacusModel>();
    _rodController.text = model.rodCount.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soroban — Abacus Calculator'),
        centerTitle: true,
        backgroundColor: Colors.indigo[700],
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SafeArea(
        child: Consumer<AbacusModel>(
          builder: (context, model, _) {
            return Column(
              children: [
                // Rod count controls
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.indigo[50],
                    border: Border(
                      bottom: BorderSide(color: Colors.indigo[200]!, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.settings, color: Colors.indigo, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Number of Rods:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.indigo,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 60,
                        child: TextField(
                          controller: _rodController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (s) {
                            final v = int.tryParse(s) ?? model.rodCount;
                            model.setRodCount(v);
                            _rodController.text = model.rodCount.toString();
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          final v = int.tryParse(_rodController.text) ?? model.rodCount;
                          model.setRodCount(v);
                          _rodController.text = model.rodCount.toString();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        child: const Text('Apply'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Reset'),
                        onPressed: model.resetAll,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Main content area
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Soroban Board
                        Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          child: SorobanBoard(),
                        ),
                        
                        // Calculator Controls
                        Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          child: const CalculatorControls(),
                        ),
                        
                        // Calculation History
                        const CalculationHistory(),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
