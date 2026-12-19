import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/draft_listing_model.dart';

class LocalDraftRepository {
  LocalDraftRepository({this.databaseName = defaultDatabaseName});

  static const String defaultDatabaseName = 'harmoni_market.db';
  static const String tableName = 'draft_listings';
  static const int _databaseVersion = 1;

  final String databaseName;
  Database? _database;

  Future<Database> _getDatabase() async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    final dbDirectory = await getDatabasesPath();
    final dbPath = join(dbDirectory, databaseName);

    final db = await openDatabase(
      dbPath,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            local_id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            price INTEGER NOT NULL,
            category TEXT NOT NULL,
            condition TEXT NOT NULL,
            description TEXT NOT NULL,
            local_image_paths TEXT NOT NULL,
            cod_location_name TEXT NOT NULL,
            cod_lat REAL NOT NULL,
            cod_lng REAL NOT NULL,
            sync_status TEXT NOT NULL,
            error_message TEXT,
            updated_at TEXT NOT NULL
          )
        ''');
      },
    );

    _database = db;
    return db;
  }

  Future<List<DraftListingModel>> getDrafts() async {
    final db = await _getDatabase();
    final rows = await db.query(
      tableName,
      orderBy: 'updated_at DESC',
    );
    return rows.map(DraftListingModel.fromJson).toList();
  }

  Future<DraftListingModel?> getDraftById(String localId) async {
    final db = await _getDatabase();
    final rows = await db.query(
      tableName,
      where: 'local_id = ?',
      whereArgs: [localId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DraftListingModel.fromJson(rows.first);
  }

  Future<void> saveDraft(DraftListingModel draft) async {
    final db = await _getDatabase();
    await db.insert(
      tableName,
      draft.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateSyncStatus(
    String localId, {
    required DraftSyncStatus status,
    String? errorMessage,
  }) async {
    final db = await _getDatabase();
    await db.update(
      tableName,
      {
        'sync_status': status.value,
        'error_message': errorMessage,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'local_id = ?',
      whereArgs: [localId],
    );
  }

  Future<void> deleteDraft(String localId) async {
    final db = await _getDatabase();
    await db.delete(
      tableName,
      where: 'local_id = ?',
      whereArgs: [localId],
    );
  }

  Future<void> clearAll() async {
    final db = await _getDatabase();
    await db.delete(tableName);
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
