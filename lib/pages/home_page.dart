import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/kos_service.dart';
import '../services/notification_service.dart';
import '../services/profile_service.dart';
import '../widgets/role_guard.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<UserProfile?> _profileFuture;
  late Future<List<Map<String, dynamic>>> _kosFuture;
  String _permissionStatus = 'Memeriksa...';

  @override
  void initState() {
    super.initState();
    _profileFuture = ProfileService().getMyProfile();
    _kosFuture = KosService().fetchAll();
    _setupNotificationPermissionAndToken();
  }

  Future<void> _setupNotificationPermissionAndToken() async {
    try {
      final status = await NotificationService.instance.requestPermission();
      final token = await NotificationService.instance.getToken();
      if (token != null) {
        await NotificationService.instance.saveTokenToSupabase(token);
        NotificationService.instance.listenTokenRefresh(
          NotificationService.instance.saveTokenToSupabase,
        );
      }
      if (mounted) {
        setState(() => _permissionStatus = status.name);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _permissionStatus = 'tidak didukung');
      }
    }
  }

  void _refreshKos() {
    setState(() {
      _kosFuture = KosService().fetchAll();
    });
  }

  Future<void> _logout() async {
    await AuthService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _showKosDialog({Map<String, dynamic>? existing}) async {
    final nameC = TextEditingController(
      text: (existing?['name'] ?? '') as String,
    );
    final addrC = TextEditingController(
      text: (existing?['address'] ?? '') as String,
    );
    final priceC = TextEditingController(
      text: existing?['price'] != null ? '${existing!['price']}' : '',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Tambah Kos' : 'Edit Kos'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameC,
              decoration: const InputDecoration(labelText: 'Nama Kos'),
            ),
            TextField(
              controller: addrC,
              decoration: const InputDecoration(labelText: 'Alamat'),
            ),
            TextField(
              controller: priceC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga per bulan'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved != true || !mounted) return;
    try {
      final price = int.tryParse(priceC.text.trim()) ?? 0;
      if (existing == null) {
        await KosService().add(
          name: nameC.text.trim(),
          address: addrC.text.trim(),
          price: price,
        );
      } else {
        final ok = await KosService().update(existing['id'] as String, {
          'name': nameC.text.trim(),
          'address': addrC.text.trim(),
          'price': price,
        });
        if (!mounted) return;
        if (!ok) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ditolak RLS: bukan milik Anda')),
          );
          return;
        }
      }
      _refreshKos();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Operasi ditolak: $e')),
      );
    }
  }

  Future<void> _testRlsUnauthorized(Map<String, dynamic> targetKos) async {
    final id = targetKos['id'] as String;
    final updated = await KosService().update(id, {'name': 'DIUBAH USER LAIN'});
    final deleted = await KosService().delete(id);
    debugPrint(updated ? '[FAIL] UPDATE berhasil' : '[PASS] UPDATE ditolak RLS');
    debugPrint(deleted ? '[FAIL] DELETE berhasil' : '[PASS] DELETE ditolak RLS');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          (!updated && !deleted)
              ? '[PASS] UPDATE & DELETE milik user lain ditolak RLS!'
              : 'Peringatan: operasi berhasil tanpa izin!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _profileFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final p = snap.data;
        if (snap.hasError || p == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('KosFinder'),
              actions: [
                IconButton(
                  tooltip: 'Logout',
                  icon: const Icon(Icons.logout),
                  onPressed: _logout,
                ),
              ],
            ),
            body: Center(
              child: Text('Gagal memuat profil: ${snap.error ?? '-'}'),
            ),
          );
        }

        final myId = AuthService.instance.currentUser?.id;

        return Scaffold(
          appBar: AppBar(
            title: Text('KosFinder (${p.role})'),
            actions: [
              IconButton(
                tooltip: 'Refresh Kos',
                icon: const Icon(Icons.refresh),
                onPressed: _refreshKos,
              ),
              IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout),
                onPressed: _logout,
              ),
            ],
          ),
          body: ListView(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  '2415051060 - Marcellino Juventa Kurniantara',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(p.name.isEmpty ? p.email : p.name),
                subtitle: Text('${p.email} • ${p.role}'),
              ),
              ListTile(
                leading: const Icon(Icons.notifications_active),
                title: const Text('Notification Permission'),
                subtitle: Text('Status: $_permissionStatus'),
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text(
                  'Daftar Kos (RLS Protected)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _kosFuture,
                builder: (context, kosSnap) {
                  if (kosSnap.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (kosSnap.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Error memuat kos: ${kosSnap.error}'),
                    );
                  }
                  final items = kosSnap.data ?? [];
                  if (items.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Belum ada data kos.'),
                    );
                  }
                  return Column(
                    children: items.map((kos) {
                      final isMine = kos['owner_id'] == myId;
                      return ListTile(
                        title: Text((kos['name'] ?? '-') as String),
                        subtitle: Text(
                          '${kos['address'] ?? '-'} • Rp ${kos['price'] ?? 0}',
                        ),
                        trailing: isMine
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () =>
                                        _showKosDialog(existing: kos),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () async {
                                      final ok = await KosService()
                                          .delete(kos['id'] as String);
                                      if (!context.mounted) return;
                                      if (ok) _refreshKos();
                                    },
                                  ),
                                ],
                              )
                            : TextButton(
                                onPressed: () => _testRlsUnauthorized(kos),
                                child: const Text('Uji RLS'),
                              ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
          floatingActionButton: RoleGuard(
            role: p.role,
            allowed: const ['owner', 'admin'],
            child: FloatingActionButton.extended(
              onPressed: () => _showKosDialog(),
              icon: const Icon(Icons.add_home),
              label: const Text('Tambah Kos'),
            ),
          ),
        );
      },
    );
  }
}
