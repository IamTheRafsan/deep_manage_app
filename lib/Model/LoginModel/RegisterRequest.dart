/// Body of `POST /auth/register`, which provisions a whole business: the
/// tenant, the owner's account, an Owner role holding every permission, and the
/// starting warehouse, outlet and payment type.
///
/// Field names match the backend's `RegisterDto` exactly — it rejects unknown
/// properties, so renaming one here turns into a 400 at runtime rather than a
/// compile error.
class RegisterRequest {
  final String email;
  final String password;

  /// The owner's own name, not the shop's.
  final String displayName;

  /// The shop's name. Becomes the tenant name shown after sign-in.
  final String businessName;

  /// The owner's phone number, stored for reference. Not used in app logic.
  final String phoneNumber;

  const RegisterRequest({
    required this.email,
    required this.password,
    required this.displayName,
    required this.businessName,
    required this.phoneNumber,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'displayName': displayName,
        'businessName': businessName,
        'phoneNumber': phoneNumber,
      };
}
