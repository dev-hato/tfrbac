# tfrbac — Terraform Refactoring Blocks Auto Cleaner

`tfrbac` removes top-level `import`, `moved`, and `removed` blocks from Terraform
configuration files. It edits files **in place** without consulting Terraform
state. Only run it once every affected workspace and module consumer has
completed the migration.

## Install

```sh
brew install --cask dev-hato/tap/tfrbac
```

Or extract the binary for your platform from the
[latest release](https://github.com/dev-hato/tfrbac/releases/latest) and put it
on your `PATH`.

## Clean a directory

Start with a clean checkout or a backup. Run the command from the directory
you want to clean. There is no path argument, dry run, or confirmation prompt.

```sh
cd path/to/terraform-project
git status --short
tfrbac
git diff
```

- The search includes **all subdirectories**, even hidden directories such as
  `.terraform`. Work on a copy if some modules must keep their blocks.
- Only regular files ending in `.tf` are processed. Symlinks and `.tf.json`
  files are skipped.
- Each changed file is replaced separately. If parsing or writing fails, the
  command stops with an error. Earlier edits remain on disk.

Review the diff and check each affected Terraform plan before committing.

## Development

Run `go test ./...` from the repository root. [main_test.go](main_test.go)
contains before-and-after examples and filesystem tests. To run one test case:

```sh
go test -run '^Test_tfrbac$/^mixed-refactoring-blocks-between-resources$' .
```
