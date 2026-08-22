# BlokeBot plugins

This public repository is the curated plugin catalogue for
[BlokeBot](https://github.com/alsi-lawr/BlokeBot).

The catalogue is in [`catalog.json`](catalog.json). Its format is defined by
[`catalog.schema.json`](catalog.schema.json).

## Catalogue rules

- Each release uses a declared version and one mutable Git tag.
- The catalogue does not accept or store commit SHA references.
- Plugin source repositories and catalogue media must use HTTPS.
- A plugin package can contain its manifest, Lua source and modules, and declared browser or media
  assets.
- A plugin package cannot contain native binaries, .NET assemblies, LuaRocks dependencies, unsafe
  links, undeclared files, or paths outside its package directory.
- BlokeBot validates compatibility and package contents before it activates a plugin.
- Plugins are fully trusted. They run with the BlokeBot account's file, process, and network access.

The catalogue starts empty. Plugin entries will be added after the v0.13 host contract and reference
plugin pass review.
