# Topic Tool Roadmap

## Goal
Maintain and improve a lightweight, approval-free way to track work and personal topics across AI agents (Claude Code, Antigravity, Codex, and the Claude/Gemini/ChatGPT web apps) and across sessions, with clean archiving and deletion when resolved.

## Decisions
- **Plain files.** Topics are Markdown files in `~/Topics/open/` and `~/Topics/archive/`, not tied to any agent or database. No external frameworks (e.g. Hermes Agent, OpenClaw), to avoid approval friction; the skill uses the open `SKILL.md` standard.
- **Tool vs data.** `~/Topics` is the tool's git repo (`README.md`, `ROADMAP.md`, `install.sh`, `.skills/`, `.vscode/`). `open/` and `archive/` are git-ignored and stay on each machine, so work and personal topics never mix.
- **One skill, linked per agent.** The skill lives in `.skills/topic/` (`SKILL.md` + `template.md`). `install.sh` symlinks it for each installed agent (Claude Code → `~/.claude/skills/`, Antigravity and Codex → `~/.agents/skills/`) and adds the "Topic Tracking Convention" rule to `CLAUDE.md` / `GEMINI.md` / `AGENTS.md` once. It's safe to re-run (`ln -sfn`, rule added only if missing).
- **Agents.** Gemini's terminal agent is Antigravity (`agy`). Gemini CLI was dropped: it no longer signs in personal Google accounts, and company accounts need a Google Cloud project with Gemini Code Assist. Codex CLI is the optional terminal agent for ChatGPT.
- **Web apps** (claude.ai Project, Gemini Gem, ChatGPT Project) can't access files: they get `SKILL.md` + `template.md` as uploads plus paste-in instructions, and return the complete updated file on `save` for pasting back.
- **Skill rules.** Timestamps (`YYYY-MM-DD HH:MM +hhmm`, from `date '+%F %H:%M %z'`) for `created`, `updated` and every decision entry; agent-neutral `(<Agent>)` naming; re-read the file before editing; decisions grouped under one `###` heading per day, each a short plain-language line with IDs, paths and evidence in sub-bullets (layout chosen for reading in VS Code's preview, so links stay inline); full URLs for PRs, tickets and docs (unknown links become a Next Step); IDs always in full, never shortened; confirmed/working/failing claims carry their evidence (IDs, timestamp, result, source link) or are marked "unconfirmed"; each agent session is listed under `## Sessions` with a one-line summary of what it did and a ready-to-run resume command (the agent finds its own ID; web chats use the chat URL). `list` ignores fenced code blocks; `archive` accounts for every open Next Step first.
- **VS Code** (`code ~/Topics`): Markdown All in One with side-by-side preview and front matter shown as a table.
- **This roadmap** lists only improvements to the tool. Per-machine setup is `install.sh` plus the README's web-app steps.

## Next Steps
- [ ] Decide how each machine backs up its own `open/` and `archive/` (e.g. a separate private repo, or Time Machine only)
- [ ] Extend `SKILL.md` with `/topic list archive` and `/topic reopen <slug>`
- [ ] Add `/topic search <query>` to search across both `open/` and `archive/` topics
- [ ] Highlight stale open topics (>14 days since `updated`) during `/topic list`
- [ ] Add `repo` / `paths` frontmatter matching so `/topic save` and `/topic resume` auto-detect the active topic from the current directory
- [ ] Add a topic bash/zsh helper function for instant CLI listing/opening without starting an agent
- [ ] Add Cursor support to `install.sh` and the README (skill link or User Rules)
- [ ] Run an end-to-end handoff test across Claude Code and Antigravity through `/topic archive`, and fix any gaps it finds

## Key Files
- [`README.md`](README.md): install, commands, per-agent and web-app setup
- [`install.sh`](install.sh): per-machine setup, safe to re-run
- [`.skills/topic/SKILL.md`](.skills/topic/SKILL.md), [`.skills/topic/template.md`](.skills/topic/template.md): the skill
- [`.vscode/settings.json`](.vscode/settings.json)
