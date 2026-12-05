-- Fully qualify tenant-owned row references in RLS predicates.
-- This avoids accidental inner-column binding in correlated subqueries.
DROP POLICY IF EXISTS audit_logs_member_read ON public.audit_logs;
CREATE POLICY audit_logs_member_read ON public.audit_logs FOR SELECT TO authenticated
USING (audit_logs.workspace_id IS NOT NULL AND EXISTS (
  SELECT 1 FROM public.workspace_members wm
  WHERE wm.workspace_id = audit_logs.workspace_id
    AND wm.user_id = (SELECT private.current_app_user_id())
));

DROP POLICY IF EXISTS credit_wallets_member_read ON public.credit_wallets;
CREATE POLICY credit_wallets_member_read ON public.credit_wallets FOR SELECT TO authenticated
USING (EXISTS (
  SELECT 1 FROM public.workspace_members wm
  WHERE wm.workspace_id = credit_wallets.workspace_id
    AND wm.user_id = (SELECT private.current_app_user_id())
));

DROP POLICY IF EXISTS generation_jobs_member_select ON public.generation_jobs;
CREATE POLICY generation_jobs_member_select ON public.generation_jobs FOR SELECT TO authenticated
USING (EXISTS (
  SELECT 1 FROM public.workspace_members wm
  WHERE wm.workspace_id = generation_jobs.workspace_id
    AND wm.user_id = (SELECT private.current_app_user_id())
));

DROP POLICY IF EXISTS generation_jobs_member_insert ON public.generation_jobs;
CREATE POLICY generation_jobs_member_insert ON public.generation_jobs FOR INSERT TO authenticated
WITH CHECK (EXISTS (
  SELECT 1 FROM public.workspace_members wm
  WHERE wm.workspace_id = generation_jobs.workspace_id
    AND wm.user_id = (SELECT private.current_app_user_id())
) AND generation_jobs.requested_by = (SELECT private.current_app_user_id()));

DROP POLICY IF EXISTS media_assets_member_all ON public.media_assets;
CREATE POLICY media_assets_member_all ON public.media_assets FOR ALL TO authenticated
USING (EXISTS (
  SELECT 1 FROM public.workspace_members wm
  WHERE wm.workspace_id = media_assets.workspace_id
    AND wm.user_id = (SELECT private.current_app_user_id())
))
WITH CHECK (EXISTS (
  SELECT 1 FROM public.workspace_members wm
  WHERE wm.workspace_id = media_assets.workspace_id
    AND wm.user_id = (SELECT private.current_app_user_id())
) AND (media_assets.created_by IS NULL OR media_assets.created_by = (SELECT private.current_app_user_id())));

DROP POLICY IF EXISTS voice_consents_owner_insert ON public.voice_consents;
CREATE POLICY voice_consents_owner_insert ON public.voice_consents FOR INSERT TO authenticated
WITH CHECK (voice_consents.user_id = (SELECT private.current_app_user_id()) AND EXISTS (
  SELECT 1 FROM public.workspace_members wm
  WHERE wm.workspace_id = voice_consents.workspace_id
    AND wm.user_id = (SELECT private.current_app_user_id())
));
