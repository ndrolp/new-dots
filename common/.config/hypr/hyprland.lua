-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki
require("modules.appearence.blur")
-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")
--
require("modules.rules.workspaces")
require("modules.rules.windows")
require("modules.rules.apps")

---------------------
---- MY PROGRAMS ----
---------------------

-------------------
---- AUTOSTART ----
-------------------
---

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function()
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("cliphist wipe")
	hl.exec_cmd("systemctl --user start hyprpolkitagent")
	hl.exec_cmd("wl-paste --type text --watch cliphist store ")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("bash -c 'playerctl metadata artist && playerctl metadata title'")
	hl.exec_cmd("udiskie --tray --notify")
	hl.exec_cmd("awww-daemon")
	hl.exec_cmd("~/.config/quickshell/start.sh")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "34")
hl.env("XCURSOR_THEME", "Capitaine Cursors")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Capitaine Cursors")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
-- GTK3 apps export their menus as org.gtk.Menus for the bar's app menu, found through the _GTK_*
-- properties of their X11 windows or, on Wayland, among their D-Bus objects. Apps that use DBusMenu
-- instead (Electron, Java, Qt on X11) register with com.canonical.AppMenu.Registrar, which D-Bus
-- activation starts on first use: vala-panel-appmenu-registrar ships its service file, so it needs
-- no autostart line.
hl.env("GTK_MODULES", "appmenu-gtk-module")

hl.config({
	cursor = {
		no_hardware_cursors = 1, --.55 hotfix
	},
})
-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

hl.config({
	ecosystem = {
		enforce_permissions = true,
	},
})

hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
hl.permission("/usr/(bin|local/bin)/hyprlock", "screencopy", "allow")
-- The colour picker (Super/Alt+Shift+C) reads the screen.
hl.permission("/usr/(bin|local/bin)/hyprpicker", "screencopy", "allow")
-- The shell's window previews (overview, window switcher) are screen captures.
hl.permission("/usr/(bin|local/bin)/quickshell", "screencopy", "allow")
-- The shell's screen capture uses these when they're installed: quickshell/components/panels/ScreenCapture.qml
hl.permission("/usr/(bin|local/bin)/wf-recorder", "screencopy", "allow")
hl.permission("/usr/(bin|local/bin)/wayshot", "screencopy", "allow")
-- Apps that share the screen through the portal (browsers, Discord, OBS) are covered by its rule
-- above; the portal's own picker remembers a choice for apps that keep restore tokens: xdph.conf.
hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
	general = {
		-- Gaps come from the Windows section of the shell's settings: modules/appearence/windows.lua

		-- Border size comes from the Windows section (modules/appearence/windows.lua), its colours from
		-- the colorscheme: modules/appearence/borders.lua

		-- Set to true to enable resizing windows by clicking and dragging on borders and gaps
		resize_on_border = false,

		-- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
		allow_tearing = false,

		layout = "scrolling",
	},

	decoration = {
		-- Rounding comes from the Windows section: modules/appearence/windows.lua
		rounding_power = 2,

		-- Focused and unfocused window opacity and whether shadows show come from the Windows section
		-- of the shell's settings: modules/appearence/windows.lua

		shadow = {
			range = 2,
			render_power = 3,
			color = 0xee1a1a1a,
		},
	},

	animations = {
		enabled = true,
	},
})

require("modules.appearence.borders")
require("modules.animations.core")
-- After the animations: its workspace switch uses their curves.
require("modules.appearence.windows").apply()

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
	dwindle = {
		preserve_split = true, -- You probably want this
	},
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
-- Master is the centered layout (toggled per workspace with ALT+o): modules/layouts/centered.lua
require("modules.layouts.centered").install()

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
	scrolling = {
		fullscreen_on_one_column = true,
	},
})

----------------
----  MISC  ----
----------------

hl.config({
	misc = {
		force_default_wallpaper = -1, -- Set to 0 or 1 to disable the anime mascot wallpapers
		disable_hyprland_logo = false, -- If true disables the random hyprland logo / anime girl background. :(
		allow_session_lock_restore = true, -- Lets hyprlock take over if the shell's lock screen dies while locked.
	},
})

hl.config({
	render = {
		-- Don't auto-switch the monitor to HDR on fullscreen: SDR video (YouTube) looked washed out.
		cm_auto_hdr = 0,
	},
})

---------------
---- INPUT ----
---------------

hl.config({
	input = {
		kb_layout = "es",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",

		follow_mouse = 1,

		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

		touchpad = {
			natural_scroll = true,
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------
---
require("modules.keybinds.core")
require("modules.keybinds.apps")

-- Scroll through existing workspaces with mainMod + scroll
-- Move/resize windows with mainMod + LMB/RMB and dragging

-- Laptop multimedia keys for volume and LCD brightness

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
	-- Ignore maximize requests from all apps. You'll probably like this.
	name = "suppress-maximize-events",
	match = { class = ".*" },

	suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},

	no_focus = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },

	move = "20 monitor_h-120",
	float = true,
})

-----------------------
---- MONITOR SETUP ----
-----------------------

-- Applies the saved monitor setup. It comes last so an error here can't stop the keybinds from
-- registering, which would trip Hyprland's emergency mode.
require("modules.monitors.apply").install({})
