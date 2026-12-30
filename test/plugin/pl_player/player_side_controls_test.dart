import 'package:PiliPlus/plugin/pl_player/widgets/player_side_controls.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('landscape unlocked has right screenshot above lock; buttons act',
      (tester) async {
    bool? lock;
    int screenshots = 0;
    Widget page(bool locked, bool visible, {bool showLock = true}) => MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 780,
                height: 340,
                child: PlayerSideControls(
                  landscape: true,
                  locked: locked,
                  controlsVisible: visible,
                  showLock: showLock,
                  showScreenshot: true,
                  useSafeArea: false,
                  onLockChanged: (value) => lock = value,
                  onScreenshot: () => screenshots++,
                ),
              ),
            ),
          ),
        );
    await tester.pumpWidget(page(false, true));
    final screenshot = find.byTooltip('截图');
    final lockButton = find.byTooltip('锁定');
    expect(screenshot, findsOneWidget);
    expect(lockButton, findsOneWidget);
    final screenshotCenter = tester.getCenter(screenshot);
    final lockCenter = tester.getCenter(lockButton);
    expect(screenshotCenter.dx, greaterThan(600));
    expect(screenshotCenter.dx, lockCenter.dx);
    expect(screenshotCenter.dy, lessThan(lockCenter.dy));
    expect(tester.getRect(screenshot).overlaps(tester.getRect(lockButton)), isFalse);
    await tester.tap(screenshot);
    await tester.tap(lockButton);
    expect(screenshots, 1);
    expect(lock, isTrue);

    await tester.pumpWidget(page(true, false));
    final unlock = find.byTooltip('解锁');
    expect(unlock, findsNWidgets(2));
    expect(screenshot, findsNothing);
    final centers = [
      tester.getCenter(unlock.at(0)),
      tester.getCenter(unlock.at(1)),
    ];
    expect(centers.first.dx, lessThan(200));
    expect(centers.last.dx, greaterThan(600));
    expect(centers.first.dy, closeTo(centers.last.dy, 0.01));
    await tester.tap(unlock.first);
    expect(lock, isFalse);
    lock = null;
    await tester.tap(unlock.last);
    expect(lock, isFalse);

    await tester.pumpWidget(page(false, false));
    expect(screenshot, findsNothing);
    expect(lockButton, findsNothing);
    await tester.pumpWidget(page(false, true, showLock: false));
    expect(screenshot, findsOneWidget);
    expect(lockButton, findsNothing);
  });
}
