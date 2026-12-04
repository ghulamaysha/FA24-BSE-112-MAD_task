
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/weather_model.dart';

class DatabaseHelper {

  static final DatabaseHelper instance =
      DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {

    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('weather.db');

    return _database!;
  }

  // Initialize database

  Future<Database> _initDB(String fileName) async {

    final dbPath = await getDatabasesPath();

    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Create weather table

  Future<void> _createDB(
      Database db, int version) async {

    await db.execute('''
      CREATE TABLE weather(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cityName TEXT NOT NULL,
        temperature REAL,
        condition TEXT,
        humidity INTEGER,
        windSpeed REAL,
        feelsLike REAL
      )
    ''');
  }

  // Insert weather record

  Future<int> insertWeather(WeatherModel weather) async {

    final db = await instance.database;

    return await db.insert(
      'weather',
      weather.toMap(),
    );
  }

  // Read all weather records

  Future<List<WeatherModel>> getWeatherHistory() async {

    final db = await instance.database;

    final result = await db.query(
      'weather',
      orderBy: 'id DESC',
    );

    return result
        .map((map) => WeatherModel.fromMap(map))
        .toList();
  }

  // Delete weather record

  Future<int> deleteWeather(int id) async {

    final db = await instance.database;

    return await db.delete(
      'weather',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
