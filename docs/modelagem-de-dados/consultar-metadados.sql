-- Consulta somente leitura para reproduzir o levantamento do DER.
BEGIN READ ONLY;
WITH objetos AS (
  SELECT c.oid, n.nspname AS schema, c.relname AS name, c.relkind
  FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
  WHERE n.nspname IN ('referencia', 'meteorologia', 'impactos', 'public')
    AND c.relkind IN ('r', 'p', 'v', 'm')
), tabelas AS (
  SELECT o.schema, o.name,
    (SELECT jsonb_agg(jsonb_build_object(
      'name', a.attname, 'type', format_type(a.atttypid, a.atttypmod),
      'nullable', NOT a.attnotnull,
      'default', pg_get_expr(d.adbin, d.adrelid),
      'pk', EXISTS (SELECT 1 FROM pg_constraint k WHERE k.conrelid = o.oid AND k.contype = 'p' AND a.attnum = ANY(k.conkey)),
      'fk', EXISTS (SELECT 1 FROM pg_constraint k WHERE k.conrelid = o.oid AND k.contype = 'f' AND a.attnum = ANY(k.conkey))
    ) ORDER BY a.attnum)
    FROM pg_attribute a LEFT JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
    WHERE a.attrelid = o.oid AND a.attnum > 0 AND NOT a.attisdropped) AS columns,
    (SELECT jsonb_agg(jsonb_build_object('name', k.conname, 'type', k.contype,
      'definition', pg_get_constraintdef(k.oid, true)) ORDER BY k.conname)
    FROM pg_constraint k WHERE k.conrelid = o.oid) AS constraints,
    (SELECT jsonb_agg(jsonb_build_object('name', i.indexname, 'definition', i.indexdef) ORDER BY i.indexname)
    FROM pg_indexes i WHERE i.schemaname = o.schema AND i.tablename = o.name) AS indexes
  FROM objetos o WHERE o.relkind IN ('r', 'p')
)
SELECT jsonb_build_object(
  'database', current_database(), 'server_version', current_setting('server_version'),
  'captured_at', current_timestamp,
  'schemas', (SELECT jsonb_agg(nspname ORDER BY nspname) FROM pg_namespace
    WHERE nspname IN ('referencia', 'meteorologia', 'impactos', 'public')),
  'tables', (SELECT jsonb_agg(to_jsonb(t) ORDER BY t.schema, t.name) FROM tabelas t),
  'views', (SELECT jsonb_agg(jsonb_build_object('schema', o.schema, 'name', o.name,
    'definition', pg_get_viewdef(o.oid, true)) ORDER BY o.schema, o.name)
    FROM objetos o WHERE o.relkind IN ('v', 'm')),
  'row_counts', (SELECT jsonb_object_agg(name, total) FROM (
    SELECT 'referencia.estados' AS name, count(*) AS total FROM referencia.estados
    UNION ALL SELECT 'referencia.municipios', count(*) FROM referencia.municipios
    UNION ALL SELECT 'referencia.estacoes', count(*) FROM referencia.estacoes
    UNION ALL SELECT 'referencia.tipos_evento', count(*) FROM referencia.tipos_evento
    UNION ALL SELECT 'meteorologia.observacoes', count(*) FROM meteorologia.observacoes
    UNION ALL SELECT 'meteorologia.previsoes', count(*) FROM meteorologia.previsoes
    UNION ALL SELECT 'meteorologia.resumos_diarios', count(*) FROM meteorologia.resumos_diarios
    UNION ALL SELECT 'meteorologia.eventos_climaticos', count(*) FROM meteorologia.eventos_climaticos
    UNION ALL SELECT 'impactos.impactos_climaticos', count(*) FROM impactos.impactos_climaticos
  ) contagens)
);
COMMIT;
