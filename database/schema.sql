-- Compra Clara: estructura de la base de datos en Supabase (PostgreSQL)
-- Ejecutar completo en Supabase → SQL Editor.

-- 1. Extensión para búsqueda por similitud (RAG)
create extension if not exists vector;

-- 2. Base de conocimiento del agente de soporte
--    3072 dimensiones = embeddings de Gemini (gemini-embedding-001).
--    Si se cambia el modelo de embeddings, hay que cambiar este número.
drop function if exists match_documents;
drop table if exists documents;

create table documents (
  id bigserial primary key,
  content text,
  metadata jsonb,
  embedding vector(3072)
);

-- Función que usa el nodo "Supabase Vector Store" de n8n para buscar
create or replace function match_documents (
  query_embedding vector(3072),
  match_count int default null,
  filter jsonb default '{}'
) returns table (
  id bigint,
  content text,
  metadata jsonb,
  similarity float
)
language plpgsql
as $$
begin
  return query
  select
    documents.id,
    documents.content,
    documents.metadata,
    1 - (documents.embedding <=> query_embedding) as similarity
  from documents
  where documents.metadata @> filter
  order by documents.embedding <=> query_embedding
  limit match_count;
end;
$$;

-- 3. Registro de consultas al agente de compras
--    No se guardan nombres, teléfonos ni datos de pago (RNF-02).
create table if not exists consultas (
  id bigserial primary key,
  chat_hash text not null,          -- id del chat de Telegram cifrado con hash, no el id real
  tipo_entrada text not null check (tipo_entrada in ('texto', 'voz')),
  producto_buscado text not null,
  opcion_recomendada text,
  tienda text,
  precio_total numeric(10, 2),
  creada_en timestamptz not null default now()
);

create index if not exists consultas_creada_en_idx on consultas (creada_en);

-- 4. Seguridad: Row Level Security
--    Sin políticas, nadie con la clave pública (anon) puede leer ni escribir.
--    n8n se conecta con la service_role key, que no está sujeta a RLS.
alter table documents enable row level security;
alter table consultas enable row level security;
