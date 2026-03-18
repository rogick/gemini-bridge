---
name: gemini-explore
description: Use when precisar explorar multiplos arquivos do codebase antes de planejar uma implementacao, mapear impacto de mudancas, ou analisar dependencias entre classes. Triggers: "entenda o codigo", "o que precisa mudar", "analise o fluxo", "mapeie o impacto", qualquer tarefa de implementacao nao trivial.
---

# Gemini Explore: Analise Exploratoria com Janela de Contexto Estendida

## Overview

O MCP `explore_with_gemini` permite analisar grandes volumes de codigo simultaneamente (1M tokens) sem consumir o contexto da conversa principal. Use **antes de planejar** qualquer implementacao que envolva mais de 2-3 arquivos.

## Quando Usar

- Antes de planejar implementacao que toca multiplas classes
- Para mapear impacto de mudancas (quais arquivos precisam ser alterados)
- Para entender um fluxo complexo lendo varios arquivos de uma vez
- Para pedir ao Gemini que **gere o proprio plano de implementacao**

**Nao usar para:** edicoes simples em 1 arquivo, busca de texto (use Grep), leitura pontual (use Read).

## Sintaxe de Referencia de Arquivos

```
@caminho/relativo/ao/projeto/Arquivo.java
```

Caminhos sao relativos a raiz do projeto (ex: `D:\projetos\gemini-mcp-go`).

## Padroes de Prompt

### 1. Analise de Fluxo
```
explore_with_gemini("
  Analise os arquivos abaixo e explique o fluxo de [FUNCIONALIDADE]:
  @pacote/ClasseA.java
  @pacote/ClasseB.java
")
```

### 2. Mapa de Impacto (antes de alterar algo)
```
explore_with_gemini("
  Quero [MUDANCA]. Analise os arquivos abaixo e liste:
  1. Todos os arquivos que precisam ser alterados
  2. O que muda em cada um
  @ClasseAfetada.java
  @Repositorio.java
")
```

### 3. Geracao de Plano de Implementacao
```
explore_with_gemini("
  Preciso implementar [FEATURE]. Use os arquivos abaixo como referencia e retorne:
  1. Lista de arquivos a criar/modificar
  2. Estrutura sugerida de cada arquivo
  3. Dependencias entre eles
  @ArquivoDeReferencia.java
  @InterfaceBase.java
")
```

## Fluxo Obrigatorio: Explorar → Planejar → Executar

```
1. explore_with_gemini(arquivos relevantes)
        ↓
2. Apresentar plano ao usuario para aprovacao
        ↓
3. Implementar (eu) ou execute_gemini_edits(Gemini)
```

**Nunca pule a etapa 2.** O usuario precisa aprovar o plano antes de qualquer edicao.

## Regras de Uso

- **Sempre use `@` para referenciar arquivos** — nao copie conteudo no prompt
- **Peca o plano de implementacao diretamente** no prompt exploratório quando a tarefa for clara
- **Use caminhos relativos** a raiz do projeto, nunca absolutos

## Quick Reference

| Situacao | Prompt-chave |
|---|---|
| Entender um fluxo | "explique o fluxo de X analisando os arquivos" |
| Antes de adicionar campo | "liste todos os lugares que precisam mudar" |
| Criar novo specialist/componente | "use os arquivos como referencia e gere o plano" |

## Erros Comuns

- **Caminho absoluto no @**: o `@` nao aceita `D:\projetos\...` — use sempre relativo
- **Analisar sem referenciar arquivos**: prompt sem `@` usa apenas o conhecimento do modelo, nao o codigo real
- **Pular aprovacao do plano**: o Gemini pode sugerir abordagens diferentes das esperadas — sempre revisar antes de executar
