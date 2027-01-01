import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../services/services.dart';
import '../../state/app_state.dart';

/// The owner's view of every order. Talks to [BusinessService]; the screens
/// only talk to this.
class BusinessDesk extends ChangeNotifier {
  BusinessDesk(this._service) {
    _sub = _service.changes().listen((_) => load());
    load();
  }

  final BusinessService _service;
  late final StreamSubscription<void> _sub;
  bool _disposed = false;

  LoadStatus status = LoadStatus.loading;
  bool offline = false;
  List<Order> orders = const [];
  final Set<String> _moving = {};
  bool isMoving(Order o) => _moving.contains(o.rowId);

  int count(OrderStage stage) => orders.where((o) => o.stage == stage).length;
  Order? byRow(String rowId) => orders.where((o) => o.rowId == rowId).firstOrNull;

  Future<void> load() async {
    if (status == LoadStatus.error) {
      status = LoadStatus.loading;
      _tell();
    }
    try {
      orders = await _service.all();
      status = LoadStatus.ready;
      offline = false;
    } on AraFailure catch (f) {
      offline = f.problem == AraProblem.offline;
      if (status != LoadStatus.ready) status = LoadStatus.error;
    }
    _tell();
  }

  /// Moves an order to its next stage. Returns a message to show if it fails.
  Future<String?> advance(Order o) async {
    final row = o.rowId!;
    if (o.stage == OrderStage.delivered || !_moving.add(row)) return null;
    _tell();
    try {
      await _service.moveTo(row, OrderStage.values[o.stage.index + 1]);
      return null;
    } on AraFailure catch (f) {
      return f.message;
    } finally {
      await load();
      _moving.remove(row);
      _tell();
    }
  }

  void _tell() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sub.cancel();
    super.dispose();
  }
}
