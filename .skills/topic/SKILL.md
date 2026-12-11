---
name: topic
description: Track, resume, update, archive, or delete persistent multi-session work and personal topics stored as Markdown files in ~/Topics/. Use when the user types /topic or asks to list open topics, start a new topic, resume an ongoing topic, save progress, or mark a topic resolved/done.
argument-hint: "[list | new <slug> | resume <slug> | save [slug] | archive <slug> | delete <slug>]"
allowed-tools: Read, Write, Edit, Glob, Bash
---

Manage persistent Markdown topic files in `~/Topics/open/` and `~/Topics/archive/`.
Ensure `~/Topics/open/` and `~/Topics/archive/` exist before operating.

**Rules for every write** (`new`, `save`, `archive`):
- **Timestamp:** `created`, `updated` and every `## Current Context & Decisions` entry use `YYYY-MM-DD HH:MM +hhmm` local time with offset (e.g. `2026-12-11 17:05 +0000`). Get it from `date '+%F %H:%M %z'`; don't rely on your own sense of the date or time. Leave older date-only values and entries as they are; never invent a time for them.
- **Agent name:** `<Agent>` below means the agent doing the write, e.g. `Claude Code`, `Antigravity`, `Gemini CLI`, `Claude (web)`, `Gemini (web)`, `ChatGPT (web)`, `Cursor`. Its lowercase kebab-case form (`claude-code`, `antigravity`, `gemini-cli`, `claude-web`, `gemini-web`, `chatgpt-web`, `cursor`) goes in `agents_used`.
- **Fresh read:** re-read the topic file immediately before editing it. Another agent or the editor may have changed it; merge with what's there, never overwrite it with an older copy.
- **Concise entries:** keep each `## Current Context & Decisions` bullet to 1–3 sentences (IDs and evidence don't count toward that). Put details behind links rather than nested sub-bullets.
- **Full IDs:** write every identifier (UUIDs, user/transaction/account/request IDs, commit SHAs, ticket numbers) in full and in backticks, every time it appears. Never shorten one to a prefix or with `…`, even on a repeat mention; the next agent has to be able to search for it.
- **Evidence:** when a bullet says something is confirmed, works, fails, is fixed or is the cause, include what proves it: the IDs involved, the timestamp with timezone, the result seen (status code, error message, log line), and a link to the source (log/trace search, dashboard, PR, CI run, Slack message). If there's no evidence yet, write "unconfirmed" and add a Next Step to verify it.
- **Sessions:** list the current session under `## Sessions` (add the section at the end if it's missing), one line per session ID:
  ``- <timestamp> (<Agent>): <one-line summary of what this session did> · `cd <dir> && <resume command>` ``
  e.g. ``- 2026-12-11 17:30 +0000 (Claude Code): Found the root cause and opened the fix PR · `cd ~/Projects/app && claude --resume 1b2c3d4e-0000-4000-8000-000000000000` ``
  - Find your own session or conversation ID yourself (from your environment, session folder or context) and use your agent's command to resume it by ID, e.g. `claude --resume <id>`, `agy --conversation <id>`, `codex resume <id>`. `<dir>` is the working directory from `pwd`. Web chats use the chat URL instead, if I've given it.
  - On later writes in the same session, keep its line and refresh its summary to cover everything the session did.
  - If you can't find the ID, ask me once or leave the line out; never guess one.
- **Links:** include full URLs for every referenced PR, Jira/support ticket, Slack thread, Notion/Confluence page, dashboard, etc. whenever possible — both inline in decision bullets and listed under `## Key Files & References`. Write bare IDs (e.g. `#123`, `PROJ-456`) as Markdown links (`[#123](https://github.com/org/repo/pull/123)`). If a URL can't be determined, keep the ID and add it to `## Next Steps` as a link to fill in rather than guessing.

Parse `$ARGUMENTS` (if empty, default to `list`):

1. **`list`**
   - Scan `~/Topics/open/*.md`.
   - If none exist, say "No open topics in `~/Topics/open/`."
   - Otherwise print a concise table with: **Slug** (filename without `.md`), **Updated** (as written in frontmatter), **Goal**, and the first unchecked item under **Next Steps**.
   - When extracting these, ignore everything inside fenced code blocks (```` ``` ```` / ```` ```` ````) and use only the first top-level `## Goal` and `## Next Steps` sections; skip empty items like `- [ ] `.
   - Also mention how many files are currently in `~/Topics/archive/` (e.g., *"3 archived topics in `~/Topics/archive/`"*).

2. **`new <slug>`** (normalize `<slug>` to lowercase kebab-case)
   - Check if `~/Topics/open/<slug>.md` already exists; if so, ask whether to resume it instead.
   - Read `~/Topics/.skills/topic/template.md` and write `~/Topics/open/<slug>.md` with the current timestamp, a clean Title, the current agent filled in, and the Goal inferred from our conversation (or ask me for the Goal if none is clear yet).
   - Confirm creation and ask how we should start.

3. **`resume <slug>`**
   - Read `~/Topics/open/<slug>.md` (if `<slug>` is omitted or doesn't match exactly, list open files and pick the closest match or ask).
   - Summarize current status in **3 concise bullets** (Goal, latest decision, immediate Next Step); if `## Sessions` has entries, also show the latest one's resume command. Ask how to proceed.

4. **`save [slug]`**
   - Identify the active topic file in `~/Topics/open/` (from `[slug]` or the topic discussed in this session).
   - Update YAML frontmatter: set `updated` to the current timestamp and add the current agent to `agents_used` if not already listed.
   - Append a timestamped bullet under `## Current Context & Decisions`:
     `- YYYY-MM-DD HH:MM +hhmm (<Agent>): <concise summary of findings, changes, and decisions>`
   - Refresh `## Next Steps` (check off completed items, add new ones) and `## Key Files & References`.

5. **`archive <slug>`**
   - Read `~/Topics/open/<slug>.md`.
   - If `## Next Steps` has unchecked (non-empty) items, list them and ask what happened to each: **done** (check it off), **dropped** (note it in the resolution entry), or **moved** to another topic (append it to that topic's `## Next Steps`). Don't archive until every item is accounted for.
   - Append a final timestamped resolution entry under `## Current Context & Decisions`, set `status: archived` and `updated` (current timestamp) in YAML frontmatter, and move the file to `~/Topics/archive/<slug>.md`.
   - Confirm that `<slug>` is archived and out of `~/Topics/open/`.

6. **`delete <slug>`**
   - Look for `<slug>.md` in `~/Topics/open/` first, then `~/Topics/archive/`.
   - If found in both, ask whether to delete the open copy, the archived copy, or both.
   - If `<slug>` is `archive` or `archived`, list all files in `~/Topics/archive/` and ask to confirm purging all archived topics.
   - Show the exact file path(s) to be removed and ask me to confirm once before deleting.
