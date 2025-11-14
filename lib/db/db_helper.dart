import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/user.dart';
import '../models/hike.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;
  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'hiking_app.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE hikes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        date TEXT NOT NULL,
        parking INTEGER NOT NULL,
        length TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        description TEXT,
        extra1 TEXT,
        extra2 TEXT,
        created_at TEXT DEFAULT (datetime('now'))
      )
    ''');
  }

  Future<int> insertUser(User u) async {
    final database = await db;
    return await database.insert('users', u.toMap());
  }

  Future<User?> getUserByUsername(String username) async {
    final database = await db;
    final res = await database.query('users',
        where: 'username = ?', whereArgs: [username]);
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<int> insertHike(Hike h) async {
    final database = await db;
    return await database.insert('hikes', h.toMap());
  }
  Future<List<Hike>> getAllHikes() async {
    final database = await db;
    final res = await database.query('hikes', orderBy: 'date DESC');
    return res.map((m) => Hike.fromMap(m)).toList();
  }
  Future<int> updateHike(Hike h) async {
    final database = await db;
    return await database.update('hikes', h.toMap(),
        where: 'id = ?', whereArgs: [h.id]);
  }
  Future<int> deleteHike(int id) async {
    final database = await db;
    return await database.delete('hikes', where: 'id = ?', whereArgs: [id]);
  }
  Future<int> deleteAllHikes() async {
    final database = await db;
    return await database.delete('hikes');
  }
}
