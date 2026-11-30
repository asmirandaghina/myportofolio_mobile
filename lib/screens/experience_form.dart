import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  String _category = 'full-time';
  String _periodLabel = '';
  String _thumbnail = '';
  String _description = '';
  bool _isSubmitting = false;

  final RegExp _periodPattern = RegExp(
    r'^(\d{4})\s*-\s*(\d{4}|Sekarang)$',
    caseSensitive: false,
  );

  bool _isValidHttpUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      _title = '';
      _category = 'full-time';
      _periodLabel = '';
      _thumbnail = '';
      _description = '';
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final apiClient = context.read<ApiClient>();
    final authState = context.read<AuthState>();
    final messenger = ScaffoldMessenger.of(context);

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;
    final token = authState.token;
    if (token == null) return;

    final newExperience = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      periodLabel: _periodLabel.trim(),
      thumbnail: _thumbnail.trim(),
    );

    setState(() {
      _isSubmitting = true;
    });
    try {
      final created = await apiClient.createExperience(
        newExperience,
        token: token,
      );
      if (!mounted) return;
      final viewList = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Pengalaman berhasil ditambahkan!'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Judul: ${created.title}'),
                  Text('Kategori: ${created.categoryDisplay}'),
                  Text(
                    'Periode: ${created.periodLabel.isEmpty ? "-" : created.periodLabel}',
                  ),
                  Text(
                    'URL Gambar: ${created.thumbnail.isEmpty ? "-" : created.thumbnail}',
                  ),
                  Text('Deskripsi: ${created.description}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Tambah lagi'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Lihat daftar'),
              ),
            ],
          );
        },
      );
      if (!mounted) return;
      if (viewList ?? false) {
        // Layar daftar dibuat baru sehingga langsung mengambil data terbaru.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const ExperienceListScreen(),
          ),
        );
      } else {
        _resetForm();
      }
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // Token ditolak: akhiri sesi dan minta login ulang.
        await authState.logout();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Sesi berakhir. Silakan login kembali.'),
          ),
        );
        if (!mounted) return;
        await ensureLoggedIn(context);
      } else if (e.statusCode == 403) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Hanya superuser yang boleh menambah data (403).'),
          ),
        );
      } else if (e.statusCode == 400) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Data ditolak server (400). Periksa kembali isian.'),
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(content: Text('Gagal menyimpan (${e.statusCode}).')),
        );
      }
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Tidak dapat terhubung ke server.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Tambah Pengalaman')),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: 'Asisten Dosen PBP',
                    labelText: 'Judul',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (value) => _title = value,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul tidak boleh kosong!';
                    }
                    if (value.trim().length > 255) {
                      return 'Judul maksimal 255 karakter!';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  initialValue: _category,
                  items: experienceCategories.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _category = value;
                      });
                    }
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: '2022 - 2025',
                    labelText: 'Periode',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (value) => _periodLabel = value,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return null;
                    }
                    final text = value.trim();
                    if (text.length > 50) {
                      return 'Periode maksimal 50 karakter!';
                    }
                    final match = _periodPattern.firstMatch(text);
                    if (match == null) {
                      return 'Gunakan format 2022 - 2025 atau 2022 - Sekarang!';
                    }
                    final startYear = int.parse(match.group(1)!);
                    final endYear = int.tryParse(match.group(2)!);
                    if (endYear != null && endYear < startYear) {
                      return 'Tahun selesai tidak boleh sebelum tahun mulai!';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    hintText: 'https://contoh.com/gambar.jpg (opsional)',
                    labelText: 'URL Gambar (Opsional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (value) => _thumbnail = value,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return null;
                    }
                    if (!_isValidHttpUrl(value.trim())) {
                      return 'Masukkan URL yang valid (diawali http:// atau https://)!';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Deskripsi',
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (value) => _description = value,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Deskripsi tidak boleh kosong!';
                    }
                    return null;
                  },
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(Colors.indigo),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Simpan',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}