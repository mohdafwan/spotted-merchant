import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/message_tile.dart';

class MessageLogsScreen extends ConsumerStatefulWidget {
  const MessageLogsScreen({super.key});

  @override
  ConsumerState<MessageLogsScreen> createState() => _MessageLogsScreenState();
}

class _MessageLogsScreenState extends ConsumerState<MessageLogsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(filteredMessageLogsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Message Logs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () {
              _showExportDialog(context);
            },
            tooltip: 'Export',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Search field
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by name or phone...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(messageFilterProvider.notifier)
                                  .state = ref
                                  .read(messageFilterProvider)
                                  .copyWith(searchQuery: '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    ref.read(messageFilterProvider.notifier).state = ref
                        .read(messageFilterProvider)
                        .copyWith(searchQuery: value);
                  },
                ),
                const SizedBox(height: 12),
                // Status filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        isSelected: _selectedStatus == null,
                        onTap: () {
                          setState(() => _selectedStatus = null);
                          ref.read(messageFilterProvider.notifier).state = ref
                              .read(messageFilterProvider)
                              .copyWith(status: '');
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Sent',
                        color: AppTheme.sentBlue,
                        isSelected: _selectedStatus == 'sent',
                        onTap: () {
                          setState(() => _selectedStatus = 'sent');
                          ref.read(messageFilterProvider.notifier).state = ref
                              .read(messageFilterProvider)
                              .copyWith(status: 'sent');
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Delivered',
                        color: AppTheme.deliveredCyan,
                        isSelected: _selectedStatus == 'delivered',
                        onTap: () {
                          setState(() => _selectedStatus = 'delivered');
                          ref.read(messageFilterProvider.notifier).state = ref
                              .read(messageFilterProvider)
                              .copyWith(status: 'delivered');
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Read',
                        color: AppTheme.readGreen,
                        isSelected: _selectedStatus == 'read',
                        onTap: () {
                          setState(() => _selectedStatus = 'read');
                          ref.read(messageFilterProvider.notifier).state = ref
                              .read(messageFilterProvider)
                              .copyWith(status: 'read');
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Failed',
                        color: AppTheme.failedRed,
                        isSelected: _selectedStatus == 'failed',
                        onTap: () {
                          setState(() => _selectedStatus = 'failed');
                          ref.read(messageFilterProvider.notifier).state = ref
                              .read(messageFilterProvider)
                              .copyWith(status: 'failed');
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Results count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Text(
                  '${logs.length} message${logs.length != 1 ? 's' : ''}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (_selectedStatus != null ||
                    _searchController.text.isNotEmpty)
                  TextButton.icon(
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _selectedStatus = null);
                      ref.read(messageFilterProvider.notifier).state =
                          MessageFilter();
                    },
                    icon: const Icon(Icons.clear_all, size: 18),
                    label: const Text('Clear filters'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primaryGreen,
                    ),
                  ),
              ],
            ),
          ),
          // Message list
          Expanded(
            child: logs.isEmpty
                ? _buildEmptyState(context)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      return MessageTile(
                        message: log,
                        onTap: () => _showMessageDetails(context, log),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No messages found',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  void _showMessageDetails(BuildContext context, message) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Message Details',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _DetailRow(label: 'Message ID', value: message.id),
            _DetailRow(label: 'Customer', value: message.customerName),
            _DetailRow(label: 'Phone', value: message.customerNumber),
            _DetailRow(label: 'Template', value: message.templateName),
            _DetailRow(label: 'Status', value: message.status.toUpperCase()),
            _DetailRow(label: 'Sent By', value: message.sentBy),
            if (message.errorCode != null)
              _DetailRow(
                label: 'Error',
                value: '${message.errorCode}: ${message.errorMessage}',
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Logs'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.file_present),
              title: const Text('Export as CSV'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Exporting to CSV...')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: const Text('Export as JSON'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Exporting to JSON...')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final Color? color;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppTheme.primaryGreen;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? chipColor
              : isDark
              ? const Color(0xFF252525)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? chipColor : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : isDark
                ? Colors.white70
                : Colors.black87,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
