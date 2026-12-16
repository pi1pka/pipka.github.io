import 'dart:js_interop';

@JS('showLocalNotification')
external JSPromise<JSString> localNotification();

@JS('getPushToken')
external JSPromise<JSString> pushToken();

Future<String> showLocal() async {
  final result = await localNotification().toDart;
  return result.toDart;
}

Future<String> getToken() async {
  final result = await pushToken().toDart;
  return result.toDart;
}