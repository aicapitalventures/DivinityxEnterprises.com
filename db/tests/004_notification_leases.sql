INSERT INTO commercial.notification_outbox(order_id,event_key,template_key) VALUES('00000000-0000-4000-8000-000000000003','synthetic-lease-004','DXE-EM-001');
SELECT id,lease_token,attempts FROM commercial.claim_notifications_v2(50);
SELECT commercial.complete_notification(id,'00000000-0000-4000-8000-000000000099','synthetic-message') AS stale_token_accepted FROM commercial.notification_outbox WHERE event_key='synthetic-lease-004';
SELECT commercial.complete_notification(id,lease_token,'synthetic-message-004') AS valid_token_accepted FROM commercial.notification_outbox WHERE event_key='synthetic-lease-004';
SELECT state,provider_message_id,completed_at IS NOT NULL AS completed FROM commercial.notification_outbox WHERE event_key='synthetic-lease-004';
