"use client";

import { useState } from "react";
import {
  AlertTriangle,
  CheckCircle2,
  Clock,
  FileCheck2,
  Lock,
  RotateCcw,
  ShieldCheck,
  XCircle,
} from "lucide-react";
import { useAdmin } from "@/components/admin/admin-context";
import { KycReviewStatus } from "@/lib/margly-data";

const ISSUE_PRESETS = [
  "Aadhaar back address text is blurry / glare",
  "Live selfie does not clearly show face",
  "Workshop front signboard missing",
  "Driving licence expiry date cut off",
  "PAN / shop proof unreadable",
];

const STATUS_TABS: Array<{ key: "all" | KycReviewStatus; label: string }> = [
  { key: "pending", label: "Pending review" },
  { key: "changes_requested", label: "Changes requested" },
  { key: "verified", label: "Verified" },
  { key: "rejected", label: "Rejected" },
  { key: "all", label: "All" },
];

function StatusBadge({ status }: { status: KycReviewStatus }) {
  if (status === "verified") {
    return (
      <span className="inline-flex items-center gap-1 rounded-md bg-emerald-50 px-2.5 py-0.5 text-xs font-medium text-[#059669]">
        <CheckCircle2 className="h-3 w-3" /> Verified
      </span>
    );
  }
  if (status === "changes_requested") {
    return (
      <span className="inline-flex items-center gap-1 rounded-md bg-amber-50 px-2.5 py-0.5 text-xs font-medium text-[#B45309]">
        <RotateCcw className="h-3 w-3" /> Re-upload requested
      </span>
    );
  }
  if (status === "rejected") {
    return (
      <span className="inline-flex items-center gap-1 rounded-md bg-red-100 px-2.5 py-0.5 text-xs font-medium text-[#DC2626]">
        <XCircle className="h-3 w-3" /> Rejected
      </span>
    );
  }
  return (
    <span className="inline-flex items-center gap-1 rounded-md bg-orange-50 px-2.5 py-0.5 text-xs font-medium text-[#C2410C]">
      <Clock className="h-3 w-3" /> Pending review
    </span>
  );
}

export default function AdminKycPage() {
  const { kycSubmissions, reviewKycSubmission, toggleKycDocVerified } = useAdmin();
  const [statusTab, setStatusTab] = useState<"all" | KycReviewStatus>("pending");
  const [roleFilter, setRoleFilter] = useState<"all" | "mechanic" | "driver">("all");
  const [selectedId, setSelectedId] = useState<string>(kycSubmissions[0]?.id ?? "");
  const [flaggedDocIds, setFlaggedDocIds] = useState<string[]>([]);
  const [note, setNote] = useState("");
  const [feedback, setFeedback] = useState<string | null>(null);

  const filtered = kycSubmissions.filter((s) => {
    const matchStatus = statusTab === "all" || s.status === statusTab;
    const matchRole = roleFilter === "all" || s.role === roleFilter;
    return matchStatus && matchRole;
  });

  const selected =
    filtered.find((s) => s.id === selectedId) ??
    filtered[0] ??
    kycSubmissions.find((s) => s.id === selectedId) ??
    null;

  function toggleFlagForReupload(docId: string) {
    setFlaggedDocIds((prev) =>
      prev.includes(docId) ? prev.filter((id) => id !== docId) : [...prev, docId],
    );
  }

  function applyDecision(status: KycReviewStatus) {
    if (!selected) return;
    if ((status === "changes_requested" || status === "rejected") && !note.trim()) {
      setFeedback("Please select an issue preset or enter a clear note before requesting changes or rejecting.");
      return;
    }
    if (status === "changes_requested" && flaggedDocIds.length === 0) {
      setFeedback("Select at least one document ('Flag for re-upload') so the user knows what to re-upload in the app.");
      return;
    }
    reviewKycSubmission(selected.id, status, note, flaggedDocIds);
    setFeedback(
      status === "verified"
        ? `KYC approved for ${selected.applicantName}. Recorded in audit log.`
        : status === "changes_requested"
          ? `Re-upload dispatched for ${flaggedDocIds.length} document(s) to ${selected.applicantName}'s app KYC section.`
          : `KYC rejected for ${selected.applicantName}.`,
    );
    setNote("");
    setFlaggedDocIds([]);
    setTimeout(() => setFeedback(null), 3500);
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight text-[#141E30]">
            KYC verification center
          </h1>
          <p className="mt-0.5 text-sm text-[#55657D]">
            Inspect masked Aadhaar, Driving Licence, selfie, and workshop documents via private 5-min signed URLs
          </p>
        </div>
        <div className="inline-flex items-center gap-2 rounded-lg border border-emerald-200 bg-emerald-50 px-3 py-1.5 text-xs font-medium text-[#047857]">
          <Lock className="h-3.5 w-3.5" strokeWidth={1.75} />
          UIDAI masked Aadhaar only · Zero plaintext storage
        </div>
      </div>

      {/* Filters Row */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="inline-flex flex-wrap rounded-xl border border-[#D1D9E6] bg-white p-1 text-xs font-medium">
          {STATUS_TABS.map((t) => {
            const count =
              t.key === "all"
                ? kycSubmissions.length
                : kycSubmissions.filter((s) => s.status === t.key).length;
            const active = statusTab === t.key;
            return (
              <button
                key={t.key}
                type="button"
                onClick={() => setStatusTab(t.key)}
                className={`inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 ${
                  active
                    ? "bg-[#0A2463] text-white"
                    : "text-[#3B4A62] hover:bg-[#E8EEF5]"
                }`}
              >
                <span>{t.label}</span>
                <span
                  className={`rounded px-1.5 py-0.5 font-mono text-[10px] tabular-nums ${
                    active ? "bg-white/20 text-white" : "bg-[#E8EEF5] text-[#55657D]"
                  }`}
                >
                  {count}
                </span>
              </button>
            );
          })}
        </div>

        <div className="inline-flex rounded-lg border border-[#D1D9E6] bg-white p-1 text-xs font-medium">
          {(["all", "mechanic", "driver"] as const).map((r) => (
            <button
              key={r}
              type="button"
              onClick={() => setRoleFilter(r)}
              className={`rounded-md px-3 py-1 capitalize ${
                roleFilter === r
                  ? "bg-[#0A2463] text-white"
                  : "text-[#3B4A62] hover:bg-[#E8EEF5]"
              }`}
            >
              {r}
            </button>
          ))}
        </div>
      </div>

      {feedback && (
        <div className="rounded-xl border border-[#0A2463]/20 bg-[#EEF2FF] px-4 py-3 text-xs font-medium text-[#0A2463]">
          {feedback}
        </div>
      )}

      {/* Master-Detail Inspector Layout */}
      <div className="grid gap-6 lg:grid-cols-12">
        {/* Left Queue */}
        <div className="space-y-3 lg:col-span-4">
          {filtered.map((item) => {
            const isActive = selected?.id === item.id;
            const checkedCount = item.documents.filter((d) => d.verified).length;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => {
                  setSelectedId(item.id);
                  setFlaggedDocIds([]);
                }}
                className={`w-full rounded-2xl border p-4 text-left transition-colors ${
                  isActive
                    ? "border-[#0A2463] bg-white shadow-sm"
                    : "border-[#D1D9E6] bg-[#F5F7FB] hover:border-[#94A3B8]"
                }`}
              >
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <p className="text-sm font-semibold text-[#141E30]">
                      {item.applicantName}
                    </p>
                    <p className="text-xs capitalize text-[#55657D]">
                      {item.role} · {item.corridor}
                    </p>
                  </div>
                  <StatusBadge status={item.status} />
                </div>
                <div className="mt-3 flex items-center justify-between border-t border-[#D1D9E6] pt-2.5 text-[11px] text-[#55657D]">
                  <span className="font-mono">{item.aadhaarMasked}</span>
                  <span className="font-mono font-medium tabular-nums text-[#0A2463]">
                    {checkedCount}/{item.documents.length} docs verified
                  </span>
                </div>
              </button>
            );
          })}
          {filtered.length === 0 && (
            <div className="rounded-2xl border border-[#D1D9E6] bg-white p-8 text-center text-sm text-[#55657D]">
              No KYC applications match this filter.
            </div>
          )}
        </div>

        {/* Right Document Inspector */}
        <div className="lg:col-span-8">
          {selected ? (
            <div className="space-y-6 rounded-2xl border border-[#D1D9E6] bg-white p-6">
              <div className="flex flex-wrap items-start justify-between gap-4 border-b border-[#D1D9E6] pb-5">
                <div>
                  <div className="flex flex-wrap items-center gap-2.5">
                    <h2 className="text-lg font-semibold text-[#141E30]">
                      {selected.applicantName}
                    </h2>
                    <span className="rounded-md bg-[#E8EEF5] px-2 py-0.5 text-xs font-medium capitalize text-[#0A2463]">
                      {selected.role}
                    </span>
                    <StatusBadge status={selected.status} />
                  </div>
                  <p className="mt-1 text-xs text-[#55657D]">
                    {selected.shopOrVehicle} · {selected.corridor}
                  </p>
                </div>
                <div className="text-right text-xs text-[#55657D]">
                  <p className="font-mono font-medium text-[#141E30]">{selected.phone}</p>
                  <p className="mt-0.5">Submitted {selected.submittedAt}</p>
                </div>
              </div>

              {/* Key Verification Metadata */}
              <div className="grid gap-3 sm:grid-cols-3">
                <div className="rounded-xl border border-[#D1D9E6] bg-[#E8EEF5] p-3.5">
                  <p className="text-[11px] text-[#55657D]">Masked Aadhaar (UIDAI)</p>
                  <p className="mt-1 font-mono text-sm font-semibold text-[#0A2463]">
                    {selected.aadhaarMasked}
                  </p>
                </div>
                <div className="rounded-xl border border-[#D1D9E6] bg-[#E8EEF5] p-3.5">
                  <p className="text-[11px] text-[#55657D]">
                    {selected.role === "driver" ? "Driving Licence No." : "Shop / Udyam Reg."}
                  </p>
                  <p className="mt-1 font-mono text-sm font-semibold text-[#141E30]">
                    {selected.dlOrRegNumber}
                  </p>
                </div>
                <div className="rounded-xl border border-[#D1D9E6] bg-[#E8EEF5] p-3.5">
                  <p className="text-[11px] text-[#55657D]">Storage access</p>
                  <p className="mt-1 text-xs font-semibold text-[#047857]">
                    Private bucket · 5m Signed URL
                  </p>
                </div>
              </div>

              {selected.reviewerNote && (
                <div className="flex items-start gap-2 rounded-xl border border-amber-200 bg-amber-50 p-3.5 text-xs text-amber-900">
                  <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0 text-[#B45309]" />
                  <span>
                    <span className="font-semibold">Previous officer note:</span>{" "}
                    {selected.reviewerNote}
                  </span>
                </div>
              )}

              {/* Document Checklist Grid */}
              <div>
                <h3 className="mb-3 text-sm font-semibold text-[#141E30]">
                  Submitted documents ({selected.documents.length})
                </h3>
                <div className="grid gap-3 sm:grid-cols-2">
                  {selected.documents.map((doc) => (
                    <div
                      key={doc.id}
                      className={`flex flex-col justify-between rounded-xl border p-4 ${
                        doc.verified
                          ? "border-emerald-200 bg-emerald-50/40"
                          : "border-[#D1D9E6] bg-[#F5F7FB]"
                      }`}
                    >
                      <div className="flex items-start justify-between gap-2">
                        <div>
                          <p className="flex items-center gap-1.5 text-sm font-semibold text-[#141E30]">
                            <FileCheck2 className="h-4 w-4 text-[#0A2463]" strokeWidth={1.6} />
                            {doc.label}
                          </p>
                          <p className="mt-1 break-all font-mono text-[10px] text-[#55657D]">
                            {doc.fileRef}
                          </p>
                          {doc.issueNote && (
                            <p className="mt-1.5 text-[11px] font-medium text-[#B45309]">
                              Flag: {doc.issueNote}
                            </p>
                          )}
                        </div>
                        <span className="shrink-0 font-mono text-[10px] text-[#55657D]">
                          {doc.uploadedAt}
                        </span>
                      </div>

                      <div className="mt-3 flex flex-wrap items-center justify-between gap-2 border-t border-[#D1D9E6] pt-2.5">
                        <span className="text-[11px] text-[#55657D]">
                          {flaggedDocIds.includes(doc.id)
                            ? "Selected for re-upload"
                            : doc.verified
                              ? "Marked clear"
                              : "Needs check"}
                        </span>
                        <div className="flex items-center gap-1.5">
                          <button
                            type="button"
                            onClick={() => toggleFlagForReupload(doc.id)}
                            className={`rounded-md px-2 py-1 text-[11px] font-semibold ${
                              flaggedDocIds.includes(doc.id)
                                ? "bg-[#B45309] text-white"
                                : "border border-amber-300 bg-amber-50 text-[#B45309] hover:bg-amber-100"
                            }`}
                          >
                            {flaggedDocIds.includes(doc.id) ? "Flagged ✓" : "Flag re-upload"}
                          </button>
                          <button
                            type="button"
                            onClick={() => toggleKycDocVerified(selected.id, doc.id)}
                            className={`rounded-md px-2.5 py-1 text-[11px] font-semibold ${
                              doc.verified
                                ? "border border-[#D1D9E6] bg-white text-[#3B4A62]"
                                : "bg-[#0A2463] text-white"
                            }`}
                          >
                            {doc.verified ? "Unmark" : "Mark clear"}
                          </button>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </div>

              {/* Officer Note & Actions */}
              <div className="space-y-3 border-t border-[#D1D9E6] pt-5">
                <p className="text-xs font-semibold text-[#141E30]">
                  Officer remarks / request changes preset
                </p>
                <div className="flex flex-wrap gap-1.5">
                  {ISSUE_PRESETS.map((preset) => (
                    <button
                      key={preset}
                      type="button"
                      onClick={() => setNote(preset)}
                      className="rounded-md border border-[#D1D9E6] bg-[#E8EEF5] px-2.5 py-1 text-[11px] text-[#3B4A62] hover:border-[#0A2463] hover:text-[#0A2463]"
                    >
                      {preset}
                    </button>
                  ))}
                </div>
                <textarea
                  rows={2}
                  value={note}
                  onChange={(e) => setNote(e.target.value)}
                  placeholder="Write note for applicant if requesting a clearer re-upload or rejecting..."
                  className="w-full rounded-xl border border-[#D1D9E6] bg-[#F5F7FB] px-3.5 py-2.5 text-xs outline-none focus:border-[#0A2463]"
                />
                <div className="flex flex-wrap items-center gap-3">
                  <button
                    type="button"
                    onClick={() => applyDecision("verified")}
                    className="inline-flex items-center gap-1.5 rounded-lg bg-[#059669] px-5 py-2.5 text-xs font-semibold text-white hover:bg-emerald-700"
                  >
                    <ShieldCheck className="h-4 w-4" /> Approve KYC
                  </button>
                  <button
                    type="button"
                    onClick={() => applyDecision("changes_requested")}
                    className="inline-flex items-center gap-1.5 rounded-lg bg-[#B45309] px-4 py-2.5 text-xs font-semibold text-white hover:bg-amber-800"
                  >
                    <RotateCcw className="h-4 w-4" /> Request re-upload / info
                  </button>
                  <button
                    type="button"
                    onClick={() => applyDecision("rejected")}
                    className="inline-flex items-center gap-1.5 rounded-lg bg-[#DC2626] px-4 py-2.5 text-xs font-semibold text-white hover:bg-red-700"
                  >
                    <XCircle className="h-4 w-4" /> Reject KYC
                  </button>
                </div>
              </div>
            </div>
          ) : (
            <div className="rounded-2xl border border-[#D1D9E6] bg-white p-12 text-center text-sm text-[#55657D]">
              Select a KYC submission from the queue to review documents.
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
