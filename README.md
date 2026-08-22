# BlokeBot plugins

This public repository is the curated plugin catalogue for
[BlokeBot](https://github.com/alsi-lawr/BlokeBot).

The catalogue is in [`catalog.json`](catalog.json). Its format is defined by
[`catalog.schema.json`](catalog.schema.json).

## Catalogue rules

- Each release uses a declared version and one mutable Git tag.
- The catalogue does not accept or store commit SHA references.
- Plugin source repositories and catalogue media must use HTTPS.
- A reviewed plugin package can contain any declared payload type, including native, .NET and
  WebAssembly files. Lua remains the only BlokeBot-managed plugin entry point.
- Each catalogue entry declares its supported release targets. A package cannot contain unsafe
  links, undeclared files, path or case collisions, or paths outside its package directory.
- BlokeBot validates compatibility and package contents before it activates a plugin.
- Plugins are fully trusted. They run with the BlokeBot account's file, process, and network access.

The catalogue starts empty. Plugin entries will be added after the v0.13 host contract and reference
plugin pass review.
