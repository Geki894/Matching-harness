begin;
select plan(5);
select is((public.enqueue_fake_delivery('EMAIL','leader@example.test','Lời mời mới','{"meeting":"M-1","proposal":"private"}'::jsonb,'invite:M-1:leader')->>'outcome'),'QUEUED','fake outbox accepts safe delivery');
select is((public.enqueue_fake_delivery('EMAIL','leader@example.test','Lời mời mới','{}'::jsonb,'invite:M-1:leader')->>'outcome'),'QUEUED','dedup replay stays queued');
select is((select count(*)::text from public.outbox_messages where idempotency_key='invite:M-1:leader'),'1','dedup key creates one message');
select ok(public.process_fake_outbox(10) >= 1,'fake worker claims the fixture message without assuming an empty local outbox');
select is((select status from public.outbox_messages where idempotency_key='invite:M-1:leader'),'DELIVERED','fake delivery stores terminal receipt without live egress');
select * from finish();
rollback;
