# Leruze

Leruze, harcamaları finansal açıdan takip ederken aynı zamanda etik tüketim, çevresel sürdürülebilirlik ve yapay zekâ destekli bütçe yönetimiyle analiz eden yeni nesil bir mobil asistandır. Finans yönetimi, çevresel farkındalık ve etik tüketim kavramlarını tek bir platformda birleştiren Leruze; kullanıcının sadece "ne kadar harcadığını" değil, yaptığı harcamanın çevreye ve toplumsal değerlere olan etkisini de somutlaştırır.

Projenin öne çıkan üç temel özelliği ve teknik altyapısı şu şekildedir:

İlk olarak, uygulamada anlık boykot kontrolü mekanizması yer almaktadır. Selenium tabanlı web kazıma (scraping) yöntemleriyle güncel tutulan çift veritabanı sayesinde, kullanıcı sisteme bir harcama girdiğinde ilgili marka anlık olarak taranır ve arayüzde proaktif bir "BOYKOT" uyarısı tetiklenerek tüketici bilgilendirilir.

İkinci olarak, Gemini yapay zekâ modeli ile çevresel analiz gerçekleştirilir. Harcamaların karbon salınımı, su ayak izi ve arazi kullanımı gibi ekolojik etkileri yapay zekâ tarafından analiz edilerek somutlaştırılır. Sistem, kullanıcının tüketim alışkanlıklarını iyileştirecek çevre dostu dinamik ipuçları ve alternatifler üretir.

Son olarak, sistem üzerinde akıllı hedef simülasyonu çalışmaktadır. Kullanıcının gelir-gider profilini inceleyen Gemini, belirlenen birikim hedeflerine ne kadar sürede ulaşılabileceğini hesaplar. Orijinal planla güncel durumu kıyaslayan dinamik tasarruf grafikleri sunarak stratejik finansal tavsiyeler hazırlar.

Projenin teknik mimarisinde; mobil geliştirme tarafında Flutter (Dart), backend ve veritabanı yönetiminde Firebase, yapay zekâ motorunda Gemini API, veri kazıma ve otomasyon süreçlerinde ise Python ile Selenium teknolojileri kullanılmıştır.


---

<h3>📐 Uygulama Şeması</h3>

<img src="/excalidraw.png" alt="Uygulama Şeması" width="2000" style="display: block; margin: auto;" />

### 🎥 Uygulama Tanıtım Videosu
 [Google Drive Tanıtım Videosu](https://drive.google.com/file/d/1QLAMFULO8IId2xQUWabCP0_HIkt9J3xb/view?usp=sharing)

---

<h3>📱 Uyuglama Görselleri</h3>

<img src="/app-image.png" alt="Uygulama Tasarımı" width="850" style="display: block; margin: auto;" />

---

## 🛠️ Kullanılan Teknolojiler

| Katman | Teknoloji |
|---|---|
| Mobil Uygulama | Flutter (Dart 3.0+) |
| Arayüz Tasarımı | Figma |
| Durum Yönetimi | BLoC / Cubit |
| Kimlik Doğrulama | Firebase Auth |
| Veritabanı | Firebase Firestore  |
| AI tasarım | Sticht, Lovable, buralara sen eklersin birazdan  |
| Yapay Zeka | Google Gemini API |
| Grafikler | fl_chart |

---

## 🎯 Özellikler

- **Ana Sayfa:** Aylık harcama özeti, kategoriye göre pasta grafik, son işlemler listesi ve karbon ayak izi özeti
- **Harcama Takibi:** Marka, kategori, tutar ve tarih girişi; boykotlu marka otomatik tespiti ve uyarısı
- **Boykot Rehberi:** boykot.co ve boykotdedektifi.com kaynaklı 1.000+ marka; BOYKOT / ŞÜPHELİ / TEMİZ durum filtreleri, alternatif marka önerileri
- **Takvim:** Aylık harcama takvimi, güne tıklanınca detay görünümü, haftalık analiz ve ekolojik etki özeti
- **AI Çevresel Analiz:** Gemini destekli karbon, su ve arazi ayak izi hesabı; boykot dışı alternatif marka karşılaştırması
- **Hedef Planlama:** Gemini ile kişiselleştirilmiş tasarruf hedefi, aylık birikim tahmini ve finansal tavsiye; grafik ile ilerleme takibi
- **Misafir Modu:** Kayıt olmadan sınırlı kullanım; Firebase ile tam bulut senkronizasyonu

---

## 📂 Proje Dosya Yapısı

```
Leruze/
│
├── lib/                         # Flutter kaynak kodları
│   ├── core/                    # Tema, yardımcı araçlar, paylaşılan bileşenler
│   │   ├── services/            # Gemini istemcisi (yedek model yönetimi)
│   │   ├── utils/               # Tarih, fiyat ve çevresel hesaplama araçları
│   │   ├── themes/              # Renk paleti ve uygulama teması
│   │   └── widgets/             # Alt navigasyon, üst bar, misafir kilidi
│   │
│   └── features/                # Özellik bazlı modüller
│       ├── auth/                # Firebase e-posta/şifre girişi, misafir modu
│       ├── home/                # Ana sayfa — özet, grafik, son işlemler
│       ├── activity/            # Harcama geçmişi, yapay zeka analiz kartı
│       ├── calendar/            # Aylık takvim, günlük detay, haftalık analiz
│       ├── add_expense/         # Harcama ekleme formu
│       ├── boykot/              # boykot.co veritabanı ve arayüzü
│       ├── boykot_dedektif/     # boykotdedektifi.com veritabanı ve arayüzü
│       ├── rehber/              # Hedef planlama, yapay zeka tasarruf danışmanı
│       ├── harcama/             # Harcama modeli ve durum yönetimi
│       ├── profile/             # Kullanıcı profili (gelir, hedef gider)
│       └── onboarding/          # İlk kullanım akışı
│
├── assets/
│   ├── data/
│   │   ├── boykot_firmalar.json     # boykot.co marka veritabanı
│   │   └── boykot_dedektif.json    # boykotdedektifi.com marka veritabanı
│   └── images/
│
├── web-scraping/                # Boykot verisi toplama betikleri (Python)
│   ├── boykotco.py
│   └── boykot_dedektifi.py
│
└── pubspec.yaml
```

---

## 🚀 Kurulum

```bash
flutter pub get
flutter run
```

**Gereksinimler:** Flutter 3.0+ · Dart 3.0+ · `.env` dosyasında `GEMINI_API_KEY`
