-- Avoid recursive RLS evaluation: workspace membership rows are visible only to their member.
DROP POLICY IF EXISTS workspace_members_select_self_or_owner ON public.workspace_members;
DROP POLICY IF EXISTS workspace_members_select_self ON public.workspace_members;
CREATE POLICY workspace_members_select_self ON public.workspace_members
FOR SELECT TO authenticated
USING (user_id = (SELECT private.current_app_user_id()));
