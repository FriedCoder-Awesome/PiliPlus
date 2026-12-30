import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/common_btn.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen lock and screenshot overlays. A transparent hit area outside
/// these controls leaves the player's tap/drag gestures intact.
class PlayerSideControls extends StatelessWidget {
  const PlayerSideControls({
    super.key,
    required this.landscape,
    required this.locked,
    required this.controlsVisible,
    required this.showLock,
    required this.showScreenshot,
    required this.useSafeArea,
    required this.onLockChanged,
    required this.onScreenshot,
    this.onScreenshotLongPress,
  });

  final bool landscape;
  final bool locked;
  final bool controlsVisible;
  final bool showLock;
  final bool showScreenshot;
  final bool useSafeArea;
  final ValueChanged<bool> onLockChanged;
  final VoidCallback onScreenshot;
  final VoidCallback? onScreenshotLongPress;

  static const _background = BoxDecoration(
    color: Color(0x45000000),
    borderRadius: BorderRadius.all(Radius.circular(8)),
  );

  Widget _lockButton(bool locked) => DecoratedBox(
    decoration: _background,
    child: ComBtn(
      tooltip: locked ? '解锁' : '锁定',
      width: landscape ? 44 : 34,
      height: landscape ? 44 : 34,
      icon: Icon(
        locked ? FontAwesomeIcons.lock : FontAwesomeIcons.lockOpen,
        size: landscape ? 20 : 15,
        color: Colors.white,
      ),
      onTap: () => onLockChanged(!locked),
    ),
  );

  Widget _screenshotButton() => DecoratedBox(
    decoration: _background,
    child: ComBtn(
      tooltip: '截图',
      width: landscape ? 44 : 34,
      height: landscape ? 44 : 34,
      icon: Icon(
        landscape ? Icons.photo_camera_outlined : Icons.photo_camera,
        size: landscape ? 23 : 20,
        color: Colors.white,
      ),
      onTap: onScreenshot,
      onLongPress: onScreenshotLongPress,
    ),
  );

  Widget _position({
    required bool right,
    double y = 0,
    required Widget child,
  }) => ViewSafeArea.only(
    left: !right && useSafeArea,
    right: right && useSafeArea,
    child: Align(
      alignment: Alignment(right ? 1 : -1, y),
      child: Padding(
        padding: EdgeInsets.only(
          left: right ? 0 : 12,
          right: right ? 12 : 0,
        ),
        child: child,
      ),
    ),
  );

  Widget _legacyPosition({required bool right, required Widget child}) =>
      ViewSafeArea.only(
        left: !right && useSafeArea,
        right: right && useSafeArea,
        child: Align(
          alignment: right ? Alignment.centerRight : Alignment.centerLeft,
          child: FractionalTranslation(
            translation: Offset(right ? -1 : 1, -0.4),
            child: child,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (landscape) {
      if (locked) {
        // Both hands can unlock without revealing the other playback controls.
        return Stack(
          children: [
            if (showLock) ...[
              _position(right: false, child: _lockButton(true)),
              _position(right: true, child: _lockButton(true)),
            ],
          ],
        );
      }
      if (!controlsVisible) return const SizedBox.shrink();
      return LayoutBuilder(
        builder: (context, constraints) {
          // Keep the two targets separate even on shorter landscape phones.
          const lockY = -0.12;
          final travel = constraints.maxHeight - 44;
          final screenshotY = showLock && travel > 0
              ? (lockY - 104 / travel).clamp(-1.0, -0.42).toDouble()
              : -0.42;
          return Stack(
            children: [
              if (showScreenshot)
                _position(
                  right: true,
                  y: screenshotY,
                  child: _screenshotButton(),
                ),
              if (showLock)
                _position(right: true, y: lockY, child: _lockButton(false)),
            ],
          );
        },
      );
    }
    // Keep the portrait and desktop picture-in-picture positions unchanged.
    if (!controlsVisible) return const SizedBox.shrink();
    return Stack(
      children: [
        if (showLock)
          _legacyPosition(right: false, child: _lockButton(locked)),
        if (showScreenshot)
          _legacyPosition(right: true, child: _screenshotButton()),
      ],
    );
  }
}
