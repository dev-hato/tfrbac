# Working on tfrbac

Read `README.md` for scope and test commands. Edit `.rulesync/rules/*.md` to
change agent guides, not the files generated from them. Regenerate with
`npm ci --ignore-scripts` followed by `npx --no-install rulesync generate`.

- Report vulnerabilities privately.
- Use JST in comments, commits, issues and PRs. Convert date-only values from
  another zone to the corresponding JST range.
- Add commits after review begins. For an authorized rewrite, record the included
  remote tip **before** rewriting. Push with
  `--force-with-lease=<branch>:<recorded SHA>`. Stop if rejected. Refreshing the
  expected SHA could overwrite intervening work.

<!-- markdownlint-disable-file MD025 -->

# CI and dependencies

- Avoid `eval`. Use least privilege. Disable npm lifecycle scripts in write jobs.
  Avoid freshly published dependencies.

# Go code

- Treat filenames, symlinks and HCL as untrusted. Skip non-regular files and keep
  reads and replacements inside `os.Root`. Avoid exposing file contents or secrets
  in diagnostics.
- Parse before writing. In `tfrbac`, splice token ranges to preserve unrelated
  comments and formatting. Cover newline handling and mixed blocks in
  `Test_tfrbac`. Avoid panics and unbounded resource use on malformed input.
- Skip unchanged files. Keep the exclusive, short temporary name beside the
  original. Apply permissions on the open handle. Write, sync and close
  successfully before renaming. Wrap errors with `errors.Wrap` and retain deferred
  close errors via `errors.Join`.
- Keep tests that change the process working directory or shared hooks serial.
- Verify security regression tests fail before the fix and pass afterwards.
