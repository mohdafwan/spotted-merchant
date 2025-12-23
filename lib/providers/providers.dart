import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/mock_data.dart';
import '../models/template.dart';
import '../models/message_log.dart';

/// Provider for templates list
final templatesProvider =
    StateNotifierProvider<TemplatesNotifier, List<Template>>((ref) {
      return TemplatesNotifier();
    });

class TemplatesNotifier extends StateNotifier<List<Template>> {
  TemplatesNotifier() : super(MockData.templates);

  void addTemplate(Template template) {
    state = [...state, template];
  }

  void updateTemplate(Template template) {
    state = [
      for (final t in state)
        if (t.id == template.id) template else t,
    ];
  }

  void deleteTemplate(String id) {
    state = state.where((t) => t.id != id).toList();
  }

  List<Template> getApprovedTemplates() {
    return state.where((t) => t.status == 'approved').toList();
  }
}

/// Provider for message logs
final messageLogsProvider =
    StateNotifierProvider<MessageLogsNotifier, List<MessageLog>>((ref) {
      return MessageLogsNotifier();
    });

class MessageLogsNotifier extends StateNotifier<List<MessageLog>> {
  MessageLogsNotifier() : super(MockData.messageLogs);

  void addLog(MessageLog log) {
    state = [log, ...state];
  }

  List<MessageLog> filterByStatus(String status) {
    return state.where((l) => l.status == status).toList();
  }

  List<MessageLog> filterByTemplate(String templateName) {
    return state.where((l) => l.templateName == templateName).toList();
  }

  List<MessageLog> search(String query) {
    final lowerQuery = query.toLowerCase();
    return state
        .where(
          (l) =>
              l.customerName.toLowerCase().contains(lowerQuery) ||
              l.customerNumber.contains(query) ||
              l.templateName.toLowerCase().contains(lowerQuery),
        )
        .toList();
  }
}

/// Provider for dashboard statistics
final dashboardStatsProvider = Provider<Map<String, int>>((ref) {
  final logs = ref.watch(messageLogsProvider);
  return {
    'total': logs.length,
    'sent': logs.where((l) => l.status == 'sent').length,
    'delivered': logs.where((l) => l.status == 'delivered').length,
    'read': logs.where((l) => l.status == 'read').length,
    'failed': logs.where((l) => l.status == 'failed').length,
  };
});

/// Provider for message volume chart data
final messageVolumeProvider = Provider<List<Map<String, dynamic>>>((ref) {
  return MockData.messageVolumeData;
});

/// Provider for filter state
final messageFilterProvider = StateProvider<MessageFilter>((ref) {
  return MessageFilter();
});

class MessageFilter {
  final String? status;
  final String? templateName;
  final String searchQuery;
  final DateTime? startDate;
  final DateTime? endDate;

  MessageFilter({
    this.status,
    this.templateName,
    this.searchQuery = '',
    this.startDate,
    this.endDate,
  });

  MessageFilter copyWith({
    String? status,
    String? templateName,
    String? searchQuery,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return MessageFilter(
      status: status ?? this.status,
      templateName: templateName ?? this.templateName,
      searchQuery: searchQuery ?? this.searchQuery,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  MessageFilter reset() {
    return MessageFilter();
  }
}

/// Filtered message logs provider
final filteredMessageLogsProvider = Provider<List<MessageLog>>((ref) {
  final logs = ref.watch(messageLogsProvider);
  final filter = ref.watch(messageFilterProvider);

  var filtered = logs;

  if (filter.status != null && filter.status!.isNotEmpty) {
    filtered = filtered.where((l) => l.status == filter.status).toList();
  }

  if (filter.templateName != null && filter.templateName!.isNotEmpty) {
    filtered = filtered
        .where((l) => l.templateName == filter.templateName)
        .toList();
  }

  if (filter.searchQuery.isNotEmpty) {
    final query = filter.searchQuery.toLowerCase();
    filtered = filtered
        .where(
          (l) =>
              l.customerName.toLowerCase().contains(query) ||
              l.customerNumber.contains(filter.searchQuery),
        )
        .toList();
  }

  if (filter.startDate != null) {
    filtered = filtered
        .where((l) => l.timestamp.isAfter(filter.startDate!))
        .toList();
  }

  if (filter.endDate != null) {
    filtered = filtered
        .where((l) => l.timestamp.isBefore(filter.endDate!))
        .toList();
  }

  return filtered;
});

/// Selected template for sending message
final selectedTemplateProvider = StateProvider<Template?>((ref) => null);
