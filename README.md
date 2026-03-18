# Gemini Bridge - MCP Server

![Go](https://img.shields.io/badge/Go-1.21%2B-00ADD8?style=flat-square&logo=go)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

Um servidor [Model Context Protocol (MCP)](https://modelcontextprotocol.io/) em Go que funciona como bridge entre clientes MCP (como Claude Code) e o Gemini CLI do Google.

## Descrição do Projeto

Gemini Bridge expõe as capacidades do Gemini CLI como ferramentas MCP, permitindo que clientes MCP como Claude Code utilizem o Gemini para análise e edição de código de forma segura e controlada.

O servidor implementa dois modos distintos:
- **Modo Leitura** (`explore_with_gemini`): Análise de código sem modificações
- **Modo Edição** (`execute_gemini_edits`): Edição de código com aprovação prévia

## Como Funciona

```
┌─────────────────────┐
│   Claude Code       │
│   (Cliente MCP)     │
└──────────┬──────────┘
           │ (stdio)
           │
┌──────────▼──────────┐
│  Gemini Bridge      │
│  (MCP Server)       │
│                     │
│ ┌─────────────────┐ │
│ │ explore_with_   │ │
│ │ gemini          │ │
│ └────────┬────────┘ │
│          │          │
│ ┌────────▼────────┐ │
│ │ execute_gemini_ │ │
│ │ edits           │ │
│ └────────┬────────┘ │
└──────────┬──────────┘
           │
           └─────────────────┐
                             │
                    ┌────────▼────────┐
                    │  Gemini CLI     │
                    │  (Google)       │
                    └─────────────────┘
```

**Fluxo de uso:**
1. Claude Code envia um prompt para o Gemini Bridge via MCP
2. Gemini Bridge encaminha o prompt para o Gemini CLI
3. Para `explore_with_gemini`: Gemini analisa e retorna resultados (modo `--approval-mode=plan`)
4. Para `execute_gemini_edits`: Gemini executa edições após aprovação (modo `--approval-mode=auto_edit`)
5. Resultados são retornados a Claude Code via MCP

## Pré-requisitos

- **Go 1.21 ou superior**: [Download Go](https://golang.org/dl/)
- **Gemini CLI instalado**: [Instalação do Gemini](https://github.com/googleapis/google-cloud-cli)
- **Autenticação configurada**: Execute `gcloud auth application-default login` para autenticar

Verifique a instalação:
```bash
go version
gemini --version
```

## Instalação

1. Clone ou baixe este repositório:
```bash
git clone <seu-repositorio>
cd gemini-bridge
```

2. Compile o servidor (escolha conforme seu SO):

**Linux/macOS:**
```bash
bash build.sh
```

**Windows:**
```bat
build.bat
```

Os scripts compilam para todas as plataformas e salvam os binários em `dist/`. Para compilar apenas para o SO atual:
```bash
go build -o gemini-bridge .
```

3. Verifique que o binário foi criado:
```bash
ls dist/
```

## Configuração no Claude Code

### Opção 1: Via CLI

Registre o servidor MCP usando:
```bash
claude mcp add gemini-bridge /caminho/absoluto/para/gemini-bridge
```

### Opção 2: Via settings.json (Manual)

Edite o arquivo de configuração do Claude Code (geralmente em `~/.claude/settings.json` ou `%APPDATA%\.claude\settings.json` no Windows):

```json
{
  "mcp_servers": {
    "gemini-bridge": {
      "command": "/caminho/absoluto/para/gemini-bridge",
      "args": []
    }
  }
}
```

**Exemplo no Windows:**
```json
{
  "mcp_servers": {
    "gemini-bridge": {
      "command": "C:\\Users\\seu-usuario\\projetos\\gemini-bridge\\gemini-bridge.exe",
      "args": []
    }
  }
}
```

**Exemplo no macOS/Linux:**
```json
{
  "mcp_servers": {
    "gemini-bridge": {
      "command": "/home/seu-usuario/projetos/gemini-bridge/gemini-bridge",
      "args": []
    }
  }
}
```

Após configurar, reinicie Claude Code para que o servidor seja reconhecido.

## Ferramentas Disponíveis

### 1. `explore_with_gemini`

**Descrição**: Leitura e análise de código sem modificação de arquivos.

**Quando usar:**
- Analisar estrutura de projetos
- Compreender padrões de código
- Revisar código sem fazer alterações
- Gerar planos e estratégias de desenvolvimento
- Investigar bugs ou problemas
- Explorar novas codebases

**Modo de operação**: `--approval-mode=plan`
- Nenhum arquivo será modificado
- Apenas analisa e fornece insights
- Seguro para exploração

**Exemplo de uso:**
```
Claude Code: "@arquivo.js Analize este código e explique o que ele faz"
→ Gemini Bridge executa: gemini --approval-mode=plan -p "@arquivo.js Analize..."
→ Retorna análise sem modificar arquivos
```

### 2. `execute_gemini_edits`

**Descrição**: Executa edições de código após aprovação do usuário.

**Quando usar:**
- Após aprovação de um plano do `explore_with_gemini`
- Refatorar código
- Implementar novas funcionalidades
- Corrigir bugs
- Aplicar melhorias sugeridas

**Modo de operação**: `--approval-mode=auto_edit`
- Permite escrita em arquivos de código (.js, .py, .go, etc.)
- Bloqueia comandos shell potencialmente perigosos
- Requer aprovação prévia do usuário para cada alteração

**Fluxo recomendado:**
1. Use `explore_with_gemini` para entender o código e planejar mudanças
2. Revise e aprove o plano com o usuário
3. Use `execute_gemini_edits` para aplicar as mudanças

**Exemplo de uso:**
```
Claude Code: Criar função de autenticação em "auth.js"
→ Primeiro: explore_with_gemini para planejar
→ Usuário aprova o plano
→ Depois: execute_gemini_edits para implementar
```

## Segurança

O Gemini Bridge implementa dois níveis de segurança através dos modos de aprovação do Gemini:

### Modo Plan (`explore_with_gemini`)
- **Proteção**: Máxima - nenhuma modificação de arquivo permitida
- **Uso**: Análise e planejamento seguro
- **Ideal para**: Exploração de código e investigação
- **Risco**: Nenhum em relação a modificação de arquivos

### Modo Auto-Edit (`execute_gemini_edits`)
- **Proteção**: Alta - edição de arquivos permitida, mas shell bloqueado
- **Uso**: Implementação após aprovação
- **Ideal para**: Aplicar mudanças planejadas e aprovadas
- **Risco**: Minimizado através de:
  - Requisição de aprovação prévia do usuário
  - Bloqueio de comandos shell
  - Restrição a arquivos de código

**Boas práticas:**
1. Sempre revise os planos no `explore_with_gemini` antes de usar `execute_gemini_edits`
2. Confirme que as mudanças propostas são exatamente as desejadas
3. Mantenha seu repositório versionado com commits frequentes
4. Use .gitignore adequado para evitar rastrear arquivos sensíveis

## Skill para Claude Code: gemini-explore

A skill `gemini-explore` ensina o Claude Code a usar as ferramentas deste MCP de forma estruturada — explorando antes de implementar, sempre com aprovação do usuário.

### Instalação da Skill

1. Copie a pasta `skills/gemini-explore` para o diretório de skills do Claude Code:

**Windows:**
```bash
xcopy /E /I skills\gemini-explore "%USERPROFILE%\.claude\skills\gemini-explore"
```

**macOS/Linux:**
```bash
cp -r skills/gemini-explore ~/.claude/skills/gemini-explore
```

2. Reinicie Claude Code. A skill estará disponível automaticamente.

### O que a skill faz

Ao receber tarefas de análise ou implementação, o Claude Code seguirá o fluxo:

```
1. explore_with_gemini  →  analisa o código (sem modificar)
2. Apresenta plano      →  usuário aprova
3. execute_gemini_edits →  aplica as mudanças
```

A skill é acionada automaticamente ao usar frases como _"entenda o código"_, _"analise o fluxo"_, _"mapeie o impacto"_, ou qualquer tarefa não trivial que envolva múltiplos arquivos.

---

## Estrutura do Projeto

```
gemini-bridge/
├── README.md              # Este arquivo
├── .gitignore             # Configuração Git
├── go.mod                 # Definição do módulo Go
├── go.sum                 # Hash das dependências
├── main.go                # Código principal do servidor MCP
├── build.sh               # Script de build para Linux/macOS
├── build.bat              # Script de build para Windows
├── skills/
│   └── gemini-explore/
│       └── SKILL.md       # Skill para Claude Code
└── dist/                  # Binários compilados (não versionados)
    ├── gemini-bridge-windows-amd64.exe
    ├── gemini-bridge-linux-amd64
    ├── gemini-bridge-linux-arm64
    ├── gemini-bridge-darwin-amd64
    └── gemini-bridge-darwin-arm64
```

## Versionamento e Releases

O projeto usa **Git tags semver** (`v1.2.3`) para versionar os binários. A versão é embutida no binário via `ldflags` no momento do build.

### Publicar uma nova release

```bash
git tag v1.2.0
git push origin v1.2.0
```

O GitHub Actions (`.github/workflows/release.yml`) executa automaticamente:
1. Build para todas as plataformas com a versão embutida
2. Geração do arquivo `SHA256SUMS` com hash de cada binário
3. Criação da GitHub Release com os binários como assets

Os binários ficam disponíveis na aba **Releases** do repositório com o padrão de nome:
```
gemini-bridge-v1.2.0-windows-amd64.exe
gemini-bridge-v1.2.0-linux-amd64
gemini-bridge-v1.2.0-linux-arm64
gemini-bridge-v1.2.0-darwin-amd64
gemini-bridge-v1.2.0-darwin-arm64
SHA256SUMS
```

### Build local com versão

Os scripts `build.sh` e `build.bat` detectam automaticamente a tag atual via `git describe`:

```bash
bash build.sh    # gera dist/gemini-bridge-v1.2.0-linux-amd64 etc.
```

Em branches sem tag, a versão será `dev` ou algo como `v1.2.0-3-gabcdef`.

---

## Desenvolvimento

Para contribuir ou modificar o servidor:

1. Instale as dependências:
```bash
go mod tidy
```

2. Compile durante o desenvolvimento:
```bash
go build -o gemini-bridge .
```

3. Para debugging, você pode adicionar logs ao `main.go`

## Troubleshooting

**Erro: "gemini: command not found"**
- Verifique se o Gemini CLI está instalado: `which gemini` (Linux/macOS) ou `where gemini` (Windows)
- Certifique-se de que está no PATH do sistema

**Erro: "permission denied" (Linux/macOS)**
- Conceda permissão de execução: `chmod +x gemini-bridge`

**Erro: "authentication failed"**
- Autentique-se: `gcloud auth application-default login`
- Verifique suas credenciais: `gcloud auth list`

**Claude Code não reconhece o servidor**
- Verifique o caminho absoluto no settings.json
- Certifique-se de usar o caminho correto para seu SO (Windows: backslash escapado ou forward slash, macOS/Linux: forward slash)
- Reinicie Claude Code após configurar

## Licença

MIT License - veja LICENSE para detalhes

## Contribuindo

Sugestões, reportes de bugs e pull requests são bem-vindos!

---

**Desenvolvido como bridge para integrar o Gemini CLI com clientes MCP**
