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
`.rulesync/rules/overview.md` to change agent guides. Regenerate with
`npm ci --ignore-scripts` followed by `npx --no-install rulesync generate`.
The full `scripts/format/format/format.sh` also changes Go files and dependencies.
It synchronizes the GoReleaser version using Docker and yq.

## Editing files safely

- `main.go` walks the current directory. Treat filenames, symlinks and HCL as
  untrusted. Skip non-regular files and keep reads and replacements inside
  `os.Root`. Avoid exposing file contents or secrets in diagnostics.
- Parse before writing. In `tfrbac`, splice token ranges to preserve unrelated
  comments and formatting. Cover newline handling and mixed blocks in
  `Test_tfrbac`. Avoid panics and unbounded resource use on malformed input.
- Skip unchanged files. Keep the exclusive, short temporary name beside the
  original. Apply permissions on the open handle to avoid symlink substitution.
  Write, sync and close successfully before renaming. Wrap errors with
  `errors.Wrap` and retain deferred close errors via `errors.Join`.
- Token tests may run in parallel. Directory tests change the process working
  directory or shared hooks and must stay serial.

## CI and collaboration

- Pass workflow inputs through `env:`, quote expansions, and avoid `eval`.
  Use least privilege. Disable credential persistence and npm lifecycle scripts
  in write jobs. Pin Actions by full SHA and avoid freshly published dependencies.
- Report vulnerabilities privately. Verify security regression tests fail
  before the fix and pass afterwards.
- Use JST in comments, commits, issues and PRs. Convert date-only values from
  another zone to the corresponding JST range.
- Add commits after review begins. For an authorized rewrite, record
  the included remote tip **before** rewriting. Push with
  `--force-with-lease=<branch>:<recorded SHA>`. Stop if rejected. Refreshing
  the expected SHA could overwrite intervening work.
