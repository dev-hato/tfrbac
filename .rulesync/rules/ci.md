---
root: false
targets:
  - "*"
globs:
  - ".github/workflows/**/*"
  - ".github/dependabot.yml"
  - "scripts/**/*"
  - "go.mod"
  - "package.json"
  - "renovate.json"
description: Security rules for workflows, scripts and dependencies
---

# CI and dependencies

- Pass workflow inputs through `env:`, quote expansions, and avoid `eval`.
  Use least privilege. Disable credential persistence and npm lifecycle scripts
  in write jobs. Pin Actions by full SHA and avoid freshly published dependencies.
