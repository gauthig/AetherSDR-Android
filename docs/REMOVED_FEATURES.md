# Removed features

Every feature or code area removed from the AetherSDR v26.12.2 snapshot is listed here, with the reason and how to restore it. Git history is the backup.

To restore anything: find the PR listed below, then `git show <commit>` or check out the files from the snapshot commit (the first commit in this repo, "Import AetherSDR v26.12.2 snapshot").

| Feature or area | Removed in | Reason | How to restore |
|---|---|---|---|
| Upstream GitHub workflows, issue templates, CODEOWNERS, FUNDING, dependabot | Initial import | Upstream CI and automation must not run here | Workflows and templates kept as reference in `docs/upstream/github/`; others in the snapshot commit |
| Upstream `.claude` skills/commands, `.mcp.json`, CLAUDE.md, GEMINI.md, `.specify` | Initial import | Upstream agent setup must not govern this project | Skills and commands in `docs/upstream/claude/`; the rest in the snapshot commit |

No user-visible feature has been removed yet. Those removals need Garrett's OK first.
