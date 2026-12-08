enum UserRole {
  pelanggan('Pelanggan'),
  admin('Admin'),
  mekanik('Mekanik');

  const UserRole(this.label);

  final String label;

  /// Halaman pertama setelah login.
  String get homePath => switch (this) {
        UserRole.pelanggan => '/pelanggan/beranda',
        UserRole.admin => '/admin/hari-ini',
        UserRole.mekanik => '/mekanik/tugas',
      };
}