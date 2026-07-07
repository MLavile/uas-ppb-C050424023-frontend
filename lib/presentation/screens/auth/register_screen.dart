import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../mahasiswa/mahasiswa_home.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _nimCtrl      = TextEditingController();
  final _phoneCtrl    = TextEditingController();
  final _pwCtrl       = TextEditingController();
  final _pwConfCtrl   = TextEditingController();

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register({
      'name': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'nim': _nimCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'password': _pwCtrl.text,
      'password_confirmation': _pwConfCtrl.text,
    });
    if (!mounted) return;
    if (ok) {
      AppUtils.showSuccess(context, 'Registrasi berhasil!');
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const MahasiswaHome()));
    } else {
      AppUtils.showError(context, auth.error ?? 'Registrasi gagal');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 18),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daftar Akun',
                            style: GoogleFonts.poppins(
                                fontSize: 20, fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        Text('Khusus mahasiswa',
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ],
                ),
              ),

              // Form
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          CustomTextField(
                            label: 'Nama Lengkap',
                            hint: 'Nama sesuai KTM',
                            controller: _nameCtrl,
                            prefixIcon: Icons.person_outline,
                            validator: (v) => v!.isEmpty ? 'Nama wajib diisi' : null,
                          ),
                          const SizedBox(height: 14),
                          CustomTextField(
                            label: 'Email',
                            hint: 'email@student.ac.id',
                            controller: _emailCtrl,
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              if (v!.isEmpty) return 'Email wajib diisi';
                              if (!v.contains('@')) return 'Email tidak valid';
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          CustomTextField(
                            label: 'NIM',
                            hint: 'Nomor Induk Mahasiswa',
                            controller: _nimCtrl,
                            prefixIcon: Icons.badge_outlined,
                            keyboardType: TextInputType.number,
                            validator: (v) => v!.isEmpty ? 'NIM wajib diisi' : null,
                          ),
                          const SizedBox(height: 14),
                          CustomTextField(
                            label: 'No. HP (Opsional)',
                            hint: '081234567890',
                            controller: _phoneCtrl,
                            prefixIcon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 14),
                          CustomTextField(
                            label: 'Password',
                            controller: _pwCtrl,
                            prefixIcon: Icons.lock_outlined,
                            isPassword: true,
                            validator: (v) =>
                                v!.length < 8 ? 'Minimal 8 karakter' : null,
                          ),
                          const SizedBox(height: 14),
                          CustomTextField(
                            label: 'Konfirmasi Password',
                            controller: _pwConfCtrl,
                            prefixIcon: Icons.lock_outline_rounded,
                            isPassword: true,
                            validator: (v) =>
                                v != _pwCtrl.text ? 'Password tidak sesuai' : null,
                          ),
                          const SizedBox(height: 28),
                          Consumer<AuthProvider>(
                            builder: (_, auth, __) => AppButton(
                              text: 'Buat Akun',
                              width: double.infinity,
                              isLoading: auth.isLoading,
                              onPressed: _register,
                              icon: Icons.check_circle_outline,
                            ),
                          ),
                        ],
                      ),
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

  @override
  void dispose() {
    for (final c in [_nameCtrl, _emailCtrl, _nimCtrl, _phoneCtrl, _pwCtrl, _pwConfCtrl]) {
      c.dispose();
    }
    super.dispose();
  }
}
