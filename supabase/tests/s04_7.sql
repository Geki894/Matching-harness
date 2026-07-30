begin;
select plan(9);
insert into public.accounts(id,auth_user_id,email) values ('00000000-0000-0000-0000-000000007001','00000000-0000-0000-0000-000000007002','reviewer@example.test'),('00000000-0000-0000-0000-000000007003','00000000-0000-0000-0000-000000007004','mentor-review@example.test');
insert into public.authority_epochs(account_id) values ('00000000-0000-0000-0000-000000007001'),('00000000-0000-0000-0000-000000007003');
insert into public.role_assignments(id,account_id,role,context_key) values ('00000000-0000-0000-0000-000000007005','00000000-0000-0000-0000-000000007001','QUAN_TRI','admin'),('00000000-0000-0000-0000-000000007006','00000000-0000-0000-0000-000000007003','MENTOR','profile:00000000-0000-0000-0000-000000007007');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at) values ('00000000-0000-0000-0000-000000007001','00000000-0000-0000-0000-000000007005','admin',repeat('a',64),1,clock_timestamp()+interval '1 hour',clock_timestamp()+interval '2 hour');
insert into public.professional_profiles(id,account_id,profile_type,display_name,bio,profile_status,active,accepting_requests,version) values ('00000000-0000-0000-0000-000000007007','00000000-0000-0000-0000-000000007003','MENTOR','Mentor review','Kinh nghiệm cố vấn sản phẩm và startup nhiều năm.','ACTIVE',true,true,1);
select is(public.revoke_professional_profile(repeat('a',64),'00000000-0000-0000-0000-000000007007',1,'Vi phạm quy tắc'),'REVOKED','fresh admin revokes exactly one active profile');
select is((select profile_status from public.professional_profiles where id='00000000-0000-0000-0000-000000007007'),'REVOKED','revoked profile stops matching visibility');
select ok(not (select active from public.role_assignments where id='00000000-0000-0000-0000-000000007006'),'revoke deactivates only that profile context');
select is(public.reopen_professional_profile(repeat('a',64),'00000000-0000-0000-0000-000000007007',2,'Bổ sung hồ sơ'),'REOPENED','admin can reopen revoked profile once');
select is(public.revoke_professional_profile(repeat('a',64),'00000000-0000-0000-0000-000000007007',2,'stale'),'FORBIDDEN','stale version cannot revoke reopened profile');
insert into public.professional_profiles(id,account_id,profile_type,display_name,bio,profile_status,active,accepting_requests,version) values ('00000000-0000-0000-0000-000000007008','00000000-0000-0000-0000-000000007001','NHA_DAU_TU','Self review','Kinh nghiệm đầu tư và cố vấn startup nhiều năm.','REQUESTED',false,false,1);
select is(public.review_professional_profile(repeat('a',64),'00000000-0000-0000-0000-000000007008',1,'APPROVE','Không tự duyệt'),'SELF_REVIEW_FORBIDDEN','admin cannot approve the professional profile they own');
select is((public.read_professional_review_queue(repeat('a',64))->>'outcome'),'OK','admin review queue loads profiles without a missing timestamp column');
select is(
  (public.create_professional_preapproval_invitation(
    repeat('a',64), 'bulk-mentor@example.test', 'MENTOR',
    jsonb_build_object('display_name','Bulk Mentor','organization','FPT','title','Giảng viên','bio','Kinh nghiệm cố vấn sản phẩm và startup trong nhiều năm.','interests','Công nghệ','evidence_url','https://example.test/evidence'),
    repeat('c',64)
  )->>'outcome'),
  'PENDING_DELIVERY',
  'bulk preapproval creates a 30-day claimable professional invitation'
);
select is(
  (public.create_professional_preapproval_invitation(
    repeat('a',64), 'bulk-mentor@example.test', 'MENTOR',
    jsonb_build_object('display_name','Bulk Mentor','organization','FPT','title','Giảng viên','bio','Kinh nghiệm cố vấn sản phẩm và startup trong nhiều năm.','interests','Công nghệ','evidence_url','https://example.test/evidence'),
    repeat('d',64)
  )->>'outcome'),
  'PREAPPROVAL_EXISTS',
  'same email and role do not receive duplicate preapproval'
);
select * from finish(); rollback;
