# Azahar RF for the AYN Thor (ArmadaOS)

Linux arm64 AppImage of [Azahar RF](https://github.com/rfandango/azahar-rf) (3DS) with the built-in
mods of the Android app: 60 / 120 FPS, 16:9, free camera and high detail models.

Right-click a game in the list and choose **Mods...**. Choices are used the next time the game starts.
Games with built-in mods have the entry in bold.

## Automatic updates

This repository looks for a new Azahar RF release every hour, builds it with the Mods menu, checks
that it starts, and publishes it. If a version cannot be built, an issue is opened and the last
working one stays. On the device:

    curl -fsSL https://raw.githubusercontent.com/christianball123/azahar-rf-thor/main/install.sh -o /tmp/azahar-rf.sh && bash /tmp/azahar-rf.sh

That installs the AppImage in `~/Applications` and looks for a new one after login and every 6 hours.
The app also looks for a new one each time it is opened (**Help > Update Azahar RF When Opened**).
`azahar-rf-update` looks now, `azahar-rf-update rollback` goes back a version, `azahar-rf-update off` stops it.

## Patches

- `patches/0001` to `0009`: second screen (DRM lease) and fixes, from
  [FeralAI/azahar-rf-drm-lease-appimage](https://github.com/FeralAI/azahar-rf-drm-lease-appimage)
- `patches/0010` to `0012`: the Mods menu, the mods packed into the program, every image shown at 120 Hz, and
  updating when opened

Packaged with [Azahar-AppImage-Enhanced](https://github.com/pkgforge-dev/Azahar-AppImage-Enhanced).
Unofficial: do not report problems with it to Azahar or Azahar RF. GPLv2 or later, as Azahar.
