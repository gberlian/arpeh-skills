---
name: bgrun
description: Manage local Bun services and other background processes with bgrun. Use for named process lifecycle, logs, watch mode, the local dashboard, or the Bun process-management SDK.
---

# bgrun

Verified with [`bgrun` 4.2.0](https://www.npmjs.com/package/bgrun/v/4.2.0). Use Bun 1.4.2 or newer, as declared by the package. Use the CLI for development services; use the SDK when a Bun application needs to manage processes itself.

On macOS, the 4.2.0 managed launch check can fail even for a working command: it expects Linux-style process metadata. Use a Linux environment for this version’s named background examples. For a foreground command on macOS, use `bunx bgrun@4.2.0 inline -- bun run dev`; don’t disable ownership checks to force a managed launch.

## Start and inspect a service

Use a unique name and the service's working directory. Running from that directory lets you omit `--directory`.

```bash
bunx bgrun@4.2.0 --name demo-api --command 'bun run server.ts' --no-config
bunx bgrun@4.2.0 --json
bunx bgrun@4.2.0 demo-api --logs --lines 30
bunx bgrun@4.2.0 --stop demo-api
bunx bgrun@4.2.0 --restart demo-api
bunx bgrun@4.2.0 --delete demo-api
```

- Use `--config path/to/config.toml` to load a specific configuration. Otherwise a `.config.toml` in the working directory is loaded unless you pass `--no-config`. TOML `[server]` with `port = 3000` becomes `SERVER_PORT=3000`; adapt names to what the app reads. Do not commit secrets there.
- Add `--watch` for development restarts after edits. For a foreground run with configuration loaded but no managed registration, use `bunx bgrun@4.2.0 inline -- bun run dev`.
- Use `--dashboard` for the local control plane and read the printed URL. Keep it private: the dashboard can start and stop commands. Confirm readiness by requesting the service's health endpoint; a live process or detected port is not proof of readiness.
- Avoid force-restart or bulk deletion as a first troubleshooting step. Read the process details and logs, check which process owns a conflicting port, and target only the service you manage.

## Manage processes from Bun

Install with `bun add bgrun@4.2.0`. Prefer an explicit store for tests and for independent applications.

```ts
import { createBgrun } from "bgrun";

const manager = createBgrun({ home: ".data/bgrun" });
await manager.start({ name: "demo-api", command: "bun run server.ts", cwd: "." });
console.log(await manager.list());
console.log(await manager.logs("demo-api", { lines: 30 }));
await manager.stop("demo-api");
```

The default `bgrun` export is a lazy singleton. Call `bgrun.configure({ home })` before its first operation if you need a nondefault store. Match the CLI and SDK state directory when they need to see the same processes; set `BGRUN_HOME` for the CLI. Use documented public imports and check the installed `README.md` for advanced options.
