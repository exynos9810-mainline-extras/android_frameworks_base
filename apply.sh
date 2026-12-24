#!/bin/bash
#
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Applies the patches to an Android source tree. Run it after every repo sync. The patches for
# <top>/some/project are in patches/some/project. Patches that are there already are left alone. It
# applies either all missing patches or none.
#
# usage: apply.sh [top of the source tree]    (default: $ANDROID_BUILD_TOP, or this directory)

set -e

patches=$(cd "$(dirname "$0")/patches" && pwd)
top=${1:-${ANDROID_BUILD_TOP:-$PWD}}
top=$(cd "$top" && pwd)

fail() {
    echo "error: $*" >&2
    exit 1
}

mapfile -t projects < <(cd "$patches" && find . -name '*.patch' -printf '%P\n' | sed 's,/[^/]*$,,' | sort -u)
[ ${#projects[@]} -gt 0 ] || fail "no patches in $patches"

# Look at every project before the first change. Never touch an operation or changes of someone else.
for project in "${projects[@]}"; do
    target=$top/$project
    [ -e "$target/.git" ] || fail "no git repository at $target; pass the top of the source tree"
    gitdir=$(git -C "$target" rev-parse --absolute-git-dir)
    if [ -d "$gitdir/rebase-apply" ] || [ -d "$gitdir/rebase-merge" ]; then
        fail "a git am or rebase is in progress in $target; finish or abort it first"
    fi
    git -C "$target" diff --quiet HEAD -- ||
        fail "$target has uncommitted changes; commit or stash them first"
done

# git am needs a committer; the author comes from the patch.
if ! git config user.email > /dev/null; then
    export GIT_COMMITTER_NAME=${GIT_COMMITTER_NAME:-exynos9810-patches}
    export GIT_COMMITTER_EMAIL=${GIT_COMMITTER_EMAIL:-exynos9810-patches@localhost}
fi

changed=()
before=()
undo() {
    for i in "${!changed[@]}"; do
        git -C "${changed[$i]}" reset -q --keep "${before[$i]}"
    done
}

for project in "${projects[@]}"; do
    target=$top/$project
    # A patch is there when a recent commit has its Change-Id.
    applied=$(git -C "$target" log -n 1000 --format=%B | sed -n 's/^Change-Id: //p')
    missing=()
    for patch in "$patches/$project"/*.patch; do
        id=$(sed -n '/^---$/q; s/^Change-Id: //p' "$patch" | tail -n 1)
        [ -n "$id" ] || { undo; fail "$project/$(basename "$patch") has no Change-Id"; }
        grep -qxF "$id" <<< "$applied" || missing+=("$patch")
    done
    if [ ${#missing[@]} -eq 0 ]; then
        echo "$project: already applied"
        continue
    fi
    head=$(git -C "$target" rev-parse HEAD)
    if ! git -C "$target" am --3way "${missing[@]}"; then
        git -C "$target" am --abort
        undo
        fail "a patch does not fit this version of $project; nothing was changed"
    fi
    changed+=("$target")
    before+=("$head")
    echo "$project: applied ${#missing[@]} patch(es)"
done
