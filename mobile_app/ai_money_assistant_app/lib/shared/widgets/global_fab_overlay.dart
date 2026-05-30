import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class GlobalFabOverlay extends StatefulWidget {
  const GlobalFabOverlay({
    super.key,
    this.chatUnreadCount = 1,
  });

  final int chatUnreadCount;

  @override
  State<GlobalFabOverlay> createState() => _GlobalFabOverlayState();
}

class _GlobalFabOverlayState extends State<GlobalFabOverlay> {
  double _right = 16;
  double _extraBottomOffset = 22;

  static const double _fabSize = 64;
  static const double _bottomNavHeight = 68;

  void _updatePosition(
      DragUpdateDetails details,
      Size screenSize,
      double minBottom,
      ) {
    final nextRight = (_right - details.delta.dx).clamp(
      8.0,
      screenSize.width - _fabSize - 8,
    );

    final nextExtraBottom = (_extraBottomOffset - details.delta.dy).clamp(
      8.0,
      screenSize.height - minBottom - _fabSize - 24,
    );

    setState(() {
      _right = nextRight;
      _extraBottomOffset = nextExtraBottom;
    });
  }

  Future<void> _openChatbot() async {
    await HapticFeedback.lightImpact();
    if (!mounted) return;
    context.push('/chatbot');
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final minBottom = safeBottom + _bottomNavHeight + _extraBottomOffset;

    return Positioned(
      right: _right,
      bottom: minBottom,
      child: GestureDetector(
        onPanUpdate: (details) =>
            _updatePosition(details, screenSize, minBottom),
        child: Badge(
          isLabelVisible: widget.chatUnreadCount > 0,
          label: Text(
            widget.chatUnreadCount > 9
                ? '9+'
                : widget.chatUnreadCount.toString(),
          ),
          alignment: Alignment.topRight,
          offset: const Offset(-2, 4),
          child: FloatingActionButton(
            heroTag: 'chatbot_fab',
            onPressed: _openChatbot,
            child: const Icon(
              Icons.savings,
              color: Colors.amber,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }
}
// hiển thị nút nổi ở góc phải
// kéo được khắp màn hình
// nút trên: chatbot
// badge đỏ trên nút chatbot
// bấm thì rung nhẹ