# Building pi into a Standalone Binary

## Prerequisites

- **git** (to clone the repo)
- **Docker**, **Bun**, or **Node.js** depending on the build method below

## Build for Linux x86_64 (via Docker)

Everything runs inside Docker — no Node.js, npm, or Bun required on the host.

```bash
# Build the Docker image (handles everything: npm install, ts compile, bun compile)
docker build -t pi-builder .

# Extract the binary and runtime assets to ./pi-dist/ (ownership set to current user)
docker run --rm -v "$(pwd)/pi-dist:/out" pi-builder sh -c "cp -r /pi-dist/. /out/ && chown -R $(id -u):$(id -g) /out/"
```

Or using docker-compose:

```bash
docker compose run --rm extract
```

The binary is at `./pi-dist/pi`.

### Verify

```bash
file pi-dist/pi
# Output: pi: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), dynamically linked, ...

./pi-dist/pi --help
./pi-dist/pi --version
```

**Note:** Docker for macOS/Windows runs inside a Linux VM, so `docker build` always produces a **Linux** binary on those systems. For macOS/Windows native binaries, see the next section.

## Build for Linux ARM64 (via Docker, on an ARM64 host)

Same as above — the Dockerfile detects `aarch64` and sets the Bun target to `bun-linux-arm64`.

```bash
docker build -t pi-builder .
docker run --rm -v "$(pwd)/pi-dist:/out" pi-builder sh -c "cp -r /pi-dist/. /out/ && chown -R $(id -u):$(id -g) /out/"
```

Or using docker-compose:

```bash
docker compose run --rm extract
```

## Build for macOS (native, no Docker)

Install Bun, then build the TypeScript + compile the binary natively.

```bash
# Install Bun (only needed once)
curl -fsSL https://bun.sh/install | bash
source ~/.bashrc

# Install dependencies
npm ci --ignore-scripts

# Build all packages
npm run build

# Compile standalone binary (detects darwin-arm64 or darwin-x64 automatically)
cd packages/coding-agent && bun build --compile \
  ./dist/bun/cli.js \
  ./src/utils/image-resize-worker.ts \
  --outfile dist/pi

# Verify
./dist/pi --help
```

## Build for Windows (native, no Docker)

Same as macOS, but run inside a Windows terminal (PowerShell or cmd):

```powershell
# Install dependencies
npm ci --ignore-scripts

# Build all packages
npm run build

# Compile standalone binary (detects windows-x64 or windows-arm64 automatically)
cd packages/coding-agent
bun build --compile .\dist\bun\cli.js .\src\utils\image-resize-worker.ts --outfile dist\pi.exe
```

## Distributed Contents

After a successful build, the output directory contains:

```
pi-dist/            (Docker for Linux)
  pi                   — standalone executable (bundles Bun runtime + all JS)
  package.json         — metadata
  README.md            — docs
  CHANGELOG.md         — changelog
  theme/               — TUI theme JSONs
  assets/              — PNGs for TUI
  export-html/         — session export templates
  docs/                — documentation
  examples/            — example configs
  photon_rs_bg.wasm    — image processing WASM
```

Users just need:

```bash
chmod +x pi
./pi
```

No Node.js, npm, or Bun needed on the target machine.

## Clean

```bash
# Docker build artifacts
rm -rf pi-dist && docker rmi pi-builder