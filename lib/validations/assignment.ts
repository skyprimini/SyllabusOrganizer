import { z } from "zod";
import { ASSIGNMENT_TYPES, IMPORTANT_DATE_TYPES } from "@/lib/constants";

// HTML date input gives YYYY-MM-DD; HTML time input gives HH:mm.
const isoDate = z
  .string()
  .regex(/^\d{4}-\d{2}-\d{2}$/, "Pick a date");
const optionalTime = z
  .string()
  .regex(/^\d{2}:\d{2}$/, "Pick a valid time")
  .optional()
  .or(z.literal(""));

export const assignmentSchema = z.object({
  class_id: z.string().uuid(),
  title: z.string().min(1, "Title is required").max(200),
  description: z.string().max(2000).optional().or(z.literal("")),
  due_date: isoDate,
  due_time: optionalTime,
  type: z.enum(ASSIGNMENT_TYPES),
  // Stored as numeric percent (0–100). Empty string from form coerces to null.
  weight: z
    .union([z.coerce.number().min(0).max(100), z.literal("")])
    .optional(),
  completed: z.boolean().default(false),
  notes: z.string().max(2000).optional().or(z.literal("")),
});
export type AssignmentValues = z.infer<typeof assignmentSchema>;

export const importantDateSchema = z.object({
  class_id: z.string().uuid(),
  title: z.string().min(1, "Title is required").max(200),
  date: isoDate,
  type: z.enum(IMPORTANT_DATE_TYPES),
  notes: z.string().max(2000).optional().or(z.literal("")),
});
export type ImportantDateValues = z.infer<typeof importantDateSchema>;
