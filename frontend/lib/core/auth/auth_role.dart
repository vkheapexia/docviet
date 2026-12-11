/// Application roles aligned with Backend authorization policies.
enum AuthRole {
  guest,
  reader,
  vipReader,
  creator,
  admin;

  bool get isAuthenticated => this != AuthRole.guest;
  bool get canAccessStudio => this == AuthRole.creator;
  bool get canAccessAdmin => this == AuthRole.admin;
}
