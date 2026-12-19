-- Synthetic only, run once after migration 003 and test 002.
BEGIN;
INSERT INTO commercial.orders(id,customer_id,service_key,amount_due,currency) VALUES('00000000-0000-4000-8000-000000000003','00000000-0000-4000-8000-000000000001','digital_launch',29900,'usd');
INSERT INTO commercial.agreement_acceptances(order_id,customer_id,agreement_id,consent_text) SELECT '00000000-0000-4000-8000-000000000003','00000000-0000-4000-8000-000000000001',id,'Synthetic consent' FROM commercial.agreement_versions WHERE version='synthetic-v1';
INSERT INTO commercial.agreement_versions(document_key,version,body,body_sha256,approved) VALUES('DXE-MSA-001','synthetic-v2','SYNTHETIC REVISION',encode(sha256(convert_to('SYNTHETIC REVISION','UTF8')),'hex'),true);
UPDATE commercial.agreement_current SET agreement_id=(SELECT id FROM commercial.agreement_versions WHERE document_key='DXE-MSA-001' AND version='synthetic-v2') WHERE document_key='DXE-MSA-001';
DO $$ BEGIN BEGIN UPDATE commercial.orders SET state='accepted' WHERE id='00000000-0000-4000-8000-000000000003'; RAISE EXCEPTION 'test failed'; EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'current agreement required' THEN RAISE; END IF; END; END $$;
INSERT INTO commercial.agreement_acceptances(order_id,customer_id,agreement_id,consent_text) SELECT '00000000-0000-4000-8000-000000000003','00000000-0000-4000-8000-000000000001',id,'Synthetic revised consent' FROM commercial.agreement_versions WHERE version='synthetic-v2';
UPDATE commercial.orders SET state='accepted' WHERE id='00000000-0000-4000-8000-000000000003';
SELECT state FROM commercial.orders WHERE id='00000000-0000-4000-8000-000000000003';
SELECT count(*) AS preserved_acceptances FROM commercial.agreement_acceptances WHERE order_id='00000000-0000-4000-8000-000000000003';
COMMIT;
