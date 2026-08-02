-- Complete the internal code normalization for professional-related records.
-- Earlier databases still carry NHA_DAU_TU in table constraints even though
-- current application and RPC code now use INVESTOR.
alter table public.professional_profiles
  drop constraint if exists professional_profiles_profile_type_check;
alter table public.projects
  drop constraint if exists projects_requested_participant_type_check;
alter table public.person_invitations
  drop constraint if exists person_invitations_target_kind_check;
alter table public.professional_preapprovals
  drop constraint if exists professional_preapprovals_profile_type_check;

update public.professional_profiles
set profile_type = 'INVESTOR'
where profile_type = 'NHA_DAU_TU';

update public.projects
set requested_participant_type = 'INVESTOR'
where requested_participant_type = 'NHA_DAU_TU';

update public.person_invitations
set target_kind = 'INVESTOR'
where target_kind = 'NHA_DAU_TU';

update public.professional_preapprovals
set profile_type = 'INVESTOR'
where profile_type = 'NHA_DAU_TU';

alter table public.professional_profiles
  add constraint professional_profiles_profile_type_check
  check (profile_type in ('MENTOR', 'INVESTOR'));
alter table public.projects
  add constraint projects_requested_participant_type_check
  check (requested_participant_type in ('MENTOR', 'INVESTOR'));
alter table public.person_invitations
  add constraint person_invitations_target_kind_check
  check (target_kind in ('LEADER', 'MENTOR', 'INVESTOR'));
alter table public.professional_preapprovals
  add constraint professional_preapprovals_profile_type_check
  check (profile_type in ('MENTOR', 'INVESTOR'));
