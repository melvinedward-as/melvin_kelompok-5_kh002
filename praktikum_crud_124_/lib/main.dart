import 'package:flutter/material.dart';
import 'models/user.dart';
import 'models/admin.dart';
import 'services/api_service.dart';
import 'services/admin_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Praktikum CRUD User & Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _apiService = ApiService();
  final AdminService _adminService = AdminService();

  // Konstanta ID dari NIM 20240801124 (N = 142)
  final int nimUserId = 1641;
  final int nimAdminId = 934;

  List<User> _users = [];
  List<Admin> _admins = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final users = await _apiService.getUsers();
      final admins = await _adminService.getAdmins();
      // Tambahkan contoh Admin dengan ID NIM agar bisa langsung diuji hapus/detail
      admins.insert(
        0,
        Admin(
          id: nimAdminId,
          name: 'Admin NIM 20240801124',
          email: 'admin.124@kampus.ac.id',
          department: 'Sistem Informasi',
        ),
      );
      setState(() {
        _users = users;
        _admins = admins;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Error: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // --- OPERASI USER ---
  Future<void> _addUserByNim() async {
    final newUser = User(
      id: nimUserId,
      name: 'Mahasiswa 20240801124',
      email: 'mhs124@email.com',
      city: 'Jakarta',
    );
    final created = await _apiService.createUser(newUser);
    setState(() => _users.insert(0, created));
    _showSnackBar('POST berhasil: User ID ${created.id} ditambahkan');
  }

  Future<void> _putUser(User user) async {
    final apiId = user.id > 10 ? 1 : user.id;
    await _apiService.updateUserPut(apiId, 'Nama Baru (PUT)', 'put.baru@email.com', user.city);
    setState(() {
      final idx = _users.indexWhere((u) => u.id == user.id);
      if (idx != -1) {
        _users[idx] = User(
          id: user.id,
          name: 'Nama Baru (PUT)',
          email: 'put.baru@email.com',
          city: user.city,
        );
      }
    });
    _showSnackBar('PUT berhasil untuk User ID ${user.id}');
  }

  Future<void> _patchUser(User user) async {
    final apiId = user.id > 10 ? 1 : user.id;
    await _apiService.updateUserPatch(apiId, user.name);
    setState(() {
      final idx = _users.indexWhere((u) => u.id == user.id);
      if (idx != -1) {
        _users[idx] = User(
          id: user.id,
          name: '${user.name} - Flutter Developer',
          email: user.email,
          city: user.city,
        );
      }
    });
    _showSnackBar('PATCH berhasil untuk User ID ${user.id}');
  }

  Future<void> _deleteUser(int id) async {
    final success = await _apiService.deleteUser(id);
    if (success) {
      setState(() => _users.removeWhere((u) => u.id == id));
      _showSnackBar('DELETE berhasil: User ID $id dihapus');
    }
  }

  void _showUserDetail(User user) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Detail User #${user.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: ${user.name}'),
            Text('Email: ${user.email}'),
            Text('Kota: ${user.city}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  // --- OPERASI ADMIN ---
  Future<void> _deleteAdmin(int id) async {
    final success = await _adminService.deleteAdmin(id);
    if (success) {
      setState(() => _admins.removeWhere((a) => a.id == id));
      _showSnackBar('DELETE berhasil: Admin ID $id dihapus');
    }
  }

  void _showAdminDetail(Admin admin) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Detail Admin #${admin.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: ${admin.name}'),
            Text('Email: ${admin.email}'),
            Text('Department: ${admin.department}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('CRUD User & Admin (NIM 124)'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.person), text: 'Users'),
              Tab(icon: Icon(Icons.admin_panel_settings), text: 'Admins'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadData,
              tooltip: 'Muat Ulang',
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  // TAB 1: DAFTAR USER
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ElevatedButton.icon(
                          onPressed: _addUserByNim,
                          icon: const Icon(Icons.add),
                          label: Text('POST User Baru (ID: $nimUserId)'),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _users.length,
                          itemBuilder: (context, index) {
                            final user = _users[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              child: ListTile(
                                title: Text('${user.id} - ${user.name}'),
                                subtitle: Text('${user.email} | ${user.city}'),
                                onTap: () => _showUserDetail(user),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'put') _putUser(user);
                                    if (value == 'patch') _patchUser(user);
                                    if (value == 'delete') _deleteUser(user.id);
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(value: 'put', child: Text('PUT (Ubah Nama & Email)')),
                                    PopupMenuItem(value: 'patch', child: Text('PATCH (+ Flutter Developer)')),
                                    PopupMenuItem(value: 'delete', child: Text('DELETE User')),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // TAB 2: DAFTAR ADMIN
                  ListView.builder(
                    itemCount: _admins.length,
                    itemBuilder: (context, index) {
                      final admin = _admins[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        child: ListTile(
                          leading: const Icon(Icons.shield_outlined),
                          title: Text('${admin.id} - ${admin.name}'),
                          subtitle: Text('${admin.email}\nDept: ${admin.department}'),
                          isThreeLine: true,
                          onTap: () => _showAdminDetail(admin),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: 'Hapus Admin',
                            onPressed: () => _deleteAdmin(admin.id),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
      ),
    );
  }
}