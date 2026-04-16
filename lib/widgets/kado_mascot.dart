import 'package:flutter/material.dart';
import '../models/mascot_state.dart';
import '../theme/app_theme.dart';

class KadoMascot extends StatefulWidget {
  final MascotState state;
  final double size;
  final bool showBubble;

  const KadoMascot({
    super.key,
    required this.state,
    this.size = 120,
    this.showBubble = true,
  });

  @override
  State<KadoMascot> createState() => _KadoMascotState();
}

class _KadoMascotState extends State<KadoMascot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 0, end: -15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(KadoMascot oldWidget) {
    if (oldWidget.state != widget.state) {
      // Re-trigger animation or change duration based on state if desired
      if (widget.state == MascotState.sleepy) {
        _controller.duration = const Duration(milliseconds: 3000);
      } else {
        _controller.duration = const Duration(milliseconds: 1500);
      }
      _controller.repeat(reverse: true);
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildPenguin() {
    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, widget.state == MascotState.sleepy ? _bounceAnimation.value / 3 : _bounceAnimation.value),
          child: SizedBox(
            width: widget.size,
            height: widget.size * 1.2,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Body
                Container(
                  width: widget.size * 0.8,
                  height: widget.size,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B), // Dark penguin color
                    borderRadius: BorderRadius.circular(widget.size * 0.4),
                  ),
                ),
                // Belly
                Positioned(
                  bottom: widget.size * 0.05,
                  child: Container(
                    width: widget.size * 0.65,
                    height: widget.size * 0.7,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(widget.size * 0.3),
                    ),
                  ),
                ),
                // Eyes & Beak block
                Positioned(
                  top: widget.size * 0.35,
                  child: _buildFace(),
                ),
                // Flippers (Left & Right)
                Positioned(
                  left: widget.size * 0.0,
                  top: widget.size * 0.5,
                  child: Transform.rotate(
                    angle: widget.state == MascotState.encouraging ? -0.5 : 0.2,
                    child: Container(
                      width: widget.size * 0.2,
                      height: widget.size * 0.4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(widget.size * 0.1),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: widget.size * 0.0,
                  top: widget.size * 0.5,
                  child: Transform.rotate(
                    angle: widget.state == MascotState.encouraging ? 0.5 : -0.2,
                    child: Container(
                      width: widget.size * 0.2,
                      height: widget.size * 0.4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(widget.size * 0.1),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFace() {
    // Face depends on state
    bool zzz = widget.state == MascotState.sleepy;
    bool smile = widget.state == MascotState.happy || widget.state == MascotState.encouraging;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Left Eye
            Container(
              width: widget.size * 0.1,
              height: zzz ? widget.size * 0.02 : widget.size * 0.1,
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(widget.size * 0.05),
              ),
            ),
            SizedBox(width: widget.size * 0.15),
            // Right Eye
            Container(
              width: widget.size * 0.1,
              height: zzz ? widget.size * 0.02 : widget.size * 0.1,
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(widget.size * 0.05),
              ),
            ),
          ],
        ),
        SizedBox(height: widget.size * 0.05),
        // Beak
        Container(
          width: widget.size * 0.2,
          height: smile ? widget.size * 0.12 : widget.size * 0.08,
          decoration: BoxDecoration(
            color: const Color(0xFFFBBF24), // Orange beak
            borderRadius: BorderRadius.circular(widget.size * 0.1),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showBubble)
          AnimatedOpacity(
            opacity: 1.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                widget.state.message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryPurple.withValues(alpha: 0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        _buildPenguin(),
      ],
    );
  }
}
