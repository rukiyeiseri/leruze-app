import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leruze/app.dart';
import 'package:leruze/features/profile/data/profile_service.dart';

class UserProfileFormPage extends StatefulWidget {
  const UserProfileFormPage({super.key});

  @override
  State<UserProfileFormPage> createState() => _UserProfileFormPageState();
}

class _UserProfileFormPageState extends State<UserProfileFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _salaryController = TextEditingController();
  final _creditLimitController = TextEditingController();
  final _avgExpenseController = TextEditingController();
  final _additionalIncomeController = TextEditingController();
  final _ageController = TextEditingController();

  String? _maritalStatus;
  bool _isSaving = false;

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

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await ProfileService.saveProfile(
        adSoyad: _nameController.text.trim(),
        yas: int.tryParse(_ageController.text) ?? 0,
        medeniDurum: _maritalStatus ?? '',
        aylikGelir: double.tryParse(_salaryController.text) ?? 0,
        krediLimiti: double.tryParse(_creditLimitController.text) ?? 0,
        ortalamaHarcama: double.tryParse(_avgExpenseController.text) ?? 0,
        haricGelir: double.tryParse(_additionalIncomeController.text) ?? 0,
      );
      if (!mounted) return;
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
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil kaydedilemedi. Lütfen tekrar deneyin.'),
          backgroundColor: Colors.redAccent,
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
          style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: colorPurple,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 64,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                _buildSectionHeader('Kişisel Bilgiler', colorPink),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _nameController,
                  label: 'Ad Soyad',
                  icon: Icons.person_outline,
                  validator: (v) =>
                      v!.isEmpty ? 'Lütfen adınızı giriniz' : null,
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: _buildTextField(
                        controller: _ageController,
                        label: 'Yaş',
                        icon: Icons.calendar_today_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        validator: (v) => v!.isEmpty ? 'Girin' : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 6,
                      child: DropdownButtonFormField<String>(
                        value: _maritalStatus,
                        style: const TextStyle(
                            fontSize: 17, color: Colors.black87),
                        decoration: InputDecoration(
                          labelText: 'Medeni Durum',
                          labelStyle: const TextStyle(
                              fontSize: 16, color: Colors.black54),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 20),
                          prefixIcon: const Icon(Icons.favorite_border,
                              color: colorPurple, size: 26),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                                const BorderSide(color: colorPurple, width: 2),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'Bekar',
                              child: Text('Bekar',
                                  style: TextStyle(fontSize: 17))),
                          DropdownMenuItem(
                              value: 'Evli',
                              child: Text('Evli',
                                  style: TextStyle(fontSize: 17))),
                        ],
                        onChanged: (val) =>
                            setState(() => _maritalStatus = val),
                        validator: (v) => v == null ? 'Seçiniz' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                _buildSectionHeader('Finansal Durum', colorOrange),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: _salaryController,
                  label: 'Aylık Net Maaş / Gelir',
                  icon: Icons.payments_outlined,
                  keyboardType: TextInputType.number,
                  suffixText: '₺',
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) =>
                      v!.isEmpty ? 'Maaş bilgisi zorunludur' : null,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: _creditLimitController,
                  label: 'Toplam Kredi Kartı Limiti',
                  icon: Icons.credit_card_outlined,
                  keyboardType: TextInputType.number,
                  suffixText: '₺',
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) =>
                      v!.isEmpty ? 'Kredi limiti zorunludur' : null,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: _avgExpenseController,
                  label: 'Aylık Ortalama Harcama',
                  icon: Icons.shopping_bag_outlined,
                  keyboardType: TextInputType.number,
                  suffixText: '₺',
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) =>
                      v!.isEmpty ? 'Harcama bilgisi zorunludur' : null,
                ),
                const SizedBox(height: 20),
                _buildOptionalInfoCard(),
                const SizedBox(height: 13),
                _buildTextField(
                  controller: _additionalIncomeController,
                  label: 'Harici Gelir (Kira, Ek İş vb.)',
                  icon: Icons.add_chart_outlined,
                  keyboardType: TextInputType.number,
                  suffixText: '₺',
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorDarkGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 2,
                    ),
                    onPressed: _isSaving ? null : _saveProfile,
                    child: _isSaving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            'Profilimi ve Finansımı Kaydet',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                fontStyle: FontStyle.italic),
                          ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
      style: const TextStyle(fontSize: 18, color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 16, color: Colors.black54),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        prefixIcon: Icon(icon, color: colorPurple, size: 26),
        suffixText: suffixText,
        suffixStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            color: colorDarkGreen,
            fontSize: 18),
        errorStyle: const TextStyle(fontSize: 13),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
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

  Widget _buildSectionHeader(String title, Color accentColor) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 28,
          decoration: BoxDecoration(
              color: accentColor, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 14),
        Text(title,
            style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Colors.black87)),
      ],
    );
  }

  Widget _buildOptionalInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorLightGreen.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorLightGreen),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: colorDarkGreen, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Aşağıdaki alan opsiyoneldir. Düzenli bir ek geliriniz yoksa boş bırakabilirsiniz.',
              style: TextStyle(
                  fontSize: 14,
                  color: colorDarkGreen,
                  fontWeight: FontWeight.w500,
                  height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
