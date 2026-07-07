import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/seminar_model.dart';
import '../../../data/providers/seminar_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/status_badge.dart';
import 'participants_screen.dart';

class PanitiaSeminarScreen extends StatefulWidget {
  const PanitiaSeminarScreen({super.key});
  @override
  State<PanitiaSeminarScreen> createState() => _PanitiaSeminarScreenState();
}

class _PanitiaSeminarScreenState extends State<PanitiaSeminarScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SeminarProvider>().fetchPanitiaSeminars();
    });
  }

  Future<void> _delete(int id, String title) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Seminar',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Yakin ingin menghapus "$title"?',
            style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true && mounted) {
      final res = await context.read<SeminarProvider>().deleteSeminar(id);
      if (mounted) {
        if (res) {
          AppUtils.showSuccess(context, 'Seminar dihapus');
        } else {
          AppUtils.showError(context, 'Gagal menghapus seminar');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kelola Seminar'),
        backgroundColor: AppColors.secondary,
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const SeminarFormScreen())),
        backgroundColor: AppColors.secondary,
        icon: const Icon(Icons.add_rounded),
        label: Text('Tambah Seminar',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: Consumer<SeminarProvider>(
        builder: (_, prov, __) {
          if (prov.isLoading && prov.panitiaSeminars.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (prov.panitiaSeminars.isEmpty) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.event_busy_rounded, size: 72, color: AppColors.textHint),
                const SizedBox(height: 16),
                Text('Belum ada seminar',
                    style: GoogleFonts.poppins(
                        color: AppColors.textSecondary, fontSize: 14)),
                const SizedBox(height: 8),
                Text('Tambah seminar dengan tombol di bawah',
                    style: GoogleFonts.poppins(
                        color: AppColors.textHint, fontSize: 12)),
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: prov.fetchPanitiaSeminars,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              itemCount: prov.panitiaSeminars.length,
              itemBuilder: (_, i) {
                final s = prov.panitiaSeminars[i];
                return _PanitiaSeminarCard(
                  seminar: s,
                  onEdit: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => SeminarFormScreen(seminar: s))),
                  onDelete: () => _delete(s.id, s.title),
                  onViewParticipants: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ParticipantsScreen(
                          seminarId: s.id, title: s.title))),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _PanitiaSeminarCard extends StatelessWidget {
  final SeminarModel seminar;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onViewParticipants;

  const _PanitiaSeminarCard({
    required this.seminar,
    required this.onEdit,
    required this.onDelete,
    required this.onViewParticipants,
  });

  @override
  Widget build(BuildContext context) {
    final s = seminar;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          // Status bar top
          Container(
            height: 5,
            decoration: BoxDecoration(
              color: s.status.statusColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(s.title,
                      style: GoogleFonts.poppins(
                          fontSize: 15, fontWeight: FontWeight.w700),
                      maxLines: 2, overflow: TextOverflow.ellipsis)),
                  StatusBadge(status: s.status, small: true),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Icon(Icons.person_outline, size: 13, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(s.speaker,
                        style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(AppUtils.formatDate(s.date),
                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(width: 10),
                  Icon(Icons.location_on_outlined, size: 13, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(s.location,
                        style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
                const SizedBox(height: 12),
                // Quota + pending
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${s.registeredCount}/${s.quota} peserta',
                        style: GoogleFonts.poppins(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            color: AppColors.secondary)),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: s.quota > 0
                            ? (s.registeredCount / s.quota).clamp(0.0, 1.0) : 0,
                        minHeight: 5,
                        backgroundColor: AppColors.divider,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.secondary),
                      ),
                    ),
                  ])),
                  if ((s.pendingCount ?? 0) > 0) ...[
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.warningLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('${s.pendingCount} pending',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.warning,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ]),
                const Divider(height: 20),
                Row(children: [
                  Expanded(child: GestureDetector(
                    onTap: onViewParticipants,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.people_rounded, size: 16, color: AppColors.secondary),
                        const SizedBox(width: 6),
                        Text('Peserta', style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.secondary,
                            fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  )),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.infoLight,
                        borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.edit_rounded,
                          size: 18, color: AppColors.info),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onDelete,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.errorLight,
                        borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.delete_rounded,
                          size: 18, color: AppColors.error),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Form Tambah/Edit Seminar ─────────────────────────────────────────────────
class SeminarFormScreen extends StatefulWidget {
  final SeminarModel? seminar; // null = create, not null = edit
  const SeminarFormScreen({super.key, this.seminar});
  @override
  State<SeminarFormScreen> createState() => _SeminarFormScreenState();
}

class _SeminarFormScreenState extends State<SeminarFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl, _descCtrl, _speakerCtrl,
      _locationCtrl, _quotaCtrl, _dateCtrl, _startCtrl, _endCtrl;
  String _category = 'teknologi';
  String _status = 'draft';
  bool _saving = false;
  XFile? _selectedPoster;

  String _cleanDate(String? d) {
    if (d == null || d.isEmpty) return '';
    return d.split('T').first;
  }

  String _cleanTime(String? t) {
    if (t == null || t.isEmpty) return '';
    final parts = t.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return t;
  }

  @override
  void initState() {
    super.initState();
    final s = widget.seminar;
    _titleCtrl    = TextEditingController(text: s?.title ?? '');
    _descCtrl     = TextEditingController(text: s?.description ?? '');
    _speakerCtrl  = TextEditingController(text: s?.speaker ?? '');
    _locationCtrl = TextEditingController(text: s?.location ?? '');
    _quotaCtrl    = TextEditingController(text: s != null ? s.quota.toString() : '');
    _dateCtrl     = TextEditingController(text: _cleanDate(s?.date));
    _startCtrl    = TextEditingController(text: _cleanTime(s?.startTime));
    _endCtrl      = TextEditingController(text: _cleanTime(s?.endTime));
    _category     = s?.category ?? 'teknologi';
    _status       = s?.status ?? 'draft';
  }

  Future<void> _pickPoster(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 70);
    if (pickedFile != null) {
      setState(() => _selectedPoster = pickedFile);
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) {
      _dateCtrl.text = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (t != null) {
      ctrl.text = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final data = {
      'title': _titleCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'speaker': _speakerCtrl.text.trim(),
      'location': _locationCtrl.text.trim(),
      'date': _dateCtrl.text,
      'start_time': _startCtrl.text,
      'end_time': _endCtrl.text,
      'quota': _quotaCtrl.text,
      'category': _category,
      'status': _status,
    };

    final prov = context.read<SeminarProvider>();
    bool ok;
    if (widget.seminar != null) {
      ok = await prov.updateSeminar(widget.seminar!.id, data, poster: _selectedPoster);
    } else {
      ok = await prov.createSeminar(data, poster: _selectedPoster);
    }

    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      AppUtils.showSuccess(context,
          widget.seminar != null ? 'Seminar diperbarui' : 'Seminar berhasil dibuat');
      Navigator.pop(context);
    } else {
      AppUtils.showError(context, prov.error ?? 'Gagal menyimpan seminar');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.seminar != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Seminar' : 'Tambah Seminar'),
        backgroundColor: AppColors.secondary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildPosterPicker(),
            const SizedBox(height: 20),
            _field('Judul Seminar', _titleCtrl,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 14),
            _field('Deskripsi', _descCtrl, maxLines: 4,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 14),
            _field('Pemateri', _speakerCtrl,
                icon: Icons.person_outline,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 14),
            _field('Lokasi', _locationCtrl,
                icon: Icons.location_on_outlined,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 14),
            _field('Tanggal', _dateCtrl,
                icon: Icons.calendar_today_outlined,
                readOnly: true, onTap: _pickDate,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _field('Waktu Mulai', _startCtrl,
                  icon: Icons.access_time_outlined,
                  readOnly: true, onTap: () => _pickTime(_startCtrl),
                  validator: (v) => v!.isEmpty ? 'Wajib' : null)),
              const SizedBox(width: 12),
              Expanded(child: _field('Waktu Selesai', _endCtrl,
                  icon: Icons.access_time_filled_outlined,
                  readOnly: true, onTap: () => _pickTime(_endCtrl),
                  validator: (v) => v!.isEmpty ? 'Wajib' : null)),
            ]),
            const SizedBox(height: 14),
            _field('Kuota Peserta', _quotaCtrl,
                icon: Icons.people_outline,
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 14),
            _dropdownField('Kategori', _category,
                ['teknologi','bisnis','kesehatan','pendidikan','seni','hukum','lingkungan','lainnya'],
                (v) => setState(() => _category = v!)),
            const SizedBox(height: 14),
            _dropdownField('Status', _status,
                ['draft','open','closed','cancelled'],
                (v) => setState(() => _status = v!)),
            const SizedBox(height: 28),
            AppButton(
              text: isEdit ? 'Simpan Perubahan' : 'Buat Seminar',
              width: double.infinity,
              isLoading: _saving,
              color: AppColors.secondary,
              icon: Icons.save_rounded,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {
    int maxLines = 1, String? Function(String?)? validator,
    IconData? icon, bool readOnly = false, VoidCallback? onTap,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.poppins(
          fontSize: 13, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          prefixIcon: icon != null
              ? Icon(icon, size: 18, color: AppColors.textHint) : null,
        ),
      ),
    ]);
  }

  Widget _buildPosterPicker() {
    final hasExistingPoster = widget.seminar?.posterUrl != null && _selectedPoster == null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Poster Seminar', style: GoogleFonts.poppins(
            fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              builder: (_) => SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.photo_library_rounded),
                      title: const Text('Pilih dari Galeri'),
                      onTap: () {
                        Navigator.pop(context);
                        _pickPoster(ImageSource.gallery);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.camera_alt_rounded),
                      title: const Text('Ambil dari Kamera'),
                      onTap: () {
                        Navigator.pop(context);
                        _pickPoster(ImageSource.camera);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          child: Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.divider.withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
              image: _selectedPoster != null 
                  ? DecorationImage(image: NetworkImage(_selectedPoster!.path), fit: BoxFit.cover)
                  : null,
            ),
            child: _selectedPoster == null
                ? (hasExistingPoster
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CachedNetworkImage(
                          imageUrl: widget.seminar!.posterUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) => const Icon(Icons.error),
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_rounded, size: 48, color: AppColors.textHint),
                          const SizedBox(height: 8),
                          Text('Upload Poster (Opsional)', 
                              style: GoogleFonts.poppins(color: AppColors.textHint, fontSize: 13)),
                        ],
                      ))
                : Stack(
                    children: [
                      Positioned(
                        top: 8, right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _dropdownField(String label, String value, List<String> items,
      ValueChanged<String?> onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.poppins(
          fontSize: 13, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        value: value,
        items: items.map((i) => DropdownMenuItem(
            value: i,
            child: Text(i[0].toUpperCase() + i.substring(1),
                style: GoogleFonts.poppins(fontSize: 13)))).toList(),
        onChanged: onChanged,
        decoration: const InputDecoration(),
      ),
    ]);
  }

  @override
  void dispose() {
    for (final c in [_titleCtrl, _descCtrl, _speakerCtrl, _locationCtrl,
        _quotaCtrl, _dateCtrl, _startCtrl, _endCtrl]) c.dispose();
    super.dispose();
  }
}
