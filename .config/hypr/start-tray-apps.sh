#!/bin/sh
set -eu

systemctl --user import-environment \
	DISPLAY \
	WAYLAND_DISPLAY \
	XDG_CURRENT_DESKTOP \
	XDG_SESSION_TYPE \
	XDG_SESSION_DESKTOP \
	HYPRLAND_INSTANCE_SIGNATURE

systemctl --user reset-failed xdg-desktop-portal-gtk.service
systemctl --user restart xdg-desktop-portal-gtk.service

if ! gdbus call \
	--session \
	--dest org.freedesktop.portal.Desktop \
	--object-path /org/freedesktop/portal/desktop \
	--method org.freedesktop.portal.Settings.Read \
	org.freedesktop.appearance color-scheme | grep -q 'uint32 1'
then
	printf '%s\n' 'Desktop settings portal is not reporting prefer-dark; tray apps were not started.' >&2
	exit 1
fi

systemctl --user start warp-taskbar.service
systemctl --user restart k1drive-tray.service
