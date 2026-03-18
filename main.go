package main

import (
	"context"
	"os/exec"

	"github.com/mark3labs/mcp-go/mcp"
	"github.com/mark3labs/mcp-go/server"
)

var version = "dev"

func main() {
	s := server.NewMCPServer("Gemini Bridge", version, server.WithToolCapabilities(false))

	// Ferramenta 1: Apenas Leitura (Sem risco)
	exploreTool := mcp.NewTool("explore_with_gemini",
		mcp.WithDescription("Use para ler e analisar o código sem modificá-lo. O Gemini será usado em modo de planejamento."),
		mcp.WithString("prompt", mcp.Required(), mcp.Description("O prompt para o Gemini, podendo incluir arquivos com @")),
	)
	s.AddTool(exploreTool, func(ctx context.Context, req mcp.CallToolRequest) (*mcp.CallToolResult, error) {
		prompt, _ := req.RequireString("prompt")
		
		// --approval-mode=plan garante que NENHUM arquivo será tocado
		cmd := exec.CommandContext(ctx, "gemini", "--approval-mode=plan", "-p", prompt)
		out, err := cmd.CombinedOutput()
		if err!= nil {
			return mcp.NewToolResultError(err.Error()), nil
		}
		return mcp.NewToolResultText(string(out)), nil
	})

	// Ferramenta 2: Edição de Código
	editTool := mcp.NewTool("execute_gemini_edits",
		mcp.WithDescription("Use esta ferramenta APÓS aprovar um plano com o usuário para que o Gemini escreva e edite os arquivos."),
		mcp.WithString("prompt", mcp.Required(), mcp.Description("Instruções de edição para o Gemini")),
	)
	s.AddTool(editTool, func(ctx context.Context, req mcp.CallToolRequest) (*mcp.CallToolResult, error) {
		prompt, _ := req.RequireString("prompt")
		
		// --approval-mode=auto_edit permite escrever em arquivos de código, mas pausa/bloqueia comandos shell
		cmd := exec.CommandContext(ctx, "gemini", "--approval-mode=auto_edit", "-p", prompt)
		out, err := cmd.CombinedOutput()
		if err!= nil {
			return mcp.NewToolResultError(err.Error()), nil
		}
		return mcp.NewToolResultText(string(out)), nil
	})

	// Inicia o servidor no formato de comunicação padrão do protocolo MCP
	server.ServeStdio(s)
}