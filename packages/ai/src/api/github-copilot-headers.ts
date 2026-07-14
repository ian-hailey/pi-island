// Stub - GitHub Copilot provider was removed in offline mode.
// These functions are still imported by openai-completions.ts and openai-responses.ts.

import type { Context } from "../types.ts";

export function buildCopilotDynamicHeaders(
	_model: { baseUrl?: string; provider?: string },
	_context: Context,
	_options?: { sessionId?: string },
): Record<string, string> {
	return {};
}

export function hasCopilotVisionInput(_context: Context): boolean {
	return false;
}