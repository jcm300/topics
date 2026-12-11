# Topics

Plain Markdown files for tracking work and personal topics across AI agents and sessions. Each topic is one file. Any agent that follows the `topic` skill can list, resume, save, archive and delete them.

## Layout

| Path | What's there | In git? |
|---|---|---|
| `open/` | Active topics, one `<slug>.md` each | No, stays on this machine |
| `archive/` | Resolved topics (`status: archived`) | No, stays on this machine |
| `.skills/topic/SKILL.md` | The skill: commands and rules every agent follows (single source of truth) | Yes |
| `.skills/topic/template.md` | Template for new topics | Yes |
| `install.sh` | Per-machine setup: folders, skill links, agent rules | Yes |
| `ROADMAP.md` | Decisions and planned improvements for the tool | Yes |
| `.vscode/settings.json` | VS Code settings for browsing topics (`code ~/Topics`) | Yes |
| `LICENSE` | MIT | Yes |

## Commands

| Command | What it does |
|---|---|
| `/topic list` | Table of open topics: slug, updated, goal, next step |
| `/topic new <slug>` | Create a topic from the template |
| `/topic resume <slug>` | 3-bullet status: goal, latest decision, next step; plus the latest session's resume command |
| `/topic save [slug]` | Add a timestamped decision, refresh Next Steps and references |
| `/topic archive <slug>` | Account for open Next Steps, add a resolution, move to `archive/` |
| `/topic delete <slug>` | Delete after one confirmation |

Plain language works too ("let's go back to the billing topic", "save progress").

## Setup

### Install (any machine)

The repo must be cloned to `~/Topics`: the skill and agent rules use that path, and `install.sh` stops anywhere else.

```bash
git clone https://github.com/jcm300/topics.git ~/Topics
~/Topics/install.sh
```

`install.sh` creates `open/` and `archive/`, then for each agent it finds installed (Claude Code, Antigravity, Codex) links the skill and adds the "Topic Tracking Convention" rule to that agent's rules file. It also installs the VS Code extension if `code` is available. It's safe to re-run: **run it again after installing a new agent.**

| Agent | Skill link | Rule file |
|---|---|---|
| Claude Code | `~/.claude/skills/topic` | `~/.claude/CLAUDE.md` |
| Antigravity | `~/.agents/skills/topic` | `~/.gemini/GEMINI.md` |
| Codex | `~/.agents/skills/topic` | `~/.codex/AGENTS.md` |

Each section below covers installing the agent itself and, for web apps, the copy-paste setup.

### Claude

**Web/desktop app: [claude.ai](https://claude.ai)** — copy-paste only. It can't open your files, so you upload a topic and paste the updated version back ([workflow](#web-chat-workflow)).

1. Sidebar → **Projects** → **New project**, name it `Topics`.
2. **Project instructions**: paste the [web chat instructions](#web-chat-instructions), using agent name `Claude (web)` and slug `claude-web`.
3. **Project knowledge**: upload `~/Topics/.skills/topic/SKILL.md` and `template.md`. Re-upload `SKILL.md` when it changes.

**Terminal: Claude Code (`claude`)** — full access. Reads and writes `~/Topics/` directly; sign in with your Claude account.

```bash
curl -fsSL https://claude.ai/install.sh | bash   # installs `claude`
claude                                           # sign in, then exit
~/Topics/install.sh
```

In a new session, `/topic list` should work; plain language does too.

### Gemini

**Web app: [gemini.google.com](https://gemini.google.com)** — copy-paste only. It can't open your files, so you upload a topic and paste the updated version back ([workflow](#web-chat-workflow)).

1. Gems → **New Gem**, name it `Topics`.
2. Paste the [web chat instructions](#web-chat-instructions) into **Instructions**, using agent name `Gemini (web)` and slug `gemini-web`.
3. Under **Knowledge**, upload `~/Topics/.skills/topic/SKILL.md` and `template.md`. If `.md` is rejected, upload copies renamed to `.txt`.
4. When `SKILL.md` changes, re-upload it. Uploaded files don't update by themselves.

**Terminal: Antigravity CLI (`agy`)** — full access. Reads and writes `~/Topics/` directly; sign in with that machine's Google account (work or personal).

```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash   # installs ~/.local/bin/agy, adds it to PATH
agy login
~/Topics/install.sh
```

In `agy`, `/skills` should list `topic` under `~/.agents/skills`; use `/topic list` or plain language.

> **Note:** Gemini CLI is not used. It no longer signs in personal Google accounts, and with a company account it needs a Google Cloud project with Gemini Code Assist from IT ([auth docs](https://geminicli.com/docs/get-started/authentication/#set-gcp)).

### ChatGPT

**Web/desktop app: [chatgpt.com](https://chatgpt.com)** — copy-paste only. It can't open your files, so you upload a topic and paste the updated version back ([workflow](#web-chat-workflow)).

1. Sidebar → **New project**, name it `Topics`.
2. Project settings → **Instructions**: paste the [web chat instructions](#web-chat-instructions), using agent name `ChatGPT (web)` and slug `chatgpt-web`.
3. **Files**: upload `~/Topics/.skills/topic/SKILL.md` and `template.md`. Re-upload `SKILL.md` when it changes.

**Terminal: Codex CLI (`codex`)** — full access. Reads and writes `~/Topics/` directly; sign in with your ChatGPT account.

```bash
brew install --cask codex
codex                       # choose "Sign in with ChatGPT", then exit
~/Topics/install.sh
```

In `codex`, `/skills` should list `topic` ([docs](https://learn.chatgpt.com/docs/build-skills)).

### Web chat instructions

Paste into the Gem or Project, replacing `<Agent>` and `<agent-slug>`:

~~~text
You help me maintain topic files. Follow the attached SKILL.md exactly; new topics use the attached template.md.

You can't read or write my files, so:
- To start or resume a topic, I'll paste or upload its file. Never invent or reconstruct its content.
- For `new`, `save` or `archive`, reply with the complete updated file in one ````markdown block (four backticks, since topic files contain code blocks), ready to paste over ~/Topics/open/<slug>.md. Keep everything I didn't ask to change exactly as it was.
- Sign entries and sessions as `<Agent>` and add `<agent-slug>` to agents_used.
- If I give you this chat's URL, list it under `## Sessions` with a one-line summary of what this chat did.
- You can't check the clock: before `new`, `save` or `archive`, ask me for the current date and time (as `YYYY-MM-DD HH:MM +hhmm`) unless I already gave it.
- `list` and `delete` don't work here; tell me to run them in a terminal agent (Claude Code, Antigravity or Codex).
~~~

### Web chat workflow

1. **Start:** upload or paste `~/Topics/open/<slug>.md` and say `resume`.
2. **Work** in the chat as normal.
3. **Save:** say `save`, copy the file it returns, and paste it over `~/Topics/open/<slug>.md`. Or paste the reply into Claude Code and ask it to apply it.
4. **Next session**, on any agent: the file on disk is the source of truth, not the chat history.
