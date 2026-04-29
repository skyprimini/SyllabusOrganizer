// Curated palette of 12 hues chosen for visual distinguishability
// in both light and dark mode. Saturation/lightness tuned so the
// hex values render legibly as a left-border accent or a small dot,
// not as a background fill (per the design direction).
export const CLASS_COLORS = [
  { name: "Slate", value: "#64748b" },
  { name: "Red", value: "#ef4444" },
  { name: "Orange", value: "#f97316" },
  { name: "Amber", value: "#f59e0b" },
  { name: "Lime", value: "#84cc16" },
  { name: "Emerald", value: "#10b981" },
  { name: "Teal", value: "#14b8a6" },
  { name: "Sky", value: "#0ea5e9" },
  { name: "Indigo", value: "#6366f1" },
  { name: "Violet", value: "#8b5cf6" },
  { name: "Fuchsia", value: "#d946ef" },
  { name: "Rose", value: "#f43f5e" },
] as const;

export const ASSIGNMENT_TYPES = [
  "homework",
  "quiz",
  "exam",
  "project",
  "reading",
  "other",
] as const;

export const IMPORTANT_DATE_TYPES = [
  "exam",
  "no_class",
  "holiday",
  "deadline",
  "other",
] as const;

export const SEMESTER_OPTIONS = [
  "Fall 2025",
  "Spring 2026",
  "Summer 2026",
  "Fall 2026",
  "Spring 2027",
] as const;

export const MEETING_DAYS = [
  { value: "M", label: "Mon" },
  { value: "T", label: "Tue" },
  { value: "W", label: "Wed" },
  { value: "R", label: "Thu" },
  { value: "F", label: "Fri" },
  { value: "S", label: "Sat" },
  { value: "U", label: "Sun" },
] as const;
