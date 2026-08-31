# Community link queue

This is the BlokeBot v1 reference plugin. It is an executable demonstration package, not a claim
that a community link queue is a required BlokeBot product feature.

The package demonstrates:

- two independently enabled channel features;
- generated installation and channel settings, including a protected secret;
- a `!link <https-url>` command and typed event callbacks;
- private SQLite migration and queue operations;
- generated UI document pages and a contained embedded page bridge;
- typed actions, recurring schedules, bounded HTTP, and chat output;
- a plugin automation source, action, and automatically created flow; and
- deterministic worker-fault and update-failure harness probes.

Run the author tooling from the BlokeBot 0.13 source tree:

```console
blokebot-plugin generate plugins/community.link-queue
blokebot-plugin validate plugins/community.link-queue
blokebot-plugin test plugins/community.link-queue
```

Each Lua module imports the generated v1 facade with `local blokebot = require("blokebot")`.
`.luarc.json` loads the generated SDK and plugin-specific settings, automation, and handler types.

The BlokeBot source tree also provides a deliberately invoked lifecycle composition smoke. Build
its Release PluginHarness and Core.Tests outputs first, then pass this exact package directory:

```console
python packaging/smoke/reference_plugin_smoke.py \
  --package /path/to/blokebot-plugins/plugins/community.link-queue
```

The command fails if the package layout, manifest, harness, worker, or focused lifecycle test output
is missing. Its HTTP and Twitch boundaries use deterministic local adapters; it makes no provider
calls. The same command is intended for native, container-build, and Nix check environments by
mounting or otherwise supplying the exact local package path.

The package reads its current host and feature identity from the admitted invocation context. Queue
rows use that host identity as their partition key. The metadata endpoint and protected token come
from installation settings, and the recurring interval comes from the current channel feature
settings. Failed or absent metadata enrichment leaves the raw HTTPS link usable.
