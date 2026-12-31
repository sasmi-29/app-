# AGENTS.md

## Commit workflow — required for every commit

Every commit in this repository uses the
[`commit-progression-changelog-builder`](../.agents/skills/commit-progression-changelog-builder/SKILL.md)
skill:

> `.agents/skills/commit-progression-changelog-builder/SKILL.md`

For each checkpoint:

1. Commit the scoped changes with a clear conventional commit message.
2. Prepend a progression entry to `CHANGELOG.md` (1–4 line Progression Summary and 1–4 line Keylogger Report status).
3. Commit `CHANGELOG.md` **separately** as `docs(changelog): record progression for <hash>`.
4. Push both commits to `origin`.

The bundled helper script lives at:
`.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`

## Safety & privacy rules

- Never force-push.
- Never commit secrets, signing keys, or `Source-Code/android/local.properties`.
- Never commit large `.apk` / `.aab` binaries unless explicitly requested.
- Keylogger log contents must not be accessed; report only whether a log exists and explicitly state that its contents were not read.
