-- Validation only; synthetic agreement pointers are not legal approvals.
BEGIN;
CREATE TABLE commercial.agreement_current (document_key text PRIMARY KEY, agreement_id uuid NOT NULL UNIQUE REFERENCES commercial.agreement_versions(id));
CREATE FUNCTION commercial.check_current_agreement() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog AS $$ BEGIN IF NOT EXISTS (SELECT 1 FROM commercial.agreement_versions v WHERE v.id=NEW.agreement_id AND v.document_key=NEW.document_key AND v.approved) THEN RAISE EXCEPTION 'agreement not approved or mismatched'; END IF; RETURN NEW; END $$;
CREATE TRIGGER current_agreement_check BEFORE INSERT OR UPDATE ON commercial.agreement_current FOR EACH ROW EXECUTE FUNCTION commercial.check_current_agreement();
INSERT INTO commercial.agreement_current SELECT document_key,id FROM commercial.agreement_versions WHERE version='synthetic-v1' AND approved;
CREATE FUNCTION commercial.require_current_acceptances() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog AS $$ BEGIN IF NEW.state='accepted' AND OLD.state='draft' AND EXISTS (SELECT 1 FROM unnest(ARRAY['DXE-MSA-001','DXE-PSOA-001','DXE-APR-001'] || CASE WHEN NEW.service_key='continuous_care' THEN ARRAY['DXE-CCSA-001'] ELSE ARRAY[]::text[] END) k WHERE NOT EXISTS (SELECT 1 FROM commercial.agreement_current c JOIN commercial.agreement_acceptances a ON a.agreement_id=c.agreement_id WHERE c.document_key=k AND a.order_id=NEW.id)) THEN RAISE EXCEPTION 'current agreement required'; END IF; RETURN NEW; END $$;
CREATE TRIGGER current_acceptance_gate BEFORE UPDATE ON commercial.orders FOR EACH ROW EXECUTE FUNCTION commercial.require_current_acceptances();
REVOKE ALL ON commercial.agreement_current FROM PUBLIC;
GRANT SELECT ON commercial.agreement_current TO dxe_runtime;
REVOKE ALL ON FUNCTION commercial.check_current_agreement(),commercial.require_current_acceptances() FROM PUBLIC;
COMMIT;
