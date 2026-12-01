# Statusline personalizada para o Claude Code

Uma linha no rodapé do terminal com o que importa durante a sessão: modelo, pasta, branch, worktree, tokens e os limites de uso com semáforo.

![Preview da statusline](preview.png)

```
[Sonnet 5.5] 📁 fluentforge 🔀 develop 🌿 meu-worktree | ctx 46% | 🪙 1.5M tokens | 5h 🟡 72% | 7d 🟢 55%
```

| Trecho | O que mostra |
|---|---|
| `[Sonnet 5.5]` | modelo em uso |
| `📁` | pasta atual |
| `🔀` | branch do git (ou hash curto, se a cabeça estiver solta) |
| `🌿` | worktree do git, só quando existe |
| `ctx` | % da janela de contexto usada |
| `🪙` | total de tokens da sessão (entrada + saída) |
| `5h` | limite da janela de 5 horas |
| `7d` | limite semanal |

Cores dos limites: 🟢 abaixo de 70%, 🟡 de 70% a 84%, 🔴 a partir de 85%.

## Requisitos

- Claude Code instalado.
- `jq` (lê o JSON que o Claude Code envia ao script).
- `git` (para branch e worktree).
- Terminal com suporte a emoji e cores ANSI.
- Os limites `5h` e `7d` só aparecem para assinantes Pro, Max ou Ultra, depois da primeira resposta da sessão. Com API key, a linha mostra só o resto.

Instalar o `jq`:

```bash
# Debian/Ubuntu/WSL
sudo apt install -y jq
# macOS
brew install jq
```

## Instalação

1. Copie o script e torne-o executável:

```bash
mkdir -p ~/.claude
cp statusline.sh ~/.claude/statusline.sh
chmod +x ~/.claude/statusline.sh
```

2. Abra `~/.claude/settings.json` e adicione o bloco `statusLine` (mantenha o resto do arquivo):

```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/statusline.sh",
    "refreshInterval": 5
  }
}
```

Se o Claude Code não expandir o `~` no seu sistema, use o caminho completo, por exemplo `/home/seu-usuario/.claude/statusline.sh`.

3. Reinicie a sessão do Claude Code.

`refreshInterval` (em segundos) faz a linha atualizar mesmo com a sessão parada. Sem ele, ela só roda quando acontece algo na conversa, como uma resposta nova ou um `/compact`. A documentação não informa a versão mínima dessa opção; se ela não surtir efeito, confira `claude --version`.

## Testar sem abrir o Claude Code

```bash
echo '{"model":{"display_name":"Sonnet 5.5"},"workspace":{"current_dir":"'$PWD'"},"context_window":{"used_percentage":42,"total_input_tokens":1200000,"total_output_tokens":30000},"rate_limits":{"five_hour":{"used_percentage":72},"seven_day":{"used_percentage":90}}}' | ~/.claude/statusline.sh
```

Deve imprimir a linha com o 5h em amarelo e o 7d em vermelho.

## Como funciona

O Claude Code envia um JSON para o `stdin` do script a cada atualização, e o que o script imprimir vira a statusline. Não usa SDK, API nem gasta tokens. Os campos lidos:

| Campo | Uso |
|---|---|
| `model.display_name` | modelo |
| `workspace.current_dir` | pasta e branch |
| `context_window.used_percentage` | `ctx` |
| `context_window.total_input_tokens` e `total_output_tokens` | `🪙` |
| `rate_limits.five_hour.used_percentage` | `5h` |
| `rate_limits.seven_day.used_percentage` | `7d` |
| `workspace.git_worktree` ou `worktree.name` | `🌿` (se não vier, o script detecta pelo git) |

## Personalizar

- **Faixas de cor:** altere `85` e `70` na função `icon()` do script.
- **Remover um item:** apague a linha `OUT="$OUT ..."` correspondente.
- **Menos ou mais atualizações:** mude `refreshInterval`.
- **Sem emoji:** troque os ícones por texto no script.

## Problemas comuns

| Sintoma | Causa provável |
|---|---|
| Nada aparece | script sem `chmod +x`, caminho errado no `settings.json` ou sessão não reiniciada |
| `jq: command not found` | `jq` não instalado |
| Sem `5h` e `7d` | conta com API key, ou ainda sem resposta na sessão |
| Percentuais parados | falta `refreshInterval`, ou o dado só muda quando chega resposta da API |
| `🔀` não aparece | a pasta não é um repositório git |
| Emojis quebrados | fonte ou terminal sem suporte a emoji |
