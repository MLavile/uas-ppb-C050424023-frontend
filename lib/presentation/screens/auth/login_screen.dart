import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/custom_text_field.dart';
import 'register_screen.dart';
import '../mahasiswa/mahasiswa_home.dart';
import '../panitia/panitia_home.dart';
import '../admin/admin_home.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _pwCtrl    = TextEditingController();

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_emailCtrl.text.trim(), _pwCtrl.text);
    if (!mounted) return;
    if (ok) {
      final user = auth.user!;
      Widget home;
      if (user.isAdmin)        home = const AdminHome();
      else if (user.isPanitia) home = const PanitiaHome();
      else                     home = const MahasiswaHome();
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => home));
    } else {
      AppUtils.showError(context, auth.error ?? 'Login gagal');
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
              // ── Top header ─────────────────────────────────────────────
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(Icons.school_rounded,
                            size: 44, color: Colors.white),
                      ),
                      const SizedBox(height: 20),
                      Text('Seminar Kampus',
                          style: GoogleFonts.poppins(
                              fontSize: 28, fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      const SizedBox(height: 8),
                      Text('Sistem Registrasi Seminar',
                          style: GoogleFonts.poppins(
                              fontSize: 14, color: Colors.white70)),
                    ],
                  ),
                ),
              ),

              // ── Form card ──────────────────────────────────────────────
              Expanded(
                flex: 3,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  padding: const EdgeInsets.all(28),
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Selamat Datang!',
                              style: GoogleFonts.poppins(
                                  fontSize: 22, fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary)),
                          Text('Masuk ke akun Anda',
                              style: GoogleFonts.poppins(
                                  fontSize: 14, color: AppColors.textSecondary)),
                          const SizedBox(height: 28),

                          CustomTextField(
                            label: 'Email',
                            hint: 'email@contoh.com',
                            controller: _emailCtrl,
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => v!.isEmpty ? 'Email wajib diisi' : null,
                          ),
                          const SizedBox(height: 16),

                          CustomTextField(
                            label: 'Password',
                            hint: 'Masukkan password',
                            controller: _pwCtrl,
                            prefixIcon: Icons.lock_outlined,
                            isPassword: true,
                            validator: (v) => v!.isEmpty ? 'Password wajib diisi' : null,
                          ),
                          const SizedBox(height: 28),

                          Consumer<AuthProvider>(
                            builder: (_, auth, __) => AppButton(
                              text: 'Masuk',
                              width: double.infinity,
                              isLoading: auth.isLoading,
                              onPressed: _login,
                            ),
                          ),
                          const SizedBox(height: 20),

                          Center(
                            child: GestureDetector(
                              onTap: () => Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const RegisterScreen())),
                              child: RichText(
                                text: TextSpan(
                                  text: 'Belum punya akun? ',
                                  style: GoogleFonts.poppins(
                                      color: AppColors.textSecondary, fontSize: 13),
                                  children: [
                                    TextSpan(
                                      text: 'Daftar Sekarang',
                                      style: GoogleFonts.poppins(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Demo accounts hint
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.infoLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Akun Demo:',
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12, color: AppColors.info)),
                                const SizedBox(height: 6),
                                _demoRow('Admin', 'admin@seminar.ac.id'),
                                _demoRow('Panitia', 'panitia.tekno@seminar.ac.id'),
                                _demoRow('Mahasiswa', 'budi@student.ac.id'),
                                Text('Password semua: password',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11, color: AppColors.info)),
                              ],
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

  Widget _demoRow(String role, String email) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text('• $role: $email',
          style: GoogleFonts.poppins(fontSize: 11, color: AppColors.info)),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }
}
