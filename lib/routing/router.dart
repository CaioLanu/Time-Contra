import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/session_repository.dart';
import '../domain/models/profile.dart';
import '../ui/accounts/view_models/sign_in_view_model.dart';
import '../ui/accounts/widgets/sign_in_screen.dart';
import '../ui/fields/view_models/fields_view_model.dart';
import '../ui/fields/widgets/fields_screen.dart';
import '../ui/search/view_models/search_view_model.dart';
import '../ui/search/widgets/search_screen.dart';

const signInPath = '/sign-in';
const managerPath = '/manager';
const renterPath = '/renter';

typedef Redirect = ({String location, String? notice});

Redirect? redirectFor(Profile? profile, Uri location) {
  final path = location.path;
  if (profile == null) {
    return path == signInPath ? null : (location: signInPath, notice: null);
  }
  final home = profile.role == Role.manager ? managerPath : renterPath;
  if (path == signInPath) return (location: home, notice: null);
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
  GlobalKey<ScaffoldMessengerState> messengerKey,
) => GoRouter(
  initialLocation: signInPath,
  refreshListenable: session,
  redirect: (context, state) {
    final redirect = redirectFor(session.currentProfile(), state.uri);
    final notice = redirect?.notice;
    if (notice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(notice)),
        );
      });
    }
    return redirect?.location;
  },
  routes: [
    GoRoute(
      path: signInPath,
      builder: (context, state) =>
          SignInScreen(viewModel: SignInViewModel(session)),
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
