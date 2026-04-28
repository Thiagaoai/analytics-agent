-- Memória persistente do Agente
-- Schema: agente_analytics

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE SCHEMA IF NOT EXISTS agente_analytics;

CREATE TABLE IF NOT EXISTS agente_analytics.clientes (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nome          TEXT NOT NULL UNIQUE,
  setor         TEXT,
  contatos      JSONB,
  notas         TEXT,
  criado_em     TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS agente_analytics.projetos (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cliente_id    UUID REFERENCES agente_analytics.clientes(id) ON DELETE SET NULL,
  nome          TEXT NOT NULL,
  tipo          TEXT NOT NULL,
  stack         JSONB,
  brand_kit     JSONB,
  repo_url      TEXT,
  deploy_url    TEXT,
  status        TEXT NOT NULL DEFAULT 'ativo',
  criado_em     TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS agente_analytics.sessoes (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  projeto_id          UUID REFERENCES agente_analytics.projetos(id) ON DELETE CASCADE,
  agente              TEXT NOT NULL DEFAULT 'analytics',
  iniciada_em         TIMESTAMPTZ NOT NULL DEFAULT now(),
  encerrada_em        TIMESTAMPTZ,
  resumo              TEXT,
  arquivos_modificados TEXT[],
  proximos_passos     TEXT,
  tokens_usados       INTEGER,
  scorecard           JSONB
);

CREATE TABLE IF NOT EXISTS agente_analytics.decisoes (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  projeto_id  UUID REFERENCES agente_analytics.projetos(id) ON DELETE CASCADE,
  sessao_id   UUID REFERENCES agente_analytics.sessoes(id) ON DELETE SET NULL,
  tipo        TEXT NOT NULL,
  decisao     TEXT NOT NULL,
  contexto    TEXT,
  criado_em   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS agente_analytics.entregas (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  projeto_id        UUID REFERENCES agente_analytics.projetos(id) ON DELETE CASCADE,
  sessao_id         UUID REFERENCES agente_analytics.sessoes(id) ON DELETE SET NULL,
  titulo            TEXT NOT NULL,
  descricao         TEXT,
  url_preview       TEXT,
  url_producao      TEXT,
  lighthouse_scores JSONB,
  screenshots       JSONB,
  entregue_em       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS agente_analytics.padroes (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  categoria   TEXT NOT NULL,
  titulo      TEXT NOT NULL,
  descricao   TEXT NOT NULL,
  contexto    TEXT,
  tags        TEXT[],
  uso_count   INTEGER NOT NULL DEFAULT 0,
  ultimo_uso  TIMESTAMPTZ,
  criado_em   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_projetos_cliente ON agente_analytics.projetos(cliente_id);
CREATE INDEX IF NOT EXISTS idx_projetos_status ON agente_analytics.projetos(status);
CREATE INDEX IF NOT EXISTS idx_sessoes_projeto ON agente_analytics.sessoes(projeto_id);
CREATE INDEX IF NOT EXISTS idx_sessoes_iniciada ON agente_analytics.sessoes(iniciada_em DESC);
CREATE INDEX IF NOT EXISTS idx_decisoes_projeto ON agente_analytics.decisoes(projeto_id);
CREATE INDEX IF NOT EXISTS idx_entregas_projeto ON agente_analytics.entregas(projeto_id);
CREATE INDEX IF NOT EXISTS idx_padroes_categoria ON agente_analytics.padroes(categoria);
CREATE INDEX IF NOT EXISTS idx_padroes_tags ON agente_analytics.padroes USING gin(tags);

CREATE OR REPLACE FUNCTION agente_analytics.tg_touch_atualizado_em()
RETURNS TRIGGER AS $$
BEGIN
  NEW.atualizado_em = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS touch_clientes ON agente_analytics.clientes;
CREATE TRIGGER touch_clientes BEFORE UPDATE ON agente_analytics.clientes
  FOR EACH ROW EXECUTE FUNCTION agente_analytics.tg_touch_atualizado_em();

DROP TRIGGER IF EXISTS touch_projetos ON agente_analytics.projetos;
CREATE TRIGGER touch_projetos BEFORE UPDATE ON agente_analytics.projetos
  FOR EACH ROW EXECUTE FUNCTION agente_analytics.tg_touch_atualizado_em();

GRANT USAGE ON SCHEMA agente_analytics TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA agente_analytics TO service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA agente_analytics TO service_role;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA agente_analytics TO service_role;

ALTER TABLE agente_analytics.clientes ENABLE ROW LEVEL SECURITY;
ALTER TABLE agente_analytics.projetos ENABLE ROW LEVEL SECURITY;
ALTER TABLE agente_analytics.sessoes  ENABLE ROW LEVEL SECURITY;
ALTER TABLE agente_analytics.decisoes ENABLE ROW LEVEL SECURITY;
ALTER TABLE agente_analytics.entregas ENABLE ROW LEVEL SECURITY;
ALTER TABLE agente_analytics.padroes  ENABLE ROW LEVEL SECURITY;
