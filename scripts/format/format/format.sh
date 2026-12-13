#!/usr/bin/env bash
set -e

go mod tidy
go fix ./...
go fmt ./...
tag_name="$(yq '.jobs.super-linter.steps[-1].uses' .github/workflows/super-linter.yml | sed -e 's;/slim@.*;:slim;g')"
tag_version="$(yq '.jobs.super-linter.steps[-1].uses | line_comment' .github/workflows/super-linter.yml)"
version="$(docker run --rm --entrypoint '' "ghcr.io/${tag_name}-${tag_version}" /bin/sh -c 'goreleaser -v' | grep GitVersion | sed -e 's/GitVersion: *//g')"
GORELEASER_VERSION="v$version" yq -i \
	'(.jobs.goreleaser.steps[] | select(.id == "publish") | .with.version) = strenv(GORELEASER_VERSION)' \
	.github/workflows/release.yml

# 書き込み権限のあるジョブで動くため、依存パッケージのスクリプトは実行しない
npm install --ignore-scripts

# .rulesync/ のルールから、各AIエージェント向けのファイルを生成する
npx --no-install rulesync generate
