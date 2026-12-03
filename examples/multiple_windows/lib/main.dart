// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:ui' show AppExitType;

import 'package:flutter/rendering.dart' show RenderView;
import 'package:flutter/services.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter/src/widgets/_window_positioner.dart';
import 'package:material_ui/material_ui.dart';

/// Demonstrates declarative top-level and anchored window management using
/// [WindowManager.windows], [RegularWindow], [DialogWindow], [PopupWindow],
/// and [TooltipWindow].
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  //runWidget(const DeclarativeMultiWindowApp());
  runApp(const DeclarativeMultiWindowApp());
}

class _JustinsDeclarativeMultiWindowApp extends StatelessWidget {
  const _JustinsDeclarativeMultiWindowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return JustinsChildWindowManager(
      windows: [],
      child: MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Justins Declarative Windowing')),
          body: Center(
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                FilledButton(
                  onPressed: widget.onOpenDocument,
                  child: const Text('New Document Window'),
                ),
                OutlinedButton(
                  onPressed: widget.onShowAboutDialog,
                  child: const Text('Modal Dialog'),
                ),
                OutlinedButton(
                  onPressed: widget.onToggleModelessDialog,
                  child: const Text('Toggle Modeless Dialog'),
                ),
                ViewAnchor(
                  view: _showPopup
                      ? PopupWindow(
                          anchorRect: _popupAnchorRect,
                          positioner: const WindowPositioner(
                            parentAnchor: WindowPositionerAnchor.bottomLeft,
                            childAnchor: WindowPositionerAnchor.topLeft,
                          ),
                          onDestroyed: () {
                            if (mounted) {
                              setState(() => _showPopup = false);
                            }
                          },
                          child: Material(
                            elevation: 4,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Text('Declarative PopupWindow'),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () => setState(() => _showPopup = false),
                                    child: const Text('Dismiss'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : null,
                  child: OutlinedButton(
                    key: _popupButtonKey,
                    onPressed: () {
                      setState(() {
                        if (!_showPopup) {
                          _popupAnchorRect = _measureRect(_popupButtonKey);
                        }
                        _showPopup = !_showPopup;
                      });
                    },
                    child: Text(_showPopup ? 'Hide Popup' : 'Show Popup'),
                  ),
                ),
                ViewAnchor(
                  view: _showTooltip
                      ? TooltipWindow(
                          anchorRect: _tooltipAnchorRect,
                          positioner: const WindowPositioner(
                            parentAnchor: WindowPositionerAnchor.bottom,
                            childAnchor: WindowPositionerAnchor.top,
                          ),
                          onDestroyed: () {
                            if (mounted) {
                              setState(() => _showTooltip = false);
                            }
                          },
                          child: const Material(
                            color: Colors.black87,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              child: Text(
                                'Declarative TooltipWindow',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        )
                      : null,
                  child: MouseRegion(
                    key: _tooltipButtonKey,
                    onEnter: (_) => setState(() {
                      _tooltipAnchorRect = _measureRect(_tooltipButtonKey);
                      _showTooltip = true;
                    }),
                    onExit: (_) => setState(() => _showTooltip = false),
                    child: const Chip(label: Text('Hover for Tooltip')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DocumentModel {
  _DocumentModel({required this.id, required this.title});

  final int id;
  String title;
  bool isDirty = false;
  bool isMaximized = false;
}

class DeclarativeMultiWindowApp extends StatefulWidget {
  const DeclarativeMultiWindowApp({super.key});

  @override
  State<DeclarativeMultiWindowApp> createState() => _DeclarativeMultiWindowAppState();
}

class _DeclarativeMultiWindowAppState extends State<DeclarativeMultiWindowApp> {
  int _nextId = 1;
  final List<_DocumentModel> _documents = <_DocumentModel>[];
  WindowController? _mainController;
  bool _showAboutDialog = false;
  bool _showModelessDialog = false;

  void _openDocument() {
    setState(() {
      final int id = _nextId++;
      _documents.add(_DocumentModel(id: id, title: 'Document $id'));
    });
  }

  void _closeDocument(_DocumentModel doc) {
    setState(() {
      _documents.remove(doc);
    });
  }

  @override
  Widget build(BuildContext context) {
    return WindowManager(
      windows: <Widget>[
        RegularWindow(
          key: const ValueKey<String>('main'),
          size: const Size(800, 600),
          constraints: const BoxConstraints(minWidth: 400, minHeight: 300),
          title: 'Declarative Windowing (${_documents.length} open)',
          onControllerCreated: (WindowController controller) {
            _mainController = controller;
          },
          onDestroyed: () {
            ServicesBinding.instance.exitApplication(AppExitType.required);
          },
          child: MaterialApp(
            home: _MainWindowBody(
              documents: _documents,
              onOpenDocument: _openDocument,
              onShowAboutDialog: () => setState(() => _showAboutDialog = true),
              onToggleModelessDialog: () =>
                  setState(() => _showModelessDialog = !_showModelessDialog),
            ),
          ),
        ),
        for (final _DocumentModel doc in _documents)
          RegularWindow(
            key: ValueKey<int>(doc.id),
            size: const Size(500, 400),
            title: '${doc.title}${doc.isDirty ? ' *' : ''}',
            isMaximized: doc.isMaximized,
            onCloseRequested: () => _closeDocument(doc),
            child: MaterialApp(
              home: Scaffold(
                appBar: AppBar(title: Text(doc.title)),
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      ElevatedButton(
                        onPressed: () => setState(() => doc.isDirty = !doc.isDirty),
                        child: Text(doc.isDirty ? 'Mark Saved' : 'Mark Dirty (Updates Title)'),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => setState(() => doc.isMaximized = !doc.isMaximized),
                        child: Text(doc.isMaximized ? 'Restore' : 'Maximize'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => _closeDocument(doc),
                        child: const Text('Close Window'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_showAboutDialog && _mainController != null)
          DialogWindow.shrinkWrap(
            key: const ValueKey<String>('about-dialog'),
            parent: _mainController,
            title: 'About',
            onCloseRequested: () => setState(() => _showAboutDialog = false),
            child: MaterialApp(
              home: Material(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Text('Declarative Multi-Window Demo'),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => setState(() => _showAboutDialog = false),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_showModelessDialog)
          DialogWindow(
            key: const ValueKey<String>('modeless-dialog'),
            size: const Size(360, 240),
            title: 'Modeless Utility Dialog',
            onCloseRequested: () => setState(() => _showModelessDialog = false),
            child: MaterialApp(
              home: Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => setState(() => _showModelessDialog = false),
                    child: const Text('Close'),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MainWindowBody extends StatefulWidget {
  const _MainWindowBody({
    required this.documents,
    required this.onOpenDocument,
    required this.onShowAboutDialog,
    required this.onToggleModelessDialog,
  });

  final List<_DocumentModel> documents;
  final VoidCallback onOpenDocument;
  final VoidCallback onShowAboutDialog;
  final VoidCallback onToggleModelessDialog;

  @override
  State<_MainWindowBody> createState() => _MainWindowBodyState();
}

class _MainWindowBodyState extends State<_MainWindowBody> {
  final GlobalKey _popupButtonKey = GlobalKey();
  final GlobalKey _tooltipButtonKey = GlobalKey();
  bool _showPopup = false;
  bool _showTooltip = false;
  Rect _popupAnchorRect = Rect.zero;
  Rect _tooltipAnchorRect = Rect.zero;

  Rect _measureRect(GlobalKey key) {
    final box = key.currentContext!.findRenderObject()! as RenderBox;
    RenderObject root = box;
    for (RenderObject? node = box.parent; node != null && node is! RenderView; node = node.parent) {
      root = node;
    }
    return MatrixUtils.transformRect(box.getTransformTo(root), Offset.zero & box.size);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Declarative Windowing')),
      body: Center(
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            FilledButton(
              onPressed: widget.onOpenDocument,
              child: const Text('New Document Window'),
            ),
            OutlinedButton(onPressed: widget.onShowAboutDialog, child: const Text('Modal Dialog')),
            OutlinedButton(
              onPressed: widget.onToggleModelessDialog,
              child: const Text('Toggle Modeless Dialog'),
            ),
            ViewAnchor(
              view: _showPopup
                  ? PopupWindow(
                      anchorRect: _popupAnchorRect,
                      positioner: const WindowPositioner(
                        parentAnchor: WindowPositionerAnchor.bottomLeft,
                        childAnchor: WindowPositionerAnchor.topLeft,
                      ),
                      onDestroyed: () {
                        if (mounted) {
                          setState(() => _showPopup = false);
                        }
                      },
                      child: Material(
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Text('Declarative PopupWindow'),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => setState(() => _showPopup = false),
                                child: const Text('Dismiss'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : null,
              child: OutlinedButton(
                key: _popupButtonKey,
                onPressed: () {
                  setState(() {
                    if (!_showPopup) {
                      _popupAnchorRect = _measureRect(_popupButtonKey);
                    }
                    _showPopup = !_showPopup;
                  });
                },
                child: Text(_showPopup ? 'Hide Popup' : 'Show Popup'),
              ),
            ),
            ViewAnchor(
              view: _showTooltip
                  ? TooltipWindow(
                      anchorRect: _tooltipAnchorRect,
                      positioner: const WindowPositioner(
                        parentAnchor: WindowPositionerAnchor.bottom,
                        childAnchor: WindowPositionerAnchor.top,
                      ),
                      onDestroyed: () {
                        if (mounted) {
                          setState(() => _showTooltip = false);
                        }
                      },
                      child: const Material(
                        color: Colors.black87,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Text(
                            'Declarative TooltipWindow',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    )
                  : null,
              child: MouseRegion(
                key: _tooltipButtonKey,
                onEnter: (_) => setState(() {
                  _tooltipAnchorRect = _measureRect(_tooltipButtonKey);
                  _showTooltip = true;
                }),
                onExit: (_) => setState(() => _showTooltip = false),
                child: const Chip(label: Text('Hover for Tooltip')),
              ),
            ),
            const SizedBox(height: 12),
            // TODO(justinmc): What if I just stick a RegularWindow somewhere... regular? You can do it, but it has to be inside of a ViewCollection. Kind of special, but it's the same way that Window works. In fact, the widgets like RegularWindow just wrap a Window.
            /*
            ViewCollection(
              views: [
                RegularWindow(
                  key: const ValueKey<String>('justins free window'),
                  size: const Size(500, 400),
                  title: 'justins werid window',
                  isMaximized: false,
                  //onCloseRequested: () => _closeDocument(doc),
                  child: MaterialApp(
                    home: Scaffold(
                      appBar: AppBar(title: const Text('justins weird window')),
                      body: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const Text('justins weird window'),
                            /*
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => _closeDocument(doc),
                          child: const Text('Close Window'),
                        ),
                        */
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            */
          ],
        ),
      ),
    );
  }
}

/*
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:material_ui/material_ui.dart';

import 'app/main_window.dart';
import 'app/models.dart';

class MainControllerWindowDelegate with WindowControllerDelegate {
  @override
  void onWindowDestroyed() {
    super.onWindowDestroyed();
    ServicesBinding.instance.exitApplication(AppExitType.required);
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runWidget(const MultiWindowApp());
}

class MultiWindowApp extends StatefulWidget {
  const MultiWindowApp({super.key});

  @override
  State<MultiWindowApp> createState() => _MultiWindowAppState();
}

class _MultiWindowAppState extends State<MultiWindowApp> {
  final WindowController controller = WindowController(
    size: const Size(800, 600),
    title: 'Multi-Window Reference Application',
    delegate: MainControllerWindowDelegate(),
  );
  final WindowSettings settings = WindowSettings();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WindowSettingsAccessor(
      windowSettings: settings,
      child: WindowManager(
        initialWindows: [
          WindowEntry(
            controller: controller,
            builder: (context) => MaterialApp(home: MainWindow(controller: controller)),
          ),
        ],
      ),
    );
  }
}
*/
