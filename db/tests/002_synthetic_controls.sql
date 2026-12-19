-- Run once on fresh validation schema only; synthetic fixtures retained.
BEGIN;
INSERT INTO commercial.customers(id,email) VALUES('00000000-0000-4000-8000-000000000001','synthetic@example.invalid');
INSERT INTO commercial.orders(id,customer_id,service_key,amount_due,currency) VALUES('00000000-0000-4000-8000-000000000002','00000000-0000-4000-8000-000000000001','digital_launch',29900,'usd');
DO $$ BEGIN BEGIN UPDATE commercial.orders SET state='accepted' WHERE id='00000000-0000-4000-8000-000000000002'; RAISE EXCEPTION 'test failed'; EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'required agreement missing' THEN RAISE; END IF; END; END $$;
INSERT INTO commercial.agreement_versions(document_key,version,body,body_sha256,approved) SELECT k,'synthetic-v1','SYNTHETIC ONLY',encode(sha256(convert_to('SYNTHETIC ONLY','UTF8')),'hex'),true FROM unnest(ARRAY['DXE-MSA-001','DXE-PSOA-001','DXE-APR-001']) k;
INSERT INTO commercial.agreement_acceptances(order_id,customer_id,agreement_id,consent_text) SELECT '00000000-0000-4000-8000-000000000002','00000000-0000-4000-8000-000000000001',id,'Synthetic consent' FROM commercial.agreement_versions WHERE version='synthetic-v1';
UPDATE commercial.orders SET state='accepted' WHERE id='00000000-0000-4000-8000-000000000002';
UPDATE commercial.orders SET state='checkout_pending' WHERE id='00000000-0000-4000-8000-000000000002';
DO $$ BEGIN BEGIN PERFORM commercial.record_test_payment('00000000-0000-4000-8000-000000000002','evt_synthetic_wrong','pi_synthetic_wrong',1); RAISE EXCEPTION 'test failed'; EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'payment reconciliation failed' THEN RAISE; END IF; END; END $$;
SELECT commercial.record_test_payment('00000000-0000-4000-8000-000000000002','evt_synthetic_ok','pi_synthetic_ok',29900) AS first_payment;
SELECT commercial.record_test_payment('00000000-0000-4000-8000-000000000002','evt_synthetic_ok','pi_synthetic_ok',29900) AS duplicate_payment;
SELECT state,(SELECT count(*) FROM commercial.payment_records WHERE order_id=o.id) AS payments,(SELECT count(*) FROM commercial.notification_outbox WHERE order_id=o.id) AS notifications FROM commercial.orders o WHERE id='00000000-0000-4000-8000-000000000002';
SELECT count(*) AS first_claim FROM commercial.claim_notifications(1);
SELECT count(*) AS second_claim FROM commercial.claim_notifications(1);
SELECT has_table_privilege('dxe_runtime','commercial.payment_records','INSERT') AS runtime_payment_write,has_function_privilege('dxe_payment_worker','commercial.record_test_payment(uuid,text,text,bigint)','EXECUTE') AS worker_execute;
COMMIT;
