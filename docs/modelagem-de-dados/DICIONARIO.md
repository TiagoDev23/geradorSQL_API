# Dicionário do banco meteorológico

Levantamento do PostgreSQL real em 23/11/2026 (America/Fortaleza).
Banco `gerador_api_demo`, PostgreSQL 17.11. A captura registra o instante UTC em `metadados-demo.json`.

Foram encontrados 9 tabelas, 2 views e 9 chaves estrangeiras nos schemas consultados. O schema `public` está vazio de tabelas e views.

Os tipos abaixo usam a representação de `format_type` do PostgreSQL. `smallserial` e `bigserial` dos scripts correspondem a `smallint` e `bigint` com defaults de sequência. No DER, `timestamptz`, `varchar` e `char` abreviam os mesmos tipos.

## Relações e cardinalidades

Todas as colunas de FK são obrigatórias e aceitam valores repetidos. Cada registro filho referencia exatamente um pai por FK, e cada pai admite zero ou muitos filhos. As ações de atualização e exclusão são `NO ACTION` nas nove FKs.

| Tabela filha | FK | Referência |
|---|---|---|
| impactos.impactos_climaticos | evento_id | meteorologia.eventos_climaticos(id) |
| impactos.impactos_climaticos | municipio_id | referencia.municipios(id) |
| meteorologia.eventos_climaticos | municipio_id | referencia.municipios(id) |
| meteorologia.eventos_climaticos | tipo_evento_id | referencia.tipos_evento(id) |
| meteorologia.observacoes | estacao_id | referencia.estacoes(id) |
| meteorologia.previsoes | municipio_id | referencia.municipios(id) |
| meteorologia.resumos_diarios | estacao_id | referencia.estacoes(id) |
| referencia.estacoes | municipio_id | referencia.municipios(id) |
| referencia.municipios | estado_id | referencia.estados(id) |

A PK de `meteorologia.resumos_diarios` é composta por `(estacao_id, data)`. Seu relacionamento é com `referencia.estacoes`. A agregação a partir de `observacoes` ocorre no seed. As FKs de `impactos_climaticos` apontam separadamente para evento e município, e o esquema permite um município de impacto diferente do município do evento.

## impactos.impactos_climaticos

Registros observados na captura — 121.

| Coluna | Tipo PostgreSQL | Aceita NULL | Chave | Default |
|---|---|---|---|---|
| id | bigint | Não | PK | nextval('impactos.impactos_climaticos_id_seq'::regclass) |
| evento_id | bigint | Não | FK | — |
| municipio_id | bigint | Não | FK | — |
| pessoas_afetadas | integer | Sim | — | — |
| desalojados | integer | Sim | — | — |
| desabrigados | integer | Sim | — | — |
| area_agricola_afetada | numeric(14,2) | Sim | — | — |
| prejuizo_estimado | numeric(16,2) | Sim | — | — |
| interrupcao_energia | boolean | Não | — | false |
| interrupcao_agua | boolean | Não | — | false |
| descricao | text | Sim | — | — |
| registrado_em | timestamp with time zone | Não | — | now() |

### Restrições

| Nome | Definição |
|---|---|
| impactos_climaticos_area_check | `CHECK (area_agricola_afetada IS NULL OR area_agricola_afetada >= 0::numeric)` |
| impactos_climaticos_desabrigados_check | `CHECK (desabrigados IS NULL OR desabrigados >= 0)` |
| impactos_climaticos_desalojados_check | `CHECK (desalojados IS NULL OR desalojados >= 0)` |
| impactos_climaticos_evento_fkey | `FOREIGN KEY (evento_id) REFERENCES meteorologia.eventos_climaticos(id)` |
| impactos_climaticos_municipio_fkey | `FOREIGN KEY (municipio_id) REFERENCES referencia.municipios(id)` |
| impactos_climaticos_pessoas_check | `CHECK (pessoas_afetadas IS NULL OR pessoas_afetadas >= 0)` |
| impactos_climaticos_pkey | `PRIMARY KEY (id)` |
| impactos_climaticos_prejuizo_check | `CHECK (prejuizo_estimado IS NULL OR prejuizo_estimado >= 0::numeric)` |

### Índices

| Nome | Definição |
|---|---|
| impactos_climaticos_evento_id_idx | `CREATE INDEX impactos_climaticos_evento_id_idx ON impactos.impactos_climaticos USING btree (evento_id)` |
| impactos_climaticos_municipio_id_idx | `CREATE INDEX impactos_climaticos_municipio_id_idx ON impactos.impactos_climaticos USING btree (municipio_id)` |
| impactos_climaticos_pkey | `CREATE UNIQUE INDEX impactos_climaticos_pkey ON impactos.impactos_climaticos USING btree (id)` |

## meteorologia.eventos_climaticos

Registros observados na captura — 81.

| Coluna | Tipo PostgreSQL | Aceita NULL | Chave | Default |
|---|---|---|---|---|
| id | bigint | Não | PK | nextval('meteorologia.eventos_climaticos_id_seq'::regclass) |
| tipo_evento_id | smallint | Não | FK | — |
| municipio_id | bigint | Não | FK | — |
| inicio_em | timestamp with time zone | Não | — | — |
| fim_em | timestamp with time zone | Sim | — | — |
| severidade | character varying(20) | Não | — | — |
| descricao | text | Sim | — | — |
| temperatura_maxima | numeric(5,2) | Sim | — | — |
| precipitacao_total | numeric(10,2) | Sim | — | — |
| velocidade_maxima_vento | numeric(7,2) | Sim | — | — |
| criado_em | timestamp with time zone | Não | — | now() |

### Restrições

| Nome | Definição |
|---|---|
| eventos_climaticos_municipio_fkey | `FOREIGN KEY (municipio_id) REFERENCES referencia.municipios(id)` |
| eventos_climaticos_periodo_check | `CHECK (fim_em IS NULL OR fim_em >= inicio_em)` |
| eventos_climaticos_pkey | `PRIMARY KEY (id)` |
| eventos_climaticos_precipitacao_check | `CHECK (precipitacao_total IS NULL OR precipitacao_total >= 0::numeric)` |
| eventos_climaticos_severidade_check | `CHECK (severidade::text = ANY (ARRAY['BAIXA'::character varying, 'MODERADA'::character varying, 'ALTA'::character varying, 'EXTREMA'::character varying]::text[]))` |
| eventos_climaticos_tipo_fkey | `FOREIGN KEY (tipo_evento_id) REFERENCES referencia.tipos_evento(id)` |
| eventos_climaticos_vento_check | `CHECK (velocidade_maxima_vento IS NULL OR velocidade_maxima_vento >= 0::numeric)` |

### Índices

| Nome | Definição |
|---|---|
| eventos_climaticos_em_curso_idx | `CREATE INDEX eventos_climaticos_em_curso_idx ON meteorologia.eventos_climaticos USING btree (inicio_em) WHERE (fim_em IS NULL)` |
| eventos_climaticos_municipio_inicio_idx | `CREATE INDEX eventos_climaticos_municipio_inicio_idx ON meteorologia.eventos_climaticos USING btree (municipio_id, inicio_em)` |
| eventos_climaticos_pkey | `CREATE UNIQUE INDEX eventos_climaticos_pkey ON meteorologia.eventos_climaticos USING btree (id)` |
| eventos_climaticos_tipo_evento_id_idx | `CREATE INDEX eventos_climaticos_tipo_evento_id_idx ON meteorologia.eventos_climaticos USING btree (tipo_evento_id)` |

## meteorologia.observacoes

Registros observados na captura — 43200.

| Coluna | Tipo PostgreSQL | Aceita NULL | Chave | Default |
|---|---|---|---|---|
| id | bigint | Não | PK | nextval('meteorologia.observacoes_id_seq'::regclass) |
| estacao_id | bigint | Não | FK | — |
| observado_em | timestamp with time zone | Não | — | — |
| temperatura | numeric(5,2) | Sim | — | — |
| temperatura_minima | numeric(5,2) | Sim | — | — |
| temperatura_maxima | numeric(5,2) | Sim | — | — |
| umidade | numeric(5,2) | Sim | — | — |
| pressao_atmosferica | numeric(8,2) | Sim | — | — |
| precipitacao | numeric(8,2) | Sim | — | — |
| velocidade_vento | numeric(7,2) | Sim | — | — |
| direcao_vento | smallint | Sim | — | — |
| radiacao_solar | numeric(10,2) | Sim | — | — |
| criado_em | timestamp with time zone | Não | — | now() |

### Restrições

| Nome | Definição |
|---|---|
| observacoes_direcao_vento_check | `CHECK (direcao_vento IS NULL OR direcao_vento >= 0 AND direcao_vento <= 359)` |
| observacoes_estacao_fkey | `FOREIGN KEY (estacao_id) REFERENCES referencia.estacoes(id)` |
| observacoes_estacao_observado_em_key | `UNIQUE (estacao_id, observado_em)` |
| observacoes_pkey | `PRIMARY KEY (id)` |
| observacoes_precipitacao_check | `CHECK (precipitacao IS NULL OR precipitacao >= 0::numeric)` |
| observacoes_radiacao_solar_check | `CHECK (radiacao_solar IS NULL OR radiacao_solar >= 0::numeric)` |
| observacoes_umidade_check | `CHECK (umidade IS NULL OR umidade >= 0::numeric AND umidade <= 100::numeric)` |
| observacoes_velocidade_vento_check | `CHECK (velocidade_vento IS NULL OR velocidade_vento >= 0::numeric)` |

### Índices

| Nome | Definição |
|---|---|
| observacoes_estacao_observado_em_key | `CREATE UNIQUE INDEX observacoes_estacao_observado_em_key ON meteorologia.observacoes USING btree (estacao_id, observado_em)` |
| observacoes_observado_em_idx | `CREATE INDEX observacoes_observado_em_idx ON meteorologia.observacoes USING btree (observado_em)` |
| observacoes_pkey | `CREATE UNIQUE INDEX observacoes_pkey ON meteorologia.observacoes USING btree (id)` |

## meteorologia.previsoes

Registros observados na captura — 405.

| Coluna | Tipo PostgreSQL | Aceita NULL | Chave | Default |
|---|---|---|---|---|
| id | bigint | Não | PK | nextval('meteorologia.previsoes_id_seq'::regclass) |
| municipio_id | bigint | Não | FK | — |
| gerada_em | timestamp with time zone | Não | — | — |
| prevista_para | timestamp with time zone | Não | — | — |
| temperatura_minima | numeric(5,2) | Sim | — | — |
| temperatura_maxima | numeric(5,2) | Sim | — | — |
| umidade | numeric(5,2) | Sim | — | — |
| precipitacao_prevista | numeric(8,2) | Sim | — | — |
| probabilidade_chuva | numeric(5,2) | Sim | — | — |
| velocidade_vento | numeric(7,2) | Sim | — | — |

### Restrições

| Nome | Definição |
|---|---|
| previsoes_horizonte_check | `CHECK (prevista_para >= gerada_em)` |
| previsoes_municipio_fkey | `FOREIGN KEY (municipio_id) REFERENCES referencia.municipios(id)` |
| previsoes_municipio_gerada_prevista_key | `UNIQUE (municipio_id, gerada_em, prevista_para)` |
| previsoes_pkey | `PRIMARY KEY (id)` |
| previsoes_precipitacao_check | `CHECK (precipitacao_prevista IS NULL OR precipitacao_prevista >= 0::numeric)` |
| previsoes_probabilidade_chuva_check | `CHECK (probabilidade_chuva IS NULL OR probabilidade_chuva >= 0::numeric AND probabilidade_chuva <= 100::numeric)` |
| previsoes_umidade_check | `CHECK (umidade IS NULL OR umidade >= 0::numeric AND umidade <= 100::numeric)` |

### Índices

| Nome | Definição |
|---|---|
| previsoes_municipio_gerada_prevista_key | `CREATE UNIQUE INDEX previsoes_municipio_gerada_prevista_key ON meteorologia.previsoes USING btree (municipio_id, gerada_em, prevista_para)` |
| previsoes_municipio_prevista_para_idx | `CREATE INDEX previsoes_municipio_prevista_para_idx ON meteorologia.previsoes USING btree (municipio_id, prevista_para)` |
| previsoes_pkey | `CREATE UNIQUE INDEX previsoes_pkey ON meteorologia.previsoes USING btree (id)` |

## meteorologia.resumos_diarios

Registros observados na captura — 1890.

| Coluna | Tipo PostgreSQL | Aceita NULL | Chave | Default |
|---|---|---|---|---|
| estacao_id | bigint | Não | PK, FK | — |
| data | date | Não | PK | — |
| temperatura_minima | numeric(5,2) | Sim | — | — |
| temperatura_maxima | numeric(5,2) | Sim | — | — |
| temperatura_media | numeric(5,2) | Sim | — | — |
| umidade_media | numeric(5,2) | Sim | — | — |
| precipitacao_total | numeric(10,2) | Sim | — | — |
| velocidade_media_vento | numeric(7,2) | Sim | — | — |
| velocidade_maxima_vento | numeric(7,2) | Sim | — | — |

### Restrições

| Nome | Definição |
|---|---|
| resumos_diarios_estacao_fkey | `FOREIGN KEY (estacao_id) REFERENCES referencia.estacoes(id)` |
| resumos_diarios_pkey | `PRIMARY KEY (estacao_id, data)` |
| resumos_diarios_temperatura_check | `CHECK (temperatura_minima IS NULL OR temperatura_maxima IS NULL OR temperatura_maxima >= temperatura_minima)` |
| resumos_diarios_umidade_check | `CHECK (umidade_media IS NULL OR umidade_media >= 0::numeric AND umidade_media <= 100::numeric)` |

### Índices

| Nome | Definição |
|---|---|
| resumos_diarios_data_idx | `CREATE INDEX resumos_diarios_data_idx ON meteorologia.resumos_diarios USING btree (data)` |
| resumos_diarios_pkey | `CREATE UNIQUE INDEX resumos_diarios_pkey ON meteorologia.resumos_diarios USING btree (estacao_id, data)` |

## referencia.estacoes

Registros observados na captura — 90.

| Coluna | Tipo PostgreSQL | Aceita NULL | Chave | Default |
|---|---|---|---|---|
| id | bigint | Não | PK | nextval('referencia.estacoes_id_seq'::regclass) |
| codigo | character varying(30) | Não | — | — |
| nome | character varying(150) | Não | — | — |
| municipio_id | bigint | Não | FK | — |
| latitude | numeric(9,6) | Não | — | — |
| longitude | numeric(9,6) | Não | — | — |
| altitude | numeric(8,2) | Sim | — | — |
| ativa | boolean | Não | — | true |
| instalada_em | date | Sim | — | — |
| criado_em | timestamp with time zone | Não | — | now() |

### Restrições

| Nome | Definição |
|---|---|
| estacoes_codigo_key | `UNIQUE (codigo)` |
| estacoes_latitude_check | `CHECK (latitude >= '-90'::integer::numeric AND latitude <= 90::numeric)` |
| estacoes_longitude_check | `CHECK (longitude >= '-180'::integer::numeric AND longitude <= 180::numeric)` |
| estacoes_municipio_fkey | `FOREIGN KEY (municipio_id) REFERENCES referencia.municipios(id)` |
| estacoes_pkey | `PRIMARY KEY (id)` |

### Índices

| Nome | Definição |
|---|---|
| estacoes_ativa_idx | `CREATE INDEX estacoes_ativa_idx ON referencia.estacoes USING btree (ativa) WHERE ativa` |
| estacoes_codigo_key | `CREATE UNIQUE INDEX estacoes_codigo_key ON referencia.estacoes USING btree (codigo)` |
| estacoes_municipio_id_idx | `CREATE INDEX estacoes_municipio_id_idx ON referencia.estacoes USING btree (municipio_id)` |
| estacoes_pkey | `CREATE UNIQUE INDEX estacoes_pkey ON referencia.estacoes USING btree (id)` |

## referencia.estados

Registros observados na captura — 27.

| Coluna | Tipo PostgreSQL | Aceita NULL | Chave | Default |
|---|---|---|---|---|
| id | smallint | Não | PK | nextval('referencia.estados_id_seq'::regclass) |
| sigla | character(2) | Não | — | — |
| nome | character varying(100) | Não | — | — |

### Restrições

| Nome | Definição |
|---|---|
| estados_pkey | `PRIMARY KEY (id)` |
| estados_sigla_key | `UNIQUE (sigla)` |

### Índices

| Nome | Definição |
|---|---|
| estados_pkey | `CREATE UNIQUE INDEX estados_pkey ON referencia.estados USING btree (id)` |
| estados_sigla_key | `CREATE UNIQUE INDEX estados_sigla_key ON referencia.estados USING btree (sigla)` |

## referencia.municipios

Registros observados na captura — 81.

| Coluna | Tipo PostgreSQL | Aceita NULL | Chave | Default |
|---|---|---|---|---|
| id | bigint | Não | PK | nextval('referencia.municipios_id_seq'::regclass) |
| estado_id | smallint | Não | FK | — |
| nome | character varying(150) | Não | — | — |
| codigo_ibge | character varying(10) | Sim | — | — |
| latitude | numeric(9,6) | Sim | — | — |
| longitude | numeric(9,6) | Sim | — | — |

### Restrições

| Nome | Definição |
|---|---|
| municipios_codigo_ibge_key | `UNIQUE (codigo_ibge)` |
| municipios_estado_fkey | `FOREIGN KEY (estado_id) REFERENCES referencia.estados(id)` |
| municipios_estado_nome_key | `UNIQUE (estado_id, nome)` |
| municipios_latitude_check | `CHECK (latitude IS NULL OR latitude >= '-90'::integer::numeric AND latitude <= 90::numeric)` |
| municipios_longitude_check | `CHECK (longitude IS NULL OR longitude >= '-180'::integer::numeric AND longitude <= 180::numeric)` |
| municipios_pkey | `PRIMARY KEY (id)` |

### Índices

| Nome | Definição |
|---|---|
| municipios_codigo_ibge_key | `CREATE UNIQUE INDEX municipios_codigo_ibge_key ON referencia.municipios USING btree (codigo_ibge)` |
| municipios_estado_id_idx | `CREATE INDEX municipios_estado_id_idx ON referencia.municipios USING btree (estado_id)` |
| municipios_estado_nome_key | `CREATE UNIQUE INDEX municipios_estado_nome_key ON referencia.municipios USING btree (estado_id, nome)` |
| municipios_pkey | `CREATE UNIQUE INDEX municipios_pkey ON referencia.municipios USING btree (id)` |

## referencia.tipos_evento

Registros observados na captura — 6.

| Coluna | Tipo PostgreSQL | Aceita NULL | Chave | Default |
|---|---|---|---|---|
| id | smallint | Não | PK | nextval('referencia.tipos_evento_id_seq'::regclass) |
| codigo | character varying(50) | Não | — | — |
| nome | character varying(100) | Não | — | — |
| descricao | text | Sim | — | — |

### Restrições

| Nome | Definição |
|---|---|
| tipos_evento_codigo_key | `UNIQUE (codigo)` |
| tipos_evento_nome_key | `UNIQUE (nome)` |
| tipos_evento_pkey | `PRIMARY KEY (id)` |

### Índices

| Nome | Definição |
|---|---|
| tipos_evento_codigo_key | `CREATE UNIQUE INDEX tipos_evento_codigo_key ON referencia.tipos_evento USING btree (codigo)` |
| tipos_evento_nome_key | `CREATE UNIQUE INDEX tipos_evento_nome_key ON referencia.tipos_evento USING btree (nome)` |
| tipos_evento_pkey | `CREATE UNIQUE INDEX tipos_evento_pkey ON referencia.tipos_evento USING btree (id)` |

## Views

As views são projeções e agregações das tabelas representadas no DER. Suas definições reais estão transcritas abaixo.

### impactos.vw_resumo_eventos

```sql
 SELECT ev.id AS evento_id,
    te.codigo AS tipo_codigo,
    te.nome AS tipo_nome,
    m.nome AS municipio,
    uf.sigla AS estado,
    ev.inicio_em,
    ev.fim_em,
    ev.severidade,
    ev.precipitacao_total,
    ev.velocidade_maxima_vento,
    count(i.id) AS registros_impacto,
    COALESCE(sum(i.pessoas_afetadas), 0::bigint) AS pessoas_afetadas,
    COALESCE(sum(i.desalojados), 0::bigint) AS desalojados,
    COALESCE(sum(i.desabrigados), 0::bigint) AS desabrigados,
    COALESCE(sum(i.area_agricola_afetada), 0::numeric) AS area_agricola_afetada,
    COALESCE(sum(i.prejuizo_estimado), 0::numeric) AS prejuizo_estimado
   FROM meteorologia.eventos_climaticos ev
     JOIN referencia.tipos_evento te ON te.id = ev.tipo_evento_id
     JOIN referencia.municipios m ON m.id = ev.municipio_id
     JOIN referencia.estados uf ON uf.id = m.estado_id
     LEFT JOIN impactos.impactos_climaticos i ON i.evento_id = ev.id
  GROUP BY ev.id, te.codigo, te.nome, m.nome, uf.sigla, ev.inicio_em, ev.fim_em, ev.severidade, ev.precipitacao_total, ev.velocidade_maxima_vento;
```

### meteorologia.vw_observacoes_detalhadas

```sql
 SELECT o.id AS observacao_id,
    o.observado_em,
    e.codigo AS estacao_codigo,
    e.nome AS estacao_nome,
    m.nome AS municipio,
    uf.sigla AS estado,
    o.temperatura,
    o.umidade,
    o.precipitacao,
    o.velocidade_vento
   FROM meteorologia.observacoes o
     JOIN referencia.estacoes e ON e.id = o.estacao_id
     JOIN referencia.municipios m ON m.id = e.municipio_id
     JOIN referencia.estados uf ON uf.id = m.estado_id;
```
