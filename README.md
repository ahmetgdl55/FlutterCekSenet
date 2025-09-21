# Finansal Belge Yönetimi - Flutter Uygulaması

Bu proje, finansal belgelerin (çek, senet) yönetimi için geliştirilmiş bir Flutter uygulamasıdır. Backend bağlantısı olmadan local veri yönetimi yapabilir.

## Özellikler

### 📋 Belge Yönetimi
- **Belge Ekleme**: Yeni çek veya senet belgesi ekleme
- **Belge Düzenleme**: Mevcut belgeleri düzenleme
- **Belge Silme**: Belgeleri silme
- **Belge Görüntüleme**: Belge detaylarını görüntüleme

### 🔍 Arama ve Filtreleme
- **Arama**: Bordro No veya SC No ile arama
- **Filtreleme**: Belge türüne göre filtreleme (Çek/Senet)
- **Gelişmiş Filtreler**: Çoklu filtre seçenekleri

### 📱 Kullanıcı Arayüzü
- **Modern Tasarım**: Material Design 3 ile modern arayüz
- **Responsive**: Farklı ekran boyutlarına uyumlu
- **Kullanıcı Dostu**: Sezgisel ve kolay kullanım

### 📸 Dosya Yönetimi
- **Resim Yükleme**: Kamera veya galeriden resim seçme
- **Çoklu Dosya**: Ön yüz ve arka yüz resimleri
- **Dosya Görüntüleme**: Yüklenen resimleri görüntüleme

### 📊 İstatistikler
- **Sistem Durumu**: Veri saklama durumu
- **Belge İstatistikleri**: Toplam belge, çek ve senet sayıları
- **Dosya İstatistikleri**: Yüklenen dosya sayısı

## Kurulum

### Gereksinimler
- Flutter SDK (3.0.0 veya üzeri)
- Dart SDK
- Android Studio / VS Code
- Android/iOS cihaz veya emülatör

### Adımlar

1. **Projeyi klonlayın:**
   ```bash
   git clone <repository-url>
   cd finansal_belge_yonetimi
   ```

2. **Bağımlılıkları yükleyin:**
   ```bash
   flutter pub get
   ```

3. **Uygulamayı çalıştırın:**
   ```bash
   flutter run
   ```

## Kullanım

### Ana Sayfa
- Tüm belgeleri listeler
- Arama çubuğu ile hızlı arama
- Filtre butonu ile gelişmiş filtreleme
- + butonu ile yeni belge ekleme

### Belge Ekleme/Düzenleme
1. **Belge Türü Seçimi**: Çek veya Senet
2. **Bilgi Girişi**: Bordro No ve SC No
3. **Resim Yükleme**: Ön yüz ve arka yüz resimleri
4. **Kaydetme**: Formu tamamlayıp kaydetme

### Belge Detayları
- Belge bilgilerini görüntüleme
- Yüklenen resimleri görüntüleme
- Düzenleme ve silme seçenekleri

### Filtreleme
- Belge türüne göre filtreleme
- Arama terimleri ile filtreleme
- Filtreleri temizleme

## Teknik Detaylar

### Mimari
- **Model**: Document sınıfı ile veri modeli
- **Service**: DocumentService ile veri yönetimi
- **Screens**: UI ekranları
- **Local Storage**: SharedPreferences ile veri saklama

### Veri Yapısı
```dart
class Document {
  String id;
  String bordroNo;
  String scNo;
  DocumentType tip; // 0: Çek, 1: Senet
  String? onYuzPath;
  String? arkaYuzPath;
  DateTime createdAt;
  DateTime updatedAt;
}
```

### Bağımlılıklar
- `image_picker`: Resim seçme
- `path_provider`: Dosya yolu yönetimi
- `shared_preferences`: Local veri saklama
- `intl`: Tarih formatlama

## API Uyumluluğu

Bu uygulama, backend API'si ile uyumlu olacak şekilde tasarlanmıştır:

- **POST /documents/**: Belge oluşturma/güncelleme
- **GET /documents/**: Belge listeleme
- **GET /documents/{id}**: Belge detayı
- **GET /documents/files/list**: Dosya listesi
- **GET /documents/data/status**: Sistem durumu

## Geliştirme

### Proje Yapısı
```
lib/
├── main.dart
├── models/
│   └── document.dart
├── services/
│   └── document_service.dart
└── screens/
    ├── home_screen.dart
    ├── add_edit_document_screen.dart
    ├── document_detail_screen.dart
    ├── filter_screen.dart
    └── status_screen.dart
```

### Katkıda Bulunma
1. Fork yapın
2. Feature branch oluşturun
3. Değişikliklerinizi commit edin
4. Pull request oluşturun

## Lisans

Bu proje MIT lisansı altında lisanslanmıştır.
