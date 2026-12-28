-- Helpdesk initial schema. Source of truth: the ER diagram.
-- Requires PostgreSQL 13+ (gen_random_uuid() is built in).

BEGIN;

CREATE TABLE organizations (
  id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  name       TEXT        NOT NULL,
  plan       TEXT        NOT NULL CHECK (plan IN ('starter', 'pro', 'enterprise')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE agents (
  id             UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  name           TEXT        NOT NULL,
  email          TEXT        NOT NULL UNIQUE,
  role           TEXT        NOT NULL CHECK (role IN ('agent', 'supervisor', 'admin')),
  org_id         UUID        NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deactivated_at TIMESTAMPTZ
);

CREATE TABLE tickets (
  id          UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  subject     TEXT        NOT NULL,
  body        TEXT        NOT NULL,
  priority    TEXT        NOT NULL CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
  status      TEXT        NOT NULL DEFAULT 'open'
                          CHECK (status IN ('open', 'pending', 'resolved', 'closed')),
  org_id      UUID        NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  created_by  UUID        NOT NULL REFERENCES agents(id) ON DELETE RESTRICT,
  assignee_id UUID        REFERENCES agents(id) ON DELETE SET NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  resolved_at TIMESTAMPTZ
);

CREATE TABLE comments (
  id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_id  UUID        NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
  author_id  UUID        NOT NULL REFERENCES agents(id) ON DELETE RESTRICT,
  body       TEXT        NOT NULL,
  internal   BOOLEAN     NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE tags (
  id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id    UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  name      TEXT NOT NULL,
  color_hex TEXT NOT NULL,
  UNIQUE (org_id, name)
);

CREATE TABLE ticket_tags (
  id        UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_id UUID        NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
  tag_id    UUID        NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  added_by  UUID        NOT NULL REFERENCES agents(id) ON DELETE RESTRICT,
  added_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (ticket_id, tag_id)
);

-- PostgreSQL does not index foreign key columns automatically.
-- agents.email, tags.org_id and ticket_tags.ticket_id are covered by UNIQUE constraints.
CREATE INDEX idx_agents_org_id        ON agents (org_id);
CREATE INDEX idx_tickets_org_id       ON tickets (org_id);
CREATE INDEX idx_tickets_created_by   ON tickets (created_by);
CREATE INDEX idx_tickets_assignee_id  ON tickets (assignee_id);
CREATE INDEX idx_comments_ticket_id   ON comments (ticket_id);
CREATE INDEX idx_comments_author_id   ON comments (author_id);
CREATE INDEX idx_ticket_tags_tag_id   ON ticket_tags (tag_id);
CREATE INDEX idx_ticket_tags_added_by ON ticket_tags (added_by);

COMMIT;