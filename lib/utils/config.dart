/// Конфигурация приложения
/// 
/// ВАЖНО: Для production используйте реальные значения Ad Unit ID
/// Для тестирования можно использовать тестовые ID из документации Yandex Mobile Ads
class AppConfig {
  // Ad Unit ID для рекламного баннера
  // Замените на ваш реальный Ad Unit ID из Yandex Mobile Ads
  // Для тестирования можно использовать тестовый ID: 'demo-banner-yandex'
  static const String adUnitId = 'R-M-17945234-2';
  
  // Можно также использовать переменные окружения через dart-define:
  // static const String adUnitId = String.fromEnvironment(
  //   'AD_UNIT_ID',
  //   defaultValue: 'demo-banner-yandex',
  // );
}



