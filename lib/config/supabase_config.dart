// Konfigurasi Supabase dipisahkan dari file UI.
// Untuk keamanan, nilai dapat diberikan lewat --dart-define saat build/run:
// flutter run -d chrome --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
const String supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://YOUR_PROJECT.supabase.co',
);

const String supabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: 'YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY',
);
