
# Incident Retrieval Repair

## Retrieval-Model Decisions

### Decision 1: Embedding Storage

Spec said: Each incident chunk must store an embedding using the pgvector `vector(1536)` type.

Schema decided: The `incident_chunks` table uses `embedding vector(1536) NOT NULL`.

Reason: Vector storage allows the database to perform similarity searches directly. Using TEXT would store the embedding as ordinary text instead of a searchable vector.

### Decision 2: ON DELETE Decision

Spec said: The foreign key must reference `incidents(id)` and use `ON DELETE CASCADE`.

Schema decided: `incident_id BIGINT NOT NULL REFERENCES incidents(id) ON DELETE CASCADE`.

Reason: Incident chunks are derived data and have no independent meaning without their original incident. Cascading deletion prevents orphaned chunks.

### Decision 3: Filter-Metadata / Denormalisation

Spec said: The retrieval table must contain `team_id BIGINT NOT NULL` and `severity TEXT NOT NULL`.

Schema decided: Both columns are stored directly in `incident_chunks`.

Reason: Denormalising this metadata allows retrieval queries to filter chunks by team and severity without requiring an additional join to the incidents table.

## Rejected Shape

### Shape: Single Embedding Column on Incidents

What it was: A single `embedding TEXT` column added directly to the `incidents` table.

Why rejected: An incident can contain a long, multi-paragraph description that needs to be divided into smaller chunks. One embedding for the entire incident loses chunk-level retrieval granularity.

What would break: The system would not be able to retrieve the three most relevant individual sections of past incidents. It would only retrieve an entire incident as one embedding, reducing retrieval precision and preventing independent chunk-level similarity searches.

