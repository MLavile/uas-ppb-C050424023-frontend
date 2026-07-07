import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/providers/admin_provider.dart';
import '../../../core/utils/file_saver.dart';

class AdminReportScreen extends StatefulWidget {
  const AdminReportScreen({super.key});

  @override
  State<AdminReportScreen> createState() => _AdminReportScreenState();
}

class _AdminReportScreenState extends State<AdminReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Laporan & Rekapitulasi'),
        backgroundColor: const Color(0xFF0D1B5E),
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          indicatorColor: AppColors.accent,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Laporan Seminar'),
            Tab(text: 'Laporan Pendaftaran'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _SeminarReportTab(),
          _RegistrationReportTab(),
        ],
      ),
    );
  }
}

// ── TAB: LAPORAN SEMINAR ─────────────────────────────────────────────────────
class _SeminarReportTab extends StatefulWidget {
  const _SeminarReportTab();

  @override
  State<_SeminarReportTab> createState() => _SeminarReportTabState();
}

class _SeminarReportTabState extends State<_SeminarReportTab> {
  final _fromDateCtrl = TextEditingController();
  final _toDateCtrl = TextEditingController();
  String _category = '';
  String _status = '';
  List<dynamic> _data = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    final prov = context.read<AdminProvider>();
    final results = await prov.fetchSeminarReport(
      fromDate: _fromDateCtrl.text,
      toDate: _toDateCtrl.text,
      category: _category,
      status: _status,
    );
    if (mounted) {
      setState(() {
        _data = results;
        _loading = false;
      });
    }
  }

  void _export() {
    if (_data.isEmpty) {
      AppUtils.showError(context, 'Tidak ada data untuk diekspor');
      return;
    }
    final csv = StringBuffer();
    csv.writeln('ID,Judul,Pemateri,Kategori,Lokasi,Tanggal,Waktu Mulai,Waktu Selesai,Kuota,Terdaftar,Disetujui,Pending,Ditolak,Status,Dibuat Oleh');
    for (var item in _data) {
      csv.writeln(
        '${item['id']},'
        '"${item['title'].toString().replaceAll('"', '""')}",'
        '"${item['speaker'].toString().replaceAll('"', '""')}",'
        '"${item['category']}",'
        '"${item['location'].toString().replaceAll('"', '""')}",'
        '"${item['date']}",'
        '${item['start_time']},'
        '${item['end_time']},'
        '${item['quota']},'
        '${item['registered_count']},'
        '${item['approved_count']},'
        '${item['pending_count']},'
        '${item['rejected_count']},'
        '${item['status']},'
        '"${item['created_by'].toString().replaceAll('"', '""')}"'
      );
    }
    final now = DateTime.now();
    final filename = 'laporan_seminar_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.csv';
    saveFileWeb(csv.toString(), filename);
    AppUtils.showSuccess(context, 'Laporan berhasil diekspor (CSV)');
  }

  Future<void> _selectDate(TextEditingController ctrl) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) {
      setState(() {
        ctrl.text = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      });
      _fetch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filters Card
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _dateField('Dari Tanggal', _fromDateCtrl, () => _selectDate(_fromDateCtrl)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _dateField('Hingga Tanggal', _toDateCtrl, () => _selectDate(_toDateCtrl)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _dropdownField(
                      'Kategori',
                      _category,
                      ['', 'teknologi', 'bisnis', 'kesehatan', 'pendidikan', 'seni', 'hukum', 'lingkungan', 'lainnya'],
                      (val) {
                        setState(() => _category = val ?? '');
                        _fetch();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _dropdownField(
                      'Status',
                      _status,
                      ['', 'draft', 'open', 'closed', 'cancelled'],
                      (val) {
                        setState(() => _status = val ?? '');
                        _fetch();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _fromDateCtrl.clear();
                        _toDateCtrl.clear();
                        _category = '';
                        _status = '';
                      });
                      _fetch();
                    },
                    icon: const Icon(Icons.clear_all_rounded, size: 18),
                    label: const Text('Reset Filter'),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _export,
                    icon: const Icon(Icons.download_rounded, size: 18, color: Colors.white),
                    label: Text('Ekspor CSV', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // List
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _data.isEmpty
                  ? Center(
                      child: Text('Tidak ada data seminar',
                          style: GoogleFonts.poppins(color: AppColors.textSecondary)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _data.length,
                      itemBuilder: (_, i) {
                        final item = _data[i];
                        final catColor = AppUtils.categoryColor(item['category']);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: catColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      item['category'].toString().toUpperCase(),
                                      style: GoogleFonts.poppins(fontSize: 10, color: catColor, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    item['status'].toString().toUpperCase(),
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: item['status'] == 'open'
                                          ? AppColors.success
                                          : item['status'] == 'draft'
                                              ? AppColors.textSecondary
                                              : AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(item['title'] ?? '',
                                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.person_rounded, size: 14, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text('Pemateri: ${item['speaker']}',
                                        style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Text('${item['date']}  •  ${item['start_time']} - ${item['end_time']}',
                                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                                ],
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _miniInfo('Kuota', '${item['quota']}'),
                                  _miniInfo('Disetujui', '${item['approved_count']}'),
                                  _miniInfo('Pending', '${item['pending_count']}'),
                                  _miniInfo('Rate', '${item['fill_rate']}%'),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _miniInfo(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textHint)),
        Text(val, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _dateField(String label, TextEditingController ctrl, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          readOnly: true,
          onTap: onTap,
          decoration: InputDecoration(
            hintText: 'Pilih...',
            hintStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textHint),
            suffixIcon: const Icon(Icons.calendar_today_rounded, size: 16),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  Widget _dropdownField(String label, String val, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
          child: DropdownButtonFormField<String>(
            value: val,
            onChanged: onChanged,
            decoration: const InputDecoration(border: InputBorder.none),
            items: items
                .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e.isEmpty ? 'Semua' : e[0].toUpperCase() + e.substring(1),
                          style: GoogleFonts.poppins(fontSize: 12)),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}

// ── TAB: LAPORAN PENDAFTARAN ─────────────────────────────────────────────────
class _RegistrationReportTab extends StatefulWidget {
  const _RegistrationReportTab();

  @override
  State<_RegistrationReportTab> createState() => _RegistrationReportTabState();
}

class _RegistrationReportTabState extends State<_RegistrationReportTab> {
  final _fromDateCtrl = TextEditingController();
  final _toDateCtrl = TextEditingController();
  String _status = '';
  List<dynamic> _data = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    final prov = context.read<AdminProvider>();
    final results = await prov.fetchRegistrationReport(
      fromDate: _fromDateCtrl.text,
      toDate: _toDateCtrl.text,
      status: _status,
    );
    if (mounted) {
      setState(() {
        _data = results;
        _loading = false;
      });
    }
  }

  void _export() {
    if (_data.isEmpty) {
      AppUtils.showError(context, 'Tidak ada data untuk diekspor');
      return;
    }
    final csv = StringBuffer();
    csv.writeln('ID,Nama Mahasiswa,NIM,Email,Telepon,Judul Seminar,Tanggal Seminar,Lokasi,Kategori,Status,Catatan,Alasan Penolakan,Disetujui Oleh,Disetujui Pada,Tanggal Daftar');
    for (var item in _data) {
      csv.writeln(
        '${item['id']},'
        '"${item['mahasiswa_name'].toString().replaceAll('"', '""')}",'
        '"${item['mahasiswa_nim']}",'
        '"${item['mahasiswa_email']}",'
        '"${(item['mahasiswa_phone'] ?? '').toString().replaceAll('"', '""')}",'
        '"${item['seminar_title'].toString().replaceAll('"', '""')}",'
        '"${item['seminar_date']}",'
        '"${item['seminar_location'].toString().replaceAll('"', '""')}",'
        '"${item['seminar_category']}",'
        '${item['status']},'
        '"${(item['notes'] ?? '').toString().replaceAll('"', '""')}",'
        '"${(item['rejection_reason'] ?? '').toString().replaceAll('"', '""')}",'
        '"${(item['approved_by'] ?? '').toString().replaceAll('"', '""')}",'
        '"${item['approved_at'] ?? ''}",'
        '"${item['registered_at']}"'
      );
    }
    final now = DateTime.now();
    final filename = 'laporan_pendaftaran_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.csv';
    saveFileWeb(csv.toString(), filename);
    AppUtils.showSuccess(context, 'Laporan berhasil diekspor (CSV)');
  }

  Future<void> _selectDate(TextEditingController ctrl) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) {
      setState(() {
        ctrl.text = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      });
      _fetch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filters Card
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _dateField('Dari Tanggal', _fromDateCtrl, () => _selectDate(_fromDateCtrl)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _dateField('Hingga Tanggal', _toDateCtrl, () => _selectDate(_toDateCtrl)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _dropdownField(
                      'Status Pendaftaran',
                      _status,
                      ['', 'pending', 'approved', 'rejected'],
                      (val) {
                        setState(() => _status = val ?? '');
                        _fetch();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _fromDateCtrl.clear();
                        _toDateCtrl.clear();
                        _status = '';
                      });
                      _fetch();
                    },
                    icon: const Icon(Icons.clear_all_rounded, size: 18),
                    label: const Text('Reset Filter'),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _export,
                    icon: const Icon(Icons.download_rounded, size: 18, color: Colors.white),
                    label: Text('Ekspor CSV', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // List
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _data.isEmpty
                  ? Center(
                      child: Text('Tidak ada data pendaftaran',
                          style: GoogleFonts.poppins(color: AppColors.textSecondary)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _data.length,
                      itemBuilder: (_, i) {
                        final item = _data[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: Colors.indigo.shade50,
                                    child: Text(
                                      item['mahasiswa_name'] != null ? item['mahasiswa_name'][0].toUpperCase() : '?',
                                      style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.indigo),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item['mahasiswa_name'] ?? '-',
                                            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold)),
                                        Text('NIM: ${item['mahasiswa_nim']}',
                                            style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: item['status'] == 'approved'
                                          ? AppColors.successLight
                                          : item['status'] == 'rejected'
                                              ? AppColors.errorLight
                                              : AppColors.warningLight,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item['status'].toString().toUpperCase(),
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: item['status'] == 'approved'
                                            ? AppColors.success
                                            : item['status'] == 'rejected'
                                                ? AppColors.error
                                                : AppColors.warning,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 16),
                              Text('Seminar:', style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textHint, fontWeight: FontWeight.bold)),
                              Text(item['seminar_title'] ?? '',
                                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Text('Daftar pada: ${item['registered_at']}',
                                      style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                              if (item['notes'] != null && item['notes'].toString().trim().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                                  child: Text(
                                    'Catatan: "${item['notes']}"',
                                    style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _dateField(String label, TextEditingController ctrl, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          readOnly: true,
          onTap: onTap,
          decoration: InputDecoration(
            hintText: 'Pilih...',
            hintStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textHint),
            suffixIcon: const Icon(Icons.calendar_today_rounded, size: 16),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  Widget _dropdownField(String label, String val, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
          child: DropdownButtonFormField<String>(
            initialValue: val,
            onChanged: onChanged,
            decoration: const InputDecoration(border: InputBorder.none),
            items: items
                .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e.isEmpty ? 'Semua' : e[0].toUpperCase() + e.substring(1),
                          style: GoogleFonts.poppins(fontSize: 12)),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}
