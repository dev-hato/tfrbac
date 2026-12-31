---
root: true
targets:
  - "*"
globs:
  - "**/*"
description: Guide for AI agents working in this repository
---

# Working on tfrbac

Read `README.md` for scope and test commands. Edit `.rulesync/rules/*.md` to
change agent guides, not the files generated from them. Regenerate with
`npm ci --ignore-scripts` followed by `npx --no-install rulesync generate`.

- Report vulnerabilities privately. Verify security regression tests fail before
  the fix and pass afterwards.
- Use JST in comments, commits, issues and PRs. Convert date-only values from
  another zone to the corresponding JST range.
- Add commits after review begins. For an authorized rewrite, record the included
  remote tip **before** rewriting. Push with
  `--force-with-lease=<branch>:<recorded SHA>`. Stop if rejected. Refreshing the
  expected SHA could overwrite intervening work.
