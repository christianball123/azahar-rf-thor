# Azahar RF for the AYN Thor (ArmadaOS)

Linux arm64 AppImage of [Azahar RF](https://github.com/rfandango/azahar-rf) (3DS) with the built-in
mods of the Android app: 60 / 120 FPS, 16:9, free camera and high detail models.

Right-click a game, choose **Properties**, then the **Mods** tab.

## Automatic updates

This repository looks for a new Azahar RF release every hour, builds it with the Mods menu, checks
that it starts, and publishes it. If a version cannot be built, an issue is opened and the last
working one stays. On the device:

    curl -fsSL https://raw.githubusercontent.com/christianball123/azahar-rf-thor/main/install.sh -o /tmp/azahar-rf.sh && bash /tmp/azahar-rf.sh

That installs the AppImage in `~/Applications` and looks for a new one after login and every 6 hours.
The app also looks for a new one each time it is opened (**Help > Update Azahar RF When Opened**).
`azahar-rf-update` looks now, `azahar-rf-update rollback` goes back a version, `azahar-rf-update off` stops it.

## Patches

- `patches/feral`: copies of [FeralAI's patches](https://github.com/FeralAI/azahar-rf-drm-lease-appimage)
  (second screen, fixes, and the Mods tab: right-click a game > Properties > Mods). The newest ones are
  used when they fit.
- `patches/1001`: every image of the 120 FPS mods shown on Linux and in Game Mode
- `patches/1002`: updating when opened; moves choices from the old Mods menu into the Mods tab

Packaged with [Azahar-AppImage-Enhanced](https://github.com/pkgforge-dev/Azahar-AppImage-Enhanced).
Unofficial: do not report problems with it to Azahar or Azahar RF. GPLv2 or later, as Azahar.
