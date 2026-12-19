-- DXE BR04 validation-only baseline; live payments forbidden.
BEGIN;
CREATE SCHEMA commercial;
REVOKE ALL ON SCHEMA commercial FROM PUBLIC;
CREATE TABLE commercial.customers (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), email text NOT NULL CHECK(length(email) BETWEEN 3 AND 320), created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE commercial.agreement_versions (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), document_key text NOT NULL, version text NOT NULL, body text NOT NULL, body_sha256 text NOT NULL CHECK(body_sha256 = encode(sha256(convert_to(body,'UTF8')),'hex')), approved boolean NOT NULL DEFAULT false, UNIQUE(document_key,version));
CREATE TABLE commercial.orders (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), customer_id uuid NOT NULL REFERENCES commercial.customers(id), service_key text NOT NULL CHECK(service_key IN ('digital_launch','business_growth','business_intelligence','continuous_care')), amount_due bigint NOT NULL CHECK(amount_due>0), currency text NOT NULL CHECK(currency='usd'), state text NOT NULL DEFAULT 'draft' CHECK(state IN ('draft','accepted','checkout_pending','paid','cancelled')), created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(id,customer_id));
CREATE TABLE commercial.agreement_acceptances (order_id uuid NOT NULL, customer_id uuid NOT NULL, agreement_id uuid NOT NULL REFERENCES commercial.agreement_versions(id), accepted_at timestamptz NOT NULL DEFAULT clock_timestamp(), consent_text text NOT NULL CHECK(length(consent_text)>0), PRIMARY KEY(order_id,agreement_id), FOREIGN KEY(order_id,customer_id) REFERENCES commercial.orders(id,customer_id));
CREATE TABLE commercial.payment_records (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), order_id uuid NOT NULL REFERENCES commercial.orders(id), stripe_payment_id text NOT NULL, livemode boolean NOT NULL CHECK(NOT livemode), amount bigint NOT NULL CHECK(amount>0), currency text NOT NULL CHECK(currency='usd'), verified_at timestamptz NOT NULL DEFAULT now(), UNIQUE(livemode,stripe_payment_id));
CREATE TABLE commercial.webhook_events (event_id text PRIMARY KEY, livemode boolean NOT NULL CHECK(NOT livemode), event_type text NOT NULL, received_at timestamptz NOT NULL DEFAULT now(), processed_at timestamptz);
CREATE TABLE commercial.notification_outbox (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), order_id uuid NOT NULL REFERENCES commercial.orders(id), event_key text NOT NULL UNIQUE, template_key text NOT NULL, state text NOT NULL DEFAULT 'pending' CHECK(state IN ('pending','processing','sent','failed')), attempts integer NOT NULL DEFAULT 0 CHECK(attempts>=0), next_attempt_at timestamptz NOT NULL DEFAULT now(), created_at timestamptz NOT NULL DEFAULT now());
CREATE FUNCTION commercial.reject_mutation() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog AS $$ BEGIN RAISE EXCEPTION 'immutable record'; END $$;
CREATE TRIGGER acceptance_immutable BEFORE UPDATE OR DELETE ON commercial.agreement_acceptances FOR EACH ROW EXECUTE FUNCTION commercial.reject_mutation();
CREATE TRIGGER agreement_immutable BEFORE UPDATE OR DELETE ON commercial.agreement_versions FOR EACH ROW EXECUTE FUNCTION commercial.reject_mutation();
CREATE TRIGGER payment_immutable BEFORE UPDATE OR DELETE ON commercial.payment_records FOR EACH ROW EXECUTE FUNCTION commercial.reject_mutation();
REVOKE ALL ON ALL TABLES IN SCHEMA commercial FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA commercial FROM PUBLIC;
COMMIT;
