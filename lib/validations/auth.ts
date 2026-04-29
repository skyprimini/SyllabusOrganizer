import { z } from "zod";

export const loginSchema = z.object({
  email: z.string().email("Enter a valid email"),
  password: z.string().min(1, "Password is required"),
});
export type LoginValues = z.infer<typeof loginSchema>;

export const signupSchema = z.object({
  email: z.string().email("Enter a valid email"),
  password: z
    .string()
    .min(8, "Password must be at least 8 characters")
    .max(72, "Password is too long"),
});
export type SignupValues = z.infer<typeof signupSchema>;

export const resetRequestSchema = z.object({
  email: z.string().email("Enter a valid email"),
});
export type ResetRequestValues = z.infer<typeof resetRequestSchema>;

export const resetUpdateSchema = z.object({
  password: z
    .string()
    .min(8, "Password must be at least 8 characters")
    .max(72, "Password is too long"),
});
export type ResetUpdateValues = z.infer<typeof resetUpdateSchema>;
