// Supabase Configuration
// Update these values based on your actual table structure

class SupabaseConfig {
  // Replace with your actual table name
  static const String tableName = 'note'; // Change this to your actual table name
  
  // Replace with your actual column names
  static const String textColumn = 'note'; // Change this to your actual text column name
  static const String idColumn = 'id';
  static const String createdAtColumn = 'created_at';
  
  // Test data template
  static Map<String, dynamic> createTestData(String text) {
    return {
      textColumn: text,
      createdAtColumn: DateTime.now().toIso8601String(),
    };
  }
}
