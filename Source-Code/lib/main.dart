import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/state/app_state.dart';
import 'features/auth/data/firebase_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseInitializer.initialize();
  final appState = AppState();
  await appState.initialize();
  runApp(LicensiaApp(appState: appState));
}
