enum AppLang { en, ar, fr, es, it, de, pt, tr }

class AppLangInfo {
  final AppLang lang;
  final String code;
  final String label;
  final String flag;
  final bool rtl;
  const AppLangInfo(this.lang, this.code, this.label, this.flag, {this.rtl = false});
}

const kAppLanguages = <AppLangInfo>[
  AppLangInfo(AppLang.ar, 'ar', 'العربية', '🇸🇦', rtl: true),
  AppLangInfo(AppLang.en, 'en', 'English', '🇬🇧'),
  AppLangInfo(AppLang.fr, 'fr', 'Français', '🇫🇷'),
  AppLangInfo(AppLang.es, 'es', 'Español', '🇪🇸'),
  AppLangInfo(AppLang.it, 'it', 'Italiano', '🇮🇹'),
  AppLangInfo(AppLang.de, 'de', 'Deutsch', '🇩🇪'),
  AppLangInfo(AppLang.pt, 'pt', 'Português', '🇵🇹'),
  AppLangInfo(AppLang.tr, 'tr', 'Türkçe', '🇹🇷'),
];

class AppStrings {
  final AppLang lang;
  const AppStrings(this.lang);

  static const Map<String, Map<AppLang, String>> _t = {
    'disconnected': {
      AppLang.en: 'Disconnected',
      AppLang.ar: 'غير متصل',
      AppLang.fr: 'Déconnecté',
      AppLang.es: 'Desconectado',
      AppLang.it: 'Disconnesso',
      AppLang.de: 'Getrennt',
      AppLang.pt: 'Desconectado',
      AppLang.tr: 'Bağlantı Yok',
    },
    'free_edition': {
      AppLang.en: 'Free Edition',
      AppLang.ar: 'النسخة المجانية',
      AppLang.fr: 'Édition Gratuite',
      AppLang.es: 'Edición Gratuita',
      AppLang.it: 'Edizione Gratuita',
      AppLang.de: 'Kostenlose Version',
      AppLang.pt: 'Edição Gratuita',
      AppLang.tr: 'Ücretsiz Sürüm',
    },
    'live_scan': {
      AppLang.en: 'Live Scan',
      AppLang.ar: 'مسح مباشر',
      AppLang.fr: 'Scan en direct',
      AppLang.es: 'Escaneo en vivo',
      AppLang.it: 'Scansione live',
      AppLang.de: 'Live-Scan',
      AppLang.pt: 'Varredura ao vivo',
      AppLang.tr: 'Canlı Tarama',
    },
    'scan_3d': {
      AppLang.en: '3D Scan',
      AppLang.ar: 'مسح ثلاثي الأبعاد',
      AppLang.fr: 'Scan 3D',
      AppLang.es: 'Escaneo 3D',
      AppLang.it: 'Scansione 3D',
      AppLang.de: '3D-Scan',
      AppLang.pt: 'Varredura 3D',
      AppLang.tr: '3B Tarama',
    },
    'analysis': {
      AppLang.en: 'Analysis & Filter',
      AppLang.ar: 'التحليل والفلترة',
      AppLang.fr: 'Analyse et filtre',
      AppLang.es: 'Análisis y filtro',
      AppLang.it: 'Analisi e filtro',
      AppLang.de: 'Analyse & Filter',
      AppLang.pt: 'Análise e filtro',
      AppLang.tr: 'Analiz ve Filtre',
    },
    'saved_files': {
      AppLang.en: 'Saved Files',
      AppLang.ar: 'الملفات المحفوظة',
      AppLang.fr: 'Fichiers enregistrés',
      AppLang.es: 'Archivos guardados',
      AppLang.it: 'File salvati',
      AppLang.de: 'Gespeicherte Dateien',
      AppLang.pt: 'Arquivos salvos',
      AppLang.tr: 'Kaydedilen Dosyalar',
    },
    'bluetooth': {
      AppLang.en: 'Bluetooth',
      AppLang.ar: 'البلوتوث',
      AppLang.fr: 'Bluetooth',
      AppLang.es: 'Bluetooth',
      AppLang.it: 'Bluetooth',
      AppLang.de: 'Bluetooth',
      AppLang.pt: 'Bluetooth',
      AppLang.tr: 'Bluetooth',
    },
    'settings': {
      AppLang.en: 'Settings',
      AppLang.ar: 'الإعدادات',
      AppLang.fr: 'Paramètres',
      AppLang.es: 'Ajustes',
      AppLang.it: 'Impostazioni',
      AppLang.de: 'Einstellungen',
      AppLang.pt: 'Configurações',
      AppLang.tr: 'Ayarlar',
    },
    'open_grid': {
      AppLang.en: 'OPEN GRID SCAN (PI-SCAN)',
      AppLang.ar: 'فتح المسح الشبكي (PI-SCAN)',
      AppLang.fr: 'OUVRIR SCAN GRILLE (PI-SCAN)',
      AppLang.es: 'ABRIR ESCANEO CUADRÍCULA (PI-SCAN)',
      AppLang.it: 'APRI SCANSIONE GRIGLIA (PI-SCAN)',
      AppLang.de: 'RASTERSCAN ÖFFNEN (PI-SCAN)',
      AppLang.pt: 'ABRIR GRADE (PI-SCAN)',
      AppLang.tr: 'IZGARA TARAMAYI AÇ (PI-SCAN)',
    },
    'language': {
      AppLang.en: 'Language',
      AppLang.ar: 'اللغة',
      AppLang.fr: 'Langue',
      AppLang.es: 'Idioma',
      AppLang.it: 'Lingua',
      AppLang.de: 'Sprache',
      AppLang.pt: 'Idioma',
      AppLang.tr: 'Dil',
    },
  };

  String tr(String key) => _t[key]?[lang] ?? _t[key]?[AppLang.en] ?? key;
}
