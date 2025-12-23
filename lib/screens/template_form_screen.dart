import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/template.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';

class TemplateFormScreen extends ConsumerStatefulWidget {
  final Template? template;

  const TemplateFormScreen({super.key, this.template});

  @override
  ConsumerState<TemplateFormScreen> createState() => _TemplateFormScreenState();
}

class _TemplateFormScreenState extends ConsumerState<TemplateFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _bodyController;
  late TextEditingController _footerController;
  late TextEditingController _buttonsController;
  String _selectedType = 'text';

  bool get isEditing => widget.template != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.template?.name ?? '');
    _bodyController = TextEditingController(text: widget.template?.body ?? '');
    _footerController = TextEditingController(
      text: widget.template?.footer ?? '',
    );
    _buttonsController = TextEditingController(
      text: widget.template?.buttons?.join(', ') ?? '',
    );
    _selectedType = widget.template?.type ?? 'text';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bodyController.dispose();
    _footerController.dispose();
    _buttonsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Template' : 'Create Template'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: AppTheme.failedRed,
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Info banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryGreen.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.tealGreen, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Templates must be approved by Meta before they can be used. Use {{1}}, {{2}}, etc. for variables.',
                      style: TextStyle(color: AppTheme.tealGreen, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Template name
            Text(
              'Template Name',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'e.g., order_confirmation',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a template name';
                }
                if (value.contains(' ')) {
                  return 'Use underscores instead of spaces';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Template type
            Text(
              'Template Type',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _TypeSelector(
                    label: 'Text',
                    icon: Icons.text_fields,
                    isSelected: _selectedType == 'text',
                    onTap: () => setState(() => _selectedType = 'text'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TypeSelector(
                    label: 'Media',
                    icon: Icons.image_outlined,
                    isSelected: _selectedType == 'media',
                    onTap: () => setState(() => _selectedType = 'media'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TypeSelector(
                    label: 'Interactive',
                    icon: Icons.touch_app_outlined,
                    isSelected: _selectedType == 'interactive',
                    onTap: () => setState(() => _selectedType = 'interactive'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Template body
            Text('Message Body', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextFormField(
              controller: _bodyController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Hi {{1}}! Your order #{{2}} is confirmed...',
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter the message body';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            _VariableHelper(
              onInsert: (variable) {
                final text = _bodyController.text;
                final selection = _bodyController.selection;
                final newText = text.replaceRange(
                  selection.start,
                  selection.end,
                  variable,
                );
                _bodyController.text = newText;
                _bodyController.selection = TextSelection.collapsed(
                  offset: selection.start + variable.length,
                );
              },
            ),
            const SizedBox(height: 20),

            // Footer (optional)
            Text(
              'Footer (Optional)',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _footerController,
              decoration: const InputDecoration(
                hintText: 'e.g., Reply STOP to unsubscribe',
              ),
            ),
            const SizedBox(height: 20),

            // Buttons (optional)
            Text(
              'Buttons (Optional)',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _buttonsController,
              decoration: const InputDecoration(
                hintText: 'Button 1, Button 2, Button 3',
                helperText: 'Separate multiple buttons with commas',
              ),
            ),
            const SizedBox(height: 32),

            // Preview section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF252525) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.preview_outlined,
                        size: 18,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Preview',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _bodyController.text.isEmpty
                              ? 'Your message preview will appear here...'
                              : _bodyController.text,
                          style: const TextStyle(
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                        if (_footerController.text.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            _footerController.text,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_buttonsController.text.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _buttonsController.text
                          .split(',')
                          .map((btn) => btn.trim())
                          .where((btn) => btn.isNotEmpty)
                          .map(
                            (btn) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppTheme.primaryGreen,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                btn,
                                style: TextStyle(
                                  color: AppTheme.primaryGreen,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Submit button
            ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                isEditing ? 'Update Template' : 'Submit for Approval',
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final buttons = _buttonsController.text.isNotEmpty
          ? _buttonsController.text
                .split(',')
                .map((b) => b.trim())
                .where((b) => b.isNotEmpty)
                .toList()
          : null;

      final template = Template(
        id: isEditing
            ? widget.template!.id
            : 'tpl_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.toLowerCase().replaceAll(' ', '_'),
        type: _selectedType,
        status: isEditing ? widget.template!.status : 'pending',
        body: _bodyController.text,
        footer: _footerController.text.isNotEmpty
            ? _footerController.text
            : null,
        buttons: buttons,
        merchantId: 'merchant_001',
        createdBy: 'Merchant',
        createdAt: isEditing ? widget.template!.createdAt : DateTime.now(),
        lastUsed: isEditing ? widget.template!.lastUsed : null,
      );

      if (isEditing) {
        ref.read(templatesProvider.notifier).updateTemplate(template);
      } else {
        ref.read(templatesProvider.notifier).addTemplate(template);
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Template updated successfully'
                : 'Template submitted for approval',
          ),
        ),
      );
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Template'),
        content: const Text('Are you sure you want to delete this template?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(templatesProvider.notifier)
                  .deleteTemplate(widget.template!.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Template deleted')));
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.failedRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _TypeSelector extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeSelector({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryGreen.withOpacity(0.15)
              : isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryGreen : Colors.grey,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? AppTheme.primaryGreen
                    : isDark
                    ? Colors.white70
                    : Colors.black87,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VariableHelper extends StatelessWidget {
  final Function(String) onInsert;

  const _VariableHelper({required this.onInsert});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Text(
            'Insert: ',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(width: 8),
          for (int i = 1; i <= 5; i++) ...[
            GestureDetector(
              onTap: () => onInsert('{{$i}}'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '{{$i}}',
                  style: TextStyle(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
