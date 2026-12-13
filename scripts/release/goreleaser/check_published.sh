#!/usr/bin/env bash
set -euo pipefail

tag=${RELEASE_TAG:?}
version=${tag#v}
release_json=$(mktemp)
trap 'rm -f -- "$release_json"' EXIT

encoded_tag=$(jq -rn --arg tag "$tag" '$tag | @uri')
status=$(curl --silent --show-error --output "$release_json" --write-out '%{http_code}' \
  --header 'Accept: application/vnd.github+json' --header @- \
  "$GITHUB_API_URL/repos/$GITHUB_REPOSITORY/releases/tags/$encoded_tag" \
  <<< "Authorization: Bearer $GH_TOKEN")

case "$status" in
  200|404) ;;
  *)
    echo "Could not check release $tag (HTTP $status)." >&2
    exit 1
    ;;
esac

if [[ "$status" == 200 ]]; then
  if ! jq -e --arg tag "$tag" '.tag_name == $tag and (.immutable | type) == "boolean" and (.draft | type) == "boolean"' "$release_json" >/dev/null; then
    echo "GitHub returned unexpected release metadata for $tag." >&2
    exit 1
  fi
  if jq -e '.draft == false' "$release_json" >/dev/null; then
    encoded_ref=$(jq -rn --arg ref "refs/tags/$tag" '$ref | @uri')
    tag_commit=$(gh api "repos/$GITHUB_REPOSITORY/commits/$encoded_ref" --jq '.sha')
    if [[ "$tag_commit" != "$(git rev-parse HEAD)" ]]; then
      echo "The published tag $tag points to a different commit." >&2
      exit 1
    fi
  fi
fi

if [[ "$status" == 404 ]] || ! jq -e '.immutable == true and .draft == false' "$release_json" >/dev/null; then
  if [[ "${REQUIRE_PUBLISHED:-false}" == true ]]; then
    echo "GoReleaser failed and no immutable release was published for $tag." >&2
    exit 1
  fi
  echo "published=false" >> "$GITHUB_OUTPUT"
  exit 0
fi

assets=$(jq -r '.assets[] | select(.state == "uploaded" and .size > 0) | .name' "$release_json")
checksum_asset="tfrbac_${version}_checksums.txt"
if ! grep -Fxq -- "$checksum_asset" <<< "$assets"; then
  echo "The release $tag is missing its checksum file." >&2
  exit 1
fi

# GoReleaser writes the checksum list before uploading the archives.
checksums=$(gh release download "$tag" --repo "$GITHUB_REPOSITORY" --pattern "$checksum_asset" --output -)
while read -r checksum asset; do
  if [[ ! "$checksum" =~ ^[[:xdigit:]]{64}$ || -z "$asset" ]]; then
    echo "The release $tag has an invalid checksum file." >&2
    exit 1
  fi
  if ! grep -Fxq -- "$asset" <<< "$assets"; then
    echo "The release $tag is missing an archive listed in its checksum file." >&2
    exit 1
  fi
done <<< "$checksums"

# GoReleaser publishes the cask after publishing the GitHub release.
cask=$(curl --fail --silent --show-error 'https://raw.githubusercontent.com/dev-hato/homebrew-tap/main/Casks/tfrbac.rb')
tap_version=$(awk -F'"' '/^[[:space:]]*version "/ { print $2; exit }' <<< "$cask")
stable_version='^[0-9]+\.[0-9]+\.[0-9]+$'
if [[ "$tap_version" != "$version" ]] && {
  [[ ! "$tap_version" =~ $stable_version || ! "$version" =~ $stable_version ]] ||
    [[ "$(printf '%s\n' "$tap_version" "$version" | sort -V | tail -n 1)" != "$tap_version" ]]
}; then
  echo "The Homebrew cask has not been published for $tag." >&2
  exit 1
fi

echo "Release $tag and its Homebrew cask are already published."
echo "published=true" >> "$GITHUB_OUTPUT"
