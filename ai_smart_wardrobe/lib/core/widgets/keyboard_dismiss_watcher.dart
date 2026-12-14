import 'package:flutter/widgets.dart';

/// When the system closes the keyboard (Android Back / hide-keyboard key),
/// Flutter keeps the text field focused. The field then sits half-open:
/// the cursor blinks, Android still treats the keyboard as up, and the next
/// tap near the bottom of the screen brings the keyboard back instead of
/// reaching the button there. Clearing focus as soon as the keyboard is gone
/// keeps the app and the keyboard in agreement.
class KeyboardDismissWatcher extends StatefulWidget {
  const KeyboardDismissWatcher({super.key, required this.child});

  final Widget child;

  @override
  State<KeyboardDismissWatcher> createState() => _KeyboardDismissWatcherState();
}

class _KeyboardDismissWatcherState extends State<KeyboardDismissWatcher>
    with WidgetsBindingObserver {
  double _lastInset = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return;
    final inset = views.first.viewInsets.bottom;
    if (_lastInset > 0 && inset == 0) {
      final focus = FocusManager.instance.primaryFocus;
      // Only text fields; leave other focus (buttons, chips) alone.
      final inTextField =
          focus?.context?.findAncestorStateOfType<EditableTextState>() != null;
      if (inTextField) focus!.unfocus();
    }
    _lastInset = inset;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
