-- Allow an authenticated workspace owner to initialize a zero-balance wallet.
CREATE POLICY credit_wallets_owner_insert ON public.credit_wallets
FOR INSERT TO authenticated
WITH CHECK (balance = 0 AND EXISTS (
  SELECT 1 FROM public.workspaces w
  WHERE w.id = credit_wallets.workspace_id
    AND w.owner_user_id = (SELECT private.current_app_user_id())
));
GRANT INSERT ON public.credit_wallets TO authenticated;
