/// Defines the payment environment for gateway configuration.
library;

/// Represents the execution environment for a payment gateway.
///
/// Use [sandbox] for testing and [production] for live transactions.
enum PayEnvironment {
  /// Sandbox / test environment.
  ///
  /// Transactions are simulated and no real money is charged.
  sandbox,

  /// Production / live environment.
  ///
  /// Real transactions are processed and money is charged.
  production;

  /// Returns `true` if the environment is [sandbox].
  bool get isSandbox => this == PayEnvironment.sandbox;

  /// Returns `true` if the environment is [production].
  bool get isProduction => this == PayEnvironment.production;
}
