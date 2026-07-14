# Offline / Local-Only Migration

## What Changed

Pi has been stripped of all network-dependent features except for OpenAI-compatible HTTP calls to local inference engines (vllm, ollama, llama.cpp, etc.). This is a full implementation of the plan in `packages/ai/docs/offline-proposal.md`.

## Why

- **Data privacy**: no data leaves the machine except to the local inference engine
- **Air-gapped / offline environments**: fully functional without any internet connectivity
- **Simplified build**: removes 7 npm packages and ~140 source files
- **No account management**: no API keys (other than the local inference key), OAuth tokens, or credential storage

## Files Removed (by category)

### 1. Non-OpenAI Provider API Implementations (10 files)

These made direct HTTP calls to external model providers:

- `packages/ai/src/api/anthropic-messages.ts` — `api.anthropic.com`
- `packages/ai/src/api/azure-openai-responses.ts` — `{resource}.openai.azure.com`
- `packages/ai/src/api/bedrock-converse-stream.ts` — `bedrock-runtime.{region}.amazonaws.com`
- `packages/ai/src/api/cloudflare.ts` — `api.cloudflare.com`
- `packages/ai/src/api/google-generative-ai.ts` — `generativelanguage.googleapis.com`
- `packages/ai/src/api/google-vertex.ts` — `{region}-aiplatform.googleapis.com`
- `packages/ai/src/api/mistral-conversations.ts` — `api.mistral.ai`
- `packages/ai/src/api/openai-codex-responses.ts` — `chatgpt.com/backend-api`
- `packages/ai/src/api/openrouter-images.ts` — `openrouter.ai`
- `packages/ai/src/api/pi-messages.ts` — `{gateway}/messages`

Kept: `openai-completions.ts`, `openai-responses.ts`, `openai-codex-responses.ts` — these speak the OpenAI-compatible protocol used by local engines.

### 2. Non-OpenAI Provider Registrations (76 files)

~38 provider `.ts` files and their companion `.models.ts` files. Each registered a provider with a hardcoded `baseUrl` pointing to an external API. All removed:

`anthropic`, `google`, `google-vertex`, `amazon-bedrock`, `mistral`, `groq`, `together`, `fireworks`, `deepseek`, `xai`, `huggingface`, `openrouter`, `minimax`, `minimax-cn`, `xiaomi`, `xiaomi-token-plan` (3 regions), `moonshotai`, `moonshotai-cn`, `cerebras`, `cloudflare-workers-ai`, `cloudflare-ai-gateway`, `kimi-coding`, `zai`, `zai-coding-cn`, `nvidia`, `opencode`, `opencode-go`, `github-copilot`, `vercel-ai-gateway`, `ant-ling`, `azure-openai-responses`

Kept: `openai.ts` + `openai.models.ts` (protocol driver for local vllm), `openai-codex.ts` + `openai-codex.models.ts`, `faux.ts` (test/mock, no network).

### 3. OAuth Flows (5 files)

All OAuth modules made HTTP calls to identity providers and started local callback HTTP servers:

- `packages/ai/src/utils/oauth/radius.ts` — `radius.pi.dev`
- `packages/ai/src/utils/oauth/anthropic.ts` — Anthropic OAuth
- `packages/ai/src/utils/oauth/github-copilot.ts` — GitHub Copilot OAuth + model listing
- `packages/ai/src/utils/oauth/openai-codex.ts` — Codex OAuth token exchange
- `packages/ai/src/utils/oauth/device-code.ts` — polling pattern

Kept: `types.ts`, `oauth-page.ts`, `pkce.ts` (crypto only, no network), `index.ts` (pruned), `load.ts` (pruned).

### 4. Calling Home / Telemetry (1 file)

- `packages/coding-agent/src/utils/version-check.ts` — checked `pi.dev/api/latest-version`

Removed. Version check and install telemetry (`interactive-mode.ts`) both gutted of network calls.

### 5. Radius Orchestrator Network Code (1 file)

- `packages/orchestrator/src/radius.ts` — machine registration and heartbeats to `radius.pi.dev`

Removed. `serve.ts` and `supervisor.ts` pruned of radius startup.

### 6. Tool Auto-Download (functions removed from 1 file)

- `packages/coding-agent/src/utils/tools-manager.ts` — downloaded fd/rg from `api.github.com`

Download functions removed. Local PATH lookup kept — tools must be installed via your system package manager.

### 7. Proxy Stream Module (1 file)

- `packages/agent/src/proxy.ts` — proxied LLM calls through a remote server

Removed. `index.ts` pruned of proxy export.

### 8. Bedrock Native Support (3 files)

- `packages/ai/bedrock-provider.d.ts`
- `packages/ai/bedrock-provider.js`
- `packages/ai/src/bedrock-provider.ts`

Removed. `bun/register-bedrock.ts` pruned.

### 9. Unused npm Dependencies

Removed from `packages/ai/package.json`:

- `@anthropic-ai/sdk`
- `@aws-sdk/client-bedrock-runtime`
- `@google/genai`
- `@mistralai/mistralai`
- `@smithy/node-http-handler`
- `http-proxy-agent`
- `https-proxy-agent`

## Files Modified (20 files)

These were updated to remove imports, references, or conditional logic for the deleted modules:

| File | Change |
|---|---|
| `packages/ai/src/index.ts` | Removed 30+ provider exports |
| `packages/ai/src/providers/all.ts` | Stripped to only `openai`, `openai-codex`, `faux` |
| `packages/ai/src/compat.ts` | Removed non-OpenAI compat paths |
| `packages/ai/src/env-api-keys.ts` | Stripped to only `OPENAI_API_KEY` |
| `packages/ai/src/legacy-api-aliases.ts` | Removed non-OpenAI aliases |
| `packages/ai/src/types.ts` | Removed non-OpenAI type references |
| `packages/ai/src/api/github-copilot-headers.ts` | Pruned |
| `packages/ai/src/api/openai-completions.ts` | Minor cleanup |
| `packages/ai/src/api/openai-responses.ts` | Minor cleanup |
| `packages/ai/src/utils/node-http-proxy.ts` | Removed provider proxy logic |
| `packages/ai/src/utils/oauth/index.ts` | Pruned |
| `packages/ai/src/utils/oauth/load.ts` | Pruned |
| `packages/ai/src/providers/images/register-builtins.ts` | Pruned |
| `packages/ai/src/providers/openai-codex.ts` | Pruned |
| `packages/ai/scripts/generate-models.ts` | Stripped non-OpenAI model generation |
| `packages/ai/package.json` | Removed 7 deps |
| `packages/agent/src/index.ts` | Removed proxy export |
| `packages/coding-agent/src/bun/register-bedrock.ts` | Pruned |
| `packages/coding-agent/src/core/model-resolver.ts` | Pruned |
| `packages/coding-agent/src/core/radius.ts` | Pruned |
| `packages/coding-agent/src/modes/interactive/interactive-mode.ts` | Removed telemetry |
| `packages/coding-agent/src/package-manager-cli.ts` | Pruned |
| `packages/coding-agent/src/utils/tools-manager.ts` | Removed download functions |
| `packages/coding-agent/src/cli/args.ts` | Default provider `vllm`, examples use `Qwen-3.6-27b` |
| `packages/orchestrator/src/serve.ts` | Removed radius startup |
| `packages/orchestrator/src/supervisor.ts` | Removed radius startup |

## What No Longer Works

- Using Claude, Gemini, Bedrock, Mistral, Groq, or any other non-OpenAI model
- Radius gateway login and dynamic model catalogs
- OAuth-based sign-in for any provider
- Automatic version update notifications
- Install telemetry to pi.dev
- Auto-download of fd/ripgrep from GitHub
- Session sharing links pointing to pi.dev
- Remote proxy streaming through a server

## What Still Works

- OpenAI-compatible local inference (vllm, ollama, llama.cpp, etc.)
- All TUI, agent, and tooling features
- Session management, extensions, skills, themes
- Custom `models.json` configuration for local endpoints
- Print mode, interactive mode, RPC mode
- Print/session export to HTML

## Configuration

Pi now targets local inference by default. Configure your local engine in `~/.pi/agent/models.json`:

```json
{
  "providers": {
    "vllm": {
      "baseUrl": "http://192.168.1.10:4000/v1",
      "api": "openai-completions",
      "apiKey": "sk-...",
      "compat": {
        "supportsDeveloperRole": false,
        "supportsReasoningEffort": true
      },
      "models": [
        {
          "id": "Qwen-3.6-27b",
          "contextWindow": 220000,
          "reasoning": true
        }
      ]
    }
  }
}
```

The only environment variable needed is `OPENAI_API_KEY` (or omit it for local engines that don't require one).