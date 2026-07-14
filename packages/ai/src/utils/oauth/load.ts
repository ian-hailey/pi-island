/**
 * OAuth loader stubs for offline mode.
 *
 * All network-based OAuth implementations have been removed.
 * This module provides a stub loader for local-only mode.
 */

import type { OAuthAuth } from "../../auth/types.ts";

class OAuthUnavailableError extends Error {
	name = "OAuthUnavailableError";
	constructor() {
		super("OAuth authentication is not available in offline mode");
	}
}

const stubOAuth: OAuthAuth = {
	name: "OpenAI (local)",
	login: async () => {
		throw new OAuthUnavailableError();
	},
	refresh: async () => {
		throw new OAuthUnavailableError();
	},
	toAuth: async () => {
		throw new OAuthUnavailableError();
	},
};

export async function fakeOAuthLoader(): Promise<OAuthAuth> {
	return stubOAuth;
}