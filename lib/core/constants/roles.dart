/// The RBAC model, extending REQUIREMENTS.md §4's original 3 roles with a
/// 4th: `manager`. Firestore stores the wire values below verbatim on
/// `users/{uid}.role`.
///
/// `manager` outranks `power_user`: a Manager can do everything a Power
/// User can (create/edit/delete records in every module) plus set or reset
/// the Inward/Outward "Seen" acknowledgement flag (see [IoDocument.seen]),
/// which Power User cannot (`canMarkSeen()` in firestore.rules). `admin`
/// still outranks both.
enum AppRole {
  generalUser('general_user', 0),
  powerUser('power_user', 1),
  manager('manager', 2),
  admin('admin', 3);

  const AppRole(this.wireValue, this.rank);

  final String wireValue;
  final int rank;

  static AppRole fromWireValue(String? value) {
    return AppRole.values.firstWhere(
      (r) => r.wireValue == value,
      orElse: () => AppRole.generalUser,
    );
  }

  String get label => switch (this) {
    AppRole.generalUser => 'General User',
    AppRole.powerUser => 'Power User',
    AppRole.manager => 'Manager',
    AppRole.admin => 'Admin',
  };

  bool isAtLeast(AppRole other) => rank >= other.rank;

  /// General User sees only Dashboard, Inward/Outward, Employees
  /// (not Salary Details), Candidate Bank and Inventory. Tender-EMD,
  /// Work Orders & FD, Vehicle Insurance and EPF Consultancy need
  /// Power User+ (mirrored by `canManageDocuments()` in firestore.rules).
  bool get canAccessRestrictedModules => isAtLeast(AppRole.powerUser);

  /// EPF Consultancy's Reports tab (income and statistics) is
  /// Manager+ only — Power Users get the Cases tab alone.
  bool get canViewEpfReports => isAtLeast(AppRole.manager);
}
