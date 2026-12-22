import 'package:shared_preferences/shared_preferences.dart';

Future<void> saveRememberMe(bool value) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setBool('remember_me', value);
}

Future<bool> getRememberMe() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getBool('remember_me') ?? false;
}