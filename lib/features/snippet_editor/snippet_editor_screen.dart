import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SnippetEditorScreen extends StatefulWidget {
  const SnippetEditorScreen({super.key});

  @override
  State<SnippetEditorScreen> createState() => _SnippetEditorScreenState();
}

class _SnippetEditorScreenState extends State<SnippetEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _codeController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedLanguage = 'Dart';
  bool _isLoading = false;

  final List<String> _languages = ['Dart', 'Python', 'JavaScript', 'C++', 'HTML/CSS'];

  Future<void> _saveSnippet() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final supabase = Supabase.instance.client;
    final userId = supabase.auth.currentSession?.user.id;

    try {
      await supabase.from('snippets').insert({
        'user_id': userId,
        'title': _titleController.text.trim(),
        'code_content': _codeController.text.trim(),
        'language': _selectedLanguage,
        'description': _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Snippet committed securely to Vault!')),
        );
      }
    } catch (error) {
      print("Supabase Insertion Error: $error"); 
      ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Failed to publish snippet context.'), backgroundColor: Colors.redAccent),
      );
    }finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Snippet'),
        backgroundColor: const Color(0xFF0F172A),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Snippet Title',
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedLanguage,
                items: _languages.map((lang) {
                  return DropdownMenuItem(value: lang, child: Text(lang));
                }).toList(),
                onChanged: (val) => setState(() => _selectedLanguage = val!),
                decoration: InputDecoration(
                  labelText: 'Target Language',
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Brief Description (Optional)',
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _codeController,
                maxLines: 12,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 14, color: Color(0xFF38BDF8)),
                decoration: InputDecoration(
                  labelText: 'Source Code block',
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Code payload block cannot be empty' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveSnippet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981), // Green Commit color
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Commit Snippet to Vault', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}