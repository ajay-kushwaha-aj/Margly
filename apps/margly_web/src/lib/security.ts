/**
 * Shared security & validation helpers for Margly Web.
 * Covers CSV formula-injection protection, Indian identifier validation,
 * safe redirect checks, and PII masking.
 */

const INDIAN_PHONE_RE = /^(?:\+91|91|0)?([6-9]\d{9})$/;
const TRUCK_REG_RE = /^[A-Z]{2}\d{1,2}[A-Z]{0,3}\d{4}$/;
const GSTIN_RE = /^\d{2}[A-Z]{5}\d{4}[A-Z]{1}[A-Z\d]{1}Z[A-Z\d]{1}$/;
const TRACK_TOKEN_RE = /^[a-zA-Z0-9-]{6,64}$/;

export function normalizeIndianPhone(raw: string): string | null {
  const digits = raw.replace(/[\s-]/g, "");
  const match = digits.match(INDIAN_PHONE_RE);
  return match ? `+91${match[1]}` : null;
}

export function isValidTruckReg(raw: string): boolean {
  return TRUCK_REG_RE.test(raw.replace(/[\s-]/g, "").toUpperCase());
}

export function isValidGstin(raw: string): boolean {
  return GSTIN_RE.test(raw.trim().toUpperCase());
}

export function isValidTrackingToken(token: string): boolean {
  return TRACK_TOKEN_RE.test(token);
}

/** Prevents open-redirect exploits on `?next=...` login parameters. */
export function safeInternalRedirect(nextPath: string | null | undefined, fallback = "/admin/dashboard"): string {
  if (!nextPath) return fallback;
  if (!nextPath.startsWith("/") || nextPath.startsWith("//") || nextPath.includes("\\")) {
    return fallback;
  }
  return nextPath;
}

/**
 * Neutralizes CSV / Excel formula injection (OWASP recommendation).
 * Any cell beginning with =, +, -, @, tab, or CR is prefixed with a single quote.
 */
export function sanitizeCsvCell(value: string | number | null | undefined): string {
  const str = String(value ?? "");
  const needsPrefix = /^[=+\-@\t\r]/.test(str);
  const safe = needsPrefix ? `'${str}` : str;
  const escaped = safe.replace(/"/g, '""');
  return `"${escaped}"`;
}

export function maskPhone(phone: string): string {
  const clean = phone.replace(/\s/g, "");
  if (clean.length < 6) return "******";
  return `${clean.slice(0, 3)}****${clean.slice(-4)}`;
}

export function maskAadhaar(aadhaar: string): string {
  const digits = aadhaar.replace(/\D/g, "");
  if (digits.length < 4) return "XXXX-XXXX-XXXX";
  return `XXXX-XXXX-${digits.slice(-4)}`;
}
