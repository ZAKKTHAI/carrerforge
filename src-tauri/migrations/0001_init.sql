CREATE TABLE IF NOT EXISTS profile (id SMALLINT PRIMARY KEY DEFAULT 1 CHECK (id=1), display_name TEXT NOT NULL DEFAULT '', summary TEXT NOT NULL DEFAULT '', strengths TEXT NOT NULL DEFAULT '', weaknesses TEXT NOT NULL DEFAULT '', experiences JSONB NOT NULL DEFAULT '[]'::jsonb, updated_at TIMESTAMPTZ NOT NULL DEFAULT now());
INSERT INTO profile(id) VALUES(1) ON CONFLICT DO NOTHING;
CREATE TABLE IF NOT EXISTS companies (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), name TEXT NOT NULL, overview TEXT NOT NULL DEFAULT '', source_text TEXT NOT NULL DEFAULT '', created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS job_positions (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE, title TEXT NOT NULL, description TEXT NOT NULL DEFAULT '', required_skills TEXT NOT NULL DEFAULT '', preferred_skills TEXT NOT NULL DEFAULT '', source_text TEXT NOT NULL DEFAULT '', created_at TIMESTAMPTZ NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS applications (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE, position_id UUID REFERENCES job_positions(id) ON DELETE SET NULL, status TEXT NOT NULL DEFAULT '検討中', notes TEXT NOT NULL DEFAULT '', applied_at DATE, updated_at TIMESTAMPTZ NOT NULL DEFAULT now());
-- Remove the previous numeric-weight model; evaluation is now user-defined and unweighted.
DROP TABLE IF EXISTS evaluation_weights;
CREATE TABLE IF NOT EXISTS document_chunks (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE, position_id UUID REFERENCES job_positions(id) ON DELETE CASCADE, category TEXT NOT NULL DEFAULT 'uncategorized', content TEXT NOT NULL, source_label TEXT NOT NULL DEFAULT '', ordinal INTEGER NOT NULL DEFAULT 0, embedding JSONB, created_at TIMESTAMPTZ NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS knowledge_nodes (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE, node_type TEXT NOT NULL, name TEXT NOT NULL, properties JSONB NOT NULL DEFAULT '{}'::jsonb, UNIQUE(company_id,node_type,name));
CREATE TABLE IF NOT EXISTS knowledge_edges (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE, source_node UUID NOT NULL REFERENCES knowledge_nodes(id) ON DELETE CASCADE, relation TEXT NOT NULL, target_node UUID NOT NULL REFERENCES knowledge_nodes(id) ON DELETE CASCADE, evidence TEXT NOT NULL DEFAULT '', confidence NUMERIC(4,3));
CREATE TABLE IF NOT EXISTS analyses (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE, position_id UUID REFERENCES job_positions(id) ON DELETE SET NULL, result JSONB NOT NULL, overall_score DOUBLE PRECISION, completeness DOUBLE PRECISION, model_name TEXT NOT NULL DEFAULT 'manual-import', prompt_version TEXT NOT NULL DEFAULT 'v1', source_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb, profile_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb, created_at TIMESTAMPTZ NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS es_entries (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), application_id UUID NOT NULL REFERENCES applications(id) ON DELETE CASCADE, question TEXT NOT NULL, answer TEXT NOT NULL DEFAULT '', max_chars INTEGER, updated_at TIMESTAMPTZ NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS interview_items (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), application_id UUID NOT NULL REFERENCES applications(id) ON DELETE CASCADE, question TEXT NOT NULL, strategy TEXT NOT NULL DEFAULT '', checked BOOLEAN NOT NULL DEFAULT false, created_at TIMESTAMPTZ NOT NULL DEFAULT now());

-- User-defined evaluation criteria: exactly five editable Japanese criteria.
CREATE TABLE IF NOT EXISTS evaluation_criteria (
  id TEXT PRIMARY KEY,
  slot SMALLINT NOT NULL UNIQUE CHECK (slot BETWEEN 1 AND 5),
  label TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
INSERT INTO evaluation_criteria(id,slot,label,description) VALUES
 ('criterion_1',1,'',''),
 ('criterion_2',2,'',''),
 ('criterion_3',3,'',''),
 ('criterion_4',4,'',''),
 ('criterion_5',5,'','')
ON CONFLICT (id) DO NOTHING;
