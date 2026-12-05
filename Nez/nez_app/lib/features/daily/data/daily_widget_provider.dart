import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/data/auth_provider.dart';
import 'daily_widget_models.dart';
import 'daily_templates.dart';

class DashboardWidgetNotifier extends StateNotifier<List<DashboardWidget>> {
  final int? userId;

  DashboardWidgetNotifier({this.userId}) : super([]) {
    _loadWidgets();
  }

  String get _storageKey => userId != null 
      ? 'nez_dashboard_active_widgets_user_$userId'
      : 'nez_dashboard_active_widgets_v2';

  Future<void> _loadWidgets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List list = jsonDecode(jsonString);
        final loaded = list.map((item) => DashboardWidget.fromJson(Map<String, dynamic>.from(item))).toList();
        state = loaded;
        return;
      }
    } catch (_) {}
  }

  Future<void> _saveWidgets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = state.map((w) => w.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(list));
    } catch (_) {}
  }

  void addWidget(WidgetType type) {
    final meta = WidgetMeta.find(type);
    final newWidget = DashboardWidget(
      id: 'widget_${type.name}_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      title: meta.title,
      order: state.length,
    );
    state = [...state, newWidget];
    _saveWidgets();
  }

  void removeWidget(String widgetId) {
    state = state.where((w) => w.id != widgetId).toList();
    _saveWidgets();
  }

  void toggleWidget(String widgetId) {
    state = [
      for (final w in state)
        if (w.id == widgetId) w.copyWith(isEnabled: !w.isEnabled) else w,
    ];
    _saveWidgets();
  }

  void reorderWidgets(int oldIndex, int newIndex) {
    var targetIndex = newIndex;
    if (oldIndex < targetIndex) {
      targetIndex -= 1;
    }
    final items = List<DashboardWidget>.from(state);
    final item = items.removeAt(oldIndex);
    items.insert(targetIndex, item);

    // Update order indexes
    state = [
      for (int i = 0; i < items.length; i++) items[i].copyWith(order: i),
    ];
    _saveWidgets();
  }

  void updateWidgetSettings(String widgetId, Map<String, dynamic> newSettings) {
    state = [
      for (final w in state)
        if (w.id == widgetId) w.copyWith(settings: {...w.settings, ...newSettings}) else w,
    ];
    _saveWidgets();
  }

  void clearWidgets() {
    state = [];
    _saveWidgets();
  }

  void applyTemplate(DashboardTemplate template) {
    final List<DashboardWidget> newDashboard = [];
    for (int i = 0; i < template.widgetTypes.length; i++) {
      final type = template.widgetTypes[i];
      final meta = WidgetMeta.find(type);
      newDashboard.add(
        DashboardWidget(
          id: 'widget_${type.name}_${i}_${DateTime.now().millisecondsSinceEpoch}',
          type: type,
          title: meta.title,
          order: i,
        ),
      );
    }
    state = newDashboard;
    _saveWidgets();
  }
}

final dashboardWidgetProvider = StateNotifierProvider<DashboardWidgetNotifier, List<DashboardWidget>>((ref) {
  final authState = ref.watch(authProvider);
  return DashboardWidgetNotifier(userId: authState.userId);
});
