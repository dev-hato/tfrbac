---
root: false
targets:
  - "*"
globs:
  - "**/*_test.go"
description: How to write tests
---

# Testing

- Token tests may run in parallel. Directory tests change the process working
  directory or shared hooks and must stay serial.
- Verify security regression tests fail before the fix and pass afterwards.
