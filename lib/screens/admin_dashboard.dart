import 'package:flutter/material.dart';

import '../services/api_service.dart';

const _adminInk = Color(0xFF0F172A);
const _adminTeal = Color(0xFF0D9488);
const _adminTealDark = Color(0xFF115E59);
const _adminCanvas = Color(0xFFF8FAFC);
const _adminBorder = Color(0xFFE2E8F0);

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key, required this.saatLogout});

  final VoidCallback saatLogout;

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _menu = 0;
  late Future<_AdminSummary> _summary;

  // GlobalKeys to trigger child reload / add actions from FAB
  final _categoriesKey = GlobalKey<_AdminCategoriesPageState>();
  final _destinationsKey = GlobalKey<_AdminDestinationsPageState>();
  final _schedulesKey = GlobalKey<_AdminSchedulesPageState>();
  final _usersKey = GlobalKey<_AdminUsersPageState>();
  final _bookingsKey = GlobalKey<_AdminBookingsPageState>();
  final _ticketsKey = GlobalKey<_AdminTicketsPageState>();
  final _transactionsKey = GlobalKey<_AdminTransactionsPageState>();

  static const _menuItems = [
    ('Ringkasan', Icons.dashboard_rounded),
    ('Kategori', Icons.category_rounded),
    ('Destinasi', Icons.landscape_rounded),
    ('Jadwal', Icons.event_available_rounded),
    ('Pengguna', Icons.group_rounded),
    ('Pemesanan', Icons.receipt_long_rounded),
    ('Tiket', Icons.confirmation_number_rounded),
    ('Transaksi', Icons.account_balance_wallet_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _summary = _loadSummary();
  }

  Future<_AdminSummary> _loadSummary() async {
    final results = await Future.wait([
      api.getCategories().catchError((_) => <Map<String, dynamic>>[]),
      api.getDestinations().catchError((_) => <Map<String, dynamic>>[]),
      api.getSchedules().catchError((_) => <Map<String, dynamic>>[]),
      api.getUsers().catchError((_) => <Map<String, dynamic>>[]),
      api.getBookings().catchError((_) => <Map<String, dynamic>>[]),
      api.getTickets().catchError((_) => <Map<String, dynamic>>[]),
      api.getTransactions().catchError((_) => <Map<String, dynamic>>[]),
    ]);
    return _AdminSummary(
      categories: results[0].length,
      destinations: results[1].length,
      schedules: results[2].length,
      users: results[3].length,
      bookings: results[4].length,
      tickets: results[5].length,
      transactions: results[6].length,
    );
  }

  void _selectMenu(int index) {
    setState(() {
      _menu = index;
      if (index == 0) _summary = _loadSummary();
    });
    _scaffoldKey.currentState?.closeDrawer();
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Colors.redAccent),
            SizedBox(width: 10),
            Text('Keluar Akun'),
          ],
        ),
        content: const Text('Apakah Anda yakin ingin keluar dari Dashboard Admin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      widget.saatLogout();
    }
  }

  Future<void> _changeAdminPassword() async {
    _scaffoldKey.currentState?.closeDrawer();
    final lamaCtrl = TextEditingController();
    final baruCtrl = TextEditingController();
    final konfirmasiCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool lamaVisible = false;
    bool baruVisible = false;

    final success = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.lock_reset_rounded, color: _adminTeal),
              SizedBox(width: 10),
              Text('Ubah Password Admin'),
            ],
          ),
          content: Form(
            key: formKey,
            child: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: lamaCtrl,
                      obscureText: !lamaVisible,
                      decoration: InputDecoration(
                        labelText: 'Password Saat Ini',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(lamaVisible ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setDlgState(() => lamaVisible = !lamaVisible),
                        ),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Password saat ini wajib diisi.' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: baruCtrl,
                      obscureText: !baruVisible,
                      decoration: InputDecoration(
                        labelText: 'Password Baru',
                        prefixIcon: const Icon(Icons.lock_open_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(baruVisible ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setDlgState(() => baruVisible = !baruVisible),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Password baru wajib diisi.';
                        if (v.length < 8) return 'Password minimal 8 karakter.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: konfirmasiCtrl,
                      obscureText: !baruVisible,
                      decoration: const InputDecoration(
                        labelText: 'Konfirmasi Password Baru',
                        prefixIcon: Icon(Icons.check_circle_outline_rounded),
                      ),
                      validator: (v) {
                        if (v != baruCtrl.text) return 'Konfirmasi password tidak cocok.';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _adminTeal),
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  try {
                    await api.updatePassword(
                      passwordLama: lamaCtrl.text,
                      passwordBaru: baruCtrl.text,
                    );
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  } catch (e) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: Colors.red.shade800,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                }
              },
              child: const Text('Simpan Password'),
            ),
          ],
        ),
      ),
    );

    lamaCtrl.dispose();
    baruCtrl.dispose();
    konfirmasiCtrl.dispose();

    if (success == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password admin berhasil diubah.'),
          backgroundColor: _adminTealDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    final account = api.currentUser ?? const <String, dynamic>{};
    final userName = (account['nama'] ?? 'Administrator').toString();
    final userEmail = (account['email'] ?? 'admin@gmail.com').toString();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _adminCanvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: _adminBorder, height: 1),
        ),
        leading: _menu == 0
            ? IconButton(
                icon: const Icon(Icons.menu_rounded, color: _adminInk),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                tooltip: 'Buka Menu',
              )
            : IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: _adminInk),
                onPressed: () => setState(() {
                  _menu = 0;
                  _summary = _loadSummary();
                }),
                tooltip: 'Kembali ke Ringkasan',
              ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _menuItems[_menu].$1,
              style: const TextStyle(
                color: _adminInk,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                letterSpacing: -0.3,
              ),
            ),
            if (_menu == 0)
              Text(
                'Halo, $userName',
                style: TextStyle(
                  color: Colors.blueGrey.shade600,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        actions: [
          if (_menu == 0)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: _adminInk),
              tooltip: 'Segarkan Data',
              onPressed: () => setState(() {
                _summary = _loadSummary();
              }),
            ),
          if (_menu != 0)
            IconButton(
              icon: const Icon(Icons.menu_rounded, color: _adminInk),
              tooltip: 'Menu Samping',
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
          IconButton(
            onPressed: _changeAdminPassword,
            icon: const Icon(Icons.lock_reset_rounded, color: _adminInk),
            tooltip: 'Ubah Password Admin',
          ),
          IconButton(
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: 'Keluar',
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: NavigationDrawer(
        selectedIndex: _menu,
        onDestinationSelected: _selectMenu,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_adminTealDark, _adminTeal],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: _adminTeal.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        child: const Icon(
                          Icons.admin_panel_settings_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'ADMINISTRATOR',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              userName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              userEmail,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _changeAdminPassword,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.lock_reset_rounded, color: Colors.white, size: 15),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Ubah Password',
                              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(indent: 20, endIndent: 20, height: 1),
          const SizedBox(height: 8),
          for (var index = 0; index < _menuItems.length; index++)
            NavigationDrawerDestination(
              icon: Icon(_menuItems[index].$2),
              label: Text(
                _menuItems[index].$1,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.hub_rounded, size: 18, color: Colors.blueGrey.shade600),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Backend: Live connected\n(Nando REST API)',
                          style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
      floatingActionButton: _buildFab(),
      body: _buildPage(),
    );
  }

  Widget? _buildFab() {
    switch (_menu) {
      case 1:
        return FloatingActionButton.extended(
          backgroundColor: _adminTeal,
          foregroundColor: Colors.white,
          elevation: 3,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah Kategori', style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: () => _categoriesKey.currentState?.tambah(),
        );
      case 2:
        return FloatingActionButton.extended(
          backgroundColor: _adminTeal,
          foregroundColor: Colors.white,
          elevation: 3,
          icon: const Icon(Icons.add_location_alt_rounded),
          label: const Text('Tambah Destinasi', style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: () => _destinationsKey.currentState?.tambah(),
        );
      case 3:
        return FloatingActionButton.extended(
          backgroundColor: _adminTeal,
          foregroundColor: Colors.white,
          elevation: 3,
          icon: const Icon(Icons.more_time_rounded),
          label: const Text('Tambah Jadwal', style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: () => _schedulesKey.currentState?.tambah(),
        );
      case 4:
        return FloatingActionButton.extended(
          backgroundColor: _adminTeal,
          foregroundColor: Colors.white,
          elevation: 3,
          icon: const Icon(Icons.person_add_rounded),
          label: const Text('Tambah Pengguna', style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: () => _usersKey.currentState?.tambah(),
        );
      case 7:
        return FloatingActionButton.extended(
          backgroundColor: _adminTeal,
          foregroundColor: Colors.white,
          elevation: 3,
          icon: const Icon(Icons.add_card_rounded),
          label: const Text('Tambah Transaksi', style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: () => _transactionsKey.currentState?.tambah(),
        );
      default:
        return null;
    }
  }

  Widget _buildPage() {
    return switch (_menu) {
      0 => _AdminHome(
          summary: _summary,
          onRefresh: () => setState(() {
            _summary = _loadSummary();
          }),
          onOpen: (index) => setState(() => _menu = index),
        ),
      1 => _AdminCategoriesPage(key: _categoriesKey),
      2 => _AdminDestinationsPage(key: _destinationsKey),
      3 => _AdminSchedulesPage(key: _schedulesKey),
      4 => _AdminUsersPage(key: _usersKey),
      5 => _AdminBookingsPage(key: _bookingsKey),
      6 => _AdminTicketsPage(key: _ticketsKey),
      7 => _AdminTransactionsPage(key: _transactionsKey),
      _ => const SizedBox.shrink(),
    };
  }
}

class _AdminSummary {
  const _AdminSummary({
    required this.categories,
    required this.destinations,
    required this.schedules,
    required this.users,
    required this.bookings,
    required this.tickets,
    required this.transactions,
  });

  final int categories;
  final int destinations;
  final int schedules;
  final int users;
  final int bookings;
  final int tickets;
  final int transactions;
}

// =========================================================================
// 0. RINGKASAN DASHBOARD ADMIN
// =========================================================================
class _AdminHome extends StatelessWidget {
  const _AdminHome({
    required this.summary,
    required this.onRefresh,
    required this.onOpen,
  });

  final Future<_AdminSummary> summary;
  final VoidCallback onRefresh;
  final ValueChanged<int> onOpen;



  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: _adminTeal,
      onRefresh: () async => onRefresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          // Banner Modern Hero
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_adminInk, Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  bottom: -15,
                  child: Icon(
                    Icons.explore_rounded,
                    size: 130,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _adminTeal.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.auto_graph_rounded,
                            color: Color(0xFF5EEAD4),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'PANEL KONTROL SISTEM',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Kelola Wisata &\nReservasi Tiket',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pantau katalog pariwisata, jadwal kuota, dan transaksi pengguna secara real-time.',
                      style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Judul Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan Data',
                style: TextStyle(
                  color: _adminInk,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Klik kartu untuk mengelola',
                style: TextStyle(color: Colors.blueGrey.shade500, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Grid Kartu 7 Modul
          FutureBuilder<_AdminSummary>(
            future: summary,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator(color: _adminTeal)),
                );
              }
              if (snapshot.hasError) {
                return _AdminError(
                  message: snapshot.error.toString(),
                  onRetry: onRefresh,
                );
              }
              final data = snapshot.data!;
              final cards = [
                ('Kategori', data.categories, Icons.category_rounded, const Color(0xFF0284C7), 1),
                ('Destinasi', data.destinations, Icons.landscape_rounded, const Color(0xFF0D9488), 2),
                ('Jadwal', data.schedules, Icons.event_available_rounded, const Color(0xFFF59E0B), 3),
                ('Pengguna', data.users, Icons.group_rounded, const Color(0xFF8B5CF6), 4),
                ('Pemesanan', data.bookings, Icons.receipt_long_rounded, const Color(0xFF10B981), 5),
                ('Tiket', data.tickets, Icons.confirmation_number_rounded, const Color(0xFFEC4899), 6),
                ('Transaksi', data.transactions, Icons.account_balance_wallet_rounded, const Color(0xFF3B82F6), 7),
              ];

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cards.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.35,
                ),
                itemBuilder: (context, index) {
                  final card = cards[index];
                  final color = card.$4;
                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    elevation: 0,
                    child: InkWell(
                      onTap: () => onOpen(card.$5),
                      borderRadius: BorderRadius.circular(20),
                      splashColor: color.withValues(alpha: 0.1),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _adminBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(card.$3, color: color, size: 22),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14,
                                  color: Colors.grey.shade400,
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${card.$2}',
                                  style: const TextStyle(
                                    color: _adminInk,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Text(
                                  card.$1,
                                  style: TextStyle(
                                    color: Colors.blueGrey.shade600,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 26),

          // Alur Pengelolaan Interaktif
          const Text(
            'Alur Pengelolaan Admin',
            style: TextStyle(
              color: _adminInk,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _adminBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InteractiveStep(
                  step: '1',
                  title: 'Buat Kategori',
                  desc: 'Kelompokkan jenis objek wisata (Alam, Budaya, Religi)',
                  onTap: () => onOpen(1),
                ),
                const Divider(height: 20),
                _InteractiveStep(
                  step: '2',
                  title: 'Buat Destinasi',
                  desc: 'Tautkan tempat wisata ke kategori yang telah tersedia',
                  onTap: () => onOpen(2),
                ),
                const Divider(height: 20),
                _InteractiveStep(
                  step: '3',
                  title: 'Buat Jadwal Kunjungan',
                  desc: 'Atur tanggal, harga tiket masuk, dan kuota pengunjung',
                  onTap: () => onOpen(3),
                ),
                const Divider(height: 20),
                _InteractiveStep(
                  step: '4',
                  title: 'Kelola Pengguna & Pemesanan',
                  desc: 'Kelola akun user dan konfirmasi status pembayaran tiket',
                  onTap: () => onOpen(5),
                ),
                const Divider(height: 20),
                _InteractiveStep(
                  step: '5',
                  title: 'Tiket & Transaksi',
                  desc: 'Pantau kode tiket dan riwayat arus kas transaksi',
                  onTap: () => onOpen(7),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class _InteractiveStep extends StatelessWidget {
  const _InteractiveStep({
    required this.step,
    required this.title,
    required this.desc,
    required this.onTap,
  });

  final String step;
  final String title;
  final String desc;
  final VoidCallback onTap;



  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: _adminTeal,
              child: Text(
                step,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _adminInk,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600, height: 1.3),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, size: 16, color: _adminTeal),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 1. KELOLA KATEGORI (MODERN & SEARCHABLE)
// =========================================================================
class _AdminCategoriesPage extends StatefulWidget {
  const _AdminCategoriesPage({super.key});

  @override
  State<_AdminCategoriesPage> createState() => _AdminCategoriesPageState();
}

class _AdminCategoriesPageState extends State<_AdminCategoriesPage> {
  late Future<List<Map<String, dynamic>>> _data;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _data = api.getCategories();
  }

  void _reload() {
    setState(() {
      _data = api.getCategories();
    });
  }

  void _notify(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade800 : _adminTealDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void tambah() => _addOrEdit();

  Future<void> _addOrEdit([Map<String, dynamic>? item]) async {
    final nameCtrl = TextEditingController(text: item?['nama']?.toString() ?? '');
    final descCtrl = TextEditingController(text: item?['deskripsi']?.toString() ?? '');

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) {
        final formKey = GlobalKey<FormState>();
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(item == null ? 'Tambah Kategori' : 'Ubah Kategori'),
          content: Form(
            key: formKey,
            child: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Kategori (contoh: Wisata Alam)'),
                    validator: (v) => (v == null || v.trim().length < 2) ? 'Nama minimal 2 karakter.' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Deskripsi Kategori (opsional)'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _adminTeal),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context, {
                    'nama': nameCtrl.text.trim(),
                    'deskripsi': descCtrl.text.trim(),
                  });
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (result == null) return;
    try {
      if (item == null) {
        await api.createCategory({
          'nama': result['nama']!,
          'deskripsi': result['deskripsi']!.isEmpty ? null : result['deskripsi'],
        });
        _notify('Kategori berhasil ditambahkan.');
      } else {
        final id = _toInt(item['id']);
        if (id == null) return;
        await api.updateCategory(id, {
          'nama': result['nama']!,
          'deskripsi': result['deskripsi']!.isEmpty ? null : result['deskripsi'],
        });
        _notify('Kategori berhasil diperbarui.');
      }
      _reload();
    } catch (e) {
      _notify(e.toString(), isError: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Kategori?'),
        content: Text(
          'Kategori "${item['nama']}" akan dihapus. Perhatian: Hapus hanya bisa jika kategori belum dipakai destinasi.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final id = _toInt(item['id']);
      if (id == null) return;
      await api.deleteCategory(id);
      _notify('Kategori berhasil dihapus.');
      _reload();
    } catch (e) {
      _notify('Gagal menghapus: $e', isError: true);
    }
  }



  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _adminTeal));
        }
        if (snapshot.hasError) {
          return _AdminError(message: snapshot.error.toString(), onRetry: _reload);
        }
        final allItems = snapshot.data ?? [];
        final items = allItems.where((i) {
          final query = _search.toLowerCase();
          final name = (i['nama'] ?? '').toString().toLowerCase();
          final desc = (i['deskripsi'] ?? '').toString().toLowerCase();
          return name.contains(query) || desc.contains(query);
        }).toList();

        return RefreshIndicator(
          color: _adminTeal,
          onRefresh: () async => _reload(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 80),
            children: [
              // Search Input
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari kategori wisata...',
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey),
                  suffixIcon: _search.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => setState(() => _search = ''),
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _search = v.trim()),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${items.length} Kategori Wisata',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade700,
                      fontSize: 13,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addOrEdit,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Tambah'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (items.isEmpty)
                _AdminEmpty(
                  message: _search.isEmpty
                      ? 'Belum ada kategori wisata.\nTekan tombol Tambah untuk membuat kategori baru.'
                      : 'Tidak ada kategori yang cocok dengan "$_search".',
                  onAdd: _addOrEdit,
                )
              else
                ...items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _adminBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0284C7).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.category_rounded, color: Color(0xFF0284C7), size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (item['nama'] ?? '-').toString(),
                                      style: const TextStyle(
                                        color: _adminInk,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      'ID #${item['id']} • Digunakan di destinasi',
                                      style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade500),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if ((item['deskripsi'] ?? '').toString().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              (item['deskripsi'] ?? '').toString(),
                              style: TextStyle(color: Colors.blueGrey.shade700, fontSize: 13, height: 1.3),
                            ),
                          ],
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _addOrEdit(item),
                                icon: const Icon(Icons.edit_rounded, size: 16),
                                label: const Text('Ubah'),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: () => _delete(item),
                                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                                label: const Text('Hapus'),
                                style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// =========================================================================
// 2. KELOLA DESTINASI (MODERN, FILTER CATEGORY & SEARCH)
// =========================================================================
class _AdminDestinationsPage extends StatefulWidget {
  const _AdminDestinationsPage({super.key});

  @override
  State<_AdminDestinationsPage> createState() => _AdminDestinationsPageState();
}

class _AdminDestinationsPageState extends State<_AdminDestinationsPage> {
  late Future<List<Map<String, dynamic>>> _destinations;
  Map<int, String> _categoryMap = {};
  String _search = '';
  int? _filterCategory;

  @override
  void initState() {
    super.initState();
    _destinations = _loadData();
  }

  Future<List<Map<String, dynamic>>> _loadData() async {
    final results = await Future.wait([
      api.getDestinations(),
      api.getCategories(),
    ]);
    final cats = results[1];
    _categoryMap = {
      for (final c in cats)
        if (_toInt(c['id']) != null) _toInt(c['id'])!: (c['nama'] ?? 'Kategori').toString(),
    };
    return results[0];
  }

  void _reload() {
    setState(() {
      _destinations = _loadData();
    });
  }

  void _notify(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade800 : _adminTealDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void tambah() => _addOrEdit();

  Future<void> _addOrEdit([Map<String, dynamic>? item]) async {
    final categories = await api.getCategories();
    if (categories.isEmpty) {
      _notify('Belum ada kategori. Silakan buat kategori terlebih dahulu sebelum menambah destinasi.', isError: true);
      return;
    }

    final nameCtrl = TextEditingController(text: item?['nama']?.toString() ?? '');
    final descCtrl = TextEditingController(text: item?['deskripsi']?.toString() ?? '');
    final locCtrl = TextEditingController(text: item?['lokasi']?.toString() ?? '');
    final photoCtrl = TextEditingController(text: item?['foto_url']?.toString() ?? '');
    int? selectedCat = _toInt(item?['kategori_id']) ?? _toInt(categories.first['id']);
    bool active = item?['aktif'] ?? true;

    if (!mounted) return;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        final formKey = GlobalKey<FormState>();
        return StatefulBuilder(
          builder: (context, setDlgState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(item == null ? 'Tambah Destinasi' : 'Ubah Destinasi'),
              content: SizedBox(
                width: 440,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<int>(
                          initialValue: categories.any((c) => _toInt(c['id']) == selectedCat) ? selectedCat : null,
                          decoration: const InputDecoration(labelText: 'Pilih Kategori'),
                          items: categories.map((c) {
                            return DropdownMenuItem<int>(
                              value: _toInt(c['id']),
                              child: Text((c['nama'] ?? 'Kategori').toString()),
                            );
                          }).toList(),
                          validator: (v) => v == null ? 'Pilih kategori.' : null,
                          onChanged: (v) => setDlgState(() => selectedCat = v),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(labelText: 'Nama Objek Wisata'),
                          validator: (v) => (v == null || v.trim().length < 2) ? 'Nama minimal 2 karakter.' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: locCtrl,
                          decoration: const InputDecoration(labelText: 'Lokasi (Kota / Kabupaten)'),
                          validator: (v) => (v == null || v.trim().length < 2) ? 'Lokasi minimal 2 karakter.' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: photoCtrl,
                          decoration: const InputDecoration(
                            labelText: 'URL Foto Destinasi (opsional, contoh: https://...)',
                            prefixIcon: Icon(Icons.image_outlined),
                          ),
                          keyboardType: TextInputType.url,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(labelText: 'Deskripsi Objek Wisata'),
                          validator: (v) => (v == null || v.trim().length < 2) ? 'Deskripsi minimal 2 karakter.' : null,
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Status Destinasi Aktif'),
                          value: active,
                          onChanged: (v) => setDlgState(() => active = v),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _adminTeal),
                  onPressed: () {
                    if (formKey.currentState!.validate() && selectedCat != null) {
                      Navigator.pop(context, {
                        'kategori_id': selectedCat,
                        'nama': nameCtrl.text.trim(),
                        'lokasi': locCtrl.text.trim(),
                        'deskripsi': descCtrl.text.trim(),
                        'foto_url': photoCtrl.text.trim().isEmpty ? null : photoCtrl.text.trim(),
                        'aktif': active,
                      });
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null) return;
    try {
      if (item == null) {
        await api.createDestination(result);
        _notify('Destinasi berhasil ditambahkan.');
      } else {
        final id = _toInt(item['id']);
        if (id == null) return;
        await api.updateDestination(id, result);
        _notify('Destinasi berhasil diperbarui.');
      }
      _reload();
    } catch (e) {
      _notify(e.toString(), isError: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Destinasi?'),
        content: Text('Destinasi "${item['nama']}" akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final id = _toInt(item['id']);
      if (id == null) return;
      await api.deleteDestination(id);
      _notify('Destinasi berhasil dihapus.');
      _reload();
    } catch (e) {
      _notify(e.toString(), isError: true);
    }
  }

  Future<void> _seedJambiDestinations() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: _adminTeal),
            SizedBox(width: 10),
            Text('Muat Koleksi Wisata Jambi'),
          ],
        ),
        content: const Text(
          'Tambahkan 8 destinasi wisata populer Jambi secara otomatis?\n\n'
          '• Gunung Kerinci\n'
          '• Danau Kaco\n'
          '• Kebun Teh Kayu Aro\n'
          '• Bukit Tempurung Garden\n'
          '• Air Terjun Telun Berasap\n'
          '• Wisata Alam Batang Asai\n'
          '• Pondok Buluh Muaro Panco\n'
          '• Bukit Rayo Sarolangun\n\n'
          'Lengkap dengan foto, lokasi, deskripsi, dan jadwal tiket kunjungannya.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _adminTeal),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Muat Sekarang'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final categories = await api.getCategories();
    if (categories.isEmpty) {
      _notify('Silakan buat minimal 1 kategori terlebih dahulu.', isError: true);
      return;
    }
    final defaultCatId = _toInt(categories.first['id'])!;

    final listWisata = [
      {
        'nama': 'Gunung Kerinci',
        'lokasi': 'Kayu Aro, Kerinci',
        'deskripsi': 'Gunung berapi tertinggi di Indonesia dengan ketinggian 3.805 mdpl dan panorama alam memukau.',
        'foto_url': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e0/Mount_Kerinci.jpg/1280px-Mount_Kerinci.jpg',
        'harga': 25000,
        'kuota': 50,
      },
      {
        'nama': 'Danau Kaco',
        'lokasi': 'Lempur, Kerinci',
        'deskripsi': 'Danau alami dengan air biru bening berkilau bagaikan kaca di tengah rimbunnya hutan TNKS.',
        'foto_url': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e',
        'harga': 15000,
        'kuota': 40,
      },
      {
        'nama': 'Kebun Teh Kayu Aro',
        'lokasi': 'Kayu Aro, Kerinci',
        'deskripsi': 'Kebun teh tertua di Indonesia dan tertinggi kedua di dunia dengan latar megahnya Gunung Kerinci.',
        'foto_url': 'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf',
        'harga': 10000,
        'kuota': 100,
      },
      {
        'nama': 'Bukit Tempurung Garden',
        'lokasi': 'Lubuk Bangkar, Sarolangun',
        'deskripsi': 'Wisata perbukitan asri dengan hamparan taman bunga warna-warni dan pemandangan Sarolangun dari ketinggian.',
        'foto_url': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b',
        'harga': 15000,
        'kuota': 60,
      },
      {
        'nama': 'Air Terjun Telun Berasap',
        'lokasi': 'Telun Berasap, Kerinci',
        'deskripsi': 'Air terjun megah setinggi 50 meter dengan kabut air tebal menyerupai asap dan bias pelangi alami.',
        'foto_url': 'https://images.unsplash.com/photo-1432405972618-c60b0225b8f9',
        'harga': 12000,
        'kuota': 75,
      },
      {
        'nama': 'Wisata Alam Batang Asai',
        'lokasi': 'Batang Asai, Sarolangun',
        'deskripsi': 'Aliran sungai jernih berhawa sejuk dengan jeram alami yang menantang untuk arung jeram dan susur sungai.',
        'foto_url': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470',
        'harga': 20000,
        'kuota': 30,
      },
      {
        'nama': 'Pondok Buluh Muaro Panco',
        'lokasi': 'Muaro Panco Barat, Merangin',
        'deskripsi': 'Destinasi rekreasi santai di tepian sungai dengan gazebo bambu tradisional dan kesejukan alami.',
        'foto_url': 'https://images.unsplash.com/photo-1448375240586-882707db888b',
        'harga': 10000,
        'kuota': 80,
      },
      {
        'nama': 'Bukit Rayo',
        'lokasi': 'Sarolangun',
        'deskripsi': 'Puncak bukit indah untuk menikmati panorama matahari terbit (sunrise) dan matahari terbenam (sunset).',
        'foto_url': 'https://images.unsplash.com/photo-1519681393784-d120267933ba',
        'harga': 10000,
        'kuota': 50,
      },
    ];

    int successCount = 0;
    final now = DateTime.now();
    for (int i = 0; i < listWisata.length; i++) {
      final w = listWisata[i];
      try {
        final dest = await api.createDestination({
          'kategori_id': defaultCatId,
          'nama': w['nama'],
          'lokasi': w['lokasi'],
          'deskripsi': w['deskripsi'],
          'foto_url': w['foto_url'],
          'aktif': true,
        });
        final destId = _toInt(dest['id']);
        if (destId != null) {
          final visitDate = now.add(Duration(days: (i % 7) + 1));
          final dateStr =
              '${visitDate.year}-${visitDate.month.toString().padLeft(2, '0')}-${visitDate.day.toString().padLeft(2, '0')}';
          await api.createSchedule({
            'destinasi_id': destId,
            'tanggal_kunjungan': dateStr,
            'harga_tiket': w['harga'],
            'kuota_total': w['kuota'],
            'kuota_tersedia': w['kuota'],
            'status': 'tersedia',
          }).catchError((_) => <String, dynamic>{});
        }
        successCount++;
      } catch (_) {}
    }
    _notify('$successCount wisata Jambi berhasil ditambahkan ke katalog!');
    _reload();
  }



  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _destinations,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _adminTeal));
        }
        if (snapshot.hasError) {
          return _AdminError(message: snapshot.error.toString(), onRetry: _reload);
        }
        final allItems = snapshot.data ?? [];
        final items = allItems.where((i) {
          final query = _search.toLowerCase();
          final name = (i['nama'] ?? '').toString().toLowerCase();
          final loc = (i['lokasi'] ?? '').toString().toLowerCase();
          final matchQuery = name.contains(query) || loc.contains(query);
          final matchCat = _filterCategory == null || _toInt(i['kategori_id']) == _filterCategory;
          return matchQuery && matchCat;
        }).toList();

        return RefreshIndicator(
          color: _adminTeal,
          onRefresh: () async => _reload(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 80),
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari destinasi atau lokasi...',
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey),
                  suffixIcon: _search.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => setState(() => _search = ''),
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _search = v.trim()),
              ),
              const SizedBox(height: 12),

              // Filter kategori chip
              if (_categoryMap.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('Semua Kategori'),
                        selected: _filterCategory == null,
                        onSelected: (_) => setState(() => _filterCategory = null),
                      ),
                      const SizedBox(width: 8),
                      ..._categoryMap.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(entry.value),
                            selected: _filterCategory == entry.key,
                            onSelected: (selected) {
                              setState(() => _filterCategory = selected ? entry.key : null);
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${items.length} Destinasi Wisata',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade700,
                      fontSize: 13,
                    ),
                  ),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _seedJambiDestinations,
                        icon: const Icon(Icons.auto_awesome, size: 15),
                        label: const Text('+ Wisata Jambi'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _adminTeal,
                          side: const BorderSide(color: _adminTeal),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: _addOrEdit,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Tambah'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (items.isEmpty)
                _AdminEmpty(
                  message: 'Tidak ada destinasi ditemukan.',
                  onAdd: _addOrEdit,
                )
              else
                ...items.map((item) {
                  final catName = _categoryMap[_toInt(item['kategori_id'])] ?? 'Kategori #${item['kategori_id']}';
                  final isAktif = item['aktif'] == true;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _adminBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if ((item['foto_url'] ?? '').toString().trim().isNotEmpty) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                item['foto_url'].toString().trim(),
                                height: 140,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  height: 80,
                                  color: Colors.blueGrey.shade50,
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.broken_image_rounded, size: 20, color: Colors.blueGrey.shade300),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Gagal memuat URL foto',
                                        style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade400),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: _adminTeal.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.landscape_rounded, color: _adminTeal, size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (item['nama'] ?? '-').toString(),
                                      style: const TextStyle(
                                        color: _adminInk,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        const Icon(Icons.place_outlined, size: 14, color: Colors.blueGrey),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '${item['lokasi'] ?? ''} • $catName',
                                            style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isAktif ? _adminTeal.withValues(alpha: 0.1) : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  isAktif ? 'Aktif' : 'Nonaktif',
                                  style: TextStyle(
                                    color: isAktif ? _adminTeal : Colors.grey.shade700,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if ((item['deskripsi'] ?? '').toString().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              (item['deskripsi'] ?? '').toString(),
                              style: TextStyle(color: Colors.blueGrey.shade700, fontSize: 13, height: 1.3),
                            ),
                          ],
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _addOrEdit(item),
                                icon: const Icon(Icons.edit_rounded, size: 16),
                                label: const Text('Ubah'),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: () => _delete(item),
                                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                                label: const Text('Hapus'),
                                style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

// =========================================================================
// 3. KELOLA JADWAL (MODERN, KUOTA BAR & DATE FILTER)
// =========================================================================
class _AdminSchedulesPage extends StatefulWidget {
  const _AdminSchedulesPage({super.key});

  @override
  State<_AdminSchedulesPage> createState() => _AdminSchedulesPageState();
}

class _AdminSchedulesPageState extends State<_AdminSchedulesPage> {
  late Future<List<Map<String, dynamic>>> _schedules;
  Map<int, String> _destinationMap = {};
  String _search = '';

  @override
  void initState() {
    super.initState();
    _schedules = _loadData();
  }

  Future<List<Map<String, dynamic>>> _loadData() async {
    final results = await Future.wait([
      api.getSchedules(),
      api.getDestinations(),
    ]);
    final dests = results[1];
    _destinationMap = {
      for (final d in dests)
        if (_toInt(d['id']) != null) _toInt(d['id'])!: (d['nama'] ?? 'Destinasi').toString(),
    };
    return results[0];
  }

  void _reload() {
    setState(() {
      _schedules = _loadData();
    });
  }

  void _notify(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade800 : _adminTealDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void tambah() => _addOrEdit();

  Future<void> _addOrEdit([Map<String, dynamic>? item]) async {
    final destinations = await api.getDestinations();
    if (destinations.isEmpty) {
      _notify('Belum ada destinasi. Silakan buat destinasi terlebih dahulu sebelum membuat jadwal.', isError: true);
      return;
    }

    int? selectedDest = _toInt(item?['destinasi_id']) ?? _toInt(destinations.first['id']);
    final dateCtrl = TextEditingController(text: item?['tanggal_kunjungan']?.toString() ?? '');
    final priceCtrl = TextEditingController(text: item?['harga_tiket']?.toString() ?? '15000');
    final quotaCtrl = TextEditingController(text: item?['kuota']?.toString() ?? '50');

    if (!mounted) return;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        final formKey = GlobalKey<FormState>();
        return StatefulBuilder(
          builder: (context, setDlgState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(item == null ? 'Tambah Jadwal Kunjungan' : 'Ubah Jadwal Kunjungan'),
              content: SizedBox(
                width: 440,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<int>(
                          initialValue: destinations.any((d) => _toInt(d['id']) == selectedDest) ? selectedDest : null,
                          decoration: const InputDecoration(labelText: 'Destinasi Wisata'),
                          items: destinations.map((d) {
                            return DropdownMenuItem<int>(
                              value: _toInt(d['id']),
                              child: Text((d['nama'] ?? 'Destinasi').toString()),
                            );
                          }).toList(),
                          validator: (v) => v == null ? 'Pilih destinasi.' : null,
                          onChanged: (v) => setDlgState(() => selectedDest = v),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: dateCtrl,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Tanggal Kunjungan (YYYY-MM-DD)',
                            suffixIcon: Icon(Icons.calendar_month_rounded),
                          ),
                          onTap: () async {
                            final current = DateTime.tryParse(dateCtrl.text);
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: current ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setDlgState(() {
                                dateCtrl.text =
                                    '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                              });
                            }
                          },
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Pilih tanggal kunjungan.' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Harga Tiket (Rp)'),
                          validator: (v) {
                            final val = int.tryParse(v ?? '');
                            return (val == null || val < 0) ? 'Harga tiket tidak valid.' : null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: quotaCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Kapasitas Kuota Total'),
                          validator: (v) {
                            final val = int.tryParse(v ?? '');
                            return (val == null || val < 1) ? 'Kuota minimal 1 tiket.' : null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _adminTeal),
                  onPressed: () {
                    if (formKey.currentState!.validate() && selectedDest != null) {
                      Navigator.pop(context, {
                        'destinasi_id': selectedDest,
                        'tanggal_kunjungan': dateCtrl.text.trim(),
                        'harga_tiket': int.parse(priceCtrl.text.trim()),
                        'kuota': int.parse(quotaCtrl.text.trim()),
                      });
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null) return;
    try {
      if (item == null) {
        await api.createSchedule(result);
        _notify('Jadwal kunjungan berhasil ditambahkan.');
      } else {
        final id = _toInt(item['id']);
        if (id == null) return;
        await api.updateSchedule(id, result);
        _notify('Jadwal kunjungan berhasil diperbarui.');
      }
      _reload();
    } catch (e) {
      _notify(e.toString(), isError: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Jadwal?'),
        content: Text('Jadwal tanggal ${item['tanggal_kunjungan']} akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final id = _toInt(item['id']);
      if (id == null) return;
      await api.deleteSchedule(id);
      _notify('Jadwal kunjungan berhasil dihapus.');
      _reload();
    } catch (e) {
      _notify(e.toString(), isError: true);
    }
  }



  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _schedules,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _adminTeal));
        }
        if (snapshot.hasError) {
          return _AdminError(message: snapshot.error.toString(), onRetry: _reload);
        }
        final allItems = snapshot.data ?? [];
        final items = allItems.where((i) {
          final query = _search.toLowerCase();
          final destName = (_destinationMap[_toInt(i['destinasi_id'])] ?? '').toLowerCase();
          final date = (i['tanggal_kunjungan'] ?? '').toString();
          return destName.contains(query) || date.contains(query);
        }).toList();

        return RefreshIndicator(
          color: _adminTeal,
          onRefresh: () async => _reload(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 80),
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari jadwal atau nama destinasi...',
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey),
                  suffixIcon: _search.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => setState(() => _search = ''),
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _search = v.trim()),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${items.length} Jadwal Kunjungan',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade700,
                      fontSize: 13,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addOrEdit,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Tambah'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (items.isEmpty)
                _AdminEmpty(
                  message: 'Tidak ada jadwal kunjungan ditemukan.',
                  onAdd: _addOrEdit,
                )
              else
                ...items.map((item) {
                  final destName = _destinationMap[_toInt(item['destinasi_id'])] ?? 'Destinasi #${item['destinasi_id']}';
                  final sisaKuota = _toInt(item['kuota_tersedia']) ?? _toInt(item['kuota']) ?? 0;
                  final totalKuota = _toInt(item['kuota']) ?? 0;
                  final progress = totalKuota > 0 ? (sisaKuota / totalKuota).clamp(0.0, 1.0) : 0.0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _adminBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.event_available_rounded, color: Color(0xFFD97706), size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      destName,
                                      style: const TextStyle(
                                        color: _adminInk,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Jadwal #${item['id']} • ${item['tanggal_kunjungan']}',
                                      style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                _rupiah(item['harga_tiket']),
                                style: const TextStyle(
                                  color: _adminTeal,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Kuota Progress Bar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Sisa Kuota: $sisaKuota dari $totalKuota tiket',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: sisaKuota > 0 ? Colors.blueGrey.shade700 : Colors.red.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${(progress * 100).toInt()}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: sisaKuota > 0 ? _adminTeal : Colors.red.shade700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey.shade100,
                            color: sisaKuota > 0 ? _adminTeal : Colors.red.shade600,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _addOrEdit(item),
                                icon: const Icon(Icons.edit_rounded, size: 16),
                                label: const Text('Ubah'),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: () => _delete(item),
                                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                                label: const Text('Hapus'),
                                style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

// =========================================================================
// 4. KELOLA PENGGUNA (ROLE FILTER & PROFILE DETAILS)
// =========================================================================
class _AdminUsersPage extends StatefulWidget {
  const _AdminUsersPage({super.key});

  @override
  State<_AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<_AdminUsersPage> {
  late Future<List<Map<String, dynamic>>> _users;
  String _search = '';
  String? _filterRole;

  @override
  void initState() {
    super.initState();
    _users = api.getUsers();
  }

  void _reload() {
    setState(() {
      _users = api.getUsers();
    });
  }

  void _notify(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade800 : _adminTealDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void tambah() => _addOrEdit();

  Future<void> _addOrEdit([Map<String, dynamic>? item]) async {
    final isEditing = item != null;
    final nameCtrl = TextEditingController(text: item?['nama']?.toString() ?? '');
    final emailCtrl = TextEditingController(text: item?['email']?.toString() ?? '');
    final passCtrl = TextEditingController();
    String role = item?['role']?.toString() ?? 'pengunjung';
    bool active = item?['aktif'] ?? true;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        final formKey = GlobalKey<FormState>();
        return StatefulBuilder(
          builder: (context, setDlgState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(isEditing ? 'Ubah Pengguna' : 'Tambah Pengguna Baru'),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                          validator: (v) => (v == null || v.trim().length < 2) ? 'Nama minimal 2 karakter.' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Alamat Email'),
                          validator: (v) {
                            final val = v?.trim() ?? '';
                            return (val.contains('@') && val.split('@').last.contains('.'))
                                ? null
                                : 'Format email tidak valid.';
                          },
                        ),
                        if (!isEditing) ...[
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: passCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(labelText: 'Password Awal (min. 8 karakter)'),
                            validator: (v) => (v == null || v.length < 8) ? 'Password minimal 8 karakter.' : null,
                          ),
                        ],
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: role,
                          decoration: const InputDecoration(labelText: 'Hak Akses / Role'),
                          items: const [
                            DropdownMenuItem(value: 'pengunjung', child: Text('Pengunjung (Customer)')),
                            DropdownMenuItem(value: 'admin', child: Text('Admin (Pengelola)')),
                          ],
                          onChanged: (v) {
                            if (v != null) setDlgState(() => role = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Akun Aktif'),
                          value: active,
                          onChanged: (v) => setDlgState(() => active = v),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _adminTeal),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final payload = <String, dynamic>{
                        'nama': nameCtrl.text.trim(),
                        'email': emailCtrl.text.trim(),
                        'role': role,
                        'aktif': active,
                      };
                      if (!isEditing) {
                        payload['password'] = passCtrl.text;
                      }
                      Navigator.pop(context, payload);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null) return;
    try {
      if (item == null) {
        await api.createUser(result);
        _notify('Pengguna baru berhasil dibuat.');
      } else {
        final id = _toInt(item['id']);
        if (id == null) return;
        await api.updateUser(id, result);
        _notify('Data pengguna berhasil diperbarui.');
      }
      _reload();
    } catch (e) {
      _notify(e.toString(), isError: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final currentUserId = _toInt(api.currentUser?['id']);
    final targetId = _toInt(item['id']);
    if (currentUserId == targetId) {
      _notify('Anda tidak dapat menghapus akun Anda sendiri.', isError: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Akun Pengguna?'),
        content: Text('Akun "${item['nama']}" (${item['email']}) akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      if (targetId == null) return;
      await api.deleteUser(targetId);
      _notify('Akun berhasil dihapus.');
      _reload();
    } catch (e) {
      _notify(e.toString(), isError: true);
    }
  }



  @override
  Widget build(BuildContext context) {
    final currentUserId = _toInt(api.currentUser?['id']);
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _users,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _adminTeal));
        }
        if (snapshot.hasError) {
          return _AdminError(message: snapshot.error.toString(), onRetry: _reload);
        }
        final allItems = snapshot.data ?? [];
        final items = allItems.where((i) {
          final query = _search.toLowerCase();
          final name = (i['nama'] ?? '').toString().toLowerCase();
          final email = (i['email'] ?? '').toString().toLowerCase();
          final matchQuery = name.contains(query) || email.contains(query);
          final matchRole = _filterRole == null || i['role'] == _filterRole;
          return matchQuery && matchRole;
        }).toList();

        return RefreshIndicator(
          color: _adminTeal,
          onRefresh: () async => _reload(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 80),
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari nama atau email pengguna...',
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey),
                  suffixIcon: _search.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => setState(() => _search = ''),
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _search = v.trim()),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  FilterChip(
                    label: const Text('Semua'),
                    selected: _filterRole == null,
                    onSelected: (_) => setState(() => _filterRole = null),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Pengunjung'),
                    selected: _filterRole == 'pengunjung',
                    onSelected: (sel) => setState(() => _filterRole = sel ? 'pengunjung' : null),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Admin'),
                    selected: _filterRole == 'admin',
                    onSelected: (sel) => setState(() => _filterRole = sel ? 'admin' : null),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${items.length} Pengguna Terdaftar',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade700,
                      fontSize: 13,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addOrEdit,
                    icon: const Icon(Icons.person_add_rounded, size: 16),
                    label: const Text('Tambah'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (items.isEmpty)
                _AdminEmpty(
                  message: 'Tidak ada data pengguna ditemukan.',
                  onAdd: _addOrEdit,
                )
              else
                ...items.map((item) {
                  final isMe = _toInt(item['id']) == currentUserId;
                  final role = item['role']?.toString() ?? 'pengunjung';
                  final isAktif = item['aktif'] == true;
                  final isAdmin = role == 'admin';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _adminBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: isAdmin ? const Color(0xFFE2F2EE) : const Color(0xFFEFF6FF),
                                child: Icon(
                                  isAdmin ? Icons.admin_panel_settings_rounded : Icons.person_rounded,
                                  color: isAdmin ? _adminTeal : const Color(0xFF2563EB),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          (item['nama'] ?? '-').toString(),
                                          style: const TextStyle(
                                            color: _adminInk,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16,
                                          ),
                                        ),
                                        if (isMe) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.amber.shade100,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Text('Anda', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      (item['email'] ?? '').toString(),
                                      style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isAdmin ? _adminTeal.withValues(alpha: 0.1) : Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      isAdmin ? 'Admin' : 'Pengunjung',
                                      style: TextStyle(
                                        color: isAdmin ? _adminTeal : Colors.blue.shade800,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isAktif ? 'Aktif' : 'Nonaktif',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isAktif ? Colors.green.shade700 : Colors.red.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _addOrEdit(item),
                                icon: const Icon(Icons.edit_rounded, size: 16),
                                label: const Text('Ubah'),
                              ),
                              if (!isMe) ...[
                                const SizedBox(width: 8),
                                TextButton.icon(
                                  onPressed: () => _delete(item),
                                  icon: const Icon(Icons.delete_outline_rounded, size: 16),
                                  label: const Text('Hapus'),
                                  style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

// =========================================================================
// 5. KELOLA PEMESANAN (STATUS CHIPS & QUICK CONFIRM)
// =========================================================================
class _AdminBookingsPage extends StatefulWidget {
  const _AdminBookingsPage({super.key});

  @override
  State<_AdminBookingsPage> createState() => _AdminBookingsPageState();
}

class _AdminBookingsPageState extends State<_AdminBookingsPage> {
  late Future<List<Map<String, dynamic>>> _bookings;
  String _search = '';
  String? _filterStatus;

  @override
  void initState() {
    super.initState();
    _bookings = api.getBookings();
  }

  void _reload() {
    setState(() {
      _bookings = api.getBookings();
    });
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade800 : _adminTealDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _changeStatus(Map<String, dynamic> booking, String status) async {
    if (status == 'dibatalkan') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Batalkan Pemesanan?'),
          content: const Text('Kuota jadwal akan dikembalikan dan tiket terkait otomatis ikut dibatalkan.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Kembali')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Batalkan'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    final id = _toInt(booking['id']);
    final scheduleId = _toInt(booking['jadwal_id']);
    final count = _toInt(booking['jumlah_tiket']);
    if (id == null || scheduleId == null || count == null) return;
    try {
      await api.updateBooking(id, jadwalId: scheduleId, jumlahTiket: count, status: status);
      _reload();
      _showMessage('Status pemesanan berhasil diperbarui.');
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Pemesanan?'),
        content: Text('Pemesanan "${item['kode_pemesanan'] ?? ''}" akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final id = _toInt(item['id']);
      if (id == null) return;
      await api.deleteBooking(id);
      _reload();
      _showMessage('Pemesanan berhasil dihapus.');
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    }
  }

  Future<void> _edit(Map<String, dynamic> item) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _BookingEditDialog(booking: item),
    );
    if (result == null) return;
    try {
      final id = _toInt(item['id']);
      if (id == null) return;
      await api.updateBooking(
        id,
        jadwalId: result['jadwal_id'] as int,
        jumlahTiket: result['jumlah_tiket'] as int,
        status: result['status'] as String,
      );
      _reload();
      _showMessage('Pemesanan berhasil diperbarui.');
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    }
  }

  Future<void> _detail(Map<String, dynamic> item) async {
    try {
      final id = _toInt(item['id']);
      if (id == null) return;
      final booking = await api.getBooking(id);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text((booking['kode_pemesanan'] ?? 'Detail Pemesanan').toString()),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _DetailLine('Pemesan', booking['nama_pemesan']),
                  _DetailLine('Email', booking['email']),
                  _DetailLine('Jadwal ID', '#${booking['jadwal_id']}'),
                  _DetailLine('Jumlah tiket', '${booking['jumlah_tiket']} tiket'),
                  _DetailLine('Total', _rupiah(booking['total_harga'])),
                  _DetailLine('Status', _statusLabel(booking['status'])),
                  const Divider(height: 24),
                  const Text('Daftar Tiket Terbit', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  for (final ticket in (booking['tiket'] as List? ?? []))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.confirmation_number_outlined, size: 16, color: _adminTeal),
                          const SizedBox(width: 8),
                          Expanded(child: Text('${ticket['kode_tiket']}')),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: ticket['status'] == 'aktif' ? _adminTeal.withValues(alpha: 0.1) : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${ticket['status']}',
                              style: TextStyle(
                                fontSize: 11,
                                color: ticket['status'] == 'aktif' ? _adminTeal : Colors.red.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
          ],
        ),
      );
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    }
  }



  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _bookings,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _adminTeal));
        }
        if (snapshot.hasError) {
          return _AdminError(message: snapshot.error.toString(), onRetry: _reload);
        }
        final allItems = snapshot.data ?? [];
        final items = allItems.where((i) {
          final query = _search.toLowerCase();
          final code = (i['kode_pemesanan'] ?? '').toString().toLowerCase();
          final name = (i['nama_pemesan'] ?? '').toString().toLowerCase();
          final email = (i['email'] ?? '').toString().toLowerCase();
          final matchQuery = code.contains(query) || name.contains(query) || email.contains(query);
          final matchStatus = _filterStatus == null || i['status'] == _filterStatus;
          return matchQuery && matchStatus;
        }).toList();

        return RefreshIndicator(
          color: _adminTeal,
          onRefresh: () async => _reload(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 80),
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari kode, nama, atau email pemesan...',
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey),
                  suffixIcon: _search.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => setState(() => _search = ''),
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _search = v.trim()),
              ),
              const SizedBox(height: 12),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Semua Status'),
                      selected: _filterStatus == null,
                      onSelected: (_) => setState(() => _filterStatus = null),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Menunggu Bayar'),
                      selected: _filterStatus == 'menunggu_pembayaran',
                      onSelected: (sel) => setState(() => _filterStatus = sel ? 'menunggu_pembayaran' : null),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Terkonfirmasi'),
                      selected: _filterStatus == 'terkonfirmasi',
                      onSelected: (sel) => setState(() => _filterStatus = sel ? 'terkonfirmasi' : null),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Dibatalkan'),
                      selected: _filterStatus == 'dibatalkan',
                      onSelected: (sel) => setState(() => _filterStatus = sel ? 'dibatalkan' : null),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Text(
                '${items.length} Pemesanan Terdaftar',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey.shade700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),

              if (items.isEmpty)
                const _AdminEmpty(message: 'Tidak ada pemesanan ditemukan.')
              else
                ...items.map((item) {
                  final status = item['status']?.toString() ?? '';
                  final canConfirm = status == 'menunggu_pembayaran';
                  final canCancel = status == 'menunggu_pembayaran' || status == 'terkonfirmasi';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _adminBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF059669), size: 20),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  (item['kode_pemesanan'] ?? '').toString(),
                                  style: const TextStyle(
                                    color: _adminInk,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              _AdminStatusChip(status: status),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${item['nama_pemesan'] ?? ''} • ${item['email'] ?? ''}',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Jadwal #${item['jadwal_id']} • ${item['jumlah_tiket']} tiket • Total: ${_rupiah(item['total_harga'])}',
                            style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 13),
                          ),
                          const SizedBox(height: 14),
                          const Divider(height: 1),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _detail(item),
                                icon: const Icon(Icons.info_outline_rounded, size: 16),
                                label: const Text('Detail'),
                              ),
                              if (status != 'dibatalkan')
                                OutlinedButton.icon(
                                  onPressed: () => _edit(item),
                                  icon: const Icon(Icons.edit_rounded, size: 16),
                                  label: const Text('Ubah'),
                                ),
                              if (canConfirm)
                                FilledButton.tonalIcon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _adminTeal.withValues(alpha: 0.12),
                                    foregroundColor: _adminTealDark,
                                  ),
                                  onPressed: () => _changeStatus(item, 'terkonfirmasi'),
                                  icon: const Icon(Icons.check_rounded, size: 16),
                                  label: const Text('Konfirmasi'),
                                ),
                              if (canCancel)
                                TextButton.icon(
                                  onPressed: () => _changeStatus(item, 'dibatalkan'),
                                  icon: const Icon(Icons.cancel_outlined, size: 16),
                                  label: const Text('Batalkan'),
                                  style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
                                ),
                              if (status == 'dibatalkan')
                                TextButton.icon(
                                  onPressed: () => _delete(item),
                                  icon: const Icon(Icons.delete_outline_rounded, size: 16),
                                  label: const Text('Hapus'),
                                  style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

class _BookingEditDialog extends StatefulWidget {
  const _BookingEditDialog({required this.booking});

  final Map<String, dynamic> booking;

  @override
  State<_BookingEditDialog> createState() => _BookingEditDialogState();
}

class _BookingEditDialogState extends State<_BookingEditDialog> {
  late Future<List<Map<String, dynamic>>> _schedules;
  late int? _scheduleId = _toInt(widget.booking['jadwal_id']);
  late int? _count = _toInt(widget.booking['jumlah_tiket']);
  late String _status = widget.booking['status']?.toString() ?? 'menunggu_pembayaran';

  @override
  void initState() {
    super.initState();
    _schedules = api.getSchedules();
  }



  @override
  Widget build(BuildContext context) {
    final canEditBooking = widget.booking['status'] == 'menunggu_pembayaran';
    const allowedStatuses = ['menunggu_pembayaran', 'terkonfirmasi', 'dibatalkan'];

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Ubah Data Pemesanan'),
      content: SizedBox(
        width: 420,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _schedules,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _adminTeal)));
            }
            final schedules = snapshot.data ?? [];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: schedules.any((item) => _toInt(item['id']) == _scheduleId) ? _scheduleId : null,
                  decoration: const InputDecoration(labelText: 'Pilih Jadwal'),
                  items: schedules.map((item) {
                    return DropdownMenuItem<int>(
                      value: _toInt(item['id']),
                      child: Text(
                        '#${item['id']} • ${item['tanggal_kunjungan']} (${_rupiah(item['harga_tiket'])})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: canEditBooking ? (value) => setState(() => _scheduleId = value) : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _count?.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah Tiket'),
                  readOnly: !canEditBooking,
                  onChanged: (value) => _count = int.tryParse(value),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: allowedStatuses.contains(_status) ? _status : allowedStatuses.first,
                  decoration: const InputDecoration(labelText: 'Status Pemesanan'),
                  items: allowedStatuses.map((value) {
                    return DropdownMenuItem(value: value, child: Text(_statusLabel(value)));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _status = value);
                  },
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _adminTeal),
          onPressed: () {
            if (_scheduleId == null || _count == null || _count! <= 0) return;
            Navigator.pop(context, {
              'jadwal_id': _scheduleId,
              'jumlah_tiket': _count,
              'status': _status,
            });
          },
          child: const Text('Simpan Perubahan'),
        ),
      ],
    );
  }
}

// =========================================================================
// 6. KELOLA TIKET (SEARCH & STATUS MANAGEMENT)
// =========================================================================
class _AdminTicketsPage extends StatefulWidget {
  const _AdminTicketsPage({super.key});

  @override
  State<_AdminTicketsPage> createState() => _AdminTicketsPageState();
}

class _AdminTicketsPageState extends State<_AdminTicketsPage> {
  late Future<List<Map<String, dynamic>>> _tickets;
  String _filter = '';
  String? _filterStatus;

  @override
  void initState() {
    super.initState();
    _tickets = api.getTickets();
  }

  void _reload() {
    setState(() {
      _tickets = api.getTickets();
    });
  }

  void _notify(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade800 : _adminTealDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _toggle(Map<String, dynamic> ticket) async {
    final status = ticket['status'] == 'aktif' ? 'dibatalkan' : 'aktif';
    try {
      final id = _toInt(ticket['id']);
      if (id == null) return;
      await api.updateTicket(id, status: status);
      _reload();
      _notify('Status tiket diubah menjadi $status.');
    } catch (error) {
      _notify(error.toString(), isError: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Tiket?'),
        content: Text('Tiket "${ticket['kode_tiket']}" akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final id = _toInt(ticket['id']);
      if (id == null) return;
      await api.deleteTicket(id);
      _reload();
      _notify('Tiket berhasil dihapus.');
    } catch (e) {
      _notify(e.toString(), isError: true);
    }
  }



  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _tickets,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _adminTeal));
        }
        if (snapshot.hasError) {
          return _AdminError(message: snapshot.error.toString(), onRetry: _reload);
        }
        var allItems = snapshot.data ?? [];
        var items = allItems.where((t) {
          final code = (t['kode_tiket'] ?? '').toString().toLowerCase();
          final pid = (t['pemesanan_id'] ?? '').toString();
          final matchQuery = _filter.isEmpty || code.contains(_filter) || pid.contains(_filter);
          final matchStatus = _filterStatus == null || t['status'] == _filterStatus;
          return matchQuery && matchStatus;
        }).toList();

        return RefreshIndicator(
          color: _adminTeal,
          onRefresh: () async => _reload(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 80),
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari kode tiket / pemesanan ID...',
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey),
                  suffixIcon: _filter.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => setState(() => _filter = ''),
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _filter = v.trim().toLowerCase()),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  FilterChip(
                    label: const Text('Semua'),
                    selected: _filterStatus == null,
                    onSelected: (_) => setState(() => _filterStatus = null),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Aktif'),
                    selected: _filterStatus == 'aktif',
                    onSelected: (sel) => setState(() => _filterStatus = sel ? 'aktif' : null),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Dibatalkan'),
                    selected: _filterStatus == 'dibatalkan',
                    onSelected: (sel) => setState(() => _filterStatus = sel ? 'dibatalkan' : null),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Text(
                '${items.length} Tiket Ditemukan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey.shade700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),

              if (items.isEmpty)
                const _AdminEmpty(message: 'Tidak ada data tiket ditemukan.')
              else
                ...items.map((item) {
                  final isAktif = item['status'] == 'aktif';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _adminBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isAktif
                                  ? const Color(0xFFEC4899).withValues(alpha: 0.12)
                                  : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.confirmation_number_rounded,
                              color: isAktif ? const Color(0xFFDB2777) : Colors.red.shade700,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (item['kode_tiket'] ?? 'Tiket').toString(),
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Pemesanan #${item['pemesanan_id']}',
                                  style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          _AdminStatusChip(status: item['status']?.toString() ?? 'aktif'),
                          const SizedBox(width: 8),
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert_rounded, color: Colors.blueGrey),
                            onSelected: (val) {
                              if (val == 'toggle') _toggle(item);
                              if (val == 'delete') _delete(item);
                            },
                            itemBuilder: (ctx) => [
                              PopupMenuItem(
                                value: 'toggle',
                                child: Text(isAktif ? 'Batalkan Tiket' : 'Aktifkan Tiket'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Hapus Tiket', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

// =========================================================================
// 7. KELOLA TRANSAKSI (RECEIPT CARDS & MANUAL ADD)
// =========================================================================
class _AdminTransactionsPage extends StatefulWidget {
  const _AdminTransactionsPage({super.key});

  @override
  State<_AdminTransactionsPage> createState() => _AdminTransactionsPageState();
}

class _AdminTransactionsPageState extends State<_AdminTransactionsPage> {
  late Future<List<Map<String, dynamic>>> _transactions;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _transactions = api.getTransactions();
  }

  void _reload() {
    setState(() {
      _transactions = api.getTransactions();
    });
  }

  void _notify(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade800 : _adminTealDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void tambah() => _addOrEdit();

  Future<void> _addOrEdit([Map<String, dynamic>? item]) async {
    final bookings = await api.getBookings();
    if (bookings.isEmpty && item == null) {
      _notify('Belum ada data pemesanan di database.', isError: true);
      return;
    }

    int? selectedBooking = _toInt(item?['pemesanan_id']) ?? (bookings.isNotEmpty ? _toInt(bookings.first['id']) : null);
    final amountCtrl = TextEditingController(text: item?['jumlah']?.toString() ?? '50000');
    final statusCtrl = TextEditingController(text: item?['status']?.toString() ?? 'terkonfirmasi');

    if (!mounted) return;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        final formKey = GlobalKey<FormState>();
        return StatefulBuilder(
          builder: (context, setDlgState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(item == null ? 'Tambah Transaksi Manual' : 'Ubah Data Transaksi'),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item == null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber.shade200),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline_rounded, color: Colors.orange, size: 20),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Transaksi normal dibuat otomatis saat checkout. Form ini untuk penyesuaian khusus.',
                                    style: TextStyle(fontSize: 12, height: 1.3),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        DropdownButtonFormField<int>(
                          initialValue: selectedBooking,
                          decoration: const InputDecoration(labelText: 'Tautkan ke Pemesanan'),
                          items: bookings.map((b) {
                            return DropdownMenuItem<int>(
                              value: _toInt(b['id']),
                              child: Text(
                                '#${b['id']} - ${b['kode_pemesanan']} (${b['nama_pemesan']})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          validator: (v) => v == null ? 'Pilih pemesanan.' : null,
                          onChanged: (v) => setDlgState(() => selectedBooking = v),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: amountCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Jumlah Pembayaran (Rp)'),
                          validator: (v) {
                            final val = int.tryParse(v ?? '');
                            return (val == null || val < 0) ? 'Masukkan jumlah uang valid.' : null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: statusCtrl,
                          decoration: const InputDecoration(labelText: 'Status Transaksi (misal: terkonfirmasi)'),
                          validator: (v) => (v == null || v.trim().length < 3) ? 'Status minimal 3 karakter.' : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _adminTeal),
                  onPressed: () {
                    if (formKey.currentState!.validate() && selectedBooking != null) {
                      Navigator.pop(context, {
                        'pemesanan_id': selectedBooking,
                        'jumlah': int.parse(amountCtrl.text.trim()),
                        'status': statusCtrl.text.trim(),
                      });
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null) return;
    try {
      if (item == null) {
        await api.createTransaction(result);
        _notify('Transaksi berhasil dicatat.');
      } else {
        final id = _toInt(item['id']);
        if (id == null) return;
        await api.updateTransaction(id, result);
        _notify('Transaksi berhasil diperbarui.');
      }
      _reload();
    } catch (e) {
      _notify(e.toString(), isError: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Transaksi?'),
        content: Text('Transaksi "${item['kode_transaksi']}" akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final id = _toInt(item['id']);
      if (id == null) return;
      await api.deleteTransaction(id);
      _reload();
      _notify('Transaksi berhasil dihapus.');
    } catch (e) {
      _notify(e.toString(), isError: true);
    }
  }



  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _transactions,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _adminTeal));
        }
        if (snapshot.hasError) {
          return _AdminError(message: snapshot.error.toString(), onRetry: _reload);
        }
        final allItems = snapshot.data ?? [];
        final items = allItems.where((i) {
          final query = _search.toLowerCase();
          final code = (i['kode_transaksi'] ?? '').toString().toLowerCase();
          final pid = (i['pemesanan_id'] ?? '').toString();
          return code.contains(query) || pid.contains(query);
        }).toList();

        return RefreshIndicator(
          color: _adminTeal,
          onRefresh: () async => _reload(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 80),
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari kode transaksi atau ID pemesanan...',
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey),
                  suffixIcon: _search.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => setState(() => _search = ''),
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _search = v.trim()),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${items.length} Riwayat Transaksi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade700,
                      fontSize: 13,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addOrEdit,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Tambah Manual'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (items.isEmpty)
                _AdminEmpty(
                  message: 'Belum ada transaksi tercatat.',
                  onAdd: _addOrEdit,
                )
              else
                ...items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _adminBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3B82F6).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF2563EB), size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (item['kode_transaksi'] ?? 'Transaksi').toString(),
                                      style: const TextStyle(
                                        color: _adminInk,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Pemesanan #${item['pemesanan_id']} • Status: ${item['status']}',
                                      style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                _rupiah(item['jumlah']),
                                style: const TextStyle(
                                  color: _adminTeal,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _addOrEdit(item),
                                icon: const Icon(Icons.edit_rounded, size: 16),
                                label: const Text('Ubah'),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: () => _delete(item),
                                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                                label: const Text('Hapus'),
                                style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

// =========================================================================
// HELPER WIDGETS & UTILS
// =========================================================================

class _AdminStatusChip extends StatelessWidget {
  const _AdminStatusChip({required this.status});

  final String status;



  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'terkonfirmasi' || 'aktif' => _adminTeal,
      'dibatalkan' => Colors.red.shade700,
      _ => Colors.orange.shade800,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AdminError extends StatelessWidget {
  const _AdminError({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;



  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.cloud_off_rounded, size: 40, color: Colors.red.shade700),
            ),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Data',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: _adminInk),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 13, height: 1.4),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: _adminTeal),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AdminEmpty extends StatelessWidget {
  const _AdminEmpty({required this.message, this.onAdd});

  final String message;
  final VoidCallback? onAdd;



  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _adminTeal.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.inbox_rounded, size: 36, color: _adminTeal),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 13, height: 1.4),
            ),
            if (onAdd != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Tambah Data Baru'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.label, this.value);

  final String label;
  final dynamic value;



  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(label, style: const TextStyle(color: Colors.blueGrey, fontSize: 13)),
          ),
          Expanded(
            child: Text(
              (value ?? '-').toString(),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

String _rupiah(dynamic value) {
  final amount = _toInt(value);
  if (amount == null) return '-';
  final digits = amount.toString();
  final output = StringBuffer('Rp ');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) output.write('.');
    output.write(digits[i]);
  }
  return output.toString();
}

String _statusLabel(dynamic value) => switch (value?.toString()) {
  'menunggu_pembayaran' => 'Menunggu pembayaran',
  'terkonfirmasi' => 'Terkonfirmasi',
  'dibatalkan' => 'Dibatalkan',
  'aktif' => 'Aktif',
  _ => (value ?? 'Status').toString(),
};
