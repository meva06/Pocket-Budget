<p align="center">
  <img src="assets/icon/app_icon.png" alt="Pocket Budget Logo" width="120">
</p>

<h1 align="center">Pocket Budget</h1>

<p align="center">
  <strong>Kişisel bütçe ve finans takip uygulaması</strong><br>
  Gelir ve giderlerinizi kolayca yönetin, finansal durumunuzu analiz edin.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.10+-02569B?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart" alt="Dart">
  <img src="https://img.shields.io/badge/Platform-Android-brightgreen" alt="Platform">
</p>

---

## Uygulama Görselleri

<table>
  <tr>
    <td align="center"><b>Özet Ekranı</b></td>
    <td align="center"><b>Giriş Ekranı</b></td>
    <td align="center"><b>Gelir Ekleme</b></td>
  </tr>
  <tr>
    <td><img src="screenshots/ozet.png" width="250"></td>
    <td><img src="screenshots/giris.png" width="250"></td>
    <td><img src="screenshots/gelir_ekleme.png" width="250"></td>
  </tr>
  <tr>
    <td align="center"><b>Giderler</b></td>
    <td align="center"><b>Analiz - 1</b></td>
    <td align="center"><b>Analiz - 2</b></td>
  </tr>
  <tr>
    <td><img src="screenshots/giderler.png" width="250"></td>
    <td><img src="screenshots/analiz_1.png" width="250"></td>
    <td><img src="screenshots/analiz_2.png" width="250"></td>
  </tr>
</table>

---

## Özellikler

- **Dashboard** — Toplam bakiye, aylık gelir/gider özeti ve GitHub tarzı ısı haritası takvim
- **Gelir & Gider Takibi** — Kategori, açıklama ve tarih seçerek kayıt ekleme
- **Düzenleme & Silme** — Kaydır veya menü butonu ile düzenleme/silme
- **Sabit İşlemler** — Aylık tekrarlayan gelir ve giderleri otomatik uygulama
- **Analiz Ekranı** — Çubuk grafik ve pasta grafik ile kategori bazlı analiz
- **Isı Haritası Takvim** — Günlük gelir/gider yoğunluğunu renklerle görselleştirme
- **Tarih Seçici** — Geçmiş veya gelecek tarihler için kayıt girme
- **Profil Yönetimi** — İsim düzenleme ve çıkış yapma
- **Türkçe Arayüz** — Tam Türkçe lokalizasyon desteği

---

## Teknik Altyapı

| Teknoloji | Açıklama |
|-----------|----------|
| **Flutter** | Cross-platform UI framework |
| **Dart** | Programlama dili |
| **SQLite** (sqflite) | Gelir, gider ve sabit işlem verileri |
| **SharedPreferences** | Kullanıcı oturum bilgisi |
| **fl_chart** | Çubuk ve pasta grafikleri |
| **intl** | Türkçe tarih ve sayı biçimlendirme |
| **Material 3** | Modern tasarım sistemi |

---

## Proje Yapısı

```
lib/
├── main.dart                    # Uygulama giriş noktası
├── constants/
│   ├── app_theme.dart           # Material 3 tema tanımları
│   └── categories.dart          # Gelir/gider kategori listesi
├── utils/
│   └── currency_formatter.dart  # ₺ para birimi biçimlendirme
├── services/
│   └── database_helper.dart     # SQLite veritabanı işlemleri
├── screens/
│   ├── login_screen.dart        # Giriş / kayıt ekranı
│   ├── main_shell.dart          # Alt navigasyon çatısı
│   ├── home_screen.dart         # Özet dashboard
│   ├── income_screen.dart       # Gelir listesi ekranı
│   ├── expense_screen.dart      # Gider listesi ekranı
│   └── statistics_screen.dart   # Analiz ve grafikler
└── widgets/
    ├── income_dialog.dart       # Gelir ekleme/düzenleme dialogu
    ├── expense_dialog.dart      # Gider ekleme/düzenleme dialogu
    └── heatmap_calendar.dart    # Isı haritası takvim widget'ı
```

---

## Veritabanı Şeması

```sql
-- Gelirler
CREATE TABLE incomes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  amount REAL NOT NULL,
  date TEXT NOT NULL,
  category TEXT,
  description TEXT
);

-- Giderler
CREATE TABLE expenses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  amount REAL NOT NULL,
  date TEXT NOT NULL,
  category TEXT,
  description TEXT
);

-- Sabit İşlemler
CREATE TABLE recurring_transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  amount REAL NOT NULL,
  category TEXT,
  description TEXT,
  type TEXT NOT NULL,          -- 'income' veya 'expense'
  is_active INTEGER DEFAULT 1,
  day_of_month INTEGER DEFAULT 1,
  created_date TEXT NOT NULL
);

-- Uygulanan Sabit İşlem Kayıtları
CREATE TABLE recurring_applied (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  recurring_id INTEGER NOT NULL,
  applied_month TEXT NOT NULL,
  UNIQUE(recurring_id, applied_month)
);
```

---

## Başlarken

### Gereksinimler
- Flutter SDK >= 3.10.0
- Dart SDK >= 3.0.0

### Kurulum

```bash
# Repoyu klonlayın
git clone https://github.com/meva06/pocket_budget.git
cd pocket_budget

# Bağımlılıkları yükleyin
flutter pub get

# Uygulamayı çalıştırın
flutter run
```

### APK Oluşturma

```bash
flutter build apk --release
```