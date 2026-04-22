class AppLanguage {
  const AppLanguage({
    required this.name,
    required this.localeCode,
  });

  final String name;
  final String localeCode;
}

class LanguageCatalog {
  static const List<AppLanguage> all = [
    AppLanguage(name: 'Afrikaans', localeCode: 'af-ZA'),
    AppLanguage(name: 'Albanian', localeCode: 'sq-AL'),
    AppLanguage(name: 'Amharic', localeCode: 'am-ET'),
    AppLanguage(name: 'Arabic', localeCode: 'ar-SA'),
    AppLanguage(name: 'Armenian', localeCode: 'hy-AM'),
    AppLanguage(name: 'Azerbaijani', localeCode: 'az-AZ'),
    AppLanguage(name: 'Basque', localeCode: 'eu-ES'),
    AppLanguage(name: 'Bengali', localeCode: 'bn-IN'),
    AppLanguage(name: 'Bosnian', localeCode: 'bs-BA'),
    AppLanguage(name: 'Bulgarian', localeCode: 'bg-BG'),
    AppLanguage(name: 'Catalan', localeCode: 'ca-ES'),
    AppLanguage(name: 'Chinese (Simplified)', localeCode: 'zh-CN'),
    AppLanguage(name: 'Chinese (Traditional)', localeCode: 'zh-TW'),
    AppLanguage(name: 'Croatian', localeCode: 'hr-HR'),
    AppLanguage(name: 'Czech', localeCode: 'cs-CZ'),
    AppLanguage(name: 'Danish', localeCode: 'da-DK'),
    AppLanguage(name: 'Dutch', localeCode: 'nl-NL'),
    AppLanguage(name: 'English', localeCode: 'en-US'),
    AppLanguage(name: 'Estonian', localeCode: 'et-EE'),
    AppLanguage(name: 'Filipino', localeCode: 'fil-PH'),
    AppLanguage(name: 'Finnish', localeCode: 'fi-FI'),
    AppLanguage(name: 'French', localeCode: 'fr-FR'),
    AppLanguage(name: 'Galician', localeCode: 'gl-ES'),
    AppLanguage(name: 'Georgian', localeCode: 'ka-GE'),
    AppLanguage(name: 'German', localeCode: 'de-DE'),
    AppLanguage(name: 'Greek', localeCode: 'el-GR'),
    AppLanguage(name: 'Gujarati', localeCode: 'gu-IN'),
    AppLanguage(name: 'Hebrew', localeCode: 'he-IL'),
    AppLanguage(name: 'Hindi', localeCode: 'hi-IN'),
    AppLanguage(name: 'Hungarian', localeCode: 'hu-HU'),
    AppLanguage(name: 'Icelandic', localeCode: 'is-IS'),
    AppLanguage(name: 'Indonesian', localeCode: 'id-ID'),
    AppLanguage(name: 'Irish', localeCode: 'ga-IE'),
    AppLanguage(name: 'Italian', localeCode: 'it-IT'),
    AppLanguage(name: 'Japanese', localeCode: 'ja-JP'),
    AppLanguage(name: 'Kannada', localeCode: 'kn-IN'),
    AppLanguage(name: 'Kazakh', localeCode: 'kk-KZ'),
    AppLanguage(name: 'Khmer', localeCode: 'km-KH'),
    AppLanguage(name: 'Korean', localeCode: 'ko-KR'),
    AppLanguage(name: 'Lao', localeCode: 'lo-LA'),
    AppLanguage(name: 'Latvian', localeCode: 'lv-LV'),
    AppLanguage(name: 'Lithuanian', localeCode: 'lt-LT'),
    AppLanguage(name: 'Macedonian', localeCode: 'mk-MK'),
    AppLanguage(name: 'Malay', localeCode: 'ms-MY'),
    AppLanguage(name: 'Malayalam', localeCode: 'ml-IN'),
    AppLanguage(name: 'Marathi', localeCode: 'mr-IN'),
    AppLanguage(name: 'Mongolian', localeCode: 'mn-MN'),
    AppLanguage(name: 'Nepali', localeCode: 'ne-NP'),
    AppLanguage(name: 'Norwegian', localeCode: 'nb-NO'),
    AppLanguage(name: 'Persian', localeCode: 'fa-IR'),
    AppLanguage(name: 'Polish', localeCode: 'pl-PL'),
    AppLanguage(name: 'Portuguese', localeCode: 'pt-PT'),
    AppLanguage(name: 'Punjabi', localeCode: 'pa-IN'),
    AppLanguage(name: 'Romanian', localeCode: 'ro-RO'),
    AppLanguage(name: 'Russian', localeCode: 'ru-RU'),
    AppLanguage(name: 'Serbian', localeCode: 'sr-RS'),
    AppLanguage(name: 'Sinhala', localeCode: 'si-LK'),
    AppLanguage(name: 'Slovak', localeCode: 'sk-SK'),
    AppLanguage(name: 'Slovenian', localeCode: 'sl-SI'),
    AppLanguage(name: 'Spanish', localeCode: 'es-ES'),
    AppLanguage(name: 'Swahili', localeCode: 'sw-KE'),
    AppLanguage(name: 'Swedish', localeCode: 'sv-SE'),
    AppLanguage(name: 'Tamil', localeCode: 'ta-IN'),
    AppLanguage(name: 'Telugu', localeCode: 'te-IN'),
    AppLanguage(name: 'Thai', localeCode: 'th-TH'),
    AppLanguage(name: 'Turkish', localeCode: 'tr-TR'),
    AppLanguage(name: 'Ukrainian', localeCode: 'uk-UA'),
    AppLanguage(name: 'Urdu', localeCode: 'ur-PK'),
    AppLanguage(name: 'Uzbek', localeCode: 'uz-UZ'),
    AppLanguage(name: 'Vietnamese', localeCode: 'vi-VN'),
    AppLanguage(name: 'Welsh', localeCode: 'cy-GB'),
    AppLanguage(name: 'Zulu', localeCode: 'zu-ZA'),
  ];

  static final Map<String, AppLanguage> byName = {
    for (final language in all) language.name: language,
  };

  static String localeOf(String languageName) {
    return byName[languageName]?.localeCode ?? 'en-US';
  }
}
