#!/usr/bin/env bash
# One version number, one text. Every version of governance-protocol.md on
# main has a tag, protocol-v<version>, that is never moved.
#
#   protocol-version.sh check   fail if the text changed under a number that is already tagged
#   protocol-version.sh tag     the same, then tag HEAD if its version has no tag yet
#
# Needs the full history and the tags.
set -euo pipefail

file=governance-protocol.md
mode=${1:?check or tag}

mapfile -t versions < <(head -n 5 "$file" | sed -nE 's/^\*\*Version ([0-9]+(\.[0-9]+)+) .*/\1/p')
if [ "${#versions[@]}" -ne 1 ]; then
    echo "error: $file must name its version once in its first 5 lines, like: **Version 0.5 — January 2027**" >&2
    exit 1
fi
version=${versions[0]}
tag=protocol-v$version

if git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
    if [ "$(git rev-parse "$tag:$file")" = "$(git hash-object "$file")" ]; then
        echo "$tag: unchanged"
        exit 0
    fi
    echo "error: $file differs from $tag. Give the new text a new version number." >&2
    exit 1
fi

case "$mode" in
    check) echo "$tag is new: it is tagged when this is merged" ;;
    tag)
        git tag "$tag"
        git push origin "refs/tags/$tag"
        echo "$tag: tagged $(git rev-parse HEAD)"
        ;;
    *) echo "error: unknown mode $mode" >&2; exit 2 ;;
esac
