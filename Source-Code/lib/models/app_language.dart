class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.scriptLabel,
    required this.region,
  });

  final String code;
  final String name;
  final String nativeName;
  final String scriptLabel;
  final String region;

  static const AppLanguage english = AppLanguage(
    code: 'en',
    name: 'English',
    nativeName: 'English',
    scriptLabel: 'Latin',
    region: 'Pan-India',
  );

  static const AppLanguage tamil = AppLanguage(
    code: 'ta',
    name: 'Tamil',
    nativeName: 'தமிழ்',
    scriptLabel: 'Tamil',
    region: 'Tamil Nadu',
  );

  static const AppLanguage hindi = AppLanguage(
    code: 'hi',
    name: 'Hindi',
    nativeName: 'हिन्दी',
    scriptLabel: 'Devanagari',
    region: 'North & Central India',
  );

  static const AppLanguage telugu = AppLanguage(
    code: 'te',
    name: 'Telugu',
    nativeName: 'తెలుగు',
    scriptLabel: 'Telugu',
    region: 'Andhra Pradesh & Telangana',
  );

  static const AppLanguage kannada = AppLanguage(
    code: 'kn',
    name: 'Kannada',
    nativeName: 'ಕನ್ನಡ',
    scriptLabel: 'Kannada',
    region: 'Karnataka',
  );

  static const AppLanguage malayalam = AppLanguage(
    code: 'ml',
    name: 'Malayalam',
    nativeName: 'മലയാളം',
    scriptLabel: 'Malayalam',
    region: 'Kerala',
  );

  static const AppLanguage bengali = AppLanguage(
    code: 'bn',
    name: 'Bengali',
    nativeName: 'বাংলা',
    scriptLabel: 'Bengali',
    region: 'West Bengal',
  );

  static const AppLanguage marathi = AppLanguage(
    code: 'mr',
    name: 'Marathi',
    nativeName: 'मराठी',
    scriptLabel: 'Devanagari',
    region: 'Maharashtra',
  );

  static const List<AppLanguage> supported = [
    english,
    tamil,
    hindi,
    telugu,
    kannada,
    malayalam,
    bengali,
    marathi,
  ];

  static AppLanguage byCode(String code) {
    return supported.firstWhere(
      (language) => language.code == code,
      orElse: () => english,
    );
  }
}
