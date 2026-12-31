import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/government_service.dart';

class QuizResultEntity {
  const QuizResultEntity({
    this.id,
    required this.userEmail,
    required this.correctCount,
    required this.incorrectCount,
    required this.totalQuestions,
    required this.completedAt,
  });

  final int? id;
  final String userEmail;
  final int correctCount;
  final int incorrectCount;
  final int totalQuestions;
  final DateTime completedAt;

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'user_email': userEmail,
        'correct_count': correctCount,
        'incorrect_count': incorrectCount,
        'total_questions': totalQuestions,
        'completed_at': completedAt.toIso8601String(),
      };

  factory QuizResultEntity.fromMap(Map<String, Object?> map) {
    return QuizResultEntity(
      id: map['id'] as int?,
      userEmail: map['user_email'] as String,
      correctCount: map['correct_count'] as int,
      incorrectCount: map['incorrect_count'] as int,
      totalQuestions: map['total_questions'] as int,
      completedAt: DateTime.parse(map['completed_at'] as String),
    );
  }
}

/// Offline-first SQLite database service for Qualiva.
///
/// Manages tables for `users`, `schemes`, `bookmarks`, and `quiz_results`.
class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();
  static const String _dbName = 'qualiva.db';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String fullPath = p.join(dbPath, _dbName);

    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE users (
            email TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            salt TEXT NOT NULL,
            password_hash TEXT NOT NULL,
            phone TEXT,
            location TEXT,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE schemes (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            category TEXT NOT NULL,
            department TEXT NOT NULL,
            processing_time TEXT NOT NULL,
            purpose TEXT NOT NULL,
            application_info TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE bookmarks (
            user_email TEXT NOT NULL,
            scheme_id TEXT NOT NULL,
            saved_at TEXT NOT NULL,
            PRIMARY KEY (user_email, scheme_id)
          )
        ''');

        await db.execute('''
          CREATE TABLE quiz_results (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_email TEXT NOT NULL,
            correct_count INTEGER NOT NULL,
            incorrect_count INTEGER NOT NULL,
            total_questions INTEGER NOT NULL,
            completed_at TEXT NOT NULL
          )
        ''');

        await _seedSchemes(db);
      },
    );
  }

  Future<void> _seedSchemes(Database db) async {
    final Batch batch = db.batch();
    for (final GovernmentService s in GovernmentService.catalog) {
      batch.insert(
        'schemes',
        <String, Object?>{
          'id': s.id,
          'name': s.name,
          'description': s.description,
          'category': s.category,
          'department': s.department,
          'processing_time': s.processingTime,
          'purpose': s.purpose,
          'application_info': s.applicationInfo,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  // ---- Users ----
  Future<void> upsertUser({
    required String email,
    required String name,
    required String salt,
    required String passwordHash,
    String? phone,
    String? location,
  }) async {
    final Database db = await database;
    await db.insert(
      'users',
      <String, Object?>{
        'email': email.toLowerCase(),
        'name': name,
        'salt': salt,
        'password_hash': passwordHash,
        'phone': phone,
        'location': location,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, Object?>?> getUser(String email) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: <Object?>[email.toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  // ---- Schemes ----
  Future<List<Map<String, Object?>>> getAllSchemes({String? category}) async {
    final Database db = await database;
    return db.query(
      'schemes',
      where: category == null ? null : 'category = ?',
      whereArgs: category == null ? null : <Object?>[category],
      orderBy: 'name ASC',
    );
  }

  // ---- Bookmarks ----
  Future<void> setBookmark({
    required String userEmail,
    required String schemeId,
    required bool isSaved,
  }) async {
    final Database db = await database;
    if (isSaved) {
      await db.insert(
        'bookmarks',
        <String, Object?>{
          'user_email': userEmail.toLowerCase(),
          'scheme_id': schemeId,
          'saved_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      await db.delete(
        'bookmarks',
        where: 'user_email = ? AND scheme_id = ?',
        whereArgs: <Object?>[userEmail.toLowerCase(), schemeId],
      );
    }
  }

  Future<Set<String>> getBookmarkIds(String userEmail) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'bookmarks',
      columns: <String>['scheme_id'],
      where: 'user_email = ?',
      whereArgs: <Object?>[userEmail.toLowerCase()],
    );
    return rows.map((Map<String, Object?> r) => r['scheme_id'] as String).toSet();
  }

  // ---- Quiz Results ----
  Future<int> insertQuizResult(QuizResultEntity result) async {
    final Database db = await database;
    return db.insert('quiz_results', result.toMap());
  }

  Future<List<QuizResultEntity>> getQuizHistory(String userEmail) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'quiz_results',
      where: 'user_email = ?',
      whereArgs: <Object?>[userEmail.toLowerCase()],
      orderBy: 'completed_at DESC',
    );
    return rows.map(QuizResultEntity.fromMap).toList();
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
