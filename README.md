# Android patches for Exynos 9810 on mainline

Changes to LineageOS 24.0 for the Galaxy S9+ (star2lte) with a mainline kernel. They are kept as
patches, so that the source comes from LineageOS and stays up to date.

| Project | Changes |
| --- | --- |
| `frameworks/base` | Iris unlock and iris in system prompts, see-through shade without blur, media player fix, USB accessory mode without a kernel driver |
| `frameworks/libs/systemui` | An option for app icons without a plate behind them |
| `packages/apps/Launcher3` | Space between the hotseat and navigation buttons, an option for the wallpaper shadows |
| `packages/overlays/Lineage` | Roboto instead of Google Sans Flex |

## Use

Clone this repository anywhere, then run this after every `repo sync`:

    ./apply.sh /path/to/lineage

The script skips the patches that are already applied. If one of them no longer fits, it says so and
leaves every project as it was. It does not run on a project with uncommitted changes.

## Base

The patches were made on these commits of LineageOS `lineage-24.0`:

- `frameworks/base`: `a13cf5bff16adc794aabde96c1855f2851fcbd4f`
- `frameworks/libs/systemui`: `0e181d3d5dd8456ee158d9ac8725d9cd59fecd28`
- `packages/apps/Launcher3`: `e8af433fa8f0dcfeb01d304e827dd3f5d990d5d1`
- `packages/overlays/Lineage`: `9e5784b30e406feca0b424ce2adda39adacc1612`

## Update the patches

The patches of a project are in the folder of the same name below `patches`. Commit the change in the
project with a `Change-Id`, then export all its commits on top of LineageOS again. For example:

    rm patches/frameworks/base/*.patch
    git -C /path/to/lineage/frameworks/base format-patch --zero-commit --no-signature \
        -o "$PWD/patches/frameworks/base" <lineage commit>..HEAD
