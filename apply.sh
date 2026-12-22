#!/bin/bash
#
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Applies the patches to frameworks/base of an Android source tree. Run it after every repo sync.
# Patches that are there already are left alone. It applies either all missing patches or none.
#
# usage: apply.sh [top of the source tree]    (default: $ANDROID_BUILD_TOP, or this directory)

set -e

patches=$(cd "$(dirname "$0")/patches" && pwd)
top=${1:-${ANDROID_BUILD_TOP:-$PWD}}
target=$top/frameworks/base

fail() {
    echo "error: $*" >&2
    exit 1
}

[ -e "$target/.git" ] || fail "no git repository at $target; pass the top of the source tree"
cd "$target"

# Never touch an operation or changes of someone else.
gitdir=$(git rev-parse --git-dir)
if [ -d "$gitdir/rebase-apply" ] || [ -d "$gitdir/rebase-merge" ]; then
    fail "a git am or rebase is in progress in $target; finish or abort it first"
fi
git diff --quiet HEAD -- || fail "$target has uncommitted changes; commit or stash them first"

# A patch is there when a recent commit has its Change-Id.
applied=$(git log -n 1000 --format=%B | sed -n 's/^Change-Id: //p')
missing=()
for patch in "$patches"/*.patch; do
    id=$(sed -n '/^---$/q; s/^Change-Id: //p' "$patch" | tail -n 1)
    [ -n "$id" ] || fail "$(basename "$patch") has no Change-Id"
    if grep -qxF "$id" <<< "$applied"; then
        echo "already applied: $(basename "$patch")"
    else
        missing+=("$patch")
    fi
done

if [ ${#missing[@]} -eq 0 ]; then
    echo "nothing to do"
    exit 0
fi

# git am needs a committer; the author comes from the patch.
if ! git config user.email > /dev/null; then
    export GIT_COMMITTER_NAME=${GIT_COMMITTER_NAME:-exynos9810-patches}
    export GIT_COMMITTER_EMAIL=${GIT_COMMITTER_EMAIL:-exynos9810-patches@localhost}
fi

if ! git am --3way "${missing[@]}"; then
    git am --abort
    fail "a patch does not fit this version of frameworks/base; nothing was changed"
fi
echo "applied ${#missing[@]} patch(es) to $target"
