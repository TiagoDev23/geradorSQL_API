# API Generator

Plataforma web para criação dinâmica de endpoints REST a partir de consultas SQL
em bancos PostgreSQL.

## Visão geral

O usuário conecta um PostgreSQL que já existe, inspeciona sua estrutura, escreve
um `SELECT` parametrizado e publica essa consulta como uma rota HTTP protegida
por API Key.

```text
PostgreSQL existente
      ↓ introspecção
estrutura visível no painel
      ↓
consulta SELECT parametrizada
      ↓ publicação
endpoint REST (x-api-key)
      ↓
logs, métricas e OpenAPI
```

Publicar um endpoint não gera código: a rota é resolvida em tempo de requisição
a partir do que está cadastrado.

## Funcionalidades

- autenticação de usuários e projetos por proprietário
- conexões PostgreSQL com teste de conectividade
- introspecção de schemas, tabelas, views, colunas, PK e FK
- consultas `SELECT` salvas, com parâmetros tipados e execução de teste
- endpoints REST dinâmicos, versionados e publicáveis
- API Keys com revogação e expiração
- logs de requisição e métricas por projeto
- especificação OpenAPI gerada dos endpoints publicados
- interface web

## Stack

| Camada | Tecnologias |
|---|---|
| Frontend | Next.js, React, TypeScript, Tailwind CSS, CodeMirror 6 |
| Backend | NestJS, TypeScript |
| Banco interno | PostgreSQL via Prisma |
| Bancos dos usuários | PostgreSQL via node-postgres (`pg`) |
| Infraestrutura | Docker Compose, monorepo pnpm |

## Arquitetura resumida

```text
Control Plane                     Data Plane / Runtime

Browser                           Cliente HTTP
   ↓                                 ↓ x-api-key
Next.js                           NestJS (runtime)
   ↓ JWT                             ↓
NestJS                            SavedQuery + parâmetros
   ↓ Prisma                          ↓ node-postgres
PostgreSQL interno                PostgreSQL do usuário
```

As duas autenticações são independentes: o painel usa JWT, os endpoints
publicados usam `x-api-key`. Detalhes em [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Pré-requisitos

- Git e Docker Desktop com Docker Compose e containers Linux habilitados.
- Para desenvolvimento local, Node.js 24 e pnpm 11.22.0, versões utilizadas pelo projeto.
- Portas 3000, 3001, 5434 e 5435 disponíveis.

Os comandos abaixo usam PowerShell e devem ser executados na raiz do repositório.

## Clonar e configurar

```powershell
git clone https://github.com/TiagoDev23/geradorSQL_API.git Meu-gerador-de-api
cd Meu-gerador-de-api
```

Na primeira execução, crie os arquivos de configuração. Os comandos preservam arquivos já existentes.

```powershell
if (!(Test-Path .env)) { Copy-Item .env.example .env }
if (!(Test-Path apps/api/.env)) { Copy-Item apps/api/.env.example apps/api/.env }
if (!(Test-Path apps/web/.env.local)) { Copy-Item apps/web/.env.example apps/web/.env.local }
```

Preencha `.env` com os nomes e as credenciais dos bancos. Os valores abaixo são exemplos de configuração, e os marcadores de senha devem ser substituídos por senhas locais.

```dotenv
POSTGRES_PLATFORM_DB=gerador_api_platform
POSTGRES_PLATFORM_USER=platform
POSTGRES_PLATFORM_PASSWORD=SUBSTITUA_PELA_SENHA_DA_PLATAFORMA
POSTGRES_DEMO_DB=gerador_api_demo
POSTGRES_DEMO_USER=demo
POSTGRES_DEMO_PASSWORD=SUBSTITUA_PELA_SENHA_DO_DEMO
NEXT_PUBLIC_API_URL=http://localhost:3001
CORS_ORIGINS=http://localhost:3000
```

Em `apps/api/.env`, configure a conexão com o banco interno usando as mesmas credenciais da plataforma.

```dotenv
PORT=3001
DATABASE_URL=postgresql://platform:SENHA_DA_PLATAFORMA@127.0.0.1:5434/gerador_api_platform?schema=public
CONNECTION_ENCRYPTION_KEY=CHAVE_HEXADECIMAL_DE_64_CARACTERES
JWT_SECRET=SEGREDO_JWT_GERADO_LOCALMENTE
JWT_EXPIRES_IN=1d
CORS_ORIGINS=http://localhost:3000
```

Caracteres especiais na senha da `DATABASE_URL` precisam ser codificados para URL. A senha em `POSTGRES_PLATFORM_PASSWORD` permanece em seu formato original. A URL interna da API no Compose é montada a partir dessas variáveis, por isso senhas aleatórias em hexadecimal simplificam a configuração nos dois modos.

Gere cada senha e a chave de criptografia com uma execução independente do primeiro comando. Use o segundo para o segredo JWT.

```powershell
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))"
```

Para executar exclusivamente por Docker, esses valores também podem ser gerados com Node em um container.

```powershell
docker run --rm node:24-alpine node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
docker run --rm node:24-alpine node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))"
```

Em `apps/web/.env.local`, mantenha `NEXT_PUBLIC_API_URL=http://localhost:3001`. Os arquivos `.env` ficam apenas no ambiente local. Preserve a chave de criptografia ao reutilizar um banco interno que já contenha conexões cadastradas.

## Opção 1 — Executar tudo com Docker

Abra o Docker Desktop e aguarde o mecanismo Linux ficar disponível. Encerre servidores locais iniciados por `pnpm` com `Ctrl+C` antes de usar as mesmas portas no Docker.

```powershell
docker compose up --build -d
docker compose ps
docker compose logs api --tail 30
```

A imagem da API gera o Prisma Client durante o build e aplica as migrations existentes com `prisma migrate deploy` na inicialização. A primeira compilação precisa de acesso à internet para baixar imagens, dependências e fontes do painel.

| Serviço | Endereço no host |
|---|---|
| Painel | http://localhost:3000 |
| API | http://localhost:3001 |
| Saúde da API | http://localhost:3001/health |
| Saúde do banco interno | http://localhost:3001/health/database |
| PostgreSQL interno | 127.0.0.1:5434 |
| PostgreSQL de demonstração | 127.0.0.1:5435 |

Para encerrar os containers e preservar os volumes de dados, execute `docker compose down`. A opção `-v` remove os volumes e seus dados.

## Opção 2 — Desenvolvimento local com pnpm

Instale a versão do pnpm utilizada pelo projeto, se necessário.

```powershell
npm install --global pnpm@11.22.0
```

Inicie os bancos e prepare o backend. Ao trocar do modo Docker para desenvolvimento, pare os containers de aplicação para liberar as portas.

```powershell
docker compose stop web api
docker compose up -d postgres-platform postgres-demo
pnpm install --frozen-lockfile
pnpm --filter api exec prisma generate
pnpm --filter api exec prisma migrate deploy
```

Abra dois terminais na raiz. No primeiro, inicie o backend.

```powershell
pnpm dev:api
```

No segundo, inicie o frontend.

```powershell
pnpm dev:web
```

Acesse http://localhost:3000. A API atende em http://localhost:3001. Para encerrar cada servidor local, pressione `Ctrl+C` em seu terminal.

## Primeiro acesso e login

Abra http://localhost:3000/signup e crie sua conta. Depois entre em http://localhost:3000/login com o e-mail e a senha cadastrados. A instalação nova utiliza o cadastro pela interface, sem credenciais de login predefinidas.

Crie um projeto e acesse **Banco de dados** para cadastrar e testar a conexão PostgreSQL. Cada conta acessa seus próprios projetos.

## Preparar o banco meteorológico

O Compose cria o banco de demonstração vazio em um volume novo. Para carregar os schemas, tabelas, views e dados sintéticos, execute os scripts em ordem. O exemplo usa `demo` e `gerador_api_demo`, conforme a configuração sugerida acima.

```powershell
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)
foreach ($arquivo in @('01-schema.sql', '02-indexes.sql', '03-views.sql', '04-seed.sql')) {
    Get-Content -LiteralPath "infra/demo-database/$arquivo" -Raw -Encoding utf8 |
        docker exec -i gerador-api-demo-db psql -U demo -d gerador_api_demo -v ON_ERROR_STOP=1
    if ($LASTEXITCODE -ne 0) { throw "Falha ao executar $arquivo" }
}
```

Uma base já carregada pode ser reutilizada. As janelas do seed dependem do instante da execução e podem acrescentar observações e previsões em execuções posteriores.

No formulário de conexão da plataforma, use o endereço conforme o modo de execução da **API**.

| Campo | API no Docker | API local via pnpm |
|---|---|---|
| Host | `postgres-demo` | `127.0.0.1` |
| Porta | `5432` | `5435` |
| Banco | `gerador_api_demo` | `gerador_api_demo` |
| Usuário | `demo` | `demo` |
| Senha | Valor de `POSTGRES_DEMO_PASSWORD` | Valor de `POSTGRES_DEMO_PASSWORD` |
| SSL | Desabilitado para o demo local | Desabilitado para o demo local |

O banco contém os schemas `referencia`, `meteorologia` e `impactos`. O schema `public` fica vazio. Selecione um schema no explorador para visualizar suas tabelas.

## Problemas comuns

| Sintoma | Como resolver |
|---|---|
| Next.js abre na porta 3002 | A porta 3000 está ocupada. Para desenvolver com pnpm, execute `docker compose stop web api` e reinicie os servidores locais. |
| API falha com `EADDRINUSE` na 3001 | Encerre a outra instância da API que está usando essa porta. |
| Conexão retorna 503 | Consulte `docker compose logs api --tail 50` ou o terminal da API e confira host, porta e credenciais da conexão cadastrada. |
| `ECONNREFUSED 127.0.0.1:5435` dentro do Docker | Cadastre o banco demo como `postgres-demo:5432` quando a API estiver no Docker. |
| Erro de CORS | Configure `CORS_ORIGINS` com a origem real do painel. No modo Docker, a variável está no `.env` da raiz. No modo local, em `apps/api/.env`. No Docker, aplique com `docker compose up -d api`; no modo local, reinicie a API. |
| Prisma Client ausente | Execute `pnpm --filter api exec prisma generate` antes do build ou do servidor local. |
| Tabelas meteorológicas ausentes | Aplique os scripts do banco demo e selecione o schema correto no explorador. |

## Fluxo principal

```text
criar conta → criar projeto → cadastrar conexão PostgreSQL → testar conexão →
explorar schemas e tabelas → escrever SELECT com parâmetros → salvar e executar →
publicar como endpoint → criar API Key → consumir → acompanhar logs e OpenAPI
```

## Consumo de um endpoint

```http
GET /runtime/:projectSlug/:version/:endpointSlug
x-api-key: <sua-api-key>
```

```powershell
curl.exe "http://localhost:3001/runtime/clima-demo/v1/observacoes?estacaoId=1" -H "x-api-key: SUA_API_KEY"
```

A resposta traz `columns`, `rows`, `rowCount`, `maxRows`, `truncated` e
`durationMs`. O limite de registros é definido por endpoint e aplicado pela
plataforma.

## Banco de demonstração

O repositório inclui um banco PostgreSQL sintético de meteorologia e impactos
climáticos, usado para demonstrar a plataforma sobre um schema realista com
múltiplos schemas, chaves compostas e views. Ele é tratado como um banco externo
qualquer. Ver [docs/METEOROLOGY_DATABASE.md](docs/METEOROLOGY_DATABASE.md).

## Segurança

- credenciais de bancos externos cifradas com AES-256-GCM; a chave da aplicação
  nunca é persistida
- API Keys armazenadas apenas como hash, exibidas em texto puro uma única vez
- consultas restritas a leitura, validadas antes de gravar e de executar
- valores recebidos nunca são concatenados ao SQL: execução sempre parametrizada
- recursos acessíveis apenas ao usuário proprietário
- CORS por lista explícita de origens, sem curinga

Nenhuma auditoria externa foi realizada. Ver
[docs/DECISIONS.md](docs/DECISIONS.md) para as justificativas.

## Testes e qualidade

```bash
pnpm --filter api test
pnpm --filter web test
pnpm lint
pnpm build
```

Na validação registrada, passaram 361 testes no backend e 25 no painel. O fechamento do MVP incluiu
uma avaliação de desempenho do runtime em ambiente local, registrada em
[docs/DEVELOPMENT_REPORT.md](docs/DEVELOPMENT_REPORT.md).

## Documentação

| Documento | Conteúdo |
|---|---|
| [SPEC](docs/SPEC.md) | o que o sistema faz e a fronteira do MVP |
| [ARCHITECTURE](docs/ARCHITECTURE.md) | como o sistema está estruturado |
| [DECISIONS](docs/DECISIONS.md) | decisões técnicas e suas justificativas |
| [DEVELOPMENT_REPORT](docs/DEVELOPMENT_REPORT.md) | evolução da implementação e resultados |
| [METEOROLOGY_DATABASE](docs/METEOROLOGY_DATABASE.md) | banco de demonstração |
| [Índice da documentação](docs/README.md) | organização e geração dos diagramas |
| [Modelagem de dados](docs/modelagem-de-dados/README.md) | DER e dicionário conferidos no PostgreSQL de demonstração |
| [Demonstração do TCC](docs/evidencias-tcc/demonstracao/README.md) | capturas reais e resultados observados |

## Limitações

- PostgreSQL é o único SGBD suportado
- runtime restrito a `GET` sobre consultas `SELECT`
- sem paginação automática sobre SQL arbitrário; o controle é o limite de linhas
  por endpoint
- sem rate limiting
- sem Swagger UI embarcado — a especificação é servida em JSON
- a avaliação de desempenho descreve um ambiente local, não capacidade de
  produção

## Contexto

Desenvolvido como Trabalho de Conclusão de Curso. O objetivo é demonstrar a
criação dinâmica de endpoints REST para consulta de grandes volumes de dados em
PostgreSQL, não entregar um produto operado em produção.
