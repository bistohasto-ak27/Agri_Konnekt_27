const SUPABASE_URL = "https://flqkrrjjjvzzxellflts.supabase.co";

const SUPABASE_ANON_KEY = "sb_publishable_QTeJDByFW5gufnuPLUW7zQ_T6xSq6ve";

window.supabaseClient = window.supabase.createClient(
  SUPABASE_URL,
  SUPABASE_ANON_KEY
);
