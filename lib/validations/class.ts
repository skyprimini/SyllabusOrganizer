import { z } from "zod";
import { CLASS_COLORS } from "@/lib/constants";

const allowedColors = CLASS_COLORS.map((c) => c.value) as [string, ...string[]];

export const classSchema = z.object({
  name: z.string().min(1, "Name is required").max(120),
  code: z.string().min(1, "Course code is required").max(40),
  instructor: z.string().max(120).optional().or(z.literal("")),
  color: z.enum(allowedColors, {
    errorMap: () => ({ message: "Pick a color from the palette" }),
  }),
  semester: z.string().min(1, "Semester is required").max(40),
  meeting_days: z.string().max(20).optional().or(z.literal("")),
  meeting_time: z.string().max(40).optional().or(z.literal("")),
  location: z.string().max(120).optional().or(z.literal("")),
});
export type ClassValues = z.infer<typeof classSchema>;
