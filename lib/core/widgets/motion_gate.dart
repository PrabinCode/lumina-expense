import 'package:flutter/widgets.dart';

/// Holds an animation back until the user can actually see it.
///
/// Data often changes while a widget is hidden: behind the add-transaction
/// sheet, or in a bottom-nav tab that is not selected. Widgets using this mixin
/// keep their old state until [motionReady] turns true, then animate.
///
/// Read it from `didChangeDependencies` or `build`, so that the widget is
/// notified when its tab or route becomes visible again.
mixin MotionGate<T extends StatefulWidget> on State<T> {
  bool get motionReady {
    // Read both every time so both stay registered as dependencies.
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    final routeIsCurrent = ModalRoute.isCurrentOf(context) ?? true;
    return tickerEnabled && routeIsCurrent;
  }
}
