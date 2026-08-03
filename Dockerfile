# Stage 1: Build TypeScript source to JS
FROM node:22-slim AS builder

WORKDIR /workspace

# Copy package manifests
COPY package.json package-lock.json .npmrc tsconfig.base.json tsconfig.json ./
COPY packages/ai/package.json packages/ai/tsconfig.build.json packages/ai/
COPY packages/tui/package.json packages/tui/tsconfig.build.json packages/tui/
COPY packages/agent/package.json packages/agent/tsconfig.build.json packages/agent/
COPY packages/coding-agent/package.json packages/coding-agent/tsconfig.build.json packages/coding-agent/
COPY packages/orchestrator/package.json packages/orchestrator/tsconfig.build.json packages/orchestrator/

# Install dependencies (no lifecycle scripts for security)
RUN npm ci --ignore-scripts

# Copy source code
COPY packages/ai/src packages/ai/src
COPY packages/ai/scripts packages/ai/scripts
COPY packages/tui/src packages/tui/src
COPY packages/agent/src packages/agent/src
COPY packages/coding-agent/src packages/coding-agent/src
COPY packages/orchestrator/src packages/orchestrator/src

# Copy TUI native modules
COPY packages/tui/native packages/tui/native

# Build all packages in dependency order (orchestrator requires coding-agent dist, but is not needed for the binary)
RUN cd packages/tui && npm run build
RUN cd packages/ai && npm run build
RUN cd packages/agent && npm run build
RUN cd packages/coding-agent && npm run build

# Copy coding-agent assets (theme JSONs, PNGs, HTML templates)
COPY packages/coding-agent/src/modes/interactive/theme/*.json packages/coding-agent/dist/modes/interactive/theme/
COPY packages/coding-agent/src/modes/interactive/assets/*.png packages/coding-agent/dist/modes/interactive/assets/
COPY packages/coding-agent/src/core/export-html/template.* packages/coding-agent/dist/core/export-html/
COPY packages/coding-agent/src/core/export-html/vendor/*.js packages/coding-agent/dist/core/export-html/vendor/

# Make CLI executables executable
RUN chmod +x packages/coding-agent/dist/cli.js packages/coding-agent/dist/rpc-entry.js

# Copy docs and examples
COPY packages/coding-agent/docs packages/coding-agent/docs
COPY packages/coding-agent/examples packages/coding-agent/examples


# Stage 2: Compile standalone Bun binary (Linux only — Docker runs in a Linux VM)
FROM oven/bun:1 AS binary-builder

WORKDIR /workspace

# Detect CPU architecture for the Bun target. Docker on macOS runs containers
# inside a Linux VM, so the container always sees linux/{amd64,arm64} regardless
# of the host OS. macOS/Windows binaries must be built natively on those systems.
RUN ARCH="$(uname -m)"; \
    case "$ARCH" in \
        x86_64|amd64) echo "bun-linux-x64" > /tmp/bun-target.txt ;; \
        aarch64|arm64) echo "bun-linux-arm64" > /tmp/bun-target.txt ;; \
        *) echo "Unsupported architecture: $ARCH"; exit 1 ;; \
    esac

# Copy built JS from stage 1
COPY --from=builder /workspace/node_modules ./node_modules
COPY --from=builder /workspace/packages ./packages

# Copy WASM for photon image processing
COPY --from=builder /workspace/node_modules/@silvia-odwyer/photon-node/photon_rs_bg.wasm ./packages/coding-agent/dist/

# Copy native clipboard modules from node_modules
RUN mkdir -p ./packages/coding-agent/node_modules/@mariozechner && \
    cp -r ./node_modules/@mariozechner/clipboard* ./packages/coding-agent/node_modules/@mariozechner/ 2>/dev/null || true

# Compile the standalone binary for the detected target
RUN cd packages/coding-agent && \
    BUN_TARGET=$(cat /tmp/bun-target.txt) && \
    echo "Building for target: $BUN_TARGET" && \
    bun build --compile --target="$BUN_TARGET" \
    ./dist/bun/cli.js \
    ./src/utils/image-resize-worker.ts \
    --outfile dist/pi

# Copy assets needed at runtime next to the binary
RUN mkdir -p /pi-dist/theme /pi-dist/assets /pi-dist/export-html/vendor && \
    cp packages/coding-agent/dist/modes/interactive/theme/*.json /pi-dist/theme/ && \
    cp packages/coding-agent/dist/modes/interactive/assets/*.png /pi-dist/assets/ && \
    cp packages/coding-agent/dist/core/export-html/template.html /pi-dist/export-html/ && \
    cp packages/coding-agent/dist/core/export-html/template.css /pi-dist/export-html/ && \
    cp packages/coding-agent/dist/core/export-html/template.js /pi-dist/export-html/ && \
    cp packages/coding-agent/dist/core/export-html/vendor/*.js /pi-dist/export-html/vendor/ && \
    cp packages/coding-agent/package.json /pi-dist/ && \
    cp packages/coding-agent/dist/pi /pi-dist/ && \
    cp packages/coding-agent/README.md /pi-dist/ 2>/dev/null || true && \
    cp packages/coding-agent/CHANGELOG.md /pi-dist/ 2>/dev/null || true && \
    cp node_modules/@silvia-odwyer/photon-node/photon_rs_bg.wasm /pi-dist/ && \
    cp -r packages/coding-agent/docs /pi-dist/ && \
    cp -r packages/coding-agent/examples /pi-dist/

# Output stage — just the binary + its runtime assets
FROM alpine:3.20 AS output

COPY --from=binary-builder /pi-dist /pi-dist
