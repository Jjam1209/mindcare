import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

void main() async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'minddcare.db');
    
    print('=' * 60);
    print('SQLite Database Location');
    print('=' * 60);
    print('Database file: minddcare.db');
    print('Full path: $dbPath');
    print('=' * 60);
    print('\nTo view the database:');
    print('1. Copy the path above');
    print('2. Open DB Browser for SQLite (https://sqlitebrowser.org/)');
    print('3. Click "Open Database" and paste the path');
    print('4. Browse your tables and data!');
    print('=' * 60);
  } catch (e) {
    print('Error: $e');
  }
}

