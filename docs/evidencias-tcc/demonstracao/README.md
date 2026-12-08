# Demonstração real — 24/11/2026

Aplicação em http://localhost:3000 e API em http://localhost:3001. Projeto `meteorologia-tcc-20261124`, criado pela interface com uma conta local de demonstração. Banco existente `gerador_api_demo`, PostgreSQL 17.11, acessado pela API em `postgres-demo:5432`. Os dados meteorológicos são sintéticos já existentes na base.

| Arquivo | Funcionalidade | Resultado observado |
|---|---|---|
| [01-plataforma.png](01-plataforma.png) | Acesso à plataforma | Conta cadastrada e autenticada, projeto criado e funções administrativas disponíveis. |
| [02-conexao-postgresql.png](02-conexao-postgresql.png) | Conexão PostgreSQL | Teste pela interface retornou “Conexão estabelecida”, PostgreSQL 17.11. |
| [03-estrutura-banco.png](03-estrutura-banco.png) | Introspecção | Schemas impactos, meteorologia, public e referencia. Colunas de observacoes, PK id e FK para estacoes visíveis. |
| [04-consulta-sql.png](04-consulta-sql.png) | Execução SQL | Consulta com parâmetro INTEGER estacaoId=1 retornou 10 registros. |
| [05-endpoint-publicado.png](05-endpoint-publicado.png) | Publicação REST | Endpoint observacoes-filtradas publicado em v1, URL e autenticação x-api-key visíveis. |
| [06-consumo-endpoint.png](06-consumo-endpoint.png) | Consumo HTTP | GET real no Chrome DevTools, com URL, HTTP 200 e resposta JSON. |

## Consultas e endpoints

### Observações filtradas

```sql
SELECT id, estacao_id, observado_em, temperatura, umidade
FROM meteorologia.observacoes
WHERE estacao_id = $1
ORDER BY observado_em DESC, id
LIMIT 10
```

http://localhost:3001/runtime/meteorologia-tcc-20261124/v1/observacoes-filtradas?estacaoId=1

Teste na interface — HTTP 200, 10 registros. Consumo HTTP — 200, 10 registros.

### Observações e estações

```sql
SELECT o.id, e.codigo AS estacao, m.nome AS municipio,
       o.observado_em, o.temperatura
FROM meteorologia.observacoes o
JOIN referencia.estacoes e ON e.id = o.estacao_id
JOIN referencia.municipios m ON m.id = e.municipio_id
ORDER BY o.observado_em DESC, o.id
LIMIT 10
```

http://localhost:3001/runtime/meteorologia-tcc-20261124/v1/observacoes-estacoes

Teste na interface — HTTP 200, 10 registros. Consumo HTTP — 200, 10 registros.

### Resumo meteorológico

```sql
SELECT e.codigo AS estacao, COUNT(*) AS observacoes,
       ROUND(AVG(o.temperatura), 2) AS temperatura_media
FROM meteorologia.observacoes o
JOIN referencia.estacoes e ON e.id = o.estacao_id
GROUP BY e.codigo
ORDER BY e.codigo
LIMIT 10
```

http://localhost:3001/runtime/meteorologia-tcc-20261124/v1/resumo-meteorologico

Teste na interface — HTTP 200, 10 registros. Consumo HTTP — 200, 10 registros.

O parâmetro estacaoId foi alternado entre 1 e 2. Ambas as chamadas retornaram HTTP 200 e 10 linhas, com estacao_id correspondente ao valor enviado. Os endpoints têm limite de 1.000 linhas e as consultas aplicam LIMIT 10.

## Segurança

| Verificação | HTTP | Resultado |
|---|---|---|
| Sem API Key | 401 | API Key não informada. |
| API Key inválida | 401 | API Key inválida. |
| Parâmetro inválido | 400 | O parâmetro "estacaoId" deve ser um número inteiro. |
| API Key revogada | 401 | API Key revogada. |
| SQL fora de SELECT (EXPLAIN SELECT 1) | 400 | Somente consultas de leitura iniciadas por SELECT ou WITH são permitidas. |

O teste fora de SELECT utilizou EXPLAIN SELECT 1 pelo editor. A API recusou a gravação. A chave criada para a demonstração foi revogada ao fim dos testes e permanece revogada. Os endpoints continuam publicados.

## Execução e limitações

As operações de cadastro, conexão, exploração, consultas, publicação e revogação foram realizadas na interface web com Chrome e Playwright. Os três endpoints foram consumidos pelo cliente HTTP do Playwright. A sexta captura usa o Chrome DevTools como cliente HTTP com fetch real, em substituição ao Postman. O cabeçalho x-api-key foi configurado no navegador de teste e seu valor ficou fora das capturas.

O editor exige salvar antes de executar. Por isso as consultas foram salvas e depois testadas. Uma espera da automação excedeu o prazo após o teste de conexão e reiniciou a sessão de automação. A sessão da mesma conta local foi retomada com JWT assinado usando a configuração local, e o teste de conexão foi repetido pela interface. Nenhuma senha existente foi alterada.

As seis imagens foram obtidas diretamente por screenshot do navegador, sem alteração do DOM para simular resultados e sem retoques. A quarta captura inclui a página completa para mostrar editor e resultados. As datas retornadas pertencem à carga meteorológica existente, de agosto de 2026.

Os arquivos de evidência contêm SQL, URLs e resultados observados. Senhas, JWT e API Key completa ficaram fora dos arquivos.