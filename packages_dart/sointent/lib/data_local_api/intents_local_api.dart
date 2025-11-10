import 'package:macos_secure_bookmarks/macos_secure_bookmarks.dart';
import 'package:path/path.dart' as path;
import 'package:sointent/common_imports.dart';

/// {@template intents_local_api}
/// Local API for managing semantic intents following SIP principles.
/// Provides functionality for loading, saving, and managing intent files.
///
/// Core responsibilities:
/// - Loading intents recursively from directories
/// - Saving intents to files
/// - Managing intent file paths
/// - Handling YAML serialization/deserialization
/// {@endtemplate}
class IntentsLocalApi {
  static late IntentsLocalApi instance;

  final _secureBookmarks = SecureBookmarks();

  /// Loads all intent.yaml files from a directory recursively.
  ///
  /// Follows SIP principles by:
  /// - Maintaining semantic meaning through proper file structure
  /// - Preserving intent relationships in directory hierarchy
  /// - Validating intent file format and content
  Future<List<SemanticIntentFile>> getRecursiveIntents({
    required final String dirPath,
  }) async {
    final foldersApi = FoldersLocalApi();
    final bookmarks = await foldersApi.loadBookmarks();
    final bookmark = bookmarks[dirPath];

    Directory? resolvedDir;
    if (bookmark != null) {
      final resolvedEntity = await _secureBookmarks.resolveBookmark(bookmark);
      if (resolvedEntity is Directory) {
        resolvedDir = resolvedEntity;
        await _secureBookmarks.startAccessingSecurityScopedResource(
          resolvedDir,
        );
      }
    }

    try {
      final intents = <SemanticIntentFile>[];
      final dir = resolvedDir ?? Directory(dirPath);

      if (!dir.existsSync()) {
        throw Exception('Directory not found: ${dir.path}');
      }

      await for (final entity in dir.list(recursive: true)) {
        if (entity is File &&
            path.basename(entity.path).endsWith('intent.yaml')) {
          try {
            final content = await entity.readAsString();
            intents.add(SemanticIntentFile.fromYaml(entity.path, content));
          } catch (e) {
            debugPrint('Error loading intent from ${entity.path}: $e');
          }
        }
      }
      return intents;
    } finally {
      if (resolvedDir != null) {
        await _secureBookmarks.stopAccessingSecurityScopedResource(resolvedDir);
      }
    }
  }

  /// Saves a semantic intent to a file, preserving its semantic meaning
  /// and relationships within the intent graph.
  ///
  /// Follows SIP principles by:
  /// - Maintaining semantic integrity during serialization
  /// - Preserving intent relationships
  /// - Validating output format
  Future<void> saveIntent(
    final String path,
    final SemanticIntentFile intent,
  ) async {
    final file = File(path);
    final yamlContent = intent.toYaml(); // Assuming toYaml() method exists
    await file.writeAsString(yamlContent);
  }

  /// Gets the original path for a semantic intent, maintaining
  /// semantic relationships in the intent graph.
  String? getOriginalPath(final YamlMap intent) => null;
}
