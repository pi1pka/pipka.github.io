Future<String> showLocal() async {
  return 'Уведомления работают только в браузере';
}

Future<String> getToken() async {
  throw UnsupportedError('FCM Web работает только в браузере');
}