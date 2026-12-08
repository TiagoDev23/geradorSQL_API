# Documentação do projeto

| Caminho | Conteúdo |
|---|---|
| [SPEC.md](SPEC.md) | Escopo e requisitos do MVP |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Arquitetura da aplicação |
| [DECISIONS.md](DECISIONS.md) | Decisões técnicas |
| [DEVELOPMENT_REPORT.md](DEVELOPMENT_REPORT.md) | Histórico de desenvolvimento |
| [METEOROLOGY_DATABASE.md](METEOROLOGY_DATABASE.md) | Apresentação do banco de demonstração |
| [diagramas/](diagramas/) | Fontes PlantUML de casos de uso e classes |
| [modelagem-de-dados/](modelagem-de-dados/README.md) | DER resumido e detalhado, metadados e dicionário |
| [out/diagramas/](out/diagramas/) | Imagens existentes, preservadas na reorganização |
| [out/gerados/](out/gerados/) | Exportações atuais em SVG e PNG |

Os arquivos anteriormente localizados em `diagramas/` e `out/` na raiz foram movidos para `docs/diagramas/` e `docs/out/`, respectivamente. Os quatro arquivos existentes tiveram seus hashes conferidos durante a movimentação. A pasta `out` da raiz continha exclusivamente duas imagens dos diagramas. Os padrões de saída das aplicações continuam definidos em suas configurações próprias.

## Gerar diagramas

É necessário Java e um JAR local do PlantUML. Execute na raiz do projeto, informando o caminho do JAR instalado.

```powershell
.\docs\gerar-diagramas.ps1 -PlantUmlJar 'C:\caminho\plantuml.jar'
```

O comando processa os arquivos `.plantuml` de `docs/diagramas` e `docs/modelagem-de-dados`. Cada fonte gera SVG e PNG em `docs/out/gerados/<nome-do-diagrama>/`. O caminho é resolvido a partir do próprio script, permitindo executá-lo de outros diretórios. As imagens preservadas em `docs/out/diagramas` continuam disponíveis.

Se a política local do PowerShell bloquear scripts, execute o comando abaixo. A opção vale para esse processo.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/gerar-diagramas.ps1 -PlantUmlJar 'C:\caminho\plantuml.jar'
```

Também é possível gerar um DER diretamente pela CLI, a partir da raiz.

```powershell
java -jar 'C:\caminho\plantuml.jar' -charset UTF-8 -tsvg -o ../out/gerados/der_meteorologico_resumido docs/modelagem-de-dados/der_meteorologico_resumido.plantuml
```

O parâmetro `-o` relativo é resolvido pelo PlantUML a partir da pasta da fonte. No VS Code, abra os arquivos nos novos caminhos para usar a prévia da extensão PlantUML.
