import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app/ara_app.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  runApp(AraApp(state: AppState()));
}
