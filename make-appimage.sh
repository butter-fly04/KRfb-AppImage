#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q krfb | awk '{print $2; exit}')
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/krfb.svgz
export DESKTOP=/usr/share/applications/org.kde.krfb.desktop
export STARTUPWMCLASS=krfb
export DEPLOY_KF=1

# Deploy dependencies. KRfb loads its input and framebuffer backends at
# runtime, so pass them explicitly to bundle their dependencies as well.
quick-sharun \
	/usr/bin/krfb                                         \
	/usr/bin/krfb-virtualmonitor                          \
	/usr/share/krfb                                        \
	/usr/lib/qt6/plugins/krfb/events/x11.so                 \
	/usr/lib/qt6/plugins/krfb/events/xdp.so                 \
	/usr/lib/qt6/plugins/krfb/framebuffer/pw.so             \
	/usr/lib/qt6/plugins/krfb/framebuffer/xcb.so

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
quick-sharun --test ./dist/*.AppImage
