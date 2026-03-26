import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {

  static Future<Database> initDB() async {

    String path = join(await getDatabasesPath(), 'aidr_messages.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {

        await db.execute(
          "CREATE TABLE messages(id INTEGER PRIMARY KEY AUTOINCREMENT, text TEXT, category TEXT)"
        );

      },
    );
  }

  static Future<void> insertMessage(String text, String category) async {

    final db = await initDB();

    await db.insert(
      'messages',
      {
        'text': text,
        'category': category
      },
    );

  }

  static Future<List<Map<String, dynamic>>> getMessages() async {

    final db = await initDB();

    return db.query('messages', orderBy: 'id DESC');

  }

}