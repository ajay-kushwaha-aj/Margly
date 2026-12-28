"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import { CalendarDays, ChevronLeft, ChevronRight, X } from "lucide-react";

export interface CustomDateRange {
  start: Date;
  end: Date;
}

const WEEKDAYS = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"];
const MONTHS = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
];

function startOfDay(d: Date): Date {
  return new Date(d.getFullYear(), d.getMonth(), d.getDate());
}

function sameDay(a: Date | null, b: Date | null): boolean {
  if (!a || !b) return false;
  return (
    a.getFullYear() === b.getFullYear() &&
    a.getMonth() === b.getMonth() &&
    a.getDate() === b.getDate()
  );
}

function formatShortDate(d: Date): string {
  return `${d.getDate()} ${MONTHS[d.getMonth()].slice(0, 3)} ${d.getFullYear()}`;
}

export function rangeDaysCount(range: CustomDateRange): number {
  const s = startOfDay(range.start).getTime();
  const e = startOfDay(range.end).getTime();
  return Math.max(1, Math.round(Math.abs(e - s) / 86_400_000) + 1);
}

export function formatRangeLabel(range: CustomDateRange): string {
  if (sameDay(range.start, range.end)) return formatShortDate(range.start);
  const s = startOfDay(range.start);
  const e = startOfDay(range.end);
  if (s.getFullYear() === e.getFullYear() && s.getMonth() === e.getMonth()) {
    return `${s.getDate()} – ${e.getDate()} ${MONTHS[s.getMonth()].slice(0, 3)} ${s.getFullYear()}`;
  }
  return `${formatShortDate(s)} – ${formatShortDate(e)}`;
}

/**
 * Hotel-booking style calendar picker supporting BOTH a single date click
 * and a start -> end date range interval with live hover preview.
 */
export function AdminDateRangePicker({
  active,
  value,
  onApply,
  onClear,
  onSelectCustom,
}: {
  active: boolean;
  value: CustomDateRange | null;
  onApply: (range: CustomDateRange) => void;
  onClear: () => void;
  onSelectCustom: () => void;
}) {
  const [open, setOpen] = useState(false);
  const [viewMonth, setViewMonth] = useState<Date>(() => {
    const base = value?.end ?? new Date();
    return new Date(base.getFullYear(), base.getMonth(), 1);
  });
  const [draftStart, setDraftStart] = useState<Date | null>(value?.start ?? null);
  const [draftEnd, setDraftEnd] = useState<Date | null>(value?.end ?? null);
  const [hoverDate, setHoverDate] = useState<Date | null>(null);
  const rootRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const onOutside = (e: MouseEvent) => {
      if (rootRef.current && !rootRef.current.contains(e.target as Node)) {
        setOpen(false);
      }
    };
    const onEsc = (e: KeyboardEvent) => {
      if (e.key === "Escape") setOpen(false);
    };
    window.addEventListener("mousedown", onOutside);
    window.addEventListener("keydown", onEsc);
    return () => {
      window.removeEventListener("mousedown", onOutside);
      window.removeEventListener("keydown", onEsc);
    };
  }, []);

  const cells = useMemo(() => {
    const year = viewMonth.getFullYear();
    const month = viewMonth.getMonth();
    const firstWeekday = new Date(year, month, 1).getDay();
    const daysInMonth = new Date(year, month + 1, 0).getDate();
    const list: Array<Date | null> = [];
    for (let i = 0; i < firstWeekday; i++) list.push(null);
    for (let d = 1; d <= daysInMonth; d++) list.push(new Date(year, month, d));
    return list;
  }, [viewMonth]);

  function handleDayClick(day: Date) {
    const clean = startOfDay(day);
    if (!draftStart || (draftStart && draftEnd)) {
      setDraftStart(clean);
      setDraftEnd(null);
    } else if (clean.getTime() < draftStart.getTime()) {
      setDraftEnd(draftStart);
      setDraftStart(clean);
    } else {
      setDraftEnd(clean);
    }
  }

  function applyPreset(daysBack: number, single = false) {
    const today = startOfDay(new Date());
    if (single) {
      const target = new Date(today);
      target.setDate(today.getDate() - daysBack);
      setDraftStart(target);
      setDraftEnd(target);
      setViewMonth(new Date(target.getFullYear(), target.getMonth(), 1));
      return;
    }
    const start = new Date(today);
    start.setDate(today.getDate() - (daysBack - 1));
    setDraftStart(start);
    setDraftEnd(today);
    setViewMonth(new Date(today.getFullYear(), today.getMonth(), 1));
  }

  function handleApply() {
    if (!draftStart) return;
    const end = draftEnd ?? draftStart;
    onApply({ start: draftStart, end });
    setOpen(false);
  }

  const effectiveStart = draftStart;
  const effectiveEnd = draftEnd ?? (draftStart && hoverDate ? hoverDate : null);
  const rangeMin =
    effectiveStart && effectiveEnd
      ? Math.min(effectiveStart.getTime(), effectiveEnd.getTime())
      : null;
  const rangeMax =
    effectiveStart && effectiveEnd
      ? Math.max(effectiveStart.getTime(), effectiveEnd.getTime())
      : null;

  return (
    <div ref={rootRef} className="relative inline-flex items-center">
      <button
        type="button"
        onClick={() => {
          if (value) {
            setDraftStart(value.start);
            setDraftEnd(value.end);
          } else {
            setDraftStart(null);
            setDraftEnd(null);
          }
          setOpen((v) => !v);
          if (value) onSelectCustom();
        }}
        className={`inline-flex items-center gap-1.5 rounded-md px-3 py-1.5 text-xs font-medium transition-colors ${
          active
            ? "bg-[#0A2463] text-white"
            : "text-[#3B4A62] hover:bg-[#E8EEF5]"
        }`}
      >
        <CalendarDays className="h-3.5 w-3.5" strokeWidth={1.75} />
        {active && value ? formatRangeLabel(value) : "Custom"}
      </button>

      {active && value && (
        <button
          type="button"
          onClick={() => {
            setDraftStart(null);
            setDraftEnd(null);
            setHoverDate(null);
            setOpen(false);
            onClear();
          }}
          className="ml-1 inline-flex h-6 w-6 items-center justify-center rounded-md text-[#55657D] hover:bg-red-50 hover:text-[#DC2626]"
          title="Clear custom date range"
          aria-label="Clear custom date range"
        >
          <X className="h-3.5 w-3.5" strokeWidth={2} />
        </button>
      )}

      {open && (
        <div className="absolute right-0 top-full z-50 mt-3 w-[320px] rounded-2xl border border-[#CBD5E1] bg-[#F8FAFC] p-4 shadow-2xl sm:w-[344px]">
          <div className="flex items-center justify-between pb-3">
            <div>
              <p className="text-sm font-semibold text-[#141E30]">
                Select date or range
              </p>
              <p className="text-[11px] text-[#55657D]">
                Click once for 1 day, or pick start & end date
              </p>
            </div>
            <button
              type="button"
              onClick={() => setOpen(false)}
              className="rounded-lg p-1 text-[#55657D] hover:bg-[#E2E8F0] hover:text-[#141E30]"
              aria-label="Close calendar"
            >
              <X className="h-4 w-4" />
            </button>
          </div>

          {/* Quick presets */}
          <div className="mb-3 flex flex-wrap gap-1.5">
            <button
              type="button"
              onClick={() => applyPreset(1, true)}
              className="rounded-md border border-[#D1D9E6] bg-white px-2.5 py-1 text-[11px] font-medium text-[#3B4A62] hover:border-[#0A2463] hover:text-[#0A2463]"
            >
              Yesterday
            </button>
            <button
              type="button"
              onClick={() => applyPreset(14)}
              className="rounded-md border border-[#D1D9E6] bg-white px-2.5 py-1 text-[11px] font-medium text-[#3B4A62] hover:border-[#0A2463] hover:text-[#0A2463]"
            >
              Last 14 days
            </button>
            <button
              type="button"
              onClick={() => {
                const now = new Date();
                setDraftStart(new Date(now.getFullYear(), now.getMonth(), 1));
                setDraftEnd(startOfDay(now));
                setViewMonth(new Date(now.getFullYear(), now.getMonth(), 1));
              }}
              className="rounded-md border border-[#D1D9E6] bg-white px-2.5 py-1 text-[11px] font-medium text-[#3B4A62] hover:border-[#0A2463] hover:text-[#0A2463]"
            >
              This month
            </button>
          </div>

          {/* Month Header */}
          <div className="mb-2 flex items-center justify-between rounded-lg bg-[#E8EEF5] px-2 py-1.5">
            <button
              type="button"
              onClick={() =>
                setViewMonth((m) => new Date(m.getFullYear(), m.getMonth() - 1, 1))
              }
              className="rounded-md p-1 text-[#3B4A62] hover:bg-white"
              aria-label="Previous month"
            >
              <ChevronLeft className="h-4 w-4" />
            </button>
            <span className="text-xs font-semibold text-[#141E30]">
              {MONTHS[viewMonth.getMonth()]} {viewMonth.getFullYear()}
            </span>
            <button
              type="button"
              onClick={() =>
                setViewMonth((m) => new Date(m.getFullYear(), m.getMonth() + 1, 1))
              }
              className="rounded-md p-1 text-[#3B4A62] hover:bg-white"
              aria-label="Next month"
            >
              <ChevronRight className="h-4 w-4" />
            </button>
          </div>

          {/* Weekday Row */}
          <div className="grid grid-cols-7 text-center text-[11px] font-medium text-[#55657D]">
            {WEEKDAYS.map((w) => (
              <div key={w} className="py-1">
                {w}
              </div>
            ))}
          </div>

          {/* Day Grid */}
          <div className="grid grid-cols-7 gap-y-1 text-center text-xs">
            {cells.map((day, idx) => {
              if (!day) return <div key={`empty-${idx}`} />;
              const time = day.getTime();
              const isStart = sameDay(day, draftStart);
              const isEnd = sameDay(day, draftEnd);
              const inRange =
                rangeMin !== null &&
                rangeMax !== null &&
                time > rangeMin &&
                time < rangeMax;
              const isToday = sameDay(day, new Date());

              return (
                <button
                  key={time}
                  type="button"
                  onMouseEnter={() => setHoverDate(day)}
                  onMouseLeave={() => setHoverDate(null)}
                  onClick={() => handleDayClick(day)}
                  className={`mx-auto flex h-8 w-full items-center justify-center font-medium tabular-nums transition-colors ${
                    isStart || isEnd
                      ? "rounded-lg bg-[#0A2463] font-semibold text-white"
                      : inRange
                        ? "bg-[#DBEAFE] text-[#0A2463]"
                        : isToday
                          ? "rounded-lg border border-[#0A2463]/40 text-[#0A2463] hover:bg-[#E8EEF5]"
                          : "rounded-lg text-[#141E30] hover:bg-[#E8EEF5]"
                  }`}
                >
                  {day.getDate()}
                </button>
              );
            })}
          </div>

          {/* Selected Summary + Actions */}
          <div className="mt-4 flex items-center justify-between border-t border-[#D1D9E6] pt-3">
            <div className="text-[11px] text-[#3B4A62]">
              {draftStart ? (
                <span>
                  <span className="font-mono font-semibold text-[#0A2463]">
                    {formatRangeLabel({ start: draftStart, end: draftEnd ?? draftStart })}
                  </span>{" "}
                  ({rangeDaysCount({ start: draftStart, end: draftEnd ?? draftStart })}{" "}
                  {draftEnd && !sameDay(draftStart, draftEnd) ? "days" : "day"})
                </span>
              ) : (
                <span>Pick a date</span>
              )}
            </div>
            <div className="flex items-center gap-2">
              <button
                type="button"
                onClick={() => {
                  setDraftStart(null);
                  setDraftEnd(null);
                  setHoverDate(null);
                  onClear();
                }}
                className="rounded-lg px-2.5 py-1.5 text-xs font-medium text-[#DC2626] hover:bg-red-50"
              >
                Clear
              </button>
              <button
                type="button"
                onClick={() => {
                  if (!draftStart) {
                    onClear();
                    setOpen(false);
                    return;
                  }
                  handleApply();
                }}
                className="rounded-lg bg-[#0A2463] px-3.5 py-1.5 text-xs font-semibold text-white hover:bg-[#0B152B]"
              >
                {draftStart ? "Apply" : "Done"}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
