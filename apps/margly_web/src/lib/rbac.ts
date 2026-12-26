export type AdminRole =
  | "super_admin"
  | "ops_dispatcher"
  | "kyc_officer"
  | "finance_manager";

export const ADMIN_ROLE_LABELS: Record<AdminRole, string> = {
  super_admin: "Super Admin",
  ops_dispatcher: "Ops Dispatcher",
  kyc_officer: "KYC Officer",
  finance_manager: "Finance Manager",
};

export type AdminModuleKey =
  | "dashboard"
  | "live-map"
  | "jobs"
  | "mechanics"
  | "drivers"
  | "fleets"
  | "subscriptions"
  | "finance"
  | "pricing-engine"
  | "support"
  | "settings";

const RBAC_MATRIX: Record<AdminRole, AdminModuleKey[]> = {
  super_admin: [
    "dashboard",
    "live-map",
    "jobs",
    "mechanics",
    "drivers",
    "fleets",
    "subscriptions",
    "finance",
    "pricing-engine",
    "support",
    "settings",
  ],
  ops_dispatcher: ["dashboard", "live-map", "jobs", "drivers", "fleets", "support"],
  kyc_officer: ["dashboard", "jobs", "mechanics"],
  finance_manager: ["dashboard", "jobs", "fleets", "subscriptions", "finance", "support"],
};

export function canAccessModule(role: AdminRole, moduleKey: AdminModuleKey): boolean {
  return RBAC_MATRIX[role].includes(moduleKey);
}
