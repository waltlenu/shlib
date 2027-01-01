#!/usr/bin/env bash
# Create a shlib release: tag, build, test, package, publish.
#
# Usage: hack/release.sh [--draft] <version>
#
# The version is also the tag name: tags are bare semver 2.0.0 (e.g.
# 0.6.5, no leading "v"). A lightweight tag is created on HEAD unless it
# already exists (CI checkouts of semver tags already have it); the
# renderer picks version and date up from the tag during the build. The
# script then runs the full check suite (mise run all), builds a tarball
# and nFPM packages (deb/rpm/apk/archlinux for x86_64 and aarch64) into
# tmp/release/out/, pushes the tag to origin if it is not there yet, and
# creates a GitHub release with the assets (--verify-tag, so gh never
# auto-tags a different commit).
#
# The same script runs locally and in CI: .github/workflows/release.yml
# invokes it on semver tag pushes. Pushing a new tag also triggers that
# workflow; if the release already exists (e.g. a local --draft run), the
# CI invocation skips publication.
#
# Options:
#   --draft  Create a private draft release for trial runs; publish later
#            with: gh release edit <tag> --draft=false
set -euo pipefail

cd "$(dirname "$0")/.."

draft=0
while [[ $# -gt 0 ]]; do
    case "$1" in
        --draft)
            draft=1
            ;;
        -h | --help)
            echo "usage: hack/release.sh [--draft] <version>"
            exit 0
            ;;
        --*)
            echo "error: unknown option '$1'" >&2
            exit 2
            ;;
        *)
            break
            ;;
    esac
    shift
done

if [[ $# -ne 1 ]]; then
    echo "usage: hack/release.sh [--draft] <version>" >&2
    exit 2
fi

# Tags are bare semver 2.0.0: the tag name is the version string.
tag="$1"
version="$tag"
# Same semver 2.0.0 pattern as src/_core/version.bats. POSIX ERE (bash =~)
# has no non-capturing groups, so groups below are capturing.
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?(\+[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$ ]]; then
    echo "error: '$1' is not valid semver 2.0.0 (no leading 'v'; expected e.g. 0.6.5 or 0.6.5-rc.1)" >&2
    exit 2
fi

for cmd in git mise nfpm gh tar; do
    if ! command -v "$cmd" >/dev/null; then
        echo "error: required command '$cmd' not found in PATH" >&2
        exit 1
    fi
done

if [[ -n "$(git status --porcelain)" ]]; then
    echo "error: working tree is not clean; commit or stash changes first" >&2
    exit 1
fi

if git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
    if [[ "$(git rev-parse "$tag^{}")" != "$(git rev-parse HEAD)" ]]; then
        echo "error: tag $tag already exists on a different commit than HEAD" >&2
        exit 1
    fi
else
    # Lightweight tag; -c tag.gpgsign=false keeps user config from turning
    # this into a signed (annotated) tag.
    git -c tag.gpgsign=false tag "$tag"
    echo "created tag $tag on HEAD"
fi

echo "==> Building and checking (mise run all)"
mise run all

built="$(bash -c 'source shlib.bash && shlib::version')"
if [[ "$built" != "$version" ]]; then
    echo "error: built library reports version '$built', expected '$version'" >&2
    exit 1
fi

echo "==> Packaging version $version"
out="tmp/release/out"
root="tmp/release/root"
rm -rf tmp/release
mkdir -p "$out" \
    "$root/usr/share/shlib" \
    "$root/usr/share/man/man7" \
    "$root/usr/share/doc/shlib"
cp shlib.bash "$root/usr/share/shlib/"
cp shlib.7 "$root/usr/share/man/man7/"
cp LICENSE "$root/usr/share/doc/shlib/"

tar -czf "$out/shlib-$version.tar.gz" -C "$root" usr

export VERSION="$version"
for arch in x86_64 aarch64; do
    export ARCH="$arch"
    for packager in deb rpm apk archlinux; do
        nfpm package -f nfpm.yaml -p "$packager" -t "$out/"
    done
done

if gh release view "$tag" >/dev/null 2>&1; then
    echo "release $tag already exists; skipping publication (assets in $out/)"
    exit 0
fi

# Make sure the tag is on the remote and points at the tagged commit,
# then create the release with --verify-tag so gh cannot auto-create the
# tag on the default branch instead. Compare peeled commits: ls-remote
# reports the tag object SHA for annotated (e.g. signed) tags, so query
# the ^{} peeled ref and fall back to the plain ref for lightweight tags.
remote_tag="$(git ls-remote --tags origin "refs/tags/$tag^{}" | awk '{print $1}')"
if [[ -z "$remote_tag" ]]; then
    remote_tag="$(git ls-remote --tags origin "refs/tags/$tag" | awk '{print $1}')"
fi
if [[ -z "$remote_tag" ]]; then
    echo "==> Pushing tag $tag to origin"
    # --no-follow-tags: push.followTags=true in user config would otherwise
    # drag every reachable annotated tag along with the push.
    git push --no-follow-tags origin "$tag"
elif [[ "$remote_tag" != "$(git rev-parse "$tag^{}")" ]]; then
    echo "error: tag $tag exists on origin at $remote_tag, different from the local tag" >&2
    exit 1
fi

args=(release create "$tag" "$out"/* --title "$tag" --generate-notes --verify-tag)
if [[ "$tag" == *-* ]]; then
    args+=(--prerelease)
fi
if [[ $draft -eq 1 ]]; then
    args+=(--draft)
fi

echo "==> Creating GitHub release $tag"
gh "${args[@]}"
echo "assets written to $out/"
