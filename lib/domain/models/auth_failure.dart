enum AuthFailure implements Exception {
  invalidCredentials,
  emailNotConfirmed,
  tooManyAttempts,
  unavailable,
}
