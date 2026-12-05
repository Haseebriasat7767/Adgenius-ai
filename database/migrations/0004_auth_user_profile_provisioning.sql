-- Provision an app profile for every new Supabase Auth user.
CREATE OR REPLACE FUNCTION private.handle_new_auth_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.app_users (auth_subject, email, display_name)
  VALUES (
    NEW.id::text,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data ->> 'full_name', split_part(COALESCE(NEW.email, ''), '@', 1))
  )
  ON CONFLICT (auth_subject) DO UPDATE
    SET email = EXCLUDED.email,
        display_name = COALESCE(public.app_users.display_name, EXCLUDED.display_name),
        updated_at = now();
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.handle_new_auth_user() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS on_auth_user_created_adgenius ON auth.users;
CREATE TRIGGER on_auth_user_created_adgenius
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION private.handle_new_auth_user();
