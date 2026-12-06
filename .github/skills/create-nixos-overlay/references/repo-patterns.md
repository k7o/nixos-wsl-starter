# Repository Overlay Patterns

Current repository conventions:

- Each overlay lives in `overlays/<name>/`.
- Each overlay directory currently contains `package.nix` and `versions.json`.
- `overlays/registry.json` is the source of truth for overlay attributes, directories, and updater metadata.
- `flake.nix` derives the custom overlay list from `overlays/registry.json`.
- `Justfile` routes updates through `scripts/update-overlay.sh`, which reads `overlays/registry.json`.

Existing examples:

- `copilot` packages an npm tarball and wraps a Node entry point.
- `flux9s` packages a release tarball and uses `autoPatchelfHook` plus runtime libraries.
- `azure-workload-identity` packages a release tarball with a direct binary install.
- `herdr-core` packages a release tarball from a self-hosted release server; `scripts/update-overlay.sh`'s `release-manifest` updater reads the server's `latest.json` and checks the published checksum.

Interpretation guidance:

- Match the nearest existing example instead of inventing a new packaging style.
- Keep naming consistent across `directory`, `attribute`, and the selector passed to `just update-overlay <name>`.
- npm-based CLIs must export a writable `NPM_CONFIG_PREFIX`, `npm_config_prefix`, and `NPM_CONFIG_CACHE` in their wrapper so npm never attempts a global install into `/nix/store/.../lib`.
- Prefer a minimal derivation and minimal manifest metadata; only extend `scripts/update-overlay.sh` when the upstream artifact requires it.