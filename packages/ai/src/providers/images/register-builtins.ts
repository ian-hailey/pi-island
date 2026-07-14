import { registerImagesApiProvider } from "../../images-api-registry.ts";

export function registerBuiltInImagesApiProviders(): void {
	// No built-in image providers in offline mode (openrouter-images removed)
	return;
}

registerBuiltInImagesApiProviders();