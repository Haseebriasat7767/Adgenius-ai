-- AdGenius AI tenant isolation and RLS.
-- Run after 0001_film_studio_core.sql. Supabase Auth user id is mapped through app_users.auth_subject.

CREATE SCHEMA IF NOT EXISTS private;
REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated;
GRANT USAGE ON SCHEMA private TO authenticated;

CREATE OR REPLACE FUNCTION private.current_app_user_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = ''
AS $$
  SELECT u.id FROM public.app_users AS u
  WHERE u.auth_subject = (SELECT auth.uid())::text
  LIMIT 1
$$;
REVOKE ALL ON FUNCTION private.current_app_user_id() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.current_app_user_id() TO authenticated;

ALTER TABLE public.app_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workspaces ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workspace_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.film_projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.project_languages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.scripts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.characters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.scenes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.media_assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.model_registry ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.generation_jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.credit_wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.credit_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.voice_consents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY app_users_select_self ON public.app_users FOR SELECT TO authenticated
USING (auth_subject = (SELECT auth.uid())::text);
CREATE POLICY app_users_insert_self ON public.app_users FOR INSERT TO authenticated
WITH CHECK (auth_subject = (SELECT auth.uid())::text);
CREATE POLICY app_users_update_self ON public.app_users FOR UPDATE TO authenticated
USING (auth_subject = (SELECT auth.uid())::text)
WITH CHECK (auth_subject = (SELECT auth.uid())::text);

CREATE POLICY workspaces_select_member ON public.workspaces FOR SELECT TO authenticated
USING (owner_user_id = (SELECT private.current_app_user_id())
 OR id IN (SELECT wm.workspace_id FROM public.workspace_members wm WHERE wm.user_id = (SELECT private.current_app_user_id())));
CREATE POLICY workspaces_insert_owner ON public.workspaces FOR INSERT TO authenticated
WITH CHECK (owner_user_id = (SELECT private.current_app_user_id()));
CREATE POLICY workspaces_update_owner ON public.workspaces FOR UPDATE TO authenticated
USING (owner_user_id = (SELECT private.current_app_user_id()))
WITH CHECK (owner_user_id = (SELECT private.current_app_user_id()));
CREATE POLICY workspaces_delete_owner ON public.workspaces FOR DELETE TO authenticated
USING (owner_user_id = (SELECT private.current_app_user_id()));

CREATE POLICY workspace_members_select_self_or_owner ON public.workspace_members FOR SELECT TO authenticated
USING (user_id = (SELECT private.current_app_user_id())
 OR EXISTS (SELECT 1 FROM public.workspaces w WHERE w.id = workspace_members.workspace_id AND w.owner_user_id = (SELECT private.current_app_user_id())));
CREATE POLICY workspace_members_insert_owner ON public.workspace_members FOR INSERT TO authenticated
WITH CHECK (EXISTS (SELECT 1 FROM public.workspaces w WHERE w.id = workspace_members.workspace_id AND w.owner_user_id = (SELECT private.current_app_user_id())));
CREATE POLICY workspace_members_update_owner ON public.workspace_members FOR UPDATE TO authenticated
USING (EXISTS (SELECT 1 FROM public.workspaces w WHERE w.id = workspace_members.workspace_id AND w.owner_user_id = (SELECT private.current_app_user_id())))
WITH CHECK (EXISTS (SELECT 1 FROM public.workspaces w WHERE w.id = workspace_members.workspace_id AND w.owner_user_id = (SELECT private.current_app_user_id())));
CREATE POLICY workspace_members_delete_owner ON public.workspace_members FOR DELETE TO authenticated
USING (EXISTS (SELECT 1 FROM public.workspaces w WHERE w.id = workspace_members.workspace_id AND w.owner_user_id = (SELECT private.current_app_user_id())));

CREATE POLICY film_projects_member_all ON public.film_projects FOR ALL TO authenticated
USING (workspace_id IN (SELECT wm.workspace_id FROM public.workspace_members wm WHERE wm.user_id = (SELECT private.current_app_user_id())))
WITH CHECK (workspace_id IN (SELECT wm.workspace_id FROM public.workspace_members wm WHERE wm.user_id = (SELECT private.current_app_user_id()))
 AND created_by = (SELECT private.current_app_user_id()));

CREATE POLICY project_languages_member_all ON public.project_languages FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM public.film_projects p JOIN public.workspace_members wm ON wm.workspace_id = p.workspace_id WHERE p.id = project_languages.project_id AND wm.user_id = (SELECT private.current_app_user_id())))
WITH CHECK (EXISTS (SELECT 1 FROM public.film_projects p JOIN public.workspace_members wm ON wm.workspace_id = p.workspace_id WHERE p.id = project_languages.project_id AND wm.user_id = (SELECT private.current_app_user_id())));

CREATE POLICY scripts_member_all ON public.scripts FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM public.film_projects p JOIN public.workspace_members wm ON wm.workspace_id = p.workspace_id WHERE p.id = scripts.project_id AND wm.user_id = (SELECT private.current_app_user_id())))
WITH CHECK (EXISTS (SELECT 1 FROM public.film_projects p JOIN public.workspace_members wm ON wm.workspace_id = p.workspace_id WHERE p.id = scripts.project_id AND wm.user_id = (SELECT private.current_app_user_id()))
 AND created_by = (SELECT private.current_app_user_id()));

CREATE POLICY characters_member_all ON public.characters FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM public.film_projects p JOIN public.workspace_members wm ON wm.workspace_id = p.workspace_id WHERE p.id = characters.project_id AND wm.user_id = (SELECT private.current_app_user_id())))
WITH CHECK (EXISTS (SELECT 1 FROM public.film_projects p JOIN public.workspace_members wm ON wm.workspace_id = p.workspace_id WHERE p.id = characters.project_id AND wm.user_id = (SELECT private.current_app_user_id())));

CREATE POLICY scenes_member_all ON public.scenes FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM public.film_projects p JOIN public.workspace_members wm ON wm.workspace_id = p.workspace_id WHERE p.id = scenes.project_id AND wm.user_id = (SELECT private.current_app_user_id())))
WITH CHECK (EXISTS (SELECT 1 FROM public.film_projects p JOIN public.workspace_members wm ON wm.workspace_id = p.workspace_id WHERE p.id = scenes.project_id AND wm.user_id = (SELECT private.current_app_user_id())));

CREATE POLICY shots_member_all ON public.shots FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM public.scenes s JOIN public.film_projects p ON p.id = s.project_id JOIN public.workspace_members wm ON wm.workspace_id = p.workspace_id WHERE s.id = shots.scene_id AND wm.user_id = (SELECT private.current_app_user_id())))
WITH CHECK (EXISTS (SELECT 1 FROM public.scenes s JOIN public.film_projects p ON p.id = s.project_id JOIN public.workspace_members wm ON wm.workspace_id = p.workspace_id WHERE s.id = shots.scene_id AND wm.user_id = (SELECT private.current_app_user_id())));

CREATE POLICY media_assets_member_all ON public.media_assets FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM public.workspace_members wm WHERE wm.workspace_id = media_assets.workspace_id AND wm.user_id = (SELECT private.current_app_user_id())))
WITH CHECK (EXISTS (SELECT 1 FROM public.workspace_members wm WHERE wm.workspace_id = media_assets.workspace_id AND wm.user_id = (SELECT private.current_app_user_id()))
 AND (created_by IS NULL OR created_by = (SELECT private.current_app_user_id())));

CREATE POLICY model_registry_authenticated_read ON public.model_registry FOR SELECT TO authenticated USING (true);

CREATE POLICY generation_jobs_member_select ON public.generation_jobs FOR SELECT TO authenticated
USING (EXISTS (SELECT 1 FROM public.workspace_members wm WHERE wm.workspace_id = generation_jobs.workspace_id AND wm.user_id = (SELECT private.current_app_user_id())));
CREATE POLICY generation_jobs_member_insert ON public.generation_jobs FOR INSERT TO authenticated
WITH CHECK (EXISTS (SELECT 1 FROM public.workspace_members wm WHERE wm.workspace_id = generation_jobs.workspace_id AND wm.user_id = (SELECT private.current_app_user_id()))
 AND requested_by = (SELECT private.current_app_user_id()));

CREATE POLICY credit_wallets_member_read ON public.credit_wallets FOR SELECT TO authenticated
USING (EXISTS (SELECT 1 FROM public.workspace_members wm WHERE wm.workspace_id = credit_wallets.workspace_id AND wm.user_id = (SELECT private.current_app_user_id())));
CREATE POLICY credit_transactions_member_read ON public.credit_transactions FOR SELECT TO authenticated
USING (EXISTS (SELECT 1 FROM public.credit_wallets cw JOIN public.workspace_members wm ON wm.workspace_id = cw.workspace_id WHERE cw.id = credit_transactions.wallet_id AND wm.user_id = (SELECT private.current_app_user_id())));

CREATE POLICY voice_consents_owner_read ON public.voice_consents FOR SELECT TO authenticated
USING (user_id = (SELECT private.current_app_user_id()));
CREATE POLICY voice_consents_owner_insert ON public.voice_consents FOR INSERT TO authenticated
WITH CHECK (user_id = (SELECT private.current_app_user_id()) AND EXISTS (SELECT 1 FROM public.workspace_members wm WHERE wm.workspace_id = voice_consents.workspace_id AND wm.user_id = (SELECT private.current_app_user_id())));
CREATE POLICY voice_consents_owner_update ON public.voice_consents FOR UPDATE TO authenticated
USING (user_id = (SELECT private.current_app_user_id()))
WITH CHECK (user_id = (SELECT private.current_app_user_id()));

CREATE POLICY audit_logs_member_read ON public.audit_logs FOR SELECT TO authenticated
USING (workspace_id IS NOT NULL AND EXISTS (SELECT 1 FROM public.workspace_members wm WHERE wm.workspace_id = audit_logs.workspace_id AND wm.user_id = (SELECT private.current_app_user_id())));

GRANT SELECT, INSERT, UPDATE ON public.app_users TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workspaces, public.workspace_members, public.film_projects,
 public.project_languages, public.scripts, public.characters, public.scenes, public.shots, public.media_assets TO authenticated;
GRANT SELECT ON public.model_registry, public.credit_wallets, public.credit_transactions, public.audit_logs TO authenticated;
GRANT SELECT, INSERT ON public.generation_jobs TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.voice_consents TO authenticated;
