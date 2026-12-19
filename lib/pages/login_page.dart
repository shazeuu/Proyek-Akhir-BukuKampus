import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import '../utils/app_colors.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isRegisterMode = false;

  void submitAuth() {
    if (!formKey.currentState!.validate()) return;

    final auth = context.read<AuthState>();
    if (isRegisterMode) {
      auth.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
      );
    } else {
      auth.login(email: emailController.text.trim());
    }
  }

  void openRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  void forgotPassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur reset kata sandi akan aktif setelah integrasi Firebase Auth.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final cardColor =
        isDark ? AppColors.darkCardBackground : AppColors.cardBackground;
    final tabBgColor =
        isDark ? AppColors.darkTabBackground : AppColors.tabBackground;
    final tabActiveColor =
        isDark ? AppColors.darkTabActive : AppColors.primaryContainer;
    final tabActiveTextColor =
        isDark ? AppColors.darkTabActiveText : AppColors.onPrimaryContainer;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final onPrimaryColor =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo BukuKampus
                  Center(
                    child: Container(
                      width: 144,
                      height: 144,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: borderColor),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(27),
                        child: Image.asset(
                          'assets/images/Logo-BukuKampus.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Judul & Deskripsi
                  Text(
                    'Selamat datang',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Siap menambah wawasan hari ini? Masuk atau daftar dengan email kampus untuk menyinkronkan daftar bacaan dan catatan pribadimu.',
                    style: TextStyle(
                      fontSize: 14,
                      color: secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Kartu Form Autentikasi
                  Card(
                    elevation: 0,
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                      side: BorderSide(color: borderColor),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Pilihan Mode: Masuk / Daftar Akun
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: tabBgColor,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: !isRegisterMode
                                        ? ElevatedButton(
                                            key: const Key('login_tab_masuk'),
                                            onPressed: () {
                                              setState(() {
                                                isRegisterMode = false;
                                              });
                                            },
                                            style: ElevatedButton.styleFrom(
                                              elevation: 0,
                                              backgroundColor: tabActiveColor,
                                              foregroundColor:
                                                  tabActiveTextColor,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(30),
                                              ),
                                            ),
                                            child: const Text('Masuk'),
                                          )
                                        : TextButton(
                                            key: const Key('login_tab_masuk'),
                                            onPressed: () {
                                              setState(() {
                                                isRegisterMode = false;
                                              });
                                            },
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  secondaryTextColor,
                                            ),
                                            child: const Text('Masuk'),
                                          ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: isRegisterMode
                                        ? ElevatedButton(
                                            key: const Key('login_tab_daftar'),
                                            onPressed: () {
                                              setState(() {
                                                isRegisterMode = true;
                                              });
                                            },
                                            style: ElevatedButton.styleFrom(
                                              elevation: 0,
                                              backgroundColor: tabActiveColor,
                                              foregroundColor:
                                                  tabActiveTextColor,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(30),
                                              ),
                                            ),
                                            child: const Text('Daftar Akun'),
                                          )
                                        : TextButton(
                                            key: const Key('login_tab_daftar'),
                                            onPressed: () {
                                              setState(() {
                                                isRegisterMode = true;
                                              });
                                            },
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  secondaryTextColor,
                                            ),
                                            child: const Text('Daftar Akun'),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Nama Lengkap (hanya tampil saat tab Daftar Akun)
                            if (isRegisterMode) ...[
                              Text(
                                'Nama Lengkap',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextFormField(
                                key: const Key('login_name'),
                                controller: nameController,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  hintText: 'Nadia Putri',
                                  filled: true,
                                  fillColor: backgroundColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: borderColor),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: borderColor),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: primaryColor,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if ((value?.trim() ?? '').isEmpty) {
                                    return 'Nama lengkap wajib diisi';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                            ],

                            // Email Mahasiswa
                            Text(
                              'Email Mahasiswa',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            TextFormField(
                              key: const Key('login_email'),
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: 'nama@mahasiswa.ac.id',
                                filled: true,
                                fillColor: backgroundColor,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: primaryColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.isEmpty) return 'Email wajib diisi';
                                if (!text.contains('@')) {
                                  return 'Format email tidak valid';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Label Kata Sandi & Lupa Kata Sandi
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Kata Sandi',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                ),
                                TextButton(
                                  onPressed: forgotPassword,
                                  child: Text(
                                    'Lupa kata sandi?',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),

                            // Input Kata Sandi
                            TextFormField(
                              key: const Key('login_password'),
                              controller: passwordController,
                              obscureText: obscurePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => submitAuth(),
                              decoration: InputDecoration(
                                hintText: 'Minimal 6 karakter',
                                filled: true,
                                fillColor: backgroundColor,
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      obscurePassword = !obscurePassword;
                                    });
                                  },
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: secondaryTextColor,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: primaryColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                final text = value ?? '';
                                if (text.isEmpty) {
                                  return 'Kata sandi wajib diisi';
                                }
                                if (text.length < 6) {
                                  return 'Kata sandi minimal 6 karakter';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // Tombol Submit
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                key: const Key('login_submit'),
                                onPressed: submitAuth,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: onPrimaryColor,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      isRegisterMode
                                          ? 'Buat Akun Mahasiswa'
                                          : 'Masuk ke BukuKampus',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.arrow_forward, size: 18),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Tautan ke Halaman Register
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Belum punya akun?',
                        style: TextStyle(
                          fontSize: 14,
                          color: secondaryTextColor,
                        ),
                      ),
                      TextButton(
                        key: const Key('login_register_link'),
                        onPressed: openRegister,
                        child: Text(
                          'Buat akun sekarang!',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
