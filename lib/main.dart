import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // เปิดฐานข้อมูล
  final database = openDatabase(
    join(await getDatabasesPath(), 'library_database.db'),
    onCreate: (db, version) async {
      // สร้างตารางหนังสือ
      await db.execute(
        'CREATE TABLE books(id INTEGER PRIMARY KEY, title TEXT, pages INTEGER)',
      );
    },
    version: 1,
  );

  // เพิ่มหนังสือ
  Future<void> insertBook(Book book) async {
    final db = await database;
    await db.insert(
      'books',
      book.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ดึงรายการหนังสือทั้งหมด
  Future<List<Book>> books() async {
    final db = await database;
    final List<Map<String, Object?>> bookMaps = await db.query('books');

    return [
      for (final {
            'id': id as int,
            'title': title as String,
            'pages': pages as int,
          }
          in bookMaps)
        Book(id: id, title: title, pages: pages),
    ];
  }

  // อัปเดตหนังสือ
  Future<void> updateBook(Book book) async {
    final db = await database;
    await db.update(
      'books',
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  // ลบหนังสือตาม id
  Future<void> deleteBook(int id) async {
    final db = await database;
    await db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  // ตัวอย่างการใช้งาน
  var myBook = Book(id: 1, title: 'Flutter Essentials', pages: 320);

  await insertBook(myBook);

  // แสดงรายการหนังสือ (มีเล่มที่เพิ่งเพิ่ม)
  print(await books());

  // เพิ่มจำนวนหน้าแล้วอัปเดต
  myBook = Book(id: myBook.id, title: myBook.title, pages: myBook.pages + 20);
  await updateBook(myBook);

  // แสดงผลหลังอัปเดต
  print(await books());

  // ลบหนังสือ
  await deleteBook(myBook.id);

  // แสดงผล (ควรเป็นลิสต์ว่าง)
  print(await books());
}

class Book {
  final int id;
  final String title;
  final int pages;

  Book({required this.id, required this.title, required this.pages});

  Map<String, Object?> toMap() {
    return {'id': id, 'title': title, 'pages': pages};
    // ชื่อคีย์ต้องตรงกับชื่อคอลัมน์ในตาราง
  }

  @override
  String toString() => 'Book{id: $id, title: $title, pages: $pages}';
}
