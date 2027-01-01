# NyxFoundation/skills

Agent skills authored by Nyx Foundation — a single repository that any agent environment
(Claude Code, Pi CLI, Pi Roam, Codex CLI, per-project workspaces) references as its skill source.

Every skill is one directory containing a `SKILL.md` (YAML frontmatter: `name`, `description`,
optionally `allowed-tools`) plus any supporting files, following the
[Claude Code skills convention](https://docs.claude.com/en/docs/claude-code/skills).
Skills are grouped by domain. Keep public originals in the domain folders. Put private and imported skills under the Git-ignored `local/active/<name>/` tree. Keep retired imports under `local/inactive/`. Back up local data separately. Application-managed built-ins, synced packs and plugin caches keep their own update mechanisms.

## Main workflows

| Entry | Responsibility |
|---|---|
| [research](research/research/SKILL.md) | Investigate public sources, check claims and record reusable findings in Knowledge |
| [development](software-development/development/SKILL.md) | Domain rules, type-driven implementation, minimal changes, debugging and review |
| [office](productivity/office/SKILL.md) | Editable presentations, documents and spreadsheets, PDF delivery and checks |
| [visualization](presentation/visualization/SKILL.md) | PlantUML to PNG for architecture and flows, data charts for publications |
| [narrative-heat-engineering](creative/narrative-heat-engineering/SKILL.md) | Audience, evidence, author voice, writing and feedback |

Private integrations and additional reference bundles live under local/. Run `./integrate.sh --list` for the installed source inventory. A reference directory has a guide.md and no standalone registration.

Some skills (`creative/visually-3d`, `formal-methods/docs2formalspec`, `security/speca`) are thin
wrappers that `git clone` a Nyx Foundation tool repo and drive its CLI — the skill documents the
clone step and the workflow.

[Narrative Heat Engineering](creative/narrative-heat-engineering/SKILL.md) is the entry point for positioning, writing, [readability](creative/narrative-heat-engineering/references/writing/readability.md), reader feedback and emotion curves. Media-specific guides supply formats and checks.

The [format guides](creative/narrative-heat-engineering/references/formats/) include the [proposal and WBS templates](creative/narrative-heat-engineering/references/formats/proposal/guide.md) and [panel script checks](creative/narrative-heat-engineering/references/formats/panel/guide.md). Only NHE is registered for these workflows.

## Using these skills

Run `./integrate.sh` to link active skills into Pi CLI, Pi Roam, Codex and Claude Code. Use `--pi`, `--roam`, `--codex` or `--claude` to select clients. Append names to limit the selection. T3 Code and Herdr use the selected agent's skill discovery.

- `./integrate.sh --list` shows active names and source directories.
- `./integrate.sh --status` reports links and shared discovery from `~/.agents/skills`.
- `./integrate.sh --remove NAME` removes managed links before retiring or renaming a skill.
- Existing unrelated files stay in place. Duplicate names stop installation.

Edit each skill here. The symlinks follow edits. Run the installer again after adding a new directory. Use a new session for clients that cache discovery.

## Self-improvement flow

Because the skills are **symlinked** into each agent, editing a skill from inside any linked client edits this repo's working tree directly — there is no separate copy to reconcile. To publish
an improvement, run `sync.sh` from the repo root:

```bash
./sync.sh                  # commit all changes (auto message) + push
./sync.sh "why it changed" # commit with your own message + push
./sync.sh --pull           # pull others' updates into repo + every linked agent
./sync.sh --status         # what changed since last push
```

`sync.sh` refuses to commit anything matching a credential pattern (tokens, keys, `-----BEGIN
PRIVATE KEY-----`) so secrets never reach this public repo. **Agents: after improving a skill,
run `./sync.sh` to publish it** — the improvement then reaches every other environment on its next
`./sync.sh --pull`.

## Adding a skill

1. Create `<domain>/<skill-name>/SKILL.md` with frontmatter (`name`, `description`; keep the
   description trigger-oriented — it is what the agent uses to decide relevance).
2. Keep supporting files inside the same directory; reference them with relative paths.
3. Only original skills belong here — don't mirror vendor or upstream skill packs.
4. **No secrets** — see below.

## Public-repo policy (hard gate)

This repo is public. Never commit:

- API keys, tokens, credentials, private keys, `.env` files
- Personal information (individuals' emails, private Notion/Slack **user** IDs, DM/thread IDs)

**Allowed:** non-credential resource identifiers that skills need to address shared workspace
objects — Notion **database** IDs and Slack **channel** IDs — are kept in
[`docs/nyx-directory.md`](docs/nyx-directory.md) and referenced by skills instead of being
hard-coded in each one. These IDs are not secrets (they cannot be used without a separately
configured API key/token), so they may live here. Credentials are always configured per
environment at setup, never committed.

Placeholders like `ghp_xxxx…` / `you@example.com` are fine. Review every PR against this list
before merge.

## License

MIT — see [LICENSE](LICENSE).
