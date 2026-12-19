import 'package:flutter/foundation.dart';

class DevAuthState {
  const DevAuthState._();

  static final authenticated = ValueNotifier<bool>(false);

  static void reset() => authenticated.value = false;
}
