# ARPEH Skills

Public [Agent Skills](https://agentskills.io/) for coding agents. Each skill states the tool version it was checked against. Installing these Markdown guides does not install the tools, sign you into a provider, or run an application.

| Skill | Use it for | Checked version |
| --- | --- | --- |
| [bgrun](skills/bgrun/SKILL.md) | Local background services, logs, and lifecycle management (macOS and Linux) | 3.14.0 |
| [tradjs](skills/tradjs/SKILL.md) | Bun web apps with server-rendered JSX and native navigation | 4.6.5 |
| [jsx-ai](skills/jsx-ai/SKILL.md) | Structured model calls, streaming, and agent loops | 0.23.1 |

## Install

Run this from your project directory (requires Node.js/npm and Git; no GitHub sign-in):

```sh
npx --yes skills@1.10.1 add https://github.com/gberlian/arpeh-skills --agent claude-code --skill bgrun tradjs jsx-ai --yes
```

Replace `claude-code` with `codex` for Codex. List only the skills you want after `--skill`. Omit `--agent` and `--yes` to choose an agent interactively (keep the first `--yes`, which belongs to `npx`).

### Install without npm

Download a release from [GitHub Releases](https://github.com/gberlian/arpeh-skills/releases), extract it, then copy each wanted `skills/<name>` directory, including its `SKILL.md`, into your agent's project skills directory. Use `.claude/skills/` for Claude Code or `.agents/skills/` for Codex. To avoid overwriting your own skills, check for existing directories before copying. Open a fresh session if the agent has already scanned your project.

## Integrators

The public layout is `skills/<slug>/SKILL.md`. For a reproducible install, use a full Git commit ID from a release and fetch `https://codeload.github.com/gberlian/arpeh-skills/tar.gz/<commit>`. The archive has a single enclosing directory. Install only explicitly selected skill directories. Treat the archive as untrusted input: validate paths and entry types, stage downloads, and leave existing installs unchanged if validation fails. GitHub credentials are not required.

## Verify the guides

With Bun 1.4.2 or newer, run `bash checks/smoke.sh`. It checks an isolated bgrun background service (start, logs, restart, stop, delete), real HTTP responses from a TradJS app, and a jsx-ai request with a fake provider response (no credentials needed).
