import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/template.dart';
import '../models/message_log.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';

class SendMessageScreen extends ConsumerStatefulWidget {
  const SendMessageScreen({super.key});

  @override
  ConsumerState<SendMessageScreen> createState() => _SendMessageScreenState();
}

class _SendMessageScreenState extends ConsumerState<SendMessageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _customerNameController = TextEditingController();
  final List<TextEditingController> _variableControllers = [];
  Template? _selectedTemplate;

  @override
  void initState() {
    super.initState();
    // Check if a template was pre-selected
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final preSelected = ref.read(selectedTemplateProvider);
      if (preSelected != null) {
        setState(() {
          _selectedTemplate = preSelected;
          _initVariableControllers();
        });
        ref.read(selectedTemplateProvider.notifier).state = null;
      }
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _customerNameController.dispose();
    for (var controller in _variableControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initVariableControllers() {
    for (var controller in _variableControllers) {
      controller.dispose();
    }
    _variableControllers.clear();

    if (_selectedTemplate != null) {
      for (int i = 0; i < _selectedTemplate!.variableCount; i++) {
        _variableControllers.add(TextEditingController());
      }
    }
  }

  String _getPreviewText() {
    if (_selectedTemplate == null) return '';

    String preview = _selectedTemplate!.body;
    for (int i = 0; i < _variableControllers.length; i++) {
      final value = _variableControllers[i].text.isEmpty
          ? '{{${i + 1}}}'
          : _variableControllers[i].text;
      preview = preview.replaceAll('{{${i + 1}}}', value);
    }
    return preview;
  }

  @override
  Widget build(BuildContext context) {
    final templates = ref.watch(templatesProvider);
    final approvedTemplates = templates
        .where((t) => t.status == 'approved')
        .toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Send Message')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Recipient info section
            _SectionHeader(title: 'Recipient', icon: Icons.person_outline),
            const SizedBox(height: 12),
            TextFormField(
              controller: _customerNameController,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                hintText: 'Enter customer name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter customer name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: '+91 98765 43210',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter phone number';
                }
                if (value.length < 10) {
                  return 'Please enter a valid phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Template selection
            _SectionHeader(title: 'Template', icon: Icons.description_outlined),
            const SizedBox(height: 12),
            if (approvedTemplates.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.pendingOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.pendingOrange.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_outlined,
                      color: AppTheme.pendingOrange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No approved templates available. Please create and get templates approved first.',
                        style: TextStyle(color: AppTheme.pendingOrange),
                      ),
                    ),
                  ],
                ),
              )
            else
              DropdownButtonFormField<Template>(
                value: _selectedTemplate,
                decoration: const InputDecoration(
                  hintText: 'Select a template',
                  prefixIcon: Icon(Icons.article_outlined),
                ),
                items: approvedTemplates.map((template) {
                  return DropdownMenuItem<Template>(
                    value: template,
                    child: Text(
                      template.name.replaceAll('_', ' ').toUpperCase(),
                      style: const TextStyle(fontSize: 14),
                    ),
                  );
                }).toList(),
                onChanged: (Template? value) {
                  setState(() {
                    _selectedTemplate = value;
                    _initVariableControllers();
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a template';
                  }
                  return null;
                },
              ),
            const SizedBox(height: 24),

            // Variable inputs
            if (_selectedTemplate != null &&
                _selectedTemplate!.variableCount > 0) ...[
              _SectionHeader(
                title: 'Variables (${_selectedTemplate!.variableCount})',
                icon: Icons.code,
              ),
              const SizedBox(height: 12),
              ...List.generate(_selectedTemplate!.variableCount, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _variableControllers[index],
                    decoration: InputDecoration(
                      labelText: 'Variable {{${index + 1}}}',
                      hintText: 'Enter value for {{${index + 1}}}',
                      prefixIcon: const Icon(Icons.edit_outlined),
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter value for {{${index + 1}}}';
                      }
                      return null;
                    },
                  ),
                );
              }),
              const SizedBox(height: 24),
            ],

            // Message preview
            if (_selectedTemplate != null) ...[
              _SectionHeader(title: 'Preview', icon: Icons.preview_outlined),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF252525)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // WhatsApp-like message bubble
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
                            _getPreviewText(),
                            style: const TextStyle(
                              color: Colors.black87,
                              height: 1.4,
                            ),
                          ),
                          if (_selectedTemplate!.footer != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _selectedTemplate!.footer!,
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
                    if (_selectedTemplate!.buttons != null &&
                        _selectedTemplate!.buttons!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _selectedTemplate!.buttons!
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
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'To: ${_phoneController.text.isEmpty ? "..." : _phoneController.text}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],

            // Send button
            ElevatedButton.icon(
              onPressed: approvedTemplates.isEmpty ? null : _sendMessage,
              icon: const Icon(Icons.send),
              label: const Text('Send Message'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 16),

            // Test message info
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'This is a demo. In production, messages will be sent via Meta WhatsApp Business API.',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    if (_formKey.currentState!.validate()) {
      // Show sending dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text('Sending message...'),
            ],
          ),
        ),
      );

      // Simulate API call
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context); // Close dialog

        // Add to message logs
        final newLog = MessageLog(
          id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
          merchantId: 'merchant_001',
          customerNumber: _phoneController.text,
          customerName: _customerNameController.text,
          templateName: _selectedTemplate!.name,
          status: 'sent',
          timestamp: DateTime.now(),
          sentBy: 'Merchant',
        );

        ref.read(messageLogsProvider.notifier).addLog(newLog);

        // Show success
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Message sent to ${_customerNameController.text}',
                  ),
                ),
              ],
            ),
            backgroundColor: AppTheme.readGreen,
          ),
        );

        // Reset form
        setState(() {
          _phoneController.clear();
          _customerNameController.clear();
          _selectedTemplate = null;
          for (var controller in _variableControllers) {
            controller.dispose();
          }
          _variableControllers.clear();
        });
      });
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryGreen),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
