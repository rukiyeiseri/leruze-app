import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leruze/app.dart';

class UserProfileFormPage extends StatefulWidget {
  const UserProfileFormPage({super.key});

  @override
  State<UserProfileFormPage> createState() => _UserProfileFormPageState();
}

class _UserProfileFormPageState extends State<UserProfileFormPage> {
  final _formKey = GlobalKey<FormState>();

  // Kontrolcüler
  final _nameController = TextEditingController();
  final _salaryController = TextEditingController();
  final _creditLimitController = TextEditingController();
  final _avgExpenseController = TextEditingController();
  final _additionalIncomeController = TextEditingController();
  final _ageController = TextEditingController();

  // Durum Değişkenleri
  String? _maritalStatus;

  // Renk Paleti Tanımlamaları
  static const Color colorPink = Color(0xFFFFB0F6);
  static const Color colorPurple = Color(0xFF6F6DE8);
  static const Color colorLightGreen = Color(0xFF9FF3BE);
  static const Color colorDarkGreen = Color(0xFF008F64);
  static const Color colorOrange = Color(0xFFFFD996);

  @override
  void dispose() {
    _nameController.dispose();
    _salaryController.dispose();
    _creditLimitController.dispose();
    _avgExpenseController.dispose();
    _additionalIncomeController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profil ve finansal bilgileriniz başarıyla güncellendi!',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          backgroundColor: colorDarkGreen,
        ),
      );
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const MainApp(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Finansal Profil Kurulumu',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: colorPurple,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 64,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Form Alanı
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildSectionHeader('Kişisel Bilgiler', colorPink),
                    const SizedBox(height: 15),

                    // Ad Soyad
                    _buildTextField(
                      controller: _nameController,
                      label: 'Ad Soyad',
                      icon: Icons.person_outline,
                      validator: (v) => v!.isEmpty ? 'Lütfen adınızı giriniz' : null,
                    ),
                    const SizedBox(height: 20),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Yaş
                        Expanded(
                          flex: 4,
                          child: _buildTextField(
                            controller: _ageController,
                            label: 'Yaş',
                            icon: Icons.calendar_today_outlined,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            validator: (v) => v!.isEmpty ? 'Girin' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Medeni Durum
                        Expanded(
                          flex: 6,
                          child: DropdownButtonFormField<String>(
                            value: _maritalStatus,
                            style: const TextStyle(fontSize: 17, color: Colors.black87),
                            decoration: InputDecoration(
                              labelText: 'Medeni Durum',
                              labelStyle: const TextStyle(fontSize: 16, color: Colors.black54),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                              prefixIcon: const Icon(Icons.favorite_border, color: colorPurple, size: 26),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: colorPurple, width: 2),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'Bekar', child: Text('Bekar', style: TextStyle(fontSize: 17))),
                              DropdownMenuItem(value: 'Evli', child: Text('Evli', style: TextStyle(fontSize: 17))),
                            ],
                            onChanged: (val) => setState(() => _maritalStatus = val),
                            validator: (v) => v == null ? 'Seçiniz' : null,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 36),
                    _buildSectionHeader('Finansal Durum', colorOrange),
                    const SizedBox(height: 20),

                    // Maaş / Aylık Gelir
                    _buildTextField(
                      controller: _salaryController,
                      label: 'Aylık Net Maaş / Gelir',
                      icon: Icons.payments_outlined,
                      keyboardType: TextInputType.number,
                      suffixText: '₺',
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) => v!.isEmpty ? 'Maaş bilgisi zorunludur' : null,
                    ),
                    const SizedBox(height: 20),

                    // Kredi Limiti
                    _buildTextField(
                      controller: _creditLimitController,
                      label: 'Toplam Kredi Kartı Limiti',
                      icon: Icons.credit_card_outlined,
                      keyboardType: TextInputType.number,
                      suffixText: '₺',
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) => v!.isEmpty ? 'Kredi limiti zorunludur' : null,
                    ),
                    const SizedBox(height: 20),

                    // Aylık Ortalama Harcama
                    _buildTextField(
                      controller: _avgExpenseController,
                      label: 'Aylık Ortalama Harcama',
                      icon: Icons.shopping_bag_outlined,
                      keyboardType: TextInputType.number,
                      suffixText: '₺',
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) => v!.isEmpty ? 'Harcama bilgisi zorunludur' : null,
                    ),
                    const SizedBox(height: 20),

                    // Harici Gelir Bilgilendirme Kutusu
                    _buildOptionalInfoCard(),
                    const SizedBox(height: 13),
                    
                    // Harici Gelir Girdisi
                    _buildTextField(
                      controller: _additionalIncomeController,
                      label: 'Harici Gelir (Kira, Ek İş vb.)',
                      icon: Icons.add_chart_outlined,
                      keyboardType: TextInputType.number,
                      suffixText: '₺',
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),

                    const SizedBox(height: 20),

                    // Kaydet Butonu
                    SizedBox(
                      width: double.infinity,
                      height: 50, // Buton yüksekliği artırıldı
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorDarkGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                        ),
                        onPressed: _saveProfile,
                        child: const Text(
                          'Profilimi ve Finansımı Kaydet',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                          fontStyle:FontStyle.italic,),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Geliştirilmiş ve Büyütülmüş TextField Tasarımı
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? suffixText,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: const TextStyle(fontSize: 18, color: Colors.black87), // Yazılan metin boyutu büyütüldü
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 16, color: Colors.black54), // Label boyutu büyütüldü
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20), // İç boşluk artırılarak ferahlatıldı
        prefixIcon: Icon(icon, color: colorPurple, size: 26), // İkon boyutu büyütüldü
        suffixText: suffixText,
        suffixStyle: const TextStyle(fontWeight: FontWeight.bold, color: colorDarkGreen, fontSize: 18), // ₺ simgesi büyütüldü
        errorStyle: const TextStyle(fontSize: 13), // Hata mesajı fontu büyütüldü
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: colorPurple, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
      ),
    );
  }

  // Bölüm Başlıkları
  Widget _buildSectionHeader(String title, Color accentColor) {
    return Row(
      children: [
        Container(
          width: 8, // Kalınlık artırıldı
          height: 28, // Yükseklik artırıldı
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          title,
          style: const TextStyle(
            fontSize: 21, // Başlık fontu büyütüldü
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  // Bilgilendirme Kartı
  Widget _buildOptionalInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16), // İç boşluk artırıldı
      decoration: BoxDecoration(
        color: colorLightGreen.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorLightGreen),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: colorDarkGreen, size: 24), // İkon boyutu büyütüldü
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Aşağıdaki alan opsiyoneldir. Düzenli bir ek geliriniz yoksa boş bırakabilirsiniz.',
              style: TextStyle(
                fontSize: 14, // Bilgi metni fontu büyütüldü
                color: colorDarkGreen, 
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const TextAlign centerText = TextAlign.center;