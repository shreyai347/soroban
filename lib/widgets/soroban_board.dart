import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/abacus_model.dart';
import 'rod_widget.dart';

class SorobanBoard extends StatelessWidget {
  SorobanBoard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AbacusModel>();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF8B5E3C), Color(0xFF6F4A2B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black26, offset: Offset(0, 6), blurRadius: 12),
        ],
      ),
      child: Container(
        // inner "panel" where rods live
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Color(0xFFFFF7F0),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            // Decimal point indicators row
            Container(
              height: 20,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // left plank
                  Container(width: 12, height: 20),
                  SizedBox(width: 10),
                  // decimal indicators - make scrollable
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(model.rodCount, (i) {
                          final isDecimalPoint = model.isDecimalPointRod(i);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: SizedBox(
                              width: 72,
                              child: Center(
                                child: isDecimalPoint
                                    ? Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFE74C3C),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black26,
                                              offset: Offset(0, 2),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                      )
                                    : SizedBox.shrink(),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  // right plank
                  Container(width: 12, height: 20),
                ],
              ),
            ),
            
            // Main abacus rods
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // left plank
                Container(width: 12, color: Color(0xFF5C3A22)),
                SizedBox(width: 10),
                // rods - make scrollable
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(model.rodCount, (i) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: SizedBox(
                            width: 72,
                            child: Column(
                              children: [
                                RodWidget(index: i),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                // right plank
                Container(width: 12, color: Color(0xFF5C3A22)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
