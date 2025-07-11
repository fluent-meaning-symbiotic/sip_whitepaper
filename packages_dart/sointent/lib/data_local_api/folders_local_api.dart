import 'package:shared_preferences/shared_preferences.dart';

class FoldersLocalApi {
  FoldersLocalApi();

  static const _foldersKey = 'folders';
  static const _bookmarksKey = 'bookmarks';

  Future<List<String>> getRecentPaths() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_foldersKey) ?? [];
  }

  Future<void> savePath(
    final String path, {
    final String? macOSBookmark,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final folders = await getRecentPaths();
    if (!folders.contains(path)) {
      folders.insert(0, path);
      // Keep only 10 most recent
      if (folders.length > 10) folders.removeLast();
      await prefs.setStringList(_foldersKey, folders);
    }

    if (macOSBookmark != null) {
      final bookmarks = await _getBookmarks();
      bookmarks[path] = macOSBookmark;
      await _saveBookmarks(bookmarks);
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_foldersKey);
    await prefs.remove(_bookmarksKey);
  }

  Future<Map<String, String>> _getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final folders = await getRecentPaths();
    final bookmarks = prefs.getStringList(_bookmarksKey) ?? [];
    final map = <String, String>{};
    for (var i = 0; i < folders.length; i++) {
      if (i < bookmarks.length && bookmarks[i].isNotEmpty) {
        map[folders[i]] = bookmarks[i];
      }
    }
    return map;
  }

  Future<void> _saveBookmarks(final Map<String, String> bookmarks) async {
    final prefs = await SharedPreferences.getInstance();
    final folders = await getRecentPaths();
    final newBookmarks = List.generate(
      folders.length,
      (final i) => bookmarks[folders[i]] ?? '',
      growable: false,
    );
    await prefs.setStringList(_bookmarksKey, newBookmarks);
  }
}
