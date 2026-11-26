import 'package:flutter/material.dart';

import 'screens/admin_dashboard.dart';
import 'services/api_service.dart';

const _ink = Color(0xFF17324D);
const _teal = Color(0xFF087E78);
const _canvas = Color(0xFFF4F7F8);

void main() {
  runApp(const ReservasiApp());
}

class ReservasiApp extends StatefulWidget {
  const ReservasiApp({super.key});

  @override
  State<ReservasiApp> createState() => _ReservasiAppState();
}

class _ReservasiAppState extends State<ReservasiApp> {
  bool sudahLogin = false;
  String? role;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jelajah',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _teal,
          primary: _teal,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _canvas,
          foregroundColor: _ink,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _canvas,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE5EAED)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _teal, width: 1.5),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _teal,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFEAF0F1)),
          ),
        ),
      ),
      home: sudahLogin
          ? role == 'admin'
                ? AdminDashboard(
                    saatLogout: () {
                      api.logout();
                      setState(() {
                        sudahLogin = false;
                        role = null;
                      });
                    },
                  )
                : HalamanUtama(
                    saatLogout: () {
                      api.logout();
                      setState(() {
                        sudahLogin = false;
                        role = null;
                      });
                    },
                  )
          : HalamanLogin(
              saatLogin: () => setState(() {
                role = api.currentUser?['role'] as String?;
                sudahLogin = true;
              }),
            ),
    );
  }
}

class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key, required this.saatLogin});

  final VoidCallback saatLogin;

  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin> {
  final _formKey = GlobalKey<FormState>();
  final nama = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool modeDaftar = false;
  bool sedangProses = false;
  bool passwordTerlihat = false;

  @override
  void dispose() {
    nama.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> kirim() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => sedangProses = true);

    try {
      if (modeDaftar) {
        await api.register(
          nama: nama.text.trim(),
          email: email.text.trim(),
          password: password.text,
        );

        if (!mounted) return;
        setState(() => modeDaftar = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Akun berhasil dibuat. Silakan masuk.')),
        );
      } else {
        await api.login(email: email.text.trim(), password: password.text);
        widget.saatLogin();
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => sedangProses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = modeDaftar ? 'Mulai petualanganmu' : 'Senang bertemu lagi';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 190,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_teal, Color(0xFF35A89A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -14,
                          bottom: -34,
                          child: Icon(
                            Icons.landscape_rounded,
                            size: 190,
                            color: Colors.white.withValues(alpha: 0.13),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Icon(
                                Icons.explore_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'JELAJAH',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: Colors.white70,
                                          letterSpacing: 2,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Temukan tempat\nistimewa berikutnya.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      height: 1.15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(color: _ink, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    modeDaftar
                        ? 'Daftar untuk memesan tiket wisata.'
                        : 'Masuk untuk melihat dan mengelola pemesananmu.',
                    style: TextStyle(color: Colors.blueGrey.shade600),
                  ),
                  const SizedBox(height: 22),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (modeDaftar) ...[
                          TextFormField(
                            controller: nama,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Nama lengkap',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) =>
                                (value?.trim().length ?? 0) < 2
                                ? 'Nama minimal 2 karakter.'
                                : null,
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.mail_outline),
                          ),
                          validator: (value) {
                            final input = value?.trim() ?? '';
                            return input.contains('@') &&
                                    input.split('@').last.contains('.')
                                ? null
                                : 'Masukkan alamat email yang valid.';
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: password,
                          obscureText: !passwordTerlihat,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => kirim(),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => passwordTerlihat = !passwordTerlihat,
                              ),
                              icon: Icon(
                                passwordTerlihat
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                              tooltip: passwordTerlihat
                                  ? 'Sembunyikan password'
                                  : 'Tampilkan password',
                            ),
                          ),
                          validator: (value) {
                            final input = value ?? '';
                            if (input.isEmpty) return 'Password wajib diisi.';
                            if (modeDaftar && input.length < 8) {
                              return 'Password minimal 8 karakter.';
                            }
                            if (input.length > 72) {
                              return 'Password maksimal 72 karakter.';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: sedangProses ? null : kirim,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    child: sedangProses
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(modeDaftar ? 'Buat akun' : 'Masuk'),
                  ),
                  TextButton(
                    onPressed: sedangProses
                        ? null
                        : () => setState(() => modeDaftar = !modeDaftar),
                    child: Text(
                      modeDaftar
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key, required this.saatLogout});

  final VoidCallback saatLogout;

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int tabTerpilih = 0;
  final _pemesananKey = GlobalKey<_HalamanPemesananState>();
  final _tiketKey = GlobalKey<_HalamanTiketState>();
  final _transaksiKey = GlobalKey<_HalamanTransaksiState>();
  final _profilKey = GlobalKey<_HalamanProfilState>();

  void _muatUlangAktivitas() {
    _pemesananKey.currentState?.muatUlang();
    _tiketKey.currentState?.muatUlang();
    _transaksiKey.currentState?.muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.explore_rounded, color: _teal),
            const SizedBox(width: 8),
            Text(
              const [
                'Jelajah',
                'Pemesanan Saya',
                'Tiket Saya',
                'Transaksi',
                'Profil',
              ][tabTerpilih],
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: widget.saatLogout,
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Keluar',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: tabTerpilih,
        children: [
          HalamanJadwal(saatPemesanan: _muatUlangAktivitas),
          HalamanPemesanan(
            key: _pemesananKey,
            saatPerubahan: _muatUlangAktivitas,
          ),
          HalamanTiket(
            key: _tiketKey,
            saatPerubahan: _muatUlangAktivitas,
          ),
          HalamanTransaksi(key: _transaksiKey),
          HalamanProfil(key: _profilKey),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabTerpilih,
        onDestinationSelected: (index) {
          setState(() => tabTerpilih = index);
          if (index == 1) _pemesananKey.currentState?.muatUlang();
          if (index == 2) _tiketKey.currentState?.muatUlang();
          if (index == 3) _transaksiKey.currentState?.muatUlang();
          if (index == 4) _profilKey.currentState?.muatUlang();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.travel_explore_outlined),
            selectedIcon: Icon(Icons.travel_explore),
            label: 'Jelajah',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.airplane_ticket_outlined),
            selectedIcon: Icon(Icons.airplane_ticket),
            label: 'Tiket',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class HalamanJadwal extends StatefulWidget {
  const HalamanJadwal({super.key, required this.saatPemesanan});

  final VoidCallback saatPemesanan;

  @override
  State<HalamanJadwal> createState() => _HalamanJadwalState();
}

class _HalamanJadwalState extends State<HalamanJadwal> {
  late Future<_KatalogData> katalog;
  int? kategoriTerpilih;
  int? destinasiTerpilih;
  DateTime? tanggalTerpilih;

  @override
  void initState() {
    super.initState();
    katalog = _muatKatalog();
  }

  Future<_KatalogData> _muatKatalog() async {
    final values = await Future.wait([
      api.getCategories(),
      api.getDestinations(categoryId: kategoriTerpilih),
      api.getSchedules(
        destinasiId: destinasiTerpilih,
        tanggal: tanggalTerpilih == null ? null : _dateOnly(tanggalTerpilih!),
      ),
    ]);
    final destinations = values[1];
    final destinationIds = destinations
        .map((item) => _asInt(item['id']))
        .whereType<int>()
        .toSet();
    final schedules = kategoriTerpilih == null
        ? values[2]
        : values[2]
              .where(
                (item) => destinationIds.contains(
                  _asInt(item['destinasi_id']),
                ),
              )
              .toList();
    return _KatalogData(
      categories: values[0],
      destinations: destinations,
      schedules: schedules,
    );
  }

  void _muatUlang() {
    setState(() {
      katalog = _muatKatalog();
    });
  }

  Future<void> pesan(Map<String, dynamic> item) async {
    final id = _asInt(item['id']);
    final harga = _asInt(item['harga_tiket']);
    final kuota = _asInt(item['kuota_tersedia']);
    if (id == null || harga == null || kuota == null) {
      _tampilkanPesan('Data jadwal dari server tidak lengkap.');
      return;
    }

    final jumlah = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LembarPesanan(harga: harga, kuota: kuota),
    );
    if (jumlah == null) return;

    try {
      final result = await api.createBooking(jadwalId: id, jumlahTiket: jumlah);
      if (!mounted) return;
      widget.saatPemesanan();
      _muatUlang();
      _tampilkanPesan(
        'Pemesanan ${result['kode_pemesanan'] ?? ''} berhasil dibuat.',
      );
    } catch (error) {
      if (mounted) _tampilkanPesan(error.toString());
    }
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_KatalogData>(
      future: katalog,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _StatusPanel(
            icon: Icons.wifi_off_rounded,
            title: 'Belum bisa memuat wisata',
            message: snapshot.error.toString(),
            actionLabel: 'Coba lagi',
            onAction: _muatUlang,
          );
        }

        final data = snapshot.data!;
        return RefreshIndicator(
          onRefresh: () async => _muatUlang(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_ink, Color(0xFF275878)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Rencanakan perjalananmu',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.75,
                                      ),
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Liburan seru\nberawal di sini.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 23,
                                      height: 1.15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 16,
                                        color: Color(0xFF82DCC9),
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'Pesan tiket dengan mudah',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.travel_explore_rounded,
                              size: 76,
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Jelajahi wisata',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: _ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pilih kategori, destinasi, dan tanggal kunjungan.',
                        style: TextStyle(color: Colors.blueGrey.shade600),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<int?>(
                        initialValue: kategoriTerpilih,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.category_outlined),
                          hintText: 'Semua kategori',
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Semua kategori'),
                          ),
                          ...data.categories.map(
                            (category) => DropdownMenuItem<int?>(
                              value: _asInt(category['id']),
                              child: Text(
                                (category['nama'] ?? 'Kategori').toString(),
                              ),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            kategoriTerpilih = value;
                            destinasiTerpilih = null;
                            katalog = _muatKatalog();
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int?>(
                        initialValue: destinasiTerpilih,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.place_outlined),
                          hintText: 'Semua destinasi',
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Semua destinasi'),
                          ),
                          ...data.destinations.map(
                            (destination) => DropdownMenuItem<int?>(
                              value: _asInt(destination['id']),
                              child: Text(
                                (destination['nama'] ?? 'Destinasi').toString(),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            destinasiTerpilih = value;
                            katalog = _muatKatalog();
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate:
                                      tanggalTerpilih ?? DateTime.now(),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime(2100),
                                );
                                if (date == null || !mounted) return;
                                setState(() {
                                  tanggalTerpilih = date;
                                  katalog = _muatKatalog();
                                });
                              },
                              icon: const Icon(Icons.calendar_month_outlined),
                              label: Text(
                                tanggalTerpilih == null
                                    ? 'Semua tanggal'
                                    : _formatTanggal(
                                        _dateOnly(tanggalTerpilih!),
                                      ),
                              ),
                            ),
                          ),
                          if (tanggalTerpilih != null) ...[
                            const SizedBox(width: 8),
                            IconButton.outlined(
                              onPressed: () {
                                setState(() {
                                  tanggalTerpilih = null;
                                  katalog = _muatKatalog();
                                });
                              },
                              icon: const Icon(Icons.close),
                              tooltip: 'Hapus filter tanggal',
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
              if (data.schedules.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _StatusPanel(
                    icon: Icons.event_busy_rounded,
                    title: 'Belum ada jadwal',
                    message:
                        'Coba pilih destinasi lain atau periksa lagi nanti.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverList.separated(
                    itemCount: data.schedules.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final item = data.schedules[index];
                      final destination = data.destinations
                          .where(
                            (value) =>
                                _asInt(value['id']) ==
                                _asInt(item['destinasi_id']),
                          )
                          .firstOrNull;
                      return _KartuJadwal(
                        item: item,
                        namaDestinasi:
                            (destination?['nama'] ?? 'Destinasi wisata')
                                .toString(),
                        lokasi: (destination?['lokasi'] ?? '').toString(),
                        fotoUrl: destination?['foto_url']?.toString(),
                        saatPesan: () => pesan(item),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _KatalogData {
  const _KatalogData({
    required this.categories,
    required this.destinations,
    required this.schedules,
  });

  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> destinations;
  final List<Map<String, dynamic>> schedules;
}

class _KartuJadwal extends StatelessWidget {
  const _KartuJadwal({
    required this.item,
    required this.namaDestinasi,
    required this.lokasi,
    this.fotoUrl,
    required this.saatPesan,
  });

  final Map<String, dynamic> item;
  final String namaDestinasi;
  final String lokasi;
  final String? fotoUrl;
  final VoidCallback saatPesan;

  @override
  Widget build(BuildContext context) {
    final harga = _asInt(item['harga_tiket']) ?? 0;
    final tersedia = _asInt(item['kuota_tersedia']) ?? 0;
    final tanggal = _formatTanggal(item['tanggal_kunjungan']);
    final hasPhoto = fotoUrl != null && fotoUrl!.trim().isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasPhoto)
            Image.network(
              fotoUrl!.trim(),
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 70,
                color: const Color(0xFFE4F4F0),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.forest_rounded, color: _teal, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      namaDestinasi,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: _teal),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!hasPhoto) ...[
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4F4F0),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.forest_rounded,
                          color: _teal,
                          size: 29,
                        ),
                      ),
                      const SizedBox(width: 13),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            namaDestinasi,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (lokasi.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              lokasi,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.blueGrey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (tersedia == 0)
                      const _LabelStatus(label: 'Habis', warna: Color(0xFFB63F39))
                    else
                      _LabelStatus(label: '$tersedia tersedia', warna: _teal),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 17,
                      color: _teal,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        tanggal,
                        style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      _formatRupiah(harga),
                      style: const TextStyle(
                        color: _teal,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      ' / tiket',
                      style: TextStyle(color: Colors.blueGrey.shade500),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton.tonal(
                  onPressed: tersedia > 0 ? saatPesan : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    backgroundColor: const Color(0xFFE6F4F1),
                    foregroundColor: _teal,
                    disabledBackgroundColor: const Color(0xFFF0F2F3),
                disabledForegroundColor: Colors.blueGrey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: Text(tersedia > 0 ? 'Pilih jadwal' : 'Kuota habis'),
            ),
          ],
        ),
      ),
    ],
  ),
);
  }
}

class _LembarPesanan extends StatefulWidget {
  const _LembarPesanan({required this.harga, required this.kuota});

  final int harga;
  final int kuota;

  @override
  State<_LembarPesanan> createState() => _LembarPesananState();
}

class _LembarPesananState extends State<_LembarPesanan> {
  int jumlah = 1;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE3E5),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Pesan tiket',
              style: TextStyle(
                color: _ink,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Pilih jumlah tiket yang kamu butuhkan.',
              style: TextStyle(color: Colors.blueGrey.shade600),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Jumlah tiket',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton.outlined(
                  onPressed: jumlah > 1 ? () => setState(() => jumlah--) : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 42,
                  child: Text(
                    '$jumlah',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton.outlined(
                  onPressed: jumlah < widget.kuota
                      ? () => setState(() => jumlah++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: _canvas,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total pembayaran',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    _formatRupiah(widget.harga * jumlah),
                    style: const TextStyle(
                      color: _teal,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.pop(context, jumlah),
              child: const Text('Lanjutkan pemesanan'),
            ),
          ],
        ),
      ),
    );
  }
}

class HalamanPemesanan extends StatefulWidget {
  const HalamanPemesanan({super.key, required this.saatPerubahan});

  final VoidCallback saatPerubahan;
  @override
  State<HalamanPemesanan> createState() => _HalamanPemesananState();
}

class _HalamanPemesananState extends State<HalamanPemesanan> {
  late Future<List<Map<String, dynamic>>> pemesanan;

  @override
  void initState() {
    super.initState();
    pemesanan = api.getBookings();
  }

  void muatUlang() {
    if (mounted) {
      setState(() {
        pemesanan = api.getBookings();
      });
    }
  }

  void _pesan(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _batalkan(Map<String, dynamic> item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan pemesanan?'),
        content: const Text(
          'Tiket akan dibatalkan dan kuota jadwal dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      final id = _asInt(item['id']);
      final jadwalId = _asInt(item['jadwal_id']);
      final jumlah = _asInt(item['jumlah_tiket']);
      if (id == null || jadwalId == null || jumlah == null) {
        throw ApiException('Data pemesanan tidak valid.');
      }
      await api.updateBooking(
        id,
        jadwalId: jadwalId,
        jumlahTiket: jumlah,
        status: 'dibatalkan',
      );
      if (!mounted) return;
      muatUlang();
      widget.saatPerubahan();
      _pesan('Pemesanan berhasil dibatalkan.');
    } catch (error) {
      if (mounted) _pesan(error.toString());
    }
  }

  Future<void> _tambahTiket(Map<String, dynamic> item) async {
    final controller = TextEditingController(text: '1');
    final count = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah tiket'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Jumlah tiket'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text);
              if (value != null && value > 0) Navigator.pop(context, value);
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (count == null) return;
    try {
      final id = _asInt(item['id']);
      if (id == null) throw ApiException('ID pemesanan tidak valid.');
      await api.addBookingTickets(id, count);
      if (!mounted) return;
      muatUlang();
      widget.saatPerubahan();
      _pesan('Tiket berhasil ditambahkan.');
    } catch (error) {
      if (mounted) _pesan(error.toString());
    }
  }

  Future<void> _detail(Map<String, dynamic> item) async {
    try {
      final id = _asInt(item['id']);
      if (id == null) throw ApiException('ID pemesanan tidak valid.');
      final detail = await api.getBooking(id);
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (detail['kode_pemesanan'] ?? 'Detail pemesanan').toString(),
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _BarisInfo(
                  label: 'Status',
                  value: _labelStatus(detail['status']),
                ),
                _BarisInfo(
                  label: 'Jadwal',
                  value: '#${detail['jadwal_id']}',
                ),
                _BarisInfo(
                  label: 'Jumlah tiket',
                  value: '${detail['jumlah_tiket']} tiket',
                ),
                _BarisInfo(
                  label: 'Total',
                  value: _formatRupiah(_asInt(detail['total_harga']) ?? 0),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tiket',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                for (final ticket in (detail['tiket'] as List? ?? []))
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.airplane_ticket_outlined,
                      color: _teal,
                    ),
                    title: Text((ticket['kode_tiket'] ?? '-').toString()),
                    subtitle: Text((ticket['status'] ?? '-').toString()),
                  ),
              ],
            ),
          ),
        ),
      );
    } catch (error) {
      if (mounted) _pesan(error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: pemesanan,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _StatusPanel(
            icon: Icons.receipt_long_outlined,
            title: 'Riwayat belum bisa dimuat',
            message: snapshot.error.toString(),
            actionLabel: 'Coba lagi',
            onAction: muatUlang,
          );
        }

        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const _StatusPanel(
            icon: Icons.confirmation_number_outlined,
            title: 'Belum ada pemesanan',
            message: 'Pilih destinasi dan jadwal untuk memulai perjalananmu.',
          );
        }

        return RefreshIndicator(
          onRefresh: () async => muatUlang(),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final item = items[index];
              final tickets = item['tiket'] is List
                  ? (item['tiket'] as List).length
                  : _asInt(item['jumlah_tiket']) ?? 0;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            color: _teal,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              (item['kode_pemesanan'] ?? 'Pemesanan')
                                  .toString(),
                              style: const TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          _LabelStatus(
                            label: _labelStatus(item['status']),
                            warna: _warnaStatus(item['status']),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 13),
                        child: Divider(height: 1),
                      ),
                      _BarisInfo(
                        label: 'Jumlah tiket',
                        value: '$tickets tiket',
                      ),
                      const SizedBox(height: 9),
                      _BarisInfo(
                        label: 'Tanggal pesan',
                        value: _formatTanggal(item['dibuat_pada']),
                      ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Total',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            _formatRupiah(_asInt(item['total_harga']) ?? 0),
                            style: const TextStyle(
                              color: _teal,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          OutlinedButton(
                            onPressed: () => _detail(item),
                            child: const Text('Detail'),
                          ),
                          if (item['status'] != 'dibatalkan')
                            OutlinedButton(
                              onPressed: () => _tambahTiket(item),
                              child: const Text('Tambah tiket'),
                            ),
                          if (item['status'] == 'menunggu_pembayaran' ||
                              item['status'] == 'terkonfirmasi')
                            TextButton(
                              onPressed: () => _batalkan(item),
                              child: const Text('Batalkan'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class HalamanTiket extends StatefulWidget {
  const HalamanTiket({super.key, required this.saatPerubahan});

  final VoidCallback saatPerubahan;
  @override
  State<HalamanTiket> createState() => _HalamanTiketState();
}

class _HalamanTiketState extends State<HalamanTiket> {
  late Future<List<Map<String, dynamic>>> tiket;

  @override
  void initState() {
    super.initState();
    tiket = api.getTickets();
  }

  void muatUlang() {
    if (mounted) {
      setState(() {
        tiket = api.getTickets();
      });
    }
  }

  Future<void> _batalkan(Map<String, dynamic> item) async {
    try {
      final id = _asInt(item['id']);
      if (id == null) throw ApiException('ID tiket tidak valid.');
      await api.updateTicket(id, status: 'dibatalkan');
      if (!mounted) return;
      muatUlang();
      widget.saatPerubahan();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tiket dibatalkan.')));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: tiket,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _StatusPanel(
            icon: Icons.airplane_ticket_outlined,
            title: 'Tiket belum bisa dimuat',
            message: snapshot.error.toString(),
            actionLabel: 'Coba lagi',
            onAction: muatUlang,
          );
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const _StatusPanel(
            icon: Icons.airplane_ticket_outlined,
            title: 'Belum ada tiket',
            message: 'Tiket dari pemesananmu akan muncul di sini.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => muatUlang(),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.airplane_ticket_outlined,
                    color: _teal,
                  ),
                  title: Text(
                    (item['kode_tiket'] ?? 'Tiket').toString(),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    'Pemesanan #${item['pemesanan_id']} • ${item['status']}',
                  ),
                  trailing: item['status'] == 'aktif'
                      ? TextButton(
                          onPressed: () => _batalkan(item),
                          child: const Text('Batalkan'),
                        )
                      : const Icon(Icons.block, color: Colors.blueGrey),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class HalamanTransaksi extends StatefulWidget {
  const HalamanTransaksi({super.key});

  @override
  State<HalamanTransaksi> createState() => _HalamanTransaksiState();
}

class _HalamanTransaksiState extends State<HalamanTransaksi> {
  late Future<List<Map<String, dynamic>>> transaksi;

  @override
  void initState() {
    super.initState();
    transaksi = api.getTransactions();
  }

  void muatUlang() {
    if (mounted) {
      setState(() {
        transaksi = api.getTransactions();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: transaksi,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _StatusPanel(
            icon: Icons.receipt_long_outlined,
            title: 'Transaksi belum bisa dimuat',
            message: snapshot.error.toString(),
            actionLabel: 'Coba lagi',
            onAction: muatUlang,
          );
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const _StatusPanel(
            icon: Icons.receipt_long_outlined,
            title: 'Belum ada transaksi',
            message: 'Riwayat transaksi dari pemesananmu akan muncul di sini.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => muatUlang(),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.receipt_long_outlined,
                    color: _teal,
                  ),
                  title: Text(
                    (item['kode_transaksi'] ?? 'Transaksi').toString(),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    'Pemesanan #${item['pemesanan_id']} • ${item['status']}',
                  ),
                  trailing: Text(
                    _formatRupiah(_asInt(item['jumlah']) ?? 0),
                    style: const TextStyle(
                      color: _teal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class HalamanProfil extends StatefulWidget {
  const HalamanProfil({super.key});

  @override
  State<HalamanProfil> createState() => _HalamanProfilState();
}

class _HalamanProfilState extends State<HalamanProfil> {
  late Future<Map<String, dynamic>> profil;

  @override
  void initState() {
    super.initState();
    profil = api.getProfile();
  }

  void muatUlang() {
    if (mounted) {
      setState(() {
        profil = api.getProfile();
      });
    }
  }

  void _pesan(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _ubahProfil(Map<String, dynamic> user) async {
    final name = TextEditingController(text: user['nama']?.toString() ?? '');
    final email = TextEditingController(text: user['email']?.toString() ?? '');
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (name.text.trim().length >= 2 &&
                  email.text.contains('@') &&
                  email.text.split('@').last.contains('.')) {
                Navigator.pop(context, [name.text.trim(), email.text.trim()]);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    name.dispose();
    email.dispose();
    if (result == null) return;
    try {
      await api.updateProfile(nama: result[0], email: result[1]);
      if (!mounted) return;
      muatUlang();
      _pesan('Profil berhasil diperbarui.');
    } catch (error) {
      if (mounted) _pesan(error.toString());
    }
  }

  Future<void> _ubahPassword() async {
    final oldPassword = TextEditingController();
    final newPassword = TextEditingController();
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPassword,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password lama'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPassword,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password baru'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (oldPassword.text.isNotEmpty &&
                  newPassword.text.length >= 8 &&
                  newPassword.text.length <= 72) {
                Navigator.pop(context, [
                  oldPassword.text,
                  newPassword.text,
                ]);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    oldPassword.dispose();
    newPassword.dispose();
    if (result == null) return;
    try {
      await api.updatePassword(
        passwordLama: result[0],
        passwordBaru: result[1],
      );
      if (mounted) _pesan('Password berhasil diperbarui.');
    } catch (error) {
      if (mounted) _pesan(error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: profil,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _StatusPanel(
            icon: Icons.person_outline,
            title: 'Profil belum bisa dimuat',
            message: snapshot.error.toString(),
            actionLabel: 'Coba lagi',
            onAction: muatUlang,
          );
        }
        final user = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 34,
                      backgroundColor: Color(0xFFE4F4F0),
                      child: Icon(Icons.person, color: _teal, size: 34),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      (user['nama'] ?? '').toString(),
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text((user['email'] ?? '').toString()),
                    const SizedBox(height: 5),
                    Text(
                      _labelRole(user['role']),
                      style: TextStyle(color: Colors.blueGrey.shade600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.tonalIcon(
              onPressed: () => _ubahProfil(user),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Ubah profil'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _ubahPassword,
              icon: const Icon(Icons.lock_outline),
              label: const Text('Ubah password'),
            ),
          ],
        );
      },
    );
  }
}

class _BarisInfo extends StatelessWidget {
  const _BarisInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: Colors.blueGrey.shade600)),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _LabelStatus extends StatelessWidget {
  const _LabelStatus({required this.label, required this.warna});

  final String label;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: warna,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: Color(0xFFE4F4F0),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: _teal),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.blueGrey.shade600, height: 1.4),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.refresh),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

String _formatRupiah(int value) {
  final digits = value.toString();
  final result = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) result.write('.');
    result.write(digits[index]);
  }
  return 'Rp $result';
}

String _dateOnly(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

String _formatTanggal(dynamic value) {
  if (value == null) return '-';
  final parsed = DateTime.tryParse(value.toString());
  if (parsed == null) return value.toString();
  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${parsed.day} ${bulan[parsed.month - 1]} ${parsed.year}';
}

String _labelStatus(dynamic status) {
  return switch (status?.toString()) {
    'menunggu_pembayaran' => 'Menunggu pembayaran',
    'terkonfirmasi' => 'Terkonfirmasi',
    'dibatalkan' => 'Dibatalkan',
    _ => (status ?? 'Status').toString(),
  };
}

Color _warnaStatus(dynamic status) {
  return switch (status?.toString()) {
    'terkonfirmasi' => _teal,
    'dibatalkan' => const Color(0xFFB63F39),
    _ => const Color(0xFFB7791F),
  };
}

String _labelRole(dynamic role) {
  return switch (role?.toString()) {
    'admin' => 'Admin',
    'pengunjung' => 'Pengunjung',
    _ => (role ?? 'Pengguna').toString(),
  };
}
