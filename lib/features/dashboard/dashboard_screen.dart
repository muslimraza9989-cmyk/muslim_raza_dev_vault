import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../snippet_editor/snippet_editor_screen.dart';
import '../auth/logout_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _supabase = Supabase.instance.client;
  String _selectedLanguageFilter = 'All';

  Future<void> _signOut() async {
    await _supabase.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LogoutScreen()),
      );
    }
  }

  Future<void> _deleteSnippet(String id) async {
    await _supabase.from('snippets').delete().eq('id', id);
  }

  // 🛠️ NEW: Confirmation Dialog Logic
  void _showDeleteConfirmation(BuildContext context, String id, String title) {
    showDialog(
      context: context,
      barrierDismissible: false, // User must explicitly choose an action
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B), // Custom slate background
          title: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.orangeAccent[400],
              ),
              const SizedBox(width: 10),
              const Text(
                'Confirm Delete',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to permanently delete "$title" from your repository?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext), // Close dialog safely
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(dialogContext); // Close the active dialog overlay

                try {
                  await _deleteSnippet(id);

                  // 🛠️ NEW: Success notification broadcast
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Snippet "$title" removed from vault successfully.',
                        ),
                        backgroundColor: const Color(
                          0xFF10B981,
                        ), // Green success confirmation
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Failed to delete selected asset.'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = _supabase.auth.currentSession?.user.id;

    final Stream<List<Map<String, dynamic>>> _snippetStream = _supabase
        .from('snippets')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId ?? '')
        .order('created_at', ascending: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DevVault Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0F172A),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: _signOut,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildLanguageFilters(),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _snippetStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                final snippets = snapshot.data!.where((item) {
                  if (_selectedLanguageFilter == 'All') return true;
                  return item['language'].toString().toLowerCase() ==
                      _selectedLanguageFilter.toLowerCase();
                }).toList();

                if (snippets.isEmpty) {
                  return const Center(
                    child: Text('No snippets found for this filter.'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: snippets.length,
                  itemBuilder: (context, index) {
                    final item = snippets[index];
                    return _buildSnippetCard(item);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6366F1),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SnippetEditorScreen()),
        ),
      ),
    );
  }

  Widget _buildLanguageFilters() {
    final languages = [
      'All',
      'Dart',
      'Python',
      'JavaScript',
      'C++',
      'HTML/CSS',
    ];
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: languages.length,
        itemBuilder: (context, index) {
          final lang = languages[index];
          final isSelected = _selectedLanguageFilter == lang;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(lang),
              selected: isSelected,
              selectedColor: const Color(0xFF6366F1),
              onSelected: (bool selected) {
                setState(() => _selectedLanguageFilter = lang);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildSnippetCard(Map<String, dynamic> item) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item['title'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF334155),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item['language'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF818CF8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (item['description'] != null)
              Text(
                item['description'],
                style: TextStyle(color: Colors.grey[400], fontSize: 14),
              ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item['code_content'],
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: Color(0xFF38BDF8),
                  fontSize: 13,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.copy_rounded, color: Colors.blueGrey),
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: item['code_content']),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied to clipboard!')),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  ),
                  // 🛠️ Hooked up to the new confirmation interceptor
                  onPressed: () => _showDeleteConfirmation(
                    context,
                    item['id'],
                    item['title'],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.code_off_rounded, size: 64, color: Colors.grey[600]),
          const SizedBox(height: 16),
          const Text(
            'Your Code Vault is Empty',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to save your first code asset.',
            style: TextStyle(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}
