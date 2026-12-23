# Course Explorer v2 (`flutter_ui_fundamentals`)

**Mahasiswa:** Marcellino Juventa Kurniantara (`2415051060`)  
**Program Studi:** Pendidikan Teknik Informatika

Aplikasi Flutter hasil praktikum Pertemuan 4–6 yang menerapkan *responsive layout*, *adaptive navigation*, *state management* dengan `Provider` (`ChangeNotifier`), serta arsitektur berlapis (*separation of concerns*).

## Arah Dependency
```text
Screens / Widgets  --->  Provider  --->  Repository  --->  Service (JSON Asset)
```
- UI (`screens/` & `widgets/`) tidak memanggil `rootBundle` atau `jsonDecode` secara langsung.
- `CourseService` tidak mengandung widget/UI (`material.dart`).
- `CourseProvider` tidak menyimpan `BuildContext` sebagai state.

## Tanggung Jawab Setiap Folder (`lib/`)
- **`models/` (`course.dart`)**: Representasi struktur data aplikasi (`Course`) beserta parsing `Course.fromJson()`.
- **`services/` (`course_service.dart`)**: Mengelola akses teknis sumber data lokal (`rootBundle.loadString` dan `jsonDecode` dari `assets/data/student_data.json`).
- **`repositories/` (`course_repository.dart`)**: Lapisan abstraksi data antara `CourseProvider` dan `CourseService` agar sumber data mudah diganti (misalnya ke REST API) tanpa mengubah UI/Provider.
- **`providers/` (`course_provider.dart`)**: Mengelola *shared state* (`courses`, `student`, `favorites`) dan *async state* (`isLoading`, `error`) menggunakan `ChangeNotifier` serta memanggil `notifyListeners()`.
- **`screens/` (`home_page.dart`, `courses_page.dart`, `favorites_page.dart`, `course_detail_page.dart`, `profile_page.dart`)**: Halaman-halaman utama aplikasi beserta form dan navigasi antar-screen.
- **`widgets/` (`course_card.dart`, `course_summary_chips.dart`, `student_identity_banner.dart`)**: Komponen UI kecil yang dapat digunakan ulang (*reusable*) di berbagai halaman.

## Dokumentasi REST Endpoint (Pertemuan 7 - Tahap 1)
- **Endpoint yang digunakan:** `https://jsonplaceholder.typicode.com/posts`
- **HTTP Method:** `GET`
- **Status Code:** `200 OK`
- **Resource:** `posts` (digunakan sebagai simulasi data course)
- **Field JSON yang ditemukan:** `userId` (`int`), `id` (`int`), `title` (`String`), `body` (`String`).
  *(Catatan: pada JSONPlaceholder, operasi POST/PUT/DELETE hanya disimulasikan dan tidak tersimpan permanen di server.)*

## Schema Database Supabase (Pertemuan 7 - Tahap 11)
- **Tabel:** `public.courses` (file SQL: `supabase/schema_courses.sql`)
- **Kolom:** `id` (`bigint identity` PK), `code` (`text`), `title` (`text`), `credits` (`integer`), `status` (`text` dengan `CHECK (status IN ('planned', 'active', 'done'))`), `created_at` (`timestamptz`).
- **RLS Policy:** Diaktifkan untuk kebutuhan praktikum dengan policy permisif (`using (true) with check (true)`); hanya untuk laboratorium/praktikum, bukan pola produksi.
