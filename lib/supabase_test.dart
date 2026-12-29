import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> testSupabaseConnection() async {
  try {
    final response = await Supabase.instance.client
        .from('companies')
        .select('id')
        .limit(1);

    print('SUPABASE CONNECTED SUCCESSFULLY');
    print(response);
  } catch (e) {
    print('SUPABASE ERROR: $e');
  }
}