import { createClient } from "@supabase/supabase-js";
import type { Database } from "@/types/database";

// Service-role client. Server-only — never import from a client component
// or anything that can be bundled to the browser. Used for privileged
// operations such as deleting a user from auth.users.
export function createAdminClient() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) {
    throw new Error(
      "SUPABASE_SERVICE_ROLE_KEY (and NEXT_PUBLIC_SUPABASE_URL) must be set to use the admin client.",
    );
  }
  return createClient<Database>(url, key, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
}
