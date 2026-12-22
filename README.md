# frameworks/base patches for Exynos 9810 on mainline

Changes to LineageOS 24.0 `frameworks/base` for the Galaxy S9+ (star2lte) with a mainline kernel.
They are kept as patches, so that the source comes from LineageOS and stays up to date.

## Use

Clone this repository anywhere, then run this after every `repo sync`:

    ./apply.sh /path/to/lineage

The script skips the patches that are already applied. If one of them no longer fits, it says so and
leaves `frameworks/base` as it was. It does not run on a tree with uncommitted changes.

## Base

The patches were made on LineageOS `lineage-24.0` at commit
`a13cf5bff16adc794aabde96c1855f2851fcbd4f`.

## Update the patches

Commit the change in `frameworks/base` with a `Change-Id`, then export all commits on top of
LineageOS again:

    rm patches/*.patch
    git -C /path/to/lineage/frameworks/base format-patch --zero-commit --no-signature \
        -o "$PWD/patches" <lineage commit>..HEAD
