import 'package:flutter/material.dart';
import 'package:nekopaws/core/database/bookmark_database.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';

// ============================================================
// BookmarkScreen — Daftar laporan kucing liar yang di-bookmark
// Data disimpan secara lokal menggunakan SQLite (sqflite)
// ============================================================

class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  List<BookmarkedReport> _bookmarks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() => _isLoading = true);
    final list = await BookmarkDatabase.instance.getAllBookmarks();
    if (mounted) {
      setState(() {
        _bookmarks = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _removeBookmark(String id) async {
    await BookmarkDatabase.instance.removeBookmark(id);
    await _loadBookmarks();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bookmark dihapus.')),
      );
    }
  }

  String _conditionIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'sehat':
        return '🟢';
      case 'sakit':
        return '🔴';
      case 'terluka':
        return '🟡';
      case 'butuh induk':
        return '🟠';
      default:
        return '⚪';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Bookmark Laporan', style: AppTextStyles.headlineLgMobile),
        backgroundColor: Theme.of(context).colorScheme.surface,
        centerTitle: true,
        elevation: 0,
        actions: [
          if (_bookmarks.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: AppColors.primary),
              tooltip: 'Hapus semua',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Hapus Semua Bookmark?'),
                    content: const Text('Semua laporan yang di-bookmark akan dihapus dari perangkat ini.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await BookmarkDatabase.instance.clearAll();
                  _loadBookmarks();
                }
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _bookmarks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bookmark_border, size: 72, color: AppColors.outlineVariant),
                      const SizedBox(height: 16),
                      Text('Belum ada bookmark', style: AppTextStyles.titleMd),
                      const SizedBox(height: 8),
                      Text(
                        'Bookmark laporan kucing liar dari tab Komunitas\nuntuk menyimpannya di sini.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMd.copyWith(color: context.onSurfaceVariantColor),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadBookmarks,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _bookmarks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final bookmark = _bookmarks[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.outlineVariant),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryContainer.withValues(alpha: 0.2),
                            child: Text(
                              _conditionIcon(bookmark.condition),
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          title: Text(
                            bookmark.condition,
                            style: AppTextStyles.titleMd,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                bookmark.notes,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyMd,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                bookmark.createdAt.length > 10
                                    ? bookmark.createdAt.substring(0, 10)
                                    : bookmark.createdAt,
                                style: AppTextStyles.labelSm,
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.bookmark_remove, color: AppColors.primary),
                            onPressed: () => _removeBookmark(bookmark.id),
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
