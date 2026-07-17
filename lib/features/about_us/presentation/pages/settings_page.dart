import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leruze/core/widgets/guest_guard.dart';
import 'package:leruze/features/admin/data/admin_service.dart';
import 'package:leruze/features/admin/presentation/pages/admin_dashboard_page.dart';
import 'package:leruze/features/auth/auth_service.dart';
import 'package:leruze/features/auth/login_page.dart';
import 'package:leruze/features/harcama/logic/expense_cubit.dart';

import '../widgets/danger_tile.dart';
import '../widgets/developer_card.dart';
import '../widgets/info_card.dart';
import '../widgets/section_title.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  static const Color primary = Color(0xFF6F6DE8);
  static const Color secondary = Color(0xFF79F2FF);
  static const Color mint = Color(0xFF9FF3BE);
  static const Color green = Color(0xFF008F64);
  static const Color maleColor = Color(0xFF5DA9FF);
  static const Color femaleColor = Color(0xFFFF8BC2);

  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    AdminService.isCurrentUserAdmin().then((value) {
      if (mounted) setState(() => _isAdmin = value);
    });
  }

  Future<void> _logout(BuildContext context) async {
    await AuthService.signOut();
    if (!context.mounted) return;
    await context.read<ExpenseCubit>().loadExpenses();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hesabı Sil'),
        content: const Text(
            'Hesabınızı ve tüm verilerinizi silmek istediğinize emin misiniz? Bu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;
    try {
      await AuthService.deleteAccount();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Hesap silinemedi. Güvenlik için lütfen tekrar giriş yapıp deneyin.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = AuthService.isGuest;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 10,
                            color: Colors.black.withOpacity(0.04),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 20, color: primary),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Ayarlar',
                    style:
                        TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [primary, secondary]),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 95,
                      height: 95,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24)),
                      padding: const EdgeInsets.all(14),
                      child: Image.asset('assets/images/512.png'),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Leruze',
                      style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bilinçli Finans & Sürdürülebilir Yaşam',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 20,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              const SectionTitle(title: 'Uygulama Hakkında'),
              const InfoCard(
                icon: Icons.eco_rounded,
                color: green,
                title: 'Leruze Nedir?',
                subtitle:
                    'Leruze; harcamalarınızı takip etmenizi, boykot farkındalığı kazanmanızı ve çevresel etkinizi analiz etmenizi sağlayan bilinçli finans uygulamasıdır.',
              ),
              const InfoCard(
                icon: Icons.cloud_rounded,
                color: primary,
                title: 'Öne Çıkan Özellikler',
                subtitle: '• Harcama takibi\n'
                    '• Boykot marka analizi\n'
                    '• Karbon ayak izi ölçümü\n'
                    '• Takvim bazlı harcama görünümü\n'
                    '• Çevresel etki analizi',
              ),
              const SizedBox(height: 22),
              const SectionTitle(title: 'Geliştirici Ekibi'),
              const DeveloperCard(
                name: 'Levent Aslan',
                role:
                    'Yüksek Lisans Öğrencisi\nBilecik Şeyh Edebali Üniversitesi',
                profileColor: maleColor,
              ),
              const DeveloperCard(
                name: 'Rukiye İşeri',
                role:
                    '1. Sınıf Bilgisayar Mühendisliği Öğrencisi\nBilecik Şeyh Edebali Üniversitesi',
                profileColor: femaleColor,
              ),
              const DeveloperCard(
                name: 'Zeynep Karabağ',
                role:
                    '1. Sınıf Bilgisayar Mühendisliği Öğrencisi\nBilecik Şeyh Edebali Üniversitesi',
                profileColor: femaleColor,
              ),
              const SizedBox(height: 22),
              const SectionTitle(title: 'Gizlilik'),
              const InfoCard(
                icon: Icons.shield_rounded,
                color: green,
                title: 'Veri Koruma',
                subtitle:
                    '• Verileriniz güvenli sunucularda şifreli olarak saklanır.\n'
                    '• Harcama ve profil bilgileriniz yalnızca size aittir; üçüncü taraflarla paylaşılmaz.\n'
                    '• Analiz işlemleri için yalnızca anonim ve toplu veriler kullanılır.\n'
                    '• Hesabınızı sildiğinizde tüm kişisel verileriniz kalıcı olarak kaldırılır.',
              ),
              if (_isAdmin) ...[
                const SizedBox(height: 22),
                const SectionTitle(title: 'Yönetici'),
                DangerTile(
                  icon: Icons.admin_panel_settings_rounded,
                  title: 'Yönetici Paneli',
                  color: primary,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AdminDashboardPage()),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              const SectionTitle(title: 'Hesap'),
              DangerTile(
                icon: isGuest ? Icons.login_rounded : Icons.logout_rounded,
                title: isGuest ? 'Giriş Yap / Üye Ol' : 'Çıkış Yap',
                color: Colors.orange,
                onTap: () => isGuest
                    ? GuestGuard.showLoginPrompt(context)
                    : _logout(context),
              ),
              if (!isGuest) ...[
                const SizedBox(height: 12),
                DangerTile(
                  icon: Icons.delete_forever_rounded,
                  title: 'Hesabı Sil',
                  color: Colors.red,
                  onTap: () => _deleteAccount(context),
                ),
              ],
              const SizedBox(height: 34),
              const Text(
                'Leruze v1.0.0',
                style: TextStyle(
                    color: Colors.black45,
                    fontWeight: FontWeight.w500,
                    fontSize: 14),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
