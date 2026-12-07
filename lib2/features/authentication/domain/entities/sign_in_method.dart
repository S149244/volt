/// Authentication routes exposed on the consolidated S-02 entry screen.
///
/// These values represent authentication methods, not operational roles.
enum SignInMethod {
  vblSso(
    title: 'VBL SSO',
    subtitle: 'VBL corporate identity',
    routePath: '/sign-in/vbl-sso',
  ),
  usernamePassword(
    title: 'Username and Password',
    subtitle: 'OTM-managed account',
    routePath: '/sign-in/otm-credentials',
  ),
  mobileNumberOtp(
    title: 'Mobile number and OTP',
    subtitle: 'Registered Driver mobile number',
    routePath: '/sign-in/driver-otp',
  );

  const SignInMethod({
    required this.title,
    required this.subtitle,
    required this.routePath,
  });

  final String title;
  final String subtitle;
  final String routePath;
}
