import 'package:flutter/material.dart';

import '../models/admin_deployment.dart';

class AddDeploymentDialog extends StatefulWidget {
  const AddDeploymentDialog({super.key});

  @override
  State<AddDeploymentDialog> createState() => _AddDeploymentDialogState();
}

class _AddDeploymentDialogState extends State<AddDeploymentDialog> {
  final _companyController = TextEditingController();
  final _internCountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _companyController.dispose();
    _internCountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      AdminDeployment(
        company: _companyController.text.trim(),
        interns: int.parse(_internCountController.text),
        status: 'Pending',
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add Deployment'),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _companyController,
              decoration: const InputDecoration(labelText: 'Host company'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a company name.'
                  : null,
            ),
            TextFormField(
              controller: _internCountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Number of interns',
              ),
              validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 0
                  ? 'Enter a positive whole number.'
                  : null,
            ),
            const SizedBox(height: 16),
            const Text(
              'This preview keeps new deployments for this session.',
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Add')),
    ],
  );
}
