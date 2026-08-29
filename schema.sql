-- Run this once against your database before the first deploy.
-- Works on any Postgres: Neon, Supabase, Railway, RDS, or a local server.

CREATE TABLE IF NOT EXISTS deals (
  id          BIGSERIAL PRIMARY KEY,
  name        TEXT        NOT NULL,
  company     TEXT        NOT NULL,
  amount      BIGINT      NOT NULL CHECK (amount >= 0),
  stage       TEXT        NOT NULL,
  probability INTEGER     NOT NULL CHECK (probability BETWEEN 0 AND 100),
  close       DATE        NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- The list view's default sort. Without this, every page load is a full scan
-- once the table outgrows a few hundred rows.
CREATE INDEX IF NOT EXISTS deals_close_idx ON deals (close);

-- Analyses are cached per deal so opening the same record twice doesn't pay
-- for a second model call. `fingerprint` is a hash of the fields the analysis
-- was derived from — when the deal is edited it stops matching and the next
-- open re-analyses. That is the whole cache-invalidation rule.
CREATE TABLE IF NOT EXISTS deal_analyses (
  deal_id     BIGINT      PRIMARY KEY REFERENCES deals(id) ON DELETE CASCADE,
  fingerprint TEXT        NOT NULL,
  analysis    JSONB       NOT NULL,
  model       TEXT        NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Seed data. Delete this block if you're starting from an empty pipeline.
INSERT INTO deals (name, company, amount, stage, probability, close) VALUES
  ('Enterprise Cloud Migration',  'Acme Grp',          500000, 'Proposal',      65, '2026-07-19'),
  ('CRM Platform Upgrade',        'Vertex Health',     320000, 'Discovery',     45, '2026-07-25'),
  ('AI Automation Suite',         'Northwind Systems', 410000, 'Presentation',  65, '2026-07-28'),
  ('Security Infrastructure',     'BrightWave Media',  180000, 'Negotiation',   78, '2026-07-30'),
  ('Data Platform Renewal',       'Cobalt Logistics',  215000, 'Closed Win',   100, '2026-08-05'),
  ('Customer Support AI',         'Apex Retail',       275000, 'Qualification', 35, '2026-08-08'),
  ('Sales Intelligence Platform', 'Nova Enterprises',  620000, 'Discovery',     40, '2026-08-12'),
  ('ERP Modernization',           'United Industries', 450000, 'Closed Win',   100, '2026-08-15'),
  ('Marketing Automation',        'Capgemini Ltd',     160000, 'Proposal',      60, '2026-08-18'),
  ('Predictive Analytics Suite',  'Kotak Mahindra',    540000, 'Negotiation',   72, '2026-08-22'),
  ('Warehouse IoT Rollout',       'Cobalt Logistics',  295000, 'Presentation',  58, '2026-08-27'),
  ('Unified Comms Migration',     'Vertex Health',     138000, 'Qualification', 30, '2026-09-02'),
  ('Billing Engine Replacement',  'Apex Retail',       385000, 'Proposal',      62, '2026-09-06'),
  ('Field Service Mobility',      'United Industries', 142000, 'Discovery',     38, '2026-09-11'),
  ('Fraud Detection Models',      'Kotak Mahindra',    705000, 'Negotiation',   80, '2026-09-15'),
  ('Data Lake Consolidation',     'Northwind Systems', 330000, 'Closed Win',   100, '2026-09-19'),
  ('Partner Portal Refresh',      'BrightWave Media',   96000, 'Closed Lost',    0, '2026-09-23'),
  ('Contact Centre Analytics',    'Nova Enterprises',  248000, 'Presentation',  55, '2026-09-29'),
  ('Compliance Reporting Suite',  'Vertex Health',     412000, 'Proposal',      64, '2026-10-04'),
  ('Supply Chain Forecasting',    'Acme Grp',          560000, 'Discovery',     42, '2026-10-09'),
  ('Loyalty Platform Build',      'Apex Retail',       188000, 'Qualification', 33, '2026-10-14'),
  ('Core Banking API Layer',      'Kotak Mahindra',    880000, 'Presentation',  57, '2026-10-20'),
  ('Digital Signage Network',     'BrightWave Media',  124000, 'Closed Lost',    0, '2026-10-25'),
  ('Renewal - Managed Services',  'Northwind Systems', 365000, 'Negotiation',   75, '2026-10-31');
