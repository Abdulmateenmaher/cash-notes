/// Fixed database version manager to ensure consistent schema
class DatabaseVersionManager {
  // Define all migration steps
  static const int initialVersion = 1;
  static const List<MigrationStep> migrationSteps = [
    MigrationStep(version: 2, description: 'Added account_id to expenses'),
    MigrationStep(version: 3, description: 'Updated account_id in expenses'),
    MigrationStep(version: 4, description: 'Added settings table'),
    MigrationStep(version: 5, description: 'Added account_id to income'),
    MigrationStep(version: 6, description: 'Added start_date and end_date to accounts'),
    MigrationStep(version: 7, description: 'Added is_deleted columns for soft delete'),
    MigrationStep(version: 8, description: 'Added timestamps'),
    MigrationStep(version: 9, description: 'Added account_types table'),
    MigrationStep(version: 10, description: 'Added transaction_type to account_types and created static types'),
    MigrationStep(version: 11, description: 'Added contacts and contact_transactions tables'),
    MigrationStep(version: 12, description: 'Added image_path column to contacts and contact_transactions tables'),
  ];

  /// Return the latest version
  static int getCurrentVersion() {
    return initialVersion + migrationSteps.length;
  }

  /// Get all migration steps that need to be applied from a given version
  static List<MigrationStep> getPendingMigrations(int currentVersion) {
    return migrationSteps.where((step) => step.version > currentVersion).toList();
  }

  /// Get the migration version for a specific step
  static int getMigrationVersion(int stepIndex) {
    if (stepIndex >= 0 && stepIndex < migrationSteps.length) {
      return migrationSteps[stepIndex].version;
    }
    return getCurrentVersion();
  }
}

/// Represents a single migration step
class MigrationStep {
  final int version;
  final String description;

  const MigrationStep({required this.version, required this.description});
}