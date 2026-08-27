# BlokeBot plugins

This public repository is the curated plugin marketplace for
[BlokeBot](https://github.com/alsi-lawr/BlokeBot).

Each plugin owns its marketplace and runtime declaration in
`plugins/<plugin-id>/plugin.toml`. There is no separate catalogue or generated index. BlokeBot
enumerates this fixed layout, validates every manifest, and transactionally derives its local
searchable marketplace snapshot.

## Repository rules

- The plugin directory name must exactly match the manifest's stable plugin ID.
- Each release uses the version and mutable Git tag declared in `plugin.toml`.
- Manifests do not accept or store commit SHA identity.
- Marketplace media URLs must use HTTPS.
- A reviewed plugin package can contain any declared payload type, including native, .NET and
  WebAssembly files. Lua remains the only BlokeBot-managed plugin entry point.
- Each manifest declares its supported release targets. A package cannot contain unsafe links,
  undeclared files, path or case collisions, or paths outside its package directory.
- BlokeBot validates compatibility and package contents before it activates a plugin.
- Plugins are fully trusted. They run with the BlokeBot account's file, process, and network access.
