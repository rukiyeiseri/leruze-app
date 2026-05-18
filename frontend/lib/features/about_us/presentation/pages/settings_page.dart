import 'package:flutter/material.dart';

import '../widgets/danger_tile.dart';
import '../widgets/developer_card.dart';
import '../widgets/info_card.dart';
import '../widgets/section_title.dart';
import '../widgets/settings_tile.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  // BRAND COLORS
  static const Color primary = Color(0xFF6F6DE8);
  static const Color secondary = Color(0xFF79F2FF);
  static const Color mint = Color(0xFF9FF3BE);
  static const Color green = Color(0xFF008F64);

  // PROFILE COLORS
  static const Color maleColor = Color(0xFF5DA9FF);
  static const Color femaleColor = Color(0xFFFF8BC2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              /// TOP BAR
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Navigator.pop(context);
                    },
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
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: primary,
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  const Text(
                    "Ayarlar",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              /// HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      primary,
                      secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 95,
                      height: 95,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Image.asset(
                        "assets/images/512.png",
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      "Leruze",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Bilinçli Finans & Sürdürülebilir Yaşam",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 20,
                        fontWeight: FontWeight.w700
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              /// APP INFO
              const SectionTitle(title: "Uygulama Hakkında"),

              const InfoCard(
                icon: Icons.eco_rounded,
                color: green,
                title: "Leruze Nedir?",
                subtitle:
                    "Leruze; harcamalarınızı takip etmenizi, boykot farkındalığı kazanmanızı ve çevresel etkinizi analiz etmenizi sağlayan bilinçli finans uygulamasıdır.",
              ),

              const InfoCard(
                icon: Icons.cloud_rounded,
                color: primary,
                title: "Öne Çıkan Özellikler",
                subtitle:
                    "• Harcama takibi\n"
                    "• Boykot marka analizi\n"
                    "• Karbon ayak izi ölçümü\n"
                    "• Takvim bazlı harcama görünümü\n"
                    "• Çevresel etki analizi",
              ),

              const SizedBox(height: 22),

              /// DEVELOPERS
              const SectionTitle(title: "Geliştirici Ekibi"),

              const DeveloperCard(
                name: "Levent Aslan",
                role:
                    "Yüksek Lisans Öğrencisi\nBilecik Şeyh Edebali Üniversitesi",
                profileColor: maleColor,
              ),

              const DeveloperCard(
                name: "Rukiye İşeri",
                role:
                    "1. Sınıf Bilgisayar Mühendisliği Öğrencisi\nBilecik Şeyh Edebali Üniversitesi",
                profileColor: femaleColor,
              ),

              const DeveloperCard(
                name: "Zeynep Karabağ",
                role:
                    "1. Sınıf Bilgisayar Mühendisliği Öğrencisi\nBilecik Şeyh Edebali Üniversitesi",
                profileColor: femaleColor,
              ),

              const SizedBox(height: 22),

              /// SETTINGS
              const SectionTitle(title: "Ayarlar"),

              SettingsTile(
                icon: Icons.dark_mode_rounded,
                title: "Tema",
                subtitle: "Açık / Koyu tema seçenekleri",
                color: primary,
                onTap: () {},
              ),

              const SizedBox(height: 12),

              SettingsTile(
                icon: Icons.notifications_active_rounded,
                title: "Bildirimler",
                subtitle: "Hatırlatma ve uyarı ayarları",
                color: secondary,
                onTap: () {},
              ),

              const SizedBox(height: 12),

              SettingsTile(
                icon: Icons.lock_outline_rounded,
                title: "Gizlilik",
                subtitle: "Veri ve güvenlik seçenekleri",
                color: green,
                onTap: () {},
              ),

              const SizedBox(height: 22),

              /// ACCOUNT
              const SectionTitle(title: "Hesap"),

              DangerTile(
                icon: Icons.logout_rounded,
                title: "Çıkış Yap",
                color: Colors.orange,
                onTap: () {},
              ),

              const SizedBox(height: 12),

              DangerTile(
                icon: Icons.delete_forever_rounded,
                title: "Hesabı Sil",
                color: Colors.red,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) {
                      return AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        title: const Text("Hesabı Sil"),
                        content: const Text(
                          "Hesabınızı silmek istediğinize emin misiniz?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text("İptal"),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            onPressed: () {},
                            child: const Text(
                              "Sil",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 34),

              const Text(
                "Leruze v1.0.0",
                style: TextStyle(
                  color: Colors.black45,
                  fontWeight: FontWeight.w500,
                  fontSize: 14
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}