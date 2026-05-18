import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:leruze/features/auth/login_page.dart';
import 'package:lottie/lottie.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  double _currentPageValue = 0.0;

  // SADECE ANA İÇERİKLER VE MAVİDEN YEŞİLE RENK PALETİ
  final List<Map<String, dynamic>> _onboardingData = [
    {
      'title': 'Bilinçli Finans Yönetimi',
      'description': 'Harcamalarını kontrol altına al. Hem bütçeni koru hem de gezegen üzerindeki etkini takip et.',
      'icon': 'assets/lottie/wallet.json',
      'bgColor': const Color.fromARGB(255, 197, 247, 249), 
      'textColor': const Color.fromARGB(255, 34, 114, 195), // Beyaz buton üstünde okunması için biraz koyulaştırıldı
      'width': 200,
      'height': 200,
    },
    {
      'title': 'Ekolojik Ayak İzi',
      'description': 'Doğaya zarar vermeden tüket. Satın aldığın ürünlerin kaynak maliyetlerini analiz et.',
      'icon': 'assets/lottie/happy.json',
      'bgColor': const Color.fromARGB(255, 236, 220, 202), 
      'textColor': const Color(0xFF008F64),
      'width': 300,
      'height': 300,
    },
    {
      'title': 'Hedef odaklı Tasarruf', // İSTEĞİNİZ DOĞRULTUSUNDA DEĞİŞTİRİLDİ
      'description': 'Geleceğin için biriktir. Kendine özel finansal hedefler koy ve birikim yolculuğunu adım adım izle.',
      'icon': 'assets/lottie/money.json',
      'bgColor': const Color.fromARGB(255, 232, 224, 239), 
      'textColor': const Color.fromARGB(255, 128, 4, 159),
      'width': 250,
      'height': 250,
    },
    {
      'title': 'Boykot Farkındalığı',
      'description': 'Bilinçli tüket, tercihini yap. Harcama eklerken boykotlu markaları gerçek zamanlı tespit et.',
      'icon': 'assets/lottie/1.json',
      'bgColor': const Color.fromARGB(255, 212, 251, 207), 
      'textColor': const Color(0xFF008F64),
      'width': 200,
      'height': 200,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPageValue = _pageController.page!;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Color _getBackgroundColor() {
    int index = _currentPageValue.floor();
    double delta = _currentPageValue - index;
    if (index >= _onboardingData.length - 1) return _onboardingData.last['bgColor'];
    
    return Color.lerp(
      _onboardingData[index]['bgColor'],
      _onboardingData[index + 1]['bgColor'],
      delta,
    )!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            
            // --- ANA KAYDIRMA ALANI ---
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _onboardingData.length,
                itemBuilder: (context, index) {
                  double difference = index - _currentPageValue;
                  double scale = (1 - (difference.abs() * 0.4)).clamp(0.0, 1.0);
                  double opacity = (1 - difference.abs()).clamp(0.0, 1.0);

                  final item = _onboardingData[index];
                  
                  return Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: scale,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Lottie.asset(
                              item['icon'],
                              width: item["width"].toDouble(),
                              height: item["height"].toDouble(),
                            ),
                            const SizedBox(height: 50),
                            
                            // Modern Başlık (Poppins Fontu)
                            Text(
                              item['title'],
                              style: GoogleFonts.poppins(
                                fontSize: 28, // Modern tasarımlarda devasa fontlar yerine daha dengeli boyutlar tercih edilir
                                fontWeight: FontWeight.bold,
                                color: item['textColor'],
                                letterSpacing: -0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 18),
                            
                            // Modern Açıklama (Poppins Fontu)
                            Text(
                              item['description'],
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: item['textColor'].withOpacity(0.85),
                                height: 1.6, // Satır arası boşluk okunabilirliği artırır
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // --- ALT KISIM: NOKTALAR VE BUTON ---
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    int currentIntIndex = _currentPageValue.round();
    bool isLastPage = currentIntIndex == _onboardingData.length - 1;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Sayfa Noktaları
          Row(
            children: List.generate(_onboardingData.length, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.only(right: 8),
                height: 8,
                width: currentIntIndex == index ? 24 : 8,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(currentIntIndex == index ? 1 : 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
          
          // İleri / Başla Butonu
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              // Buton yazısının okunması için rengi 'textColor' ile eşitledim
              foregroundColor: _onboardingData[currentIntIndex]['textColor'],
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              elevation: 0, // Modern düz tasarım için gölge kaldırıldı
            ),
            onPressed: () {
              if (isLastPage) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              } else {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOutCubic,
                );
              }
            },
            child: Text(
              isLastPage ? "Başla" : "İleri",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, 
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}