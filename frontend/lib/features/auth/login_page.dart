import 'package:flutter/material.dart';
import 'package:leruze/app.dart';
import 'package:leruze/features/auth/sign_up_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  // Renk Paleti Tanımlamaları
  static const Color colorPink = Color(0xFFFFB0F6);
  static const Color colorPurple = Color(0xFF6F6DE8);
  static const Color colorDarkGreen = Color(0xFF008F64);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      // Giriş işlemleri mantığı
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Üst Karşılama Alanı
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: colorPurple,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 64, 24, 40),
              child:  Column(
                children: [
                  Image.asset("assets/images/512.png",width: 200,height: 200,),
                  SizedBox(height: 16),
                  Text(
                    'Leruze',
                    style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Bilinçli harcama ve sürdürülebilir yaşam dünyasına tekrar hoş geldiniz.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
                  ),
                ],
              ),
            ),

            // Giriş Formu
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildSectionHeader('Giriş Yap', colorPink),
                    const SizedBox(height: 24),

                    // E-posta
                    _buildTextField(
                      controller: _emailController,
                      label: 'E-posta Adresi',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => v!.isEmpty || !v.contains('@') ? 'Geçerli bir e-posta adresi giriniz' : null,
                    ),
                    const SizedBox(height: 20),

                    // Şifre
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      style: const TextStyle(fontSize: 18, color: Colors.black87),
                      validator: (v) => v!.isEmpty ? 'Lütfen şifrenizi giriniz' : null,
                      decoration: InputDecoration(
                        labelText: 'Şifre',
                        labelStyle: const TextStyle(fontSize: 16, color: Colors.black54),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                        prefixIcon: const Icon(Icons.lock_outline, color: colorPurple, size: 26),
                        suffixIcon: IconButton(
                          icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility, color: colorPurple),
                          onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: colorPurple, width: 2),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),

                    // Giriş Butonu
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _handleLogin,
                        child: const Text('Giriş Yap', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Üye Olmadan Devam Et Butonu (Büyük ve Belirgin)
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: colorDarkGreen, width: 2),
                          foregroundColor: colorDarkGreen,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const MainApp()),
                          );
                        },
                        child: const Text(
                          'Üye Olmadan Devam Et',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Kayıt Ol Sayfasına Yönlendirme Linki
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Hesabınız yok mu? ', style: TextStyle(fontSize: 16, color: Colors.black54)),
                        GestureDetector(
                         
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const SignUpPage()),
                            );
                          },
                          child: const Text(
                            'Kayıt Ol',
                            style: TextStyle(fontSize: 16, color: colorPurple, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color accentColor) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 28,
          decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 14),
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 18, color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 16, color: Colors.black54),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        prefixIcon: Icon(icon, color: colorPurple, size: 26),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: colorPurple, width: 2),
        ),
      ),
    );
  }
}