import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/session_repository.dart';
import '../data/services/photo_picker_service.dart';
import '../domain/models/profile.dart';
import '../ui/accounts/view_models/confirm_email_view_model.dart';
import '../ui/accounts/view_models/sign_in_view_model.dart';
import '../ui/accounts/view_models/sign_up_view_model.dart';
import '../ui/accounts/widgets/confirm_email_screen.dart';
import '../ui/accounts/widgets/sign_in_screen.dart';
import '../ui/accounts/widgets/sign_up_screen.dart';
import '../ui/fields/view_models/fields_view_model.dart';
import '../ui/fields/widgets/fields_screen.dart';
import '../ui/search/view_models/search_view_model.dart';
import '../ui/search/widgets/search_screen.dart';
import 'routes.dart';

typedef Redirect = ({String location, String? notice});

Redirect? redirectFor(
  Profile? profile,
  Uri location, {
  required bool awaitingConfirmation,
}) {
  final path = location.path;
  final publicPaths = {signInPath, signUpPath, confirmEmailPath};
  if (profile == null) {
    if (path == confirmEmailPath && !awaitingConfirmation) {
      return (location: signInPath, notice: null);
    }
    return publicPaths.contains(path)
        ? null
        : (location: signInPath, notice: null);
  }
  final home = profile.role == Role.manager ? managerPath : renterPath;
  if (publicPaths.contains(path)) return (location: home, notice: null);
  if (profile.role == Role.renter && path.startsWith(managerPath)) {
    return (location: renterPath, notice: 'Esta área é só para gestores.');
  }
  if (profile.role == Role.manager && path.startsWith(renterPath)) {
    return (location: managerPath, notice: 'Esta área é só para locatários.');
  }
  return null;
}

GoRouter buildRouter(
  SessionRepository session,
  PhotoPickerService photoPicker,
  GlobalKey<ScaffoldMessengerState> messengerKey,
) {
  void showNotice(String notice) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      messengerKey.currentState?.showSnackBar(SnackBar(content: Text(notice)));
    });
  }

  final router = GoRouter(
    initialLocation: signInPath,
    refreshListenable: session,
    redirect: (context, state) {
      final redirect = redirectFor(
        session.currentProfile(),
        state.uri,
        awaitingConfirmation: session.pendingConfirmationEmail() != null,
      );
      final notice = redirect?.notice;
      if (notice != null) showNotice(notice);
      return redirect?.location;
    },
    routes: [
      GoRoute(
        path: signInPath,
        builder: (context, state) =>
            SignInScreen(viewModel: SignInViewModel(session)),
      ),
      GoRoute(
        path: signUpPath,
        builder: (context, state) =>
            SignUpScreen(viewModel: SignUpViewModel(session, photoPicker)),
      ),
      GoRoute(
        path: confirmEmailPath,
        builder: (context, state) => ConfirmEmailScreen(
          viewModel: ConfirmEmailViewModel(
            session,
            clock: DateTime.now,
            fromSignIn: state.uri.queryParameters['from'] == 'sign-in',
          ),
        ),
      ),
      GoRoute(
        path: managerPath,
        builder: (context, state) =>
            FieldsScreen(viewModel: FieldsViewModel(session)),
      ),
      GoRoute(
        path: renterPath,
        builder: (context, state) =>
            SearchScreen(viewModel: SearchViewModel(session)),
      ),
    ],
  );
  session.expiredLinks().listen((_) {
    router.go(signInPath);
    showNotice(
      'Este link expirou. Entre com seu e-mail e senha para receber um novo.',
    );
  });
  return router;
}
