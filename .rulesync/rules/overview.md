---
root: true
targets:
  - "*"
globs:
  - "**/*"
description: Guide for AI agents working in this repository
---

# Working on tfrbac

Read `README.md` for scope and test commands. Edit
`.rulesync/rules/*.md` to change agent guides. Do not edit generated files.
Regenerate with
`npm ci --ignore-scripts` followed by `npx --no-install rulesync generate`.
The full `scripts/format/format/format.sh` also changes Go files and dependencies.
It synchronizes the GoReleaser version using Docker and yq.

## Collaboration

- Report vulnerabilities privately.
- Use JST in comments, commits, issues and PRs. Convert date-only values from
  another zone to the corresponding JST range.
- Add commits after review begins. For an authorized rewrite, record
  the included remote tip **before** rewriting. Push with
  `--force-with-lease=<branch>:<recorded SHA>`. Stop if rejected. Refreshing
  the expected SHA could overwrite intervening work.
