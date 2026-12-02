class AppInstance {
  static String name = 'default';

  static String get box => name == 'default' ? 'GetStorage' : 'app_$name';
}