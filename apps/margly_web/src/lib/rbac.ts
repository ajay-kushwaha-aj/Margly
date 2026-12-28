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
  | "kyc"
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
    "kyc",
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
  kyc_officer: ["dashboard", "jobs", "kyc", "mechanics", "support"],
  finance_manager: ["dashboard", "jobs", "fleets", "subscriptions", "finance", "support"],
};

export function canAccessModule(role: AdminRole, moduleKey: AdminModuleKey): boolean {
  return RBAC_MATRIX[role].includes(moduleKey);
}

/** Resolves `/admin/<segment>` URL paths to their RBAC module key. */
export function moduleForAdminPath(pathname: string): AdminModuleKey | null {
  if (!pathname.startsWith("/admin")) return null;
  const segment = pathname.split("/")[2] ?? "dashboard";
  const valid: AdminModuleKey[] = [
    "dashboard",
    "live-map",
    "jobs",
    "kyc",
    "mechanics",
    "drivers",
    "fleets",
    "subscriptions",
    "finance",
    "pricing-engine",
    "support",
    "settings",
  ];
  return valid.includes(segment as AdminModuleKey) ? (segment as AdminModuleKey) : null;
}

export function isAdminRole(value: string | undefined | null): value is AdminRole {
  return (
    value === "super_admin" ||
    value === "ops_dispatcher" ||
    value === "kyc_officer" ||
    value === "finance_manager"
  );
}
