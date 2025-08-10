// lib/widgets/rod_widget.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/abacus_model.dart';

class RodWidget extends StatefulWidget {
  final int index;
  const RodWidget({Key? key, required this.index}) : super(key: key);

  @override
  State<RodWidget> createState() => _RodWidgetState();
}

class _RodWidgetState extends State<RodWidget> with SingleTickerProviderStateMixin {
  // layout constants
  static const double width = 72;
  static const double totalHeight = 300;
  static const double heavenArea = 80;
  static const double beamHeight = 10;
  static const double earthArea = 180; // area for 4 beads
  static const double beadSize = 44;
  static const double beadSpacing = 6;

  // animation controller used for spring/bounce on state change
  late AnimationController _animController;
  late Animation<double> _spring;

  // During a drag we track local positions
  double _dyHeaven = 0.0; // drag delta for heaven
  double _dyEarth = 0.0; // drag delta for earth stack

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _spring = CurvedAnimation(parent: _animController, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _playSpring() {
    _animController
      ..reset()
      ..forward();
  }

  // helper: compute earth bead vertical positions (inactive = lower, active = moved up toward beam)
  double _earthInactiveY(int beadIndex) {
    // beadIndex 0 is closest to beam (top of earth stack)
    // inactive = placed lower within earthArea
    // spacing for 4 beads -> 3 gaps
    final gap = (earthArea - beadSize) / 3;
    // position from top of earthArea (simple layout)
    return beamHeight + 12 + (3 - beadIndex) * (beadSize + beadSpacing) + 8;
  }

  double _earthActiveY(int beadIndex) {
    // active beads move upward toward the beam: place them just below beam
    return beamHeight + 4 + beadIndex * 4; // small offset stack near beam
  }

  // map a drag-dy on earth area to a target earthCount (0..4)
  int _mapDyToEarthCount(double dy, int current) {
    // Use dy negative = upward movement; map proportionally
    final fraction = (-dy) / earthArea;
    int delta = (fraction * 5).round(); // map to roughly 0..5
    int result = current + delta;
    if (result < 0) result = 0;
    if (result > 4) result = 4;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AbacusModel>();
    final rod = model.rods[widget.index];
    final isDecimalPoint = model.isDecimalPointRod(widget.index);

    // For earth stack drag we provide GestureDetector on the whole earth area
    return SizedBox(
      width: width,
      height: totalHeight,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // vertical rod line
          Positioned(
            top: 0,
            bottom: 0,
            child: Container(
              width: 6,
              decoration: BoxDecoration(
                color: isDecimalPoint ? Color(0xFFE74C3C) : Color(0xFF5C3A22),
                borderRadius: BorderRadius.circular(3),
                boxShadow: const [BoxShadow(color: Colors.black26, offset: Offset(0, 4), blurRadius: 6)],
              ),
            ),
          ),

          // top "frame" area (heaven)
          Positioned(
            top: 8,
            child: Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onVerticalDragStart: (_) {
                    _dyHeaven = 0.0;
                  },
                  onVerticalDragUpdate: (d) {
                    setState(() {
                      _dyHeaven += d.delta.dy;
                    });
                  },
                  onVerticalDragEnd: (e) {
                    // if drag upward beyond threshold, set active, else toggle based on final delta
                    if (_dyHeaven < -8) {
                      // move toward beam -> active
                      if (!rod.heavenActive) context.read<AbacusModel>().toggleHeaven(widget.index);
                    } else if (_dyHeaven > 8) {
                      // move down -> deactivate
                      if (rod.heavenActive) context.read<AbacusModel>().toggleHeaven(widget.index);
                    } else {
                      // small drag => toggle
                      context.read<AbacusModel>().toggleHeaven(widget.index);
                    }
                    _dyHeaven = 0.0;
                    _playSpring();
                  },
                  onTap: () {
                    context.read<AbacusModel>().toggleHeaven(widget.index);
                    _playSpring();
                  },
                  child: AnimatedBuilder(
                    animation: _spring,
                    builder: (context, child) {
                      final t = _spring.value;
                      // heaven bead position: if active -> closer to beam (lower offset)
                      final baseTop = rod.heavenActive ? 36.0 : 6.0;
                      // show small drag offset (cast clamp to double)
                      final dragOffset = _dyHeaven.clamp(-24.0, 24.0);
                      final topOffset = baseTop + dragOffset * 0.6 - (t * 4);
                      return Transform.translate(
                        offset: Offset(0, topOffset),
                        child: child,
                      );
                    },
                    child: _buildHeavenBead(rod.heavenActive),
                  ),
                ),

                // beam (visual)
                Container(
                  margin: const EdgeInsets.only(top: 28, bottom: 6),
                  width: 64,
                  height: beamHeight,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF42301F), Color(0xFF6B4A2D)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [BoxShadow(color: Colors.black26, offset: Offset(0, 3), blurRadius: 6)],
                  ),
                ),
              ],
            ),
          ),

          // earth beads area (placed below beam)
          Positioned(
            top: 120,
            child: SizedBox(
                width: 72,
                height: earthArea + 32,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: List.generate(4, (i) {
                    // beadIndex: 0 near beam, 3 farthest
                    final beadIndex = i;
                    // Determine if this bead is active:
                    final isActive = beadIndex < rod.earthActiveCount;
                    // Compute positions:
                    final inactiveY = _earthInactiveY(beadIndex);
                    final activeY = _earthActiveY(beadIndex);
                    // animation fraction
                    final anim = _spring.value;
                    // combined offset (if preview dragging)
                    double dragPreview = 0.0;
                    if (_dyEarth != 0.0) {
                      // when dragging upward (_dyEarth negative), preview upward movement
                      dragPreview = _dyEarth.clamp(-earthArea, earthArea) / 8.0;
                    }
                    final targetY = isActive ? activeY : inactiveY;
                    // smooth interpolate a bit using anim
                    final displayY = targetY + dragPreview * 0.6 - anim * 2.0 * (isActive ? 0.8 : 0.0);

                    return Positioned(
                      top: displayY,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () {
                          // tapping a bead toggles to set earthCount accordingly:
                          final newCount = beadIndex + 1;
                          if (rod.earthActiveCount == newCount) {
                            // if already that count, set to 0 for quick reset
                            context.read<AbacusModel>().setEarthCount(widget.index, 0);
                          } else {
                            context.read<AbacusModel>().setEarthCount(widget.index, newCount);
                          }
                          _playSpring();
                        },
                        onVerticalDragStart: (_) {
                          _dyEarth = 0.0;
                        },
                        onVerticalDragUpdate: (d) {
                          setState(() {
                            _dyEarth += d.delta.dy;
                          });
                        },
                        onVerticalDragEnd: (e) {
                          // decide final count based on drag
                          final newCount = _mapDyToEarthCount(_dyEarth, rod.earthActiveCount);
                          context.read<AbacusModel>().setEarthCount(widget.index, newCount);
                          _dyEarth = 0.0;
                          _playSpring();
                        },
                        child: _buildEarthBead(isActive),
                      ),
                    );
                  }),
                ),
              ),
            ),

          // small numeric display under rod
          Positioned(
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [BoxShadow(color: Colors.black12, offset: Offset(0, 3), blurRadius: 6)],
                border: Border.all(
                  color: isDecimalPoint ? Color(0xFFE74C3C) : Colors.grey[300]!,
                  width: isDecimalPoint ? 2 : 1,
                ),
              ),
              child: Text(
                '${rod.value()}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDecimalPoint ? Color(0xFFE74C3C) : Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeavenBead(bool active) {
    return Container(
      width: beadSize,
      height: beadSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: active ? const [Color(0xFFCC4A3D), Color(0xFFB2332B)] : const [Color(0xFFF2A69A), Color(0xFFE88C7F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black38, offset: Offset(0, 6), blurRadius: 10),
          BoxShadow(color: Colors.white.withOpacity(0.08), offset: Offset(-2, -2), blurRadius: 6, spreadRadius: -2),
        ],
      ),
    );
  }

  Widget _buildEarthBead(bool active) {
    return Container(
      width: beadSize,
      height: beadSize,
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: active ? const [Color(0xFFF0A23A), Color(0xFFDE8424)] : const [Color(0xFFF7D6A8), Color(0xFFEBC78A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black38, offset: Offset(0, 6), blurRadius: 10),
          BoxShadow(color: Colors.white.withOpacity(0.08), offset: Offset(-3, -3), blurRadius: 6, spreadRadius: -2),
        ],
      ),
    );
  }
}
