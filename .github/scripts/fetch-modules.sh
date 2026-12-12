#!/usr/bin/env bash
# Clones each module's documentation source into modules/ for the Jekyll build.
set -euo pipefail

active_modules=(
    "AtlassianPS.Configuration"
    "ConfluencePS"
    "JiraAgilePS"
    "JiraPS"
)

# Archived repositories are read-only, so their default branch cannot change.
archived_modules=(
    "BitbucketPS"
    "HipChatPS"
)

modules_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/modules"

# The release workflow creates the tag before it publishes the module,
# so only a published release identifies the version users can install.
latest_release_tag() {
    local url="https://api.github.com/repos/AtlassianPS/$1/releases/latest"

    # Anonymous API calls share a small rate limit per IP address, which hosted runners share.
    if [[ -n "${GITHUB_TOKEN:-}" ]]; then
        curl --fail --silent --show-error --location --header "Authorization: Bearer $GITHUB_TOKEN" "$url"
    else
        curl --fail --silent --show-error --location "$url"
    fi | ruby -rjson -e 'puts JSON.parse($stdin.read).fetch("tag_name")'
}

# Clones the given tag, or the default branch when no tag is given.
clone_module() {
    local module="$1"
    local tag="${2:-}"
    local url="https://github.com/AtlassianPS/$module.git"
    local target="$modules_dir/$module"

    if [[ -n "$tag" ]]; then
        git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$tag" "$url" "$target"
    else
        git -c advice.detachedHead=false clone --quiet --depth 1 "$url" "$target"
    fi

    printf '%s: %s at %s\n' "$module" "${tag:-default branch}" "$(git -C "$target" rev-parse --short HEAD)"
    rm -rf "$target/.git"
}

# Clones made by this script have no .git, so a .git here is a former submodule checkout that may hold work.
for checkout in "$modules_dir"/*/.git; do
    if [[ -e "$checkout" ]]; then
        printf 'error: %s is a Git checkout. Move it out of modules/ and run this script again.\n' "${checkout%/.git}" >&2
        exit 1
    fi
done

rm -rf "$modules_dir"
mkdir -p "$modules_dir"

for module in "${active_modules[@]}"; do
    if ! tag="$(latest_release_tag "$module")"; then
        printf 'error: cannot find the latest release of %s.\n' "$module" >&2
        exit 1
    fi
    clone_module "$module" "$tag"
done

for module in "${archived_modules[@]}"; do
    clone_module "$module"
done
