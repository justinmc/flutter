// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// ignore_for_file: invalid_use_of_internal_member

import 'dart:ui' show Display;

import 'package:flutter/src/foundation/_features.dart' show isWindowingEnabled;
import 'package:flutter/src/widgets/_window.dart'
    show
        BaseWindowController,
        DialogWindow,
        DialogWindowController,
        DialogWindowControllerDelegate,
        PopupWindow,
        PopupWindowController,
        PopupWindowControllerDelegate,
        RegularWindow,
        SatelliteWindow,
        SatelliteWindowController,
        SatelliteWindowControllerDelegate,
        TooltipWindow,
        TooltipWindowController,
        TooltipWindowControllerDelegate,
        WindowController,
        WindowControllerDelegate,
        WindowEntry,
        WindowManager,
        WindowRegistry,
        WindowScope,
        WindowingOwner;
import 'package:flutter/src/widgets/_window_positioner.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'multi_view_testing.dart';

class _RecordingWindowingOwner extends WindowingOwner {
  _RecordingWindowingOwner(this.tester);

  final WidgetTester tester;
  int _nextViewId = 100;
  final List<_RecordingWindowController> regularWindows = <_RecordingWindowController>[];
  final List<_RecordingDialogWindowController> dialogWindows =
      <_RecordingDialogWindowController>[];
  final List<_RecordingTooltipWindowController> tooltipWindows =
      <_RecordingTooltipWindowController>[];
  final List<_RecordingPopupWindowController> popupWindows = <_RecordingPopupWindowController>[];
  final List<_RecordingSatelliteWindowController> satelliteWindows =
      <_RecordingSatelliteWindowController>[];

  FakeView _createView() => FakeView(tester.view, viewId: _nextViewId++);

  @override
  WindowController createWindowController({
    required WindowControllerDelegate delegate,
    Size? size,
    BoxConstraints? constraints,
    required bool resizable,
    String? title,
  }) {
    final controller = _RecordingWindowController(
      view: _createView(),
      delegate: delegate,
      size: size,
      constraints: constraints,
      resizable: resizable,
      title: title,
    );
    regularWindows.add(controller);
    return controller;
  }

  @override
  DialogWindowController createDialogWindowController({
    required DialogWindowControllerDelegate delegate,
    Size? size,
    BoxConstraints? constraints,
    required bool resizable,
    BaseWindowController? parent,
    String? title,
  }) {
    final controller = _RecordingDialogWindowController(
      view: _createView(),
      delegate: delegate,
      size: size,
      constraints: constraints,
      resizable: resizable,
      parent: parent,
      title: title,
    );
    dialogWindows.add(controller);
    return controller;
  }

  @override
  TooltipWindowController createTooltipWindowController({
    required TooltipWindowControllerDelegate delegate,
    required BoxConstraints constraints,
    required Rect anchorRect,
    required WindowPositioner positioner,
    required BaseWindowController parent,
  }) {
    final controller = _RecordingTooltipWindowController(
      view: _createView(),
      delegate: delegate,
      constraints: constraints,
      anchorRect: anchorRect,
      positioner: positioner,
      parent: parent,
    );
    tooltipWindows.add(controller);
    return controller;
  }

  @override
  PopupWindowController createPopupWindowController({
    required PopupWindowControllerDelegate delegate,
    required BoxConstraints constraints,
    required Rect anchorRect,
    required WindowPositioner positioner,
    required BaseWindowController parent,
  }) {
    final controller = _RecordingPopupWindowController(
      view: _createView(),
      delegate: delegate,
      constraints: constraints,
      anchorRect: anchorRect,
      positioner: positioner,
      parent: parent,
    );
    popupWindows.add(controller);
    return controller;
  }

  @override
  SatelliteWindowController createSatelliteWindowController({
    required SatelliteWindowControllerDelegate delegate,
    required BaseWindowController parent,
    required WindowPositioner initialPositioner,
    Rect? initialAnchorRect,
    Size? size,
    BoxConstraints? constraints,
    required bool resizable,
    String? title,
  }) {
    final controller = _RecordingSatelliteWindowController(
      view: _createView(),
      delegate: delegate,
      parent: parent,
      initialPositioner: initialPositioner,
      initialAnchorRect: initialAnchorRect,
      size: size,
      constraints: constraints,
      resizable: resizable,
      title: title,
    );
    satelliteWindows.add(controller);
    return controller;
  }
}

class _RecordingWindowController extends WindowController {
  _RecordingWindowController({
    required FakeView view,
    required this.delegate,
    Size? size,
    this.constraints,
    required this.resizable,
    String? title,
  }) : _contentSize = size ?? Size.zero,
       _title = title ?? '',
       super.empty() {
    rootView = view;
  }

  final WindowControllerDelegate delegate;
  final bool resizable;
  final List<String> calls = <String>[];

  Size _contentSize;
  BoxConstraints? constraints;
  String _title;
  bool _maximized = false;
  bool _minimized = false;
  bool _fullscreen = false;
  bool _destroyed = false;

  void simulateCloseRequested() {
    delegate.onWindowCloseRequested(this);
  }

  @override
  Size get contentSize => _contentSize;

  @override
  String get title => _title;

  @override
  bool get isActivated => true;

  @override
  bool get isMaximized => _maximized;

  @override
  bool get isMinimized => _minimized;

  @override
  bool get isFullscreen => _fullscreen;

  @override
  bool get isDestroyed => _destroyed;

  @override
  void setSize(Size size) {
    calls.add('setSize($size)');
    _contentSize = size;
    notifyListeners();
  }

  @override
  void setConstraints(BoxConstraints value) {
    calls.add('setConstraints($value)');
    constraints = value;
    notifyListeners();
  }

  @override
  void setTitle(String title) {
    calls.add('setTitle($title)');
    _title = title;
    notifyListeners();
  }

  @override
  void activate() {
    calls.add('activate()');
  }

  @override
  void setMaximized(bool maximized) {
    calls.add('setMaximized($maximized)');
    _maximized = maximized;
    notifyListeners();
  }

  @override
  void setMinimized(bool minimized) {
    calls.add('setMinimized($minimized)');
    _minimized = minimized;
    notifyListeners();
  }

  @override
  void setFullscreen(bool fullscreen, {Display? display}) {
    calls.add('setFullscreen($fullscreen)');
    _fullscreen = fullscreen;
    notifyListeners();
  }

  @override
  void destroy() {
    if (_destroyed) {
      return;
    }
    _destroyed = true;
    calls.add('destroy()');
    notifyListeners();
    delegate.onWindowDestroyed();
  }
}

class _RecordingDialogWindowController extends DialogWindowController {
  _RecordingDialogWindowController({
    required FakeView view,
    required this.delegate,
    Size? size,
    this.constraints,
    required this.resizable,
    required this.parent,
    String? title,
  }) : _contentSize = size ?? Size.zero,
       _title = title ?? '',
       super.empty() {
    rootView = view;
  }

  final DialogWindowControllerDelegate delegate;
  final bool resizable;
  @override
  final BaseWindowController? parent;
  final List<String> calls = <String>[];

  Size _contentSize;
  BoxConstraints? constraints;
  String _title;
  bool _minimized = false;
  bool _destroyed = false;

  void simulateCloseRequested() {
    delegate.onWindowCloseRequested(this);
  }

  @override
  Size get contentSize => _contentSize;

  @override
  String get title => _title;

  @override
  bool get isActivated => true;

  @override
  bool get isMinimized => _minimized;

  @override
  bool get isDestroyed => _destroyed;

  @override
  void setSize(Size size) {
    calls.add('setSize($size)');
    _contentSize = size;
    notifyListeners();
  }

  @override
  void setConstraints(BoxConstraints value) {
    calls.add('setConstraints($value)');
    constraints = value;
    notifyListeners();
  }

  @override
  void setTitle(String title) {
    calls.add('setTitle($title)');
    _title = title;
    notifyListeners();
  }

  @override
  void activate() {
    calls.add('activate()');
  }

  @override
  void setMinimized(bool minimized) {
    calls.add('setMinimized($minimized)');
    _minimized = minimized;
    notifyListeners();
  }

  @override
  void destroy() {
    if (_destroyed) {
      return;
    }
    _destroyed = true;
    calls.add('destroy()');
    notifyListeners();
    delegate.onWindowDestroyed();
  }
}

class _RecordingPopupWindowController extends PopupWindowController {
  _RecordingPopupWindowController({
    required FakeView view,
    required this.delegate,
    required this.constraints,
    required this.anchorRect,
    required this.positioner,
    required this.parent,
  }) : super.empty() {
    rootView = view;
  }

  final PopupWindowControllerDelegate delegate;
  @override
  final BaseWindowController parent;
  final List<String> calls = <String>[];

  BoxConstraints constraints;
  Rect anchorRect;
  WindowPositioner positioner;
  bool _destroyed = false;

  @override
  Size get contentSize => Size.zero;

  @override
  Offset get offsetFromParent => Offset.zero;

  @override
  bool get isDestroyed => _destroyed;

  @override
  void setConstraints(BoxConstraints value) {
    calls.add('setConstraints($value)');
    constraints = value;
    notifyListeners();
  }

  @override
  void updatePosition({Rect? anchorRect, WindowPositioner? positioner}) {
    calls.add('updatePosition(anchorRect: $anchorRect, positioner: $positioner)');
    if (anchorRect != null) {
      this.anchorRect = anchorRect;
    }
    if (positioner != null) {
      this.positioner = positioner;
    }
    notifyListeners();
  }

  @override
  void destroy() {
    if (_destroyed) {
      return;
    }
    _destroyed = true;
    calls.add('destroy()');
    notifyListeners();
    delegate.onWindowDestroyed();
  }
}

class _RecordingTooltipWindowController extends TooltipWindowController {
  _RecordingTooltipWindowController({
    required FakeView view,
    required this.delegate,
    required this.constraints,
    required this.anchorRect,
    required this.positioner,
    required this.parent,
  }) : super.empty() {
    rootView = view;
  }

  final TooltipWindowControllerDelegate delegate;
  @override
  final BaseWindowController parent;
  final List<String> calls = <String>[];

  BoxConstraints constraints;
  Rect anchorRect;
  WindowPositioner positioner;
  bool _destroyed = false;

  @override
  Size get contentSize => Size.zero;

  @override
  bool get isDestroyed => _destroyed;

  @override
  void setConstraints(BoxConstraints value) {
    calls.add('setConstraints($value)');
    constraints = value;
    notifyListeners();
  }

  @override
  void updatePosition({Rect? anchorRect, WindowPositioner? positioner}) {
    calls.add('updatePosition(anchorRect: $anchorRect, positioner: $positioner)');
    if (anchorRect != null) {
      this.anchorRect = anchorRect;
    }
    if (positioner != null) {
      this.positioner = positioner;
    }
    notifyListeners();
  }

  @override
  void destroy() {
    if (_destroyed) {
      return;
    }
    _destroyed = true;
    calls.add('destroy()');
    notifyListeners();
    delegate.onWindowDestroyed();
  }
}

class _RecordingSatelliteWindowController extends SatelliteWindowController {
  _RecordingSatelliteWindowController({
    required FakeView view,
    required this.delegate,
    required this.parent,
    required this.initialPositioner,
    this.initialAnchorRect,
    Size? size,
    this.constraints,
    required this.resizable,
    String? title,
  }) : _contentSize = size ?? Size.zero,
       _title = title ?? '',
       super.empty() {
    rootView = view;
  }

  final SatelliteWindowControllerDelegate delegate;
  final WindowPositioner initialPositioner;
  final Rect? initialAnchorRect;
  final bool resizable;
  final List<String> calls = <String>[];

  @override
  BaseWindowController parent;
  Size _contentSize;
  BoxConstraints? constraints;
  String _title;
  bool _destroyed = false;

  void simulateCloseRequested() {
    delegate.onWindowCloseRequested(this);
  }

  @override
  Size get contentSize => _contentSize;

  @override
  String get title => _title;

  @override
  bool get isActivated => true;

  @override
  bool get isDestroyed => _destroyed;

  @override
  void setParent(BaseWindowController value) {
    calls.add('setParent');
    parent = value;
    notifyListeners();
  }

  @override
  void setSize(Size size) {
    calls.add('setSize($size)');
    _contentSize = size;
    notifyListeners();
  }

  @override
  void setConstraints(BoxConstraints value) {
    calls.add('setConstraints($value)');
    constraints = value;
    notifyListeners();
  }

  @override
  void setTitle(String title) {
    calls.add('setTitle($title)');
    _title = title;
    notifyListeners();
  }

  @override
  void activate() {
    calls.add('activate()');
  }

  @override
  void destroy() {
    if (_destroyed) {
      return;
    }
    _destroyed = true;
    calls.add('destroy()');
    notifyListeners();
    delegate.onWindowDestroyed();
  }
}

void main() {
  late bool originalWindowingEnabled;
  late WindowingOwner originalOwner;

  setUp(() {
    originalWindowingEnabled = isWindowingEnabled;
    originalOwner = WidgetsBinding.instance.windowingOwner;
  });

  tearDown(() {
    isWindowingEnabled = originalWindowingEnabled;
    WidgetsBinding.instance.windowingOwner = originalOwner;
  });

  group('Declarative window widgets when windowing is disabled', () {
    setUp(() {
      isWindowingEnabled = false;
    });

    testWidgets('RegularWindow throws UnsupportedError', (WidgetTester tester) async {
      await tester.pumpWidget(
        const RegularWindow(size: Size(400, 300), child: SizedBox.shrink()),
        wrapWithView: false,
      );
      expect(tester.takeException(), isA<UnsupportedError>());
    });

    testWidgets('DialogWindow throws UnsupportedError', (WidgetTester tester) async {
      await tester.pumpWidget(
        const DialogWindow(size: Size(400, 300), child: SizedBox.shrink()),
        wrapWithView: false,
      );
      expect(tester.takeException(), isA<UnsupportedError>());
    });

    testWidgets('PopupWindow throws UnsupportedError', (WidgetTester tester) async {
      await tester.pumpWidget(
        const PopupWindow(
          anchorRect: Rect.fromLTWH(0, 0, 10, 10),
          positioner: WindowPositioner(),
          child: SizedBox.shrink(),
        ),
        wrapWithView: false,
      );
      expect(tester.takeException(), isA<UnsupportedError>());
    });

    testWidgets('TooltipWindow throws UnsupportedError', (WidgetTester tester) async {
      await tester.pumpWidget(
        const TooltipWindow(
          anchorRect: Rect.fromLTWH(0, 0, 10, 10),
          positioner: WindowPositioner(),
          child: SizedBox.shrink(),
        ),
        wrapWithView: false,
      );
      expect(tester.takeException(), isA<UnsupportedError>());
    });

    testWidgets('SatelliteWindow throws UnsupportedError', (WidgetTester tester) async {
      await tester.pumpWidget(
        const SatelliteWindow(
          initialPositioner: WindowPositioner(),
          child: SizedBox.shrink(),
        ),
        wrapWithView: false,
      );
      expect(tester.takeException(), isA<UnsupportedError>());
    });
  });

  group('Declarative window widgets', () {
    late _RecordingWindowingOwner owner;

    setUp(() {
      isWindowingEnabled = true;
    });

    _RecordingWindowingOwner installOwner(WidgetTester tester) {
      owner = _RecordingWindowingOwner(tester);
      WidgetsBinding.instance.windowingOwner = owner;
      return owner;
    }

    testWidgets('RegularWindow creates, updates, and destroys controller declaratively', (
      WidgetTester tester,
    ) async {
      installOwner(tester);
      WindowController? createdController;
      var destroyedCount = 0;

      await tester.pumpWidget(
        RegularWindow(
          size: const Size(800, 600),
          constraints: const BoxConstraints(minWidth: 400, minHeight: 300),
          title: 'Initial',
          onControllerCreated: (WindowController c) => createdController = c,
          onDestroyed: () => destroyedCount += 1,
          child: Builder(
            builder: (BuildContext context) {
              return Directionality(
                textDirection: TextDirection.ltr,
                child: Text(WindowScope.titleOf(context)),
              );
            },
          ),
        ),
        wrapWithView: false,
      );

      expect(owner.regularWindows, hasLength(1));
      final _RecordingWindowController controller = owner.regularWindows.single;
      expect(createdController, same(controller));
      expect(controller.title, 'Initial');
      expect(controller.contentSize, const Size(800, 600));
      expect(find.text('Initial'), findsOneWidget);

      // Updating title, size, constraints, and state flags updates the same controller.
      await tester.pumpWidget(
        RegularWindow(
          size: const Size(1024, 768),
          constraints: const BoxConstraints(minWidth: 500, minHeight: 400),
          title: 'Updated *',
          isMaximized: true,
          isMinimized: false,
          isFullscreen: true,
          onDestroyed: () => destroyedCount += 1,
          child: Builder(
            builder: (BuildContext context) {
              return Directionality(
                textDirection: TextDirection.ltr,
                child: Text(WindowScope.titleOf(context)),
              );
            },
          ),
        ),
        wrapWithView: false,
      );

      expect(owner.regularWindows, hasLength(1));
      expect(controller.title, 'Updated *');
      expect(controller.contentSize, const Size(1024, 768));
      expect(controller.isMaximized, isTrue);
      expect(controller.isMinimized, isFalse);
      expect(controller.isFullscreen, isTrue);
      expect(find.text('Updated *'), findsOneWidget);

      // Rebuilding with the same size does not call setSize again (preserves user resize).
      controller.calls.clear();
      await tester.pumpWidget(
        RegularWindow(
          size: const Size(1024, 768),
          constraints: const BoxConstraints(minWidth: 500, minHeight: 400),
          title: 'Updated again',
          isMaximized: true,
          isMinimized: false,
          isFullscreen: true,
          onDestroyed: () => destroyedCount += 1,
          child: const SizedBox.shrink(),
        ),
        wrapWithView: false,
      );
      expect(controller.calls, <String>['setTitle(Updated again)']);

      // Unmounting destroys the native window without firing onDestroyed.
      await tester.pumpWidget(const ViewCollection(views: <Widget>[]), wrapWithView: false);
      expect(controller.isDestroyed, isTrue);
      expect(destroyedCount, 0);
    });

    testWidgets('RegularWindow.shrinkWrap creates shrinkWrap controller', (
      WidgetTester tester,
    ) async {
      installOwner(tester);

      await tester.pumpWidget(
        const RegularWindow.shrinkWrap(
          resizable: true,
          title: 'Shrink',
          child: SizedBox(width: 100, height: 50),
        ),
        wrapWithView: false,
      );

      expect(owner.regularWindows, hasLength(1));
      expect(owner.regularWindows.single.resizable, isTrue);
      expect(owner.regularWindows.single.title, 'Shrink');

      await tester.pumpWidget(const ViewCollection(views: <Widget>[]), wrapWithView: false);
    });

    testWidgets('RegularWindow onCloseRequested delegates closing to parent state', (
      WidgetTester tester,
    ) async {
      installOwner(tester);
      var closeRequests = 0;
      var externalDestroys = 0;
      late StateSetter outerSetState;
      var showWindow = true;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            outerSetState = setState;
            return WindowManager(
              windows: <Widget>[
                if (showWindow)
                  RegularWindow(
                    size: const Size(400, 300),
                    title: 'Guarded',
                    onCloseRequested: () => closeRequests += 1,
                    onDestroyed: () => externalDestroys += 1,
                    child: const SizedBox.shrink(),
                  ),
              ],
            );
          },
        ),
        wrapWithView: false,
      );

      final _RecordingWindowController controller = owner.regularWindows.single;
      controller.simulateCloseRequested();
      expect(closeRequests, 1);
      expect(controller.isDestroyed, isFalse);
      expect(externalDestroys, 0);

      // Parent removes the window declaratively; controller is destroyed cleanly.
      outerSetState(() => showWindow = false);
      await tester.pump();
      expect(controller.isDestroyed, isTrue);
      expect(externalDestroys, 0);
    });

    testWidgets('RegularWindow without onCloseRequested destroys and fires onDestroyed', (
      WidgetTester tester,
    ) async {
      installOwner(tester);
      var destroyedCount = 0;

      await tester.pumpWidget(
        RegularWindow(
          size: const Size(400, 300),
          onDestroyed: () => destroyedCount += 1,
          child: const SizedBox.shrink(),
        ),
        wrapWithView: false,
      );

      final _RecordingWindowController controller = owner.regularWindows.single;
      controller.simulateCloseRequested();
      await tester.pump();

      expect(controller.isDestroyed, isTrue);
      expect(destroyedCount, 1);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const ViewCollection(views: <Widget>[]), wrapWithView: false);
    });

    testWidgets('DialogWindow supports modeless, modal, shrinkWrap, and declarative updates', (
      WidgetTester tester,
    ) async {
      installOwner(tester);
      WindowController? parentController;

      await tester.pumpWidget(
        WindowManager(
          windows: <Widget>[
            RegularWindow(
              key: const ValueKey<String>('main'),
              size: const Size(800, 600),
              onControllerCreated: (WindowController c) => parentController = c,
              child: const SizedBox.shrink(),
            ),
            const DialogWindow(
              key: ValueKey<String>('modeless'),
              size: Size(400, 300),
              title: 'Modeless',
              child: SizedBox.shrink(),
            ),
          ],
        ),
        wrapWithView: false,
      );

      expect(owner.dialogWindows, hasLength(1));
      final _RecordingDialogWindowController modeless = owner.dialogWindows.single;
      expect(modeless.parent, isNull);
      expect(modeless.title, 'Modeless');

      // Add a modal shrinkWrap dialog referencing the parent controller, and update modeless.
      await tester.pumpWidget(
        WindowManager(
          windows: <Widget>[
            const RegularWindow(
              key: ValueKey<String>('main'),
              size: Size(800, 600),
              child: SizedBox.shrink(),
            ),
            const DialogWindow(
              key: ValueKey<String>('modeless'),
              size: Size(500, 350),
              title: 'Modeless 2',
              isMinimized: true,
              child: SizedBox.shrink(),
            ),
            DialogWindow.shrinkWrap(
              key: const ValueKey<String>('modal'),
              parent: parentController,
              title: 'Modal',
              child: const SizedBox.shrink(),
            ),
          ],
        ),
        wrapWithView: false,
      );

      expect(owner.dialogWindows, hasLength(2));
      expect(modeless.title, 'Modeless 2');
      expect(modeless.contentSize, const Size(500, 350));
      expect(modeless.isMinimized, isTrue);
      expect(owner.dialogWindows[1].parent, same(parentController));
      expect(owner.dialogWindows[1].title, 'Modal');

      await tester.pumpWidget(const ViewCollection(views: <Widget>[]), wrapWithView: false);
      expect(modeless.isDestroyed, isTrue);
      expect(owner.dialogWindows[1].isDestroyed, isTrue);
    });

    testWidgets('PopupWindow resolves enclosing WindowScope parent and diffs positioner/anchor', (
      WidgetTester tester,
    ) async {
      installOwner(tester);
      var popupDestroyed = 0;

      Widget buildTree({
        required bool showPopup,
        Rect anchorRect = const Rect.fromLTWH(10, 20, 100, 40),
        WindowPositioner positioner = const WindowPositioner(
          parentAnchor: WindowPositionerAnchor.bottomLeft,
          childAnchor: WindowPositionerAnchor.topLeft,
        ),
      }) {
        return RegularWindow(
          size: const Size(800, 600),
          child: ViewAnchor(
            view: showPopup
                ? PopupWindow(
                    anchorRect: anchorRect,
                    positioner: positioner,
                    onDestroyed: () => popupDestroyed += 1,
                    child: const Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text('Popup Body'),
                    ),
                  )
                : null,
            child: const SizedBox(width: 100, height: 40),
          ),
        );
      }

      await tester.pumpWidget(buildTree(showPopup: true), wrapWithView: false);

      expect(owner.popupWindows, hasLength(1));
      final _RecordingPopupWindowController popup = owner.popupWindows.single;
      expect(popup.parent, same(owner.regularWindows.single));
      expect(popup.anchorRect, const Rect.fromLTWH(10, 20, 100, 40));
      expect(find.text('Popup Body'), findsOneWidget);

      // Rebuilding with an equal non-const WindowPositioner should not call updatePosition.
      popup.calls.clear();
      await tester.pumpWidget(
        buildTree(
          showPopup: true,
          // ignore: prefer_const_constructors
          positioner: WindowPositioner(
            parentAnchor: WindowPositionerAnchor.bottomLeft,
            childAnchor: WindowPositionerAnchor.topLeft,
          ),
        ),
        wrapWithView: false,
      );
      expect(popup.calls, isEmpty);

      // Moving anchorRect calls updatePosition.
      await tester.pumpWidget(
        buildTree(showPopup: true, anchorRect: const Rect.fromLTWH(50, 60, 100, 40)),
        wrapWithView: false,
      );
      expect(popup.anchorRect, const Rect.fromLTWH(50, 60, 100, 40));
      expect(popup.calls, hasLength(1));

      // External dismissal (e.g., focus lost) fires onDestroyed.
      popup.destroy();
      await tester.pump();
      expect(popupDestroyed, 1);

      await tester.pumpWidget(const ViewCollection(views: <Widget>[]), wrapWithView: false);
    });

    testWidgets('TooltipWindow resolves parent and updates anchorRect and constraints', (
      WidgetTester tester,
    ) async {
      installOwner(tester);

      await tester.pumpWidget(
        const RegularWindow(
          size: Size(800, 600),
          child: ViewAnchor(
            view: TooltipWindow(
              anchorRect: Rect.fromLTWH(5, 5, 20, 20),
              positioner: WindowPositioner(),
              constraints: BoxConstraints(maxWidth: 200),
              child: Directionality(textDirection: TextDirection.ltr, child: Text('Tip')),
            ),
            child: SizedBox(width: 20, height: 20),
          ),
        ),
        wrapWithView: false,
      );

      expect(owner.tooltipWindows, hasLength(1));
      final _RecordingTooltipWindowController tooltip = owner.tooltipWindows.single;
      expect(tooltip.parent, same(owner.regularWindows.single));
      expect(find.text('Tip'), findsOneWidget);

      await tester.pumpWidget(
        const RegularWindow(
          size: Size(800, 600),
          child: ViewAnchor(
            view: TooltipWindow(
              anchorRect: Rect.fromLTWH(15, 25, 20, 20),
              positioner: WindowPositioner(),
              constraints: BoxConstraints(maxWidth: 300),
              child: Directionality(textDirection: TextDirection.ltr, child: Text('Tip')),
            ),
            child: SizedBox(width: 20, height: 20),
          ),
        ),
        wrapWithView: false,
      );

      expect(tooltip.anchorRect, const Rect.fromLTWH(15, 25, 20, 20));
      expect(tooltip.constraints, const BoxConstraints(maxWidth: 300));

      await tester.pumpWidget(const ViewCollection(views: <Widget>[]), wrapWithView: false);
      expect(tooltip.isDestroyed, isTrue);
    });

    testWidgets('SatelliteWindow supports declarative reparenting via parent property', (
      WidgetTester tester,
    ) async {
      installOwner(tester);
      WindowController? docA;
      WindowController? docB;

      await tester.pumpWidget(
        WindowManager(
          windows: <Widget>[
            RegularWindow(
              key: const ValueKey<String>('docA'),
              size: const Size(600, 400),
              onControllerCreated: (WindowController c) => docA = c,
              child: const SizedBox.shrink(),
            ),
            RegularWindow(
              key: const ValueKey<String>('docB'),
              size: const Size(600, 400),
              onControllerCreated: (WindowController c) => docB = c,
              child: const SizedBox.shrink(),
            ),
          ],
        ),
        wrapWithView: false,
      );

      await tester.pumpWidget(
        WindowManager(
          windows: <Widget>[
            const RegularWindow(
              key: ValueKey<String>('docA'),
              size: Size(600, 400),
              child: SizedBox.shrink(),
            ),
            const RegularWindow(
              key: ValueKey<String>('docB'),
              size: Size(600, 400),
              child: SizedBox.shrink(),
            ),
            SatelliteWindow(
              key: const ValueKey<String>('inspector'),
              parent: docA,
              initialPositioner: const WindowPositioner(),
              size: const Size(250, 400),
              title: 'Inspector',
              child: const SizedBox.shrink(),
            ),
          ],
        ),
        wrapWithView: false,
      );

      expect(owner.satelliteWindows, hasLength(1));
      final _RecordingSatelliteWindowController sat = owner.satelliteWindows.single;
      expect(sat.parent, same(docA));

      // Declaratively reparent the satellite window to docB.
      await tester.pumpWidget(
        WindowManager(
          windows: <Widget>[
            const RegularWindow(
              key: ValueKey<String>('docA'),
              size: Size(600, 400),
              child: SizedBox.shrink(),
            ),
            const RegularWindow(
              key: ValueKey<String>('docB'),
              size: Size(600, 400),
              child: SizedBox.shrink(),
            ),
            SatelliteWindow(
              key: const ValueKey<String>('inspector'),
              parent: docB,
              initialPositioner: const WindowPositioner(),
              size: const Size(250, 400),
              title: 'Inspector (B)',
              child: const SizedBox.shrink(),
            ),
          ],
        ),
        wrapWithView: false,
      );

      expect(owner.satelliteWindows, hasLength(1));
      expect(sat.parent, same(docB));
      expect(sat.title, 'Inspector (B)');
      expect(sat.calls, contains('setParent'));

      await tester.pumpWidget(const ViewCollection(views: <Widget>[]), wrapWithView: false);
      expect(sat.isDestroyed, isTrue);
    });

    testWidgets('WindowManager declaratively adds and removes windows while preserving identity', (
      WidgetTester tester,
    ) async {
      installOwner(tester);
      final openDocs = <String>['doc1', 'doc2'];
      late StateSetter appSetState;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            appSetState = setState;
            return WindowManager(
              windows: <Widget>[
                for (final String doc in openDocs)
                  RegularWindow(
                    key: ValueKey<String>(doc),
                    size: const Size(500, 400),
                    title: doc,
                    onCloseRequested: () => setState(() => openDocs.remove(doc)),
                    child: Directionality(textDirection: TextDirection.ltr, child: Text(doc)),
                  ),
              ],
            );
          },
        ),
        wrapWithView: false,
      );

      expect(owner.regularWindows, hasLength(2));
      final _RecordingWindowController doc1Controller = owner.regularWindows[0];
      final _RecordingWindowController doc2Controller = owner.regularWindows[1];
      expect(find.text('doc1'), findsOneWidget);
      expect(find.text('doc2'), findsOneWidget);

      // Closing doc1 via OS close request removes only doc1; doc2 keeps its controller.
      doc1Controller.simulateCloseRequested();
      await tester.pump();

      expect(doc1Controller.isDestroyed, isTrue);
      expect(doc2Controller.isDestroyed, isFalse);
      expect(find.text('doc1'), findsNothing);
      expect(find.text('doc2'), findsOneWidget);

      // Adding doc3 creates one new controller without touching doc2.
      appSetState(() => openDocs.add('doc3'));
      await tester.pump();

      expect(owner.regularWindows, hasLength(3));
      expect(doc2Controller.isDestroyed, isFalse);
      expect(owner.regularWindows[2].title, 'doc3');
      expect(find.text('doc2'), findsOneWidget);
      expect(find.text('doc3'), findsOneWidget);

      await tester.pumpWidget(const ViewCollection(views: <Widget>[]), wrapWithView: false);
    });

    testWidgets('WindowManager supports declarative windows alongside WindowRegistry entries', (
      WidgetTester tester,
    ) async {
      installOwner(tester);
      late WindowRegistry capturedRegistry;

      await tester.pumpWidget(
        WindowManager(
          windows: <Widget>[
            RegularWindow(
              key: const ValueKey<String>('declarative'),
              size: const Size(500, 400),
              title: 'Declarative',
              child: Builder(
                builder: (BuildContext context) {
                  capturedRegistry = WindowRegistry.of(context);
                  return const Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('Declarative Content'),
                  );
                },
              ),
            ),
          ],
        ),
        wrapWithView: false,
      );

      expect(find.text('Declarative Content'), findsOneWidget);

      final imperativeController = WindowController(size: const Size(300, 200), title: 'Imperative');
      final entry = WindowEntry(
        controller: imperativeController,
        builder: (BuildContext context) =>
            const Directionality(textDirection: TextDirection.ltr, child: Text('Imperative Content')),
      );
      capturedRegistry.register(entry);
      await tester.pump();

      expect(find.text('Declarative Content'), findsOneWidget);
      expect(find.text('Imperative Content'), findsOneWidget);

      capturedRegistry.unregister(entry);
      imperativeController.destroy();
      imperativeController.dispose();
      await tester.pump();

      expect(find.text('Declarative Content'), findsOneWidget);
      expect(find.text('Imperative Content'), findsNothing);

      await tester.pumpWidget(const ViewCollection(views: <Widget>[]), wrapWithView: false);
    });
  });
}
