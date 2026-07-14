// Stub - http-proxy-agent/https-proxy-agent were removed in offline mode.
// This module is still imported by openai-codex-responses.ts for runtime proxy
// resolution. Keep as a noop since proxy support was removed.

export function resolveHttpProxyUrlForTarget(_targetUrl: string, _env?: Record<string, string>): URL | null {
	return null;
}