import { z } from "zod";

export const profileSchema = z.object({
  full_name: z
    .string()
    .min(1, "Name is required")
    .max(120, "Name is too long"),
  school: z.string().min(1, "School is required").max(160, "School is too long"),
  current_semester: z
    .string()
    .min(1, "Semester is required")
    .max(40, "Semester is too long"),
});
export type ProfileValues = z.infer<typeof profileSchema>;
