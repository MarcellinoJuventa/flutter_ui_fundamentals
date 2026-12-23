# Course Data Manager (`flutter_ui_fundamentals`)

**Mahasiswa:** Marcellino Juventa Kurniantara (`2415051060`)  
**Program Studi:** Pendidikan Teknik Informatika

Aplikasi Flutter hasil praktikum Pertemuan 4–7 yang mengintegrasikan *responsive layout*, *adaptive navigation*, *state management* (`Provider` + `ChangeNotifier`), RESTful API (`http`), dan backend database **Supabase (PostgreSQL)** dengan operasi CRUD lengkap.

## Cara Menjalankan Aplikasi
1. Pastikan Flutter SDK terpasang (`flutter doctor`) dan jalankan `flutter pub get`.
2. Siapkan tabel `public.courses` pada project Supabase menggunakan SQL di `supabase/schema_courses.sql`.
3. Jalankan aplikasi dengan menyertakan URL dan publishable/anon key Supabase:
   ```bash
   flutter run -d chrome \
     --dart-define=SUPABASE_URL=https://<PROJECT_REF>.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=<PUBLISHABLE_OR_ANON_KEY>
   ```
4. Untuk menjalankan pengujian unit/widget test:
   ```bash
   flutter test
   ```

## Arsitektur Singkat & Tanggung Jawab Folder (`lib/`)
```text
Screens / Widgets  --->  Provider  --->  Repository  --->  CourseDataSource (Supabase / REST API)
```
- **`config/` (`supabase_config.dart`)**: Konfigurasi URL dan client key Supabase melalui `--dart-define` (terpisah dari UI dan bebas `service_role` key).
- **`models/` (`course.dart`)**: Model data `Course` (`id`, `code`, `title`, `credits`, `status`) beserta `Course.fromJson()` dan `toJson()`.
- **`services/` (`course_data_source.dart`, `course_api_service.dart`, `course_supabase_service.dart`)**: Kontrak `CourseDataSource` dan implementasi komunikasi backend (REST API `http` dan `Supabase`).
- **`repositories/` (`course_repository.dart`)**: Abstraksi sumber data antara `CourseProvider` dan `CourseDataSource`.
- **`providers/` (`course_provider.dart`)**: Mengelola *shared state* (`courses`, `favorites`, `isLoading`, `error`) serta operasi CRUD dan penanganan error.
- **`screens/` (`responsive_shell.dart`, `home_page.dart`, `courses_page.dart`, `favorites_page.dart`, `course_detail_page.dart`, `course_form_page.dart`, `profile_page.dart`)**: Halaman UI aplikasi, form tambah/edit, dan navigasi adaptif.
- **`widgets/` (`course_card.dart`, `course_summary_chips.dart`, `student_identity_banner.dart`, `error_view.dart`)**: Komponen UI *reusable* dan tampilan error dengan tombol retry.

## Backend yang Digunakan
1. **Latihan REST API (Tahap 1–9):** `https://jsonplaceholder.typicode.com/posts` (`GET`, `POST`, `PUT`, `DELETE`).
2. **Backend Database (Tahap 10–17):** **Supabase (PostgreSQL)** pada tabel `public.courses` dengan schema di `supabase/schema_courses.sql` dan RLS policy untuk praktikum.
