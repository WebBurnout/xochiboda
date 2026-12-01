-- Lets the admin undo marking an invitation as sent.
create or replace function public.admin_mark_invitation_unsent(p_invitation_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception using
      errcode = '42501',
      message = 'authentication required';
  end if;

  update public.invitations as i
  set sent_at = null
  where i.id = p_invitation_id;

  if not found then
    raise exception using
      errcode = 'P0002',
      message = 'invitation not found';
  end if;
end;
$$;

revoke all on function public.admin_mark_invitation_unsent(uuid) from public;
grant execute on function public.admin_mark_invitation_unsent(uuid) to authenticated;
