import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import '../utils/app_colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final nimController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isRegisterMode = false;

  void showErrorSnackBar(String message) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor:
              isDark ? AppColors.darkErrorContainer : AppColors.error,
          content: Text(
            message,
            style: TextStyle(
              color: isDark ? AppColors.darkError : Colors.white,
            ),
          ),
        ),
      );
  }

  Future<void> submitAuth() async {
    final registeredEmail = emailController.text.trim();
    if (!formKey.currentState!.validate()) {
      if (registeredEmail.isNotEmpty &&
          !AuthState.isValidCampusEmail(registeredEmail)) {
        showErrorSnackBar(AuthState.invalidCampusEmailMessage);
      }
      return;
    }

    final auth = context.read<AuthState>();
    final bool ok;
    if (isRegisterMode) {
      ok = await auth.register(
        name: nameController.text.trim(),
        nim: nimController.text.trim(),
        email: registeredEmail,
        password: passwordController.text,
      );
      if (ok && mounted) {
        switchToMode(false);
        emailController.text = registeredEmail;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Akun berhasil didaftarkan! Silakan masuk menggunakan akun baru Anda.',
            ),
          ),
        );
        return;
      }
    } else {
      ok = await auth.login(
        email: registeredEmail,
        password: passwordController.text,
      );
    }

    if (!ok && mounted) {
      showErrorSnackBar(auth.errorMessage ?? 'Autentikasi gagal.');
    }
  }

  void switchToMode(bool registerMode) {
    formKey.currentState?.reset();
    nameController.clear();
    nimController.clear();
    emailController.clear();
    passwordController.clear();
    setState(() {
      isRegisterMode = registerMode;
      obscurePassword = true;
    });
  }

  Future<void> forgotPassword() async {
    final email = emailController.text.trim();
    if (!AuthState.isValidCampusEmail(email)) {
      showErrorSnackBar(AuthState.invalidCampusEmailMessage);
      return;
    }

    final auth = context.read<AuthState>();
    final ok = await auth.sendPasswordReset(email);
    if (!mounted) return;

    if (!ok) {
      showErrorSnackBar(auth.errorMessage ?? 'Gagal mengirim tautan reset.');
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tautan reset kata sandi telah dikirim ke $email.'),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    nimController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLoading = context.select<AuthState, bool>((s) => s.isLoading);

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
              constraints: const BoxConstraints(maxWidth: 350),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo BukuKampus
                  Center(
                    child: Container(
                      width: 180,
                      height: 180,
                      padding: const EdgeInsets.all(4),
                      child: Image.asset(
                        'assets/images/Logo-BukuKampus.png',
                      ),
                    ),
                  ),

                  // Judul & Deskripsi
                  Text(
                    'Selamat datang!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Siap menambah wawasan hari ini? Masuk atau daftar untuk menyinkronkan daftar bacaanmu.',
                    textAlign: TextAlign.center,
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
                                    child: GestureDetector(
                                      key: const Key('login_tab_masuk'),
                                      onTap: () => switchToMode(false),
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        curve: Curves.easeInOut,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: !isRegisterMode
                                              ? tabActiveColor
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(30),
                                        ),
                                        child: AnimatedDefaultTextStyle(
                                          duration: const Duration(
                                            milliseconds: 220,
                                          ),
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: !isRegisterMode
                                                ? tabActiveTextColor
                                                : secondaryTextColor,
                                          ),
                                          child: const Text(
                                            'Masuk',
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: GestureDetector(
                                      key: const Key('login_tab_daftar'),
                                      onTap: () => switchToMode(true),
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        curve: Curves.easeInOut,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isRegisterMode
                                              ? tabActiveColor
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(30),
                                        ),
                                        child: AnimatedDefaultTextStyle(
                                          duration: const Duration(
                                            milliseconds: 220,
                                          ),
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: isRegisterMode
                                                ? tabActiveTextColor
                                                : secondaryTextColor,
                                          ),
                                          child: const Text(
                                            'Daftar Akun',
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Nama Lengkap (muncul halus saat tab Daftar Akun)
                            AnimatedCrossFade(
                              duration: const Duration(milliseconds: 250),
                              sizeCurve: Curves.easeInOut,
                              firstCurve: Curves.easeOut,
                              secondCurve: Curves.easeIn,
                              crossFadeState: isRegisterMode
                                  ? CrossFadeState.showSecond
                                  : CrossFadeState.showFirst,
                              firstChild: const SizedBox.shrink(),
                              secondChild: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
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
                                      hintText: 'Masukkan nama lengkap',
                                      hintStyle: TextStyle(
                                        color: secondaryTextColor.withValues(
                                          alpha: 0.55,
                                        ),
                                      ),
                                      filled: true,
                                      fillColor: backgroundColor,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide:
                                            BorderSide(color: borderColor),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide:
                                            BorderSide(color: borderColor),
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
                                      if (!isRegisterMode) return null;
                                      if ((value?.trim() ?? '').isEmpty) {
                                        return 'Nama lengkap wajib diisi';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'NIM',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: textColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  TextFormField(
                                    key: const Key('login_nim'),
                                    controller: nimController,
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.next,
                                    decoration: InputDecoration(
                                      hintText: 'Contoh: 241011061',
                                      hintStyle: TextStyle(
                                        color: secondaryTextColor.withValues(
                                          alpha: 0.55,
                                        ),
                                      ),
                                      filled: true,
                                      fillColor: backgroundColor,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide:
                                            BorderSide(color: borderColor),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide:
                                            BorderSide(color: borderColor),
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
                                      if (!isRegisterMode) return null;
                                      final text = value?.trim() ?? '';
                                      if (text.isEmpty) {
                                        return 'NIM wajib diisi';
                                      }
                                      if (int.tryParse(text) == null) {
                                        return 'NIM harus berupa angka';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),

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
                                hintText: 'nama@mahasiswa.ith.ac.id',
                                hintStyle: TextStyle(
                                  color: secondaryTextColor.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                                filled: true,
                                fillColor: backgroundColor,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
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
                                final text = value?.trim() ?? '';
                                if (text.isEmpty) return 'Email wajib diisi';
                                if (!AuthState.isValidCampusEmail(text)) {
                                  return AuthState.invalidCampusEmailMessage;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),

                            // Label Kata Sandi & Lupa Kata Sandi
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Kata Sandi',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IgnorePointer(
                                  ignoring: isRegisterMode,
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 200),
                                    opacity: isRegisterMode ? 0 : 1,
                                    child: TextButton(
                                      onPressed: forgotPassword,
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        'Lupa kata sandi?',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: primaryColor,
                                        ),
                                      ),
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
                                hintStyle: TextStyle(
                                  color: secondaryTextColor.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                                filled: true,
                                fillColor: backgroundColor,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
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
                            const SizedBox(height: 16),

                            // Tombol Submit
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                key: const Key('login_submit'),
                                onPressed: isLoading ? null : submitAuth,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: onPrimaryColor,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: isLoading
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: onPrimaryColor,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 200,
                                            ),
                                            child: Text(
                                              isRegisterMode
                                                  ? 'Buat Akun'
                                                  : 'Masuk',
                                              key: ValueKey(isRegisterMode),
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward,
                                            size: 18,
                                          ),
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

                  // Tautan pindah mode Masuk / Daftar Akun
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Wrap(
                      key: ValueKey(isRegisterMode),
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          isRegisterMode
                              ? 'Sudah punya akun?'
                              : 'Belum punya akun?',
                          style: TextStyle(
                            fontSize: 14,
                            color: secondaryTextColor,
                          ),
                        ),
                        TextButton(
                          key: const Key('login_register_link'),
                          onPressed: () => switchToMode(!isRegisterMode),
                          child: Text(
                            isRegisterMode
                                ? 'Masuk sekarang!'
                                : 'Buat akun sekarang!',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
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
