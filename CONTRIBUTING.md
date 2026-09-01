# Contributing

This repository supplies the curated plugin marketplace for BlokeBot. Each plugin owns its package
and marketplace data in `plugins/<plugin-id>/plugin.toml`.

## Plugin directory

- Put the plugin in `plugins/<plugin-id>/`.
- Make the directory name equal to the plugin ID.
- Use Lua 5.4 for each BlokeBot entry point.
- Declare every package file, host module, setting, feature, handler, page, automation, and migration.
- Declare each supported runtime target.
- Use a semantic version and a mutable Git tag.
- Do not use a commit SHA as the plugin identity.

## Local checks

Install the author tool from the compatible BlokeBot release. Run these commands from the repository
root:

```console
blokebot-plugin generate plugins/<plugin-id>
blokebot-plugin validate plugins/<plugin-id>
blokebot-plugin test plugins/<plugin-id>
```

`generate` updates the marked SDK files. `validate` checks every supported target. `test` runs the
scenarios in `tests.toml` for the current target.

## Pull request

Include this information in the pull request:

- The purpose of the plugin.
- The declared version and Git tag.
- The supported runtime targets.
- The settings and protected secrets that an administrator must supply.
- The host modules and external services that the plugin uses.
- Each native, .NET, WebAssembly, browser, or media payload.
- The result of `generate`, `validate`, and `test`.

Add a test scenario for each published handler path. Commit the generated SDK files with the plugin.

Do not submit a credential, token, private endpoint, or production data. The repository and plugin
package are public.

## Review

Review covers the manifest, package files, supported targets, runtime access, and test scenarios.
BlokeBot validates the package again before installation.

A curated plugin is fully trusted. It has the file, process, and network access of the BlokeBot
service account. The plugin worker is not a security sandbox.

Use the [plugin guide](https://www.blokebot.com/plugin-development) for the project format and API.
Use the [trusted plugin contract](https://github.com/alsi-lawr/BlokeBot/blob/master/docs/trusted-plugin-contract.md)
for the complete security and lifecycle rules.
