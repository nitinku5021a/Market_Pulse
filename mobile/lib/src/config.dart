class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );
  static const fcmTopic = String.fromEnvironment(
    'FCM_TOPIC',
    defaultValue: 'morning-briefs',
  );
}

