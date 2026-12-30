---
root: false
targets:
  - "*"
globs:
  - "**/*.go"
description: How to edit files safely and test the Go code
---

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
