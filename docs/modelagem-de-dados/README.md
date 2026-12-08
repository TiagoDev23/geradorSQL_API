# Modelagem do banco de demonstração

O DER representa o banco `gerador_api_demo`, consultado diretamente no container `gerador-api-demo-db` em 23/11/2026, no fuso America/Fortaleza. O servidor informou PostgreSQL 17.11. O levantamento utilizou `pg_catalog` em transação somente leitura e contagens de registros. A captura UTC está registrada em [metadados-demo.json](metadados-demo.json).

## Diagramas

| Versão | Fonte editável | Imagem vetorial |
|---|---|---|
| Resumida para A4 | [PlantUML](der_meteorologico_resumido.plantuml) | [SVG](../out/gerados/der_meteorologico_resumido/der_meteorologico_resumido.svg) |
| Detalhada com todas as colunas | [PlantUML](der_meteorologico_detalhado.plantuml) | [SVG](../out/gerados/der_meteorologico_detalhado/der_meteorologico_detalhado.svg) |

A versão resumida mantém as nove tabelas, todas as PKs e FKs, os nove relacionamentos e atributos selecionados. A versão detalhada apresenta as 78 colunas. Ambas usam notação pé de galinha, nomes qualificados pelo schema e tipos PostgreSQL. O asterisco indica `NOT NULL`. A PK de `resumos_diarios` é composta por `estacao_id` e `data`.

Para o texto do TCC, use o SVG resumido em A4 retrato, com altura de até 23 cm e largura proporcional de aproximadamente 13,2 cm. Isso reserva espaço para a identificação da figura e a fonte na área de 16 × 24,7 cm. A versão detalhada atende à consulta ampliada. Suas 78 colunas exigem ampliação ou divisão em páginas para leitura confortável na impressão. O [dicionário](DICIONARIO.md) registra todas as colunas, defaults, restrições, índices e definições das views.

## Criação e carga

O serviço `postgres-demo` do [Docker Compose](../../docker-compose.yml) usa `postgres:17-alpine`. O entrypoint da imagem cria o banco e o usuário definidos por `POSTGRES_DEMO_DB` e `POSTGRES_DEMO_USER` na inicialização de um volume vazio. O volume persistente é `postgres_demo_data`. A porta do host é 5435, encaminhada à porta 5432 do container. A configuração efetiva consultada usa o banco `gerador_api_demo` e o usuário `demo`.

Os scripts permanecem em [infra/demo-database](../../infra/demo-database/README.md). Sua aplicação é manual, pois o Compose não monta scripts em `/docker-entrypoint-initdb.d`.

| Ordem | Script | Finalidade |
|---|---|---|
| 1 | [01-schema.sql](../../infra/demo-database/01-schema.sql) | Cria schemas, nove tabelas, PKs, FKs, UNIQUE e CHECK |
| 2 | [02-indexes.sql](../../infra/demo-database/02-indexes.sql) | Cria onze índices adicionais, incluindo dois parciais |
| 3 | [03-views.sql](../../infra/demo-database/03-views.sql) | Cria duas views |
| 4 | [04-seed.sql](../../infra/demo-database/04-seed.sql) | Insere referências, observações, previsões, eventos e impactos e calcula resumos |
| Opcional | [generate-observations.sql](../../infra/demo-database/scripts/generate-observations.sql) | Amplia observações por quantidade de dias, intervalo e estações |

As colunas, PKs e FKs levantadas correspondem à estrutura das nove tabelas desses scripts. Os 28 índices observados compreendem nove índices de PK, oito de UNIQUE e onze adicionais. Os dois índices parciais filtram estações ativas e eventos com `fim_em IS NULL`.

O seed combina valores explícitos de referência com `generate_series`, expressões numéricas e agregações. Os dados meteorológicos são sintéticos. As janelas usam `now()`, portanto o instante da execução influencia os timestamps. `ON CONFLICT` evita duplicar chaves já presentes, os resumos usam atualização por conflito e eventos e impactos são inseridos quando suas tabelas estão vazias. Rodar a carga em outro momento pode acrescentar observações e previsões. O gerador de volume modifica apenas observações e atualiza estatísticas com `ANALYZE`.

## Estrutura confirmada

| Schema | Tabelas | Views |
|---|---|---|
| referencia | estados, municipios, estacoes, tipos_evento | — |
| meteorologia | observacoes, resumos_diarios, previsoes, eventos_climaticos | vw_observacoes_detalhadas |
| impactos | impactos_climaticos | vw_resumo_eventos |
| public | — | — |

Todas as FKs são obrigatórias. Cada filho aponta para exatamente um pai em cada relacionamento, e cada pai pode ter zero ou muitos filhos. Sete FKs atravessam schemas. As views estão documentadas no dicionário, com suas definições extraídas do banco.

As contagens observadas foram 27 estados, 81 municípios, 90 estações, 6 tipos de evento, 43.200 observações, 1.890 resumos diários, 405 previsões, 81 eventos e 121 impactos. Esses valores descrevem a captura registrada.

## Reproduzir o levantamento

Execute na raiz do repositório, no PowerShell, com o container de demonstração disponível.

```powershell
$json = Get-Content docs/modelagem-de-dados/consultar-metadados.sql -Raw |
    docker exec -i gerador-api-demo-db psql -U demo -d gerador_api_demo -X -qAt -v ON_ERROR_STOP=1
if ($LASTEXITCODE -ne 0) { throw 'Falha ao consultar metadados.' }
$json | ConvertFrom-Json | ConvertTo-Json -Depth 30 |
    Set-Content docs/modelagem-de-dados/metadados-demo.json -Encoding utf8
```

Após atualizar a captura, confira o dicionário e os dois arquivos PlantUML contra os novos metadados. A geração de imagens usa as fontes PlantUML existentes. Consulte os comandos em [docs/README.md](../README.md).
