/// Customer (client) limits per subscription tier.
///
/// All plans expose the SAME features; tiers differ ONLY by how many customers
/// a shop owner may create. New shop owners start on the Free plan and are
/// prompted to upgrade once they reach their tier's limit.
///
/// This is the single source of truth for enforcement. Plan documents in
/// Firestore also carry a `customerLimit` field for display, but the app
/// enforces the limit by plan name via [customerLimitForPlan] so a renamed or
/// mis-edited plan document cannot silently grant unlimited customers.
library;

/// Effectively-unlimited sentinel (Enterprise/Custom tiers).
const int kUnlimitedCustomers = 1 << 30;

const Map<String, int> kPlanCustomerLimits = {
  'free': 25,
  'basic': 50,
  'standard': 100,
  'premium': 200,
};

/// Returns the customer limit for the given plan name (case-insensitive).
/// Enterprise/Custom tiers are treated as unlimited. Unknown names fall back to
/// the most restrictive (Free) limit to fail safe.
int customerLimitForPlan(String? planName) {
  final name = (planName ?? '').trim().toLowerCase();
  if (name == 'enterprise' || name == 'custom') return kUnlimitedCustomers;
  return kPlanCustomerLimits[name] ?? kPlanCustomerLimits['free']!;
}
