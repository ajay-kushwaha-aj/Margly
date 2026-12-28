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

/**
 * Verifies a Cloudflare Turnstile anti-bot token server-side.
 * Fails closed in production if TURNSTILE_SECRET_KEY is configured and token is invalid.
 */
export async function verifyTurnstileToken(token: string | null | undefined, remoteIp?: string): Promise<boolean> {
  const secret = process.env.TURNSTILE_SECRET_KEY;
  if (!secret) {
    // Allow local/demo builds without Turnstile key configured
    return process.env.NODE_ENV !== "production";
  }
  if (!token) return false;
  try {
    const form = new URLSearchParams({ secret, response: token });
    if (remoteIp) form.set("remoteip", remoteIp);
    const res = await fetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", {
      method: "POST",
      body: form,
    });
    if (!res.ok) return false;
    const data = (await res.json()) as { success?: boolean };
    return data.success === true;
  } catch {
    return false;
  }
}
