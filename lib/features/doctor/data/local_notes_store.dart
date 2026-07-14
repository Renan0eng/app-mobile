import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

/// Nota clínica privada do médico — NUNCA sai do dispositivo.
class LocalNote {
  const LocalNote({
    required this.id,
    required this.patientId,
    required this.patientName,
    this.attendanceId,
    required this.content,
    required this.updatedAt,
  });

  final String id;
  final String patientId;
  final String patientName;
  final String? attendanceId;
  final String content;
  final DateTime updatedAt;

  Map<String, Object?> toRow() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'attendanceId': attendanceId,
        'content': content,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory LocalNote.fromRow(Map<String, Object?> r) => LocalNote(
        id: r['id'] as String,
        patientId: r['patientId'] as String,
        patientName: r['patientName'] as String,
        attendanceId: r['attendanceId'] as String?,
        content: r['content'] as String,
        updatedAt: DateTime.parse(r['updatedAt'] as String),
      );
}

/// Banco local CIFRADO (SQLCipher) para as notas privadas do médico.
///
/// A chave de cifra é gerada uma vez e guardada no Keychain/Keystore via
/// flutter_secure_storage. Sem backup em nuvem, sem sincronização — atende ao
/// requisito "notas do médico ficam apenas no dispositivo".
class LocalNotesStore {
  LocalNotesStore([FlutterSecureStorage? secure])
      : _secure = secure ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _secure;
  Database? _db;

  static const _kDbKey = 'pvai.local_notes.key';

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final password = await _dbPassword();
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, 'pvai_notes.db'),
      password: password,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE notes(
            id TEXT PRIMARY KEY,
            patientId TEXT NOT NULL,
            patientName TEXT NOT NULL,
            attendanceId TEXT,
            content TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
        await db.execute('CREATE INDEX idx_notes_patient ON notes(patientId)');
      },
    );
    return _db!;
  }

  Future<String> _dbPassword() async {
    var key = await _secure.read(key: _kDbKey);
    if (key == null || key.isEmpty) {
      final rnd = Random.secure();
      key = List.generate(32, (_) => rnd.nextInt(256))
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      await _secure.write(key: _kDbKey, value: key);
    }
    return key;
  }

  Future<void> upsert(LocalNote note) async {
    final db = await _open();
    await db.insert('notes', note.toRow(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<LocalNote>> all() async {
    final db = await _open();
    final rows = await db.query('notes', orderBy: 'updatedAt DESC');
    return rows.map(LocalNote.fromRow).toList();
  }

  Future<LocalNote?> byAttendance(String attendanceId) async {
    final db = await _open();
    final rows = await db.query('notes',
        where: 'attendanceId = ?', whereArgs: [attendanceId], limit: 1);
    return rows.isEmpty ? null : LocalNote.fromRow(rows.first);
  }

  Future<void> delete(String id) async {
    final db = await _open();
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
