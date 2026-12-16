import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/repositories/photo_repository.dart';
import 'data/repositories/session_repository.dart';
import 'data/services/auth_service.dart';
import 'data/services/pending_avatar_store.dart';
import 'data/services/photo_picker_service.dart';
import 'data/services/profile_service.dart';
import 'routing/router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  if (supabaseUrl.isEmpty || supabaseKey.isEmpty) {
    throw StateError(
      'SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY are required: run with --dart-define-from-file=.env',
    );
  }
  final supabase = await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );
  final session = SessionRepository(
    authService: AuthService(supabase.client.auth),
    profileService: ProfileService(supabase.client),
    pendingAvatarStore: PendingAvatarStore(SharedPreferencesAsync()),
  );
  await session.restore();
  final messengerKey = GlobalKey<ScaffoldMessengerState>();
  runApp(
    TimeContraApp(
      router: buildRouter(
        session,
        PhotoRepository(PhotoPickerService(ImagePicker())),
        messengerKey,
      ),
      messengerKey: messengerKey,
    ),
  );
}

class TimeContraApp extends StatelessWidget {
  const TimeContraApp({
    super.key,
    required this.router,
    required this.messengerKey,
  });

  final GoRouter router;
  final GlobalKey<ScaffoldMessengerState> messengerKey;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Time-Contra',
      routerConfig: router,
      scaffoldMessengerKey: messengerKey,
    );
  }
}
