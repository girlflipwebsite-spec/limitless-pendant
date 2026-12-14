import 'package:material_ui/material_ui.dart';

import 'app/spike_controller.dart';
import 'ui/app_shell.dart';
import 'ui/sign_in_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = await SpikeController.create();
  runApp(SpikeApp(controller: controller));
}

class SpikeApp extends StatelessWidget {
  const SpikeApp({super.key, required this.controller});
  final SpikeController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rememo',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0F766E), useMaterial3: true),
      home: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => controller.settings.configured
            ? AppShell(controller: controller)
            : SignInScreen(onSignIn: controller.signIn),
      ),
    );
  }
}
