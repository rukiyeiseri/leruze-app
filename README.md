# Leruze

Leruze, Türkiye'deki tüketicilerin bilinçli harcama alışkanlıkları geliştirmesini desteklemek amacıyla BTK Hackathonu kapsamında geliştirilmiş bir mobil uygulamadır. Kullanıcılar günlük harcamalarını kayıt altına alırken uygulama, girilen markayı iki farklı boykot veritabanıyla anlık olarak karşılaştırır ve uyarı verir. Her harcamanın karbon salınımı, su ayak izi ve arazi kullanımı gibi çevresel etkileri görselleştirilir; Gemini yapay zekası ise kullanıcının gelir-gider profiline göre kişiselleştirilmiş tasarruf hedefleri ve finansal tavsiyeler üretir.

---

<h3>📐 Uygulama Şeması</h3>

<img src="/excalidraw.png" alt="Uygulama Şeması" width="2000" style="display: block; margin: auto;" />

### 🎥 Tanıtım Videosu

[Google Drive — Tanıtım Videosu](#)

---

<h3>📱 Figma Görselleri</h3>

<img src="/figma.png" alt="Uygulama Tasarımı" width="850" style="display: block; margin: auto;" />

---

## 🛠️ Kullanılan Teknolojiler

| Katman | Teknoloji |
|---|---|
| Mobil Uygulama | Flutter (Dart 3.0+) |
| Arayüz Tasarımı | Figma |
| Durum Yönetimi | BLoC / Cubit |
| Kimlik Doğrulama | Firebase Auth |
| Veritabanı | Firebase Firestore · Shared Preferences |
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
