import 'package:flutter/material.dart';
import 'db/database_helper.dart';
import 'screens/folders_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Temporary database test
  final db = DatabaseHelper.instance;

  final foldersCount = await db.countRows('folders');
  final cardsCount = await db.countRows('cards');

  print('Folders: $foldersCount');
  print('Cards: $cardsCount');

  runApp(const CardOrganizerApp());
}

class CardOrganizerApp extends StatelessWidget {
  const CardOrganizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Card Organizer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const FoldersScreen(),
    );
  }
}