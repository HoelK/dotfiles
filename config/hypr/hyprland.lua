-- DOC : https://wiki.hypr.land/configuring/

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
    output		= "eDP-1",
    mode		= "1920x1080@60",
    position	= "0x0",
    scale		= 1,
})

hl.monitor({
    output		= "DP-1",
    mode		= "2560x1440@360",
    position	= "0x0",
    scale		= 1,
})


-- Default mirror fallback
hl.monitor({
	output		= "",
	mode		= "preferred",
	position	= "0x0",
	scale		= 1,
	mirror		= "eDP-1"
})

---------------------
------ PROGRAMS -----
---------------------

local terminal		= "kitty"
local browser		= "firefox"
local statusbar		= "waybar"
local newstatusbar	= "quickshell -p ~/.config/quickshell/bar -d"
local WPengine		= "hyprpaper"
local lockscreen	= "hyprlock"
local screenshot	= "hyprshot -m region"
local passmng		= "keepassxc"
local applauncher	= "fuzzel"
local filemanager	= "kitty yazi"
local discord		= "vesktop"

-- wlogout: 2x2 square buttons, centred on any screen size
local function logmenu()
	local mon  = hl.get_active_monitor()
	if not mon then return hl.exec_cmd("wlogout -b 2") end
	local w    = math.floor(mon.width / mon.scale)
	local h    = math.floor(mon.height / mon.scale)
	local size = math.floor(h * 0.32)	-- button size: 32% of screen height
	local gap  = 20						-- space between buttons
	local x    = math.floor((w - 2 * size - gap) / 2)
	local y    = math.floor((h - 2 * size - gap) / 2)
	hl.exec_cmd(string.format("wlogout -b 2 -c %d -r %d -T %d -B %d -L %d -R %d", gap, gap, y, y, x, x))
end

-------------------
---- AUTOSTART ----
-------------------

-- DOC : https://wiki.hypr.land/configuring/core/autostart/
hl.on("hyprland.start", function () 
  hl.exec_cmd(WPengine)
  hl.exec_cmd(newstatusbar)
  hl.exec_cmd(terminal)
end)

-------------------------------
------------ ENV --------------
-------------------------------

-- DOC : https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- DOC : https://wiki.hypr.land/configuring/core/config-options/

hl.config({
    general = {
        gaps_in		= 5,
        gaps_out	= 10,
        border_size	= 2,

        col		= {
            active_border	= "rgba(33ccffee)",
            inactive_border	= "rgba(595959aa)",
        },

        resize_on_border	= false,
        allow_tearing		= false,
        layout				= "dwindle",
    },

    decoration	= {
        rounding			= 10,
        rounding_power		= 2,

        active_opacity		= 1.0,
        inactive_opacity	= 1.0,

        shadow	= {
            enabled			= true,
            range			= 4,
            render_power	= 3,
            color			= 0xee1a1a1a,
        },

        blur	= {
            enabled			= true,
            size			= 3,
            passes			= 1,
            vibrancy		= 0.1696,
        },
    },

    animations = { enabled = true, },
})

-- DOC : https://wiki.hypr.land/configuring/core/animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 0.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- DOC : https://wiki.hypr.land/configuring/layouts/dwindle-layout/
hl.config({ dwindle = { preserve_split = true, }, })

-- DOC : https://wiki.hypr.land/configuring/layouts/master-layout/
hl.config({ master = { new_status = "master", }, })

-- DOC : https://wiki.hypr.land/configuring/layouts/scrolling-layout/
hl.config({ scrolling = { fullscreen_on_one_column = true, }, })

----------------
----  MISC  ----
----------------

hl.config({ misc = {
	disable_hyprland_logo = true,
	middle_click_paste = false,
}})

---------------
---- INPUT ----
---------------

hl.config({
    input = {
		-- Keyboard
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

		-- Mouse
        follow_mouse = 1,
        sensitivity = 0,

        touchpad = { natural_scroll = false },
    },
})

--Headset
hl.device({
    name    = "mediatek-inc-razer-blackshark-v2-hs-2.4",
    enabled = false,
})

-- Wacom tablet, driven by OpenTabletDriver in relative mode: the pen is a mouse.
hl.device({
	name			= "opentabletdriver-virtual-mouse",
	accel_profile	= "flat",
})

---------------------
---- KEYBINDINGS ----
---------------------
-- DOC : https://wiki.hypr.land/configuring/core/binds/

local mainMod = "SUPER"
local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())

hl.bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(lockscreen))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + Escape", logmenu)
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(passmng))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(applauncher))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(discord))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(filemanager))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("steam"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind("F10", hl.dsp.exec_cmd(screenshot))

-- Move focus
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

--Workspaces
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Audio
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2.5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 2.5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

----------------------
---- WINDOW RULES ----
----------------------
-- DOC : https://wiki.hypr.land/Configuring/Basics/Window-Rules/

hl.window_rule({
    name 			= "suppress-maximize-events",
    match			= { class = ".*" },

    suppress_event	= "maximize",
})


---------------------
------ LAYERS -------
---------------------

hl.layer_rule({ match = { namespace = "logout_dialog" },	blur = true })
hl.layer_rule({ match = { namespace = "launcher" },			blur = true, animation = "slide left" })
