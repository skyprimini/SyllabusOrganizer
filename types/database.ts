// Hand-maintained copy of the Supabase schema. To regenerate from a live
// project: `npx supabase gen types typescript --project-id <ref> > types/database.ts`
export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[];

export type AssignmentType =
  | "homework"
  | "quiz"
  | "exam"
  | "project"
  | "reading"
  | "other";

export type ImportantDateType =
  | "exam"
  | "no_class"
  | "holiday"
  | "deadline"
  | "other";

export interface Database {
  public: {
    Tables: {
      profiles: {
        Row: {
          id: string;
          full_name: string | null;
          school: string | null;
          current_semester: string | null;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id: string;
          full_name?: string | null;
          school?: string | null;
          current_semester?: string | null;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          full_name?: string | null;
          school?: string | null;
          current_semester?: string | null;
          created_at?: string;
          updated_at?: string;
        };
      };
      classes: {
        Row: {
          id: string;
          user_id: string;
          name: string;
          code: string;
          instructor: string | null;
          color: string;
          semester: string;
          meeting_days: string | null;
          meeting_time: string | null;
          location: string | null;
          created_at: string;
        };
        Insert: {
          id?: string;
          user_id: string;
          name: string;
          code: string;
          instructor?: string | null;
          color: string;
          semester: string;
          meeting_days?: string | null;
          meeting_time?: string | null;
          location?: string | null;
          created_at?: string;
        };
        Update: {
          id?: string;
          user_id?: string;
          name?: string;
          code?: string;
          instructor?: string | null;
          color?: string;
          semester?: string;
          meeting_days?: string | null;
          meeting_time?: string | null;
          location?: string | null;
          created_at?: string;
        };
      };
      assignments: {
        Row: {
          id: string;
          class_id: string;
          title: string;
          description: string | null;
          due_date: string;
          due_time: string | null;
          type: AssignmentType;
          weight: number | null;
          completed: boolean;
          notes: string | null;
          created_at: string;
        };
        Insert: {
          id?: string;
          class_id: string;
          title: string;
          description?: string | null;
          due_date: string;
          due_time?: string | null;
          type: AssignmentType;
          weight?: number | null;
          completed?: boolean;
          notes?: string | null;
          created_at?: string;
        };
        Update: {
          id?: string;
          class_id?: string;
          title?: string;
          description?: string | null;
          due_date?: string;
          due_time?: string | null;
          type?: AssignmentType;
          weight?: number | null;
          completed?: boolean;
          notes?: string | null;
          created_at?: string;
        };
      };
      important_dates: {
        Row: {
          id: string;
          class_id: string;
          title: string;
          date: string;
          type: ImportantDateType;
          notes: string | null;
          created_at: string;
        };
        Insert: {
          id?: string;
          class_id: string;
          title: string;
          date: string;
          type: ImportantDateType;
          notes?: string | null;
          created_at?: string;
        };
        Update: {
          id?: string;
          class_id?: string;
          title?: string;
          date?: string;
          type?: ImportantDateType;
          notes?: string | null;
          created_at?: string;
        };
      };
      syllabus_files: {
        Row: {
          id: string;
          class_id: string;
          file_path: string;
          uploaded_at: string;
          parsed_at: string | null;
        };
        Insert: {
          id?: string;
          class_id: string;
          file_path: string;
          uploaded_at?: string;
          parsed_at?: string | null;
        };
        Update: {
          id?: string;
          class_id?: string;
          file_path?: string;
          uploaded_at?: string;
          parsed_at?: string | null;
        };
      };
    };
    Views: Record<string, never>;
    Functions: Record<string, never>;
    Enums: {
      assignment_type: AssignmentType;
      important_date_type: ImportantDateType;
    };
  };
}

// Convenience row aliases used throughout the app.
export type Profile = Database["public"]["Tables"]["profiles"]["Row"];
export type Class = Database["public"]["Tables"]["classes"]["Row"];
export type Assignment = Database["public"]["Tables"]["assignments"]["Row"];
export type ImportantDate =
  Database["public"]["Tables"]["important_dates"]["Row"];
export type SyllabusFile =
  Database["public"]["Tables"]["syllabus_files"]["Row"];
