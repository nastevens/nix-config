------------------
---- MONITORS ----
------------------

hl.monitor({
    output = "DP-2",
    mode = "5120x1440@120",
    position = "auto",
    scale = "auto",
})

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("dunst")
end)

---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout = "us",

        -- -1.0 .. 1.0, 0 = no modification.
        sensitivity = 0,

        -- 2 = focus only changes on click.
        follow_mouse = 2,

        -- Don't change focus until click even if window is floating.
        float_switch_override_focus = 0,

        -- If all windows in special are floating, allows selecting windows
        -- "below" the special workspace.
        special_fallthrough = true,
    },
})

hl.config({
    cursor = {
        hide_on_key_press = true,
    },
})

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 5,
        border_size = 2,

        col = {
            active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        layout = "master",
    },

    decoration = {
        rounding = 3,
        dim_inactive = true,
        dim_strength = 0.2,

        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = 0xee1a1a1a, -- rgba(1a1a1aee)
        },
    },

    animations = {
        enabled = true,
    },
})

hl.curve("ease", { type = "bezier", points = { { 0.4, 0.02 }, { 0.21, 1 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 3.5, bezier = "ease", style = "popin" })
hl.animation({ leaf = "border", enabled = true, speed = 6, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "ease" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "ease" })

----------------
---  LAYOUT  ---
----------------

hl.config({
    master = {
        mfact = 0.50,
        new_on_top = true,
        new_status = "inherit",
        orientation = "center",
        slave_count_for_center_master = 0,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        anr_missed_pings = 15, -- ANR default of 5 is a bit impatient
        disable_autoreload = true, -- not useful when Nix-managed
        disable_hyprland_logo = true,
        key_press_enables_dpms = true,
        force_default_wallpaper = 0,
    },
})

---------------------
---- KEYBINDINGS ----
---------------------

local function keymod_fn(keys)
    assert(type(keys) == "table")
    local mod_string = table.concat(keys, " + ")
    return function(...)
        local parts = { mod_string }
        for i = 1, select("#", ...) do
            parts[#parts + 1] = tostring(select(i, ...))
        end
        return table.concat(parts, " + ")
    end
end

local super = keymod_fn({ "SUPER" })
local alt_super = keymod_fn({ "ALT", "SUPER" })
local ctrl_super = keymod_fn({ "CTRL", "SUPER" })
local shift_super = keymod_fn({ "SHIFT", "SUPER" })
local ctrl_shift_super = keymod_fn({ "CTRL", "SHIFT", "SUPER" })

local function calculator()
    return hl.dsp.exec_cmd("alacritty --class Calculator -e wcalc --color", {
        float = true,
        move = { "monitor_w-1000", "monitor_h*0.25" },
        size = { 500, "monitor_h*0.5" },
    })
end

-- Functional keybinds
hl.bind(super("Return"), hl.dsp.exec_cmd("alacritty"))
hl.bind(super("B"), hl.dsp.exec_cmd("firefox"))
hl.bind(super("C"), calculator())
hl.bind(super("F"), hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(super("V"), hl.dsp.window.float({ action = "toggle" }))
hl.bind(ctrl_shift_super("Q"), hl.dsp.window.close())
hl.bind(ctrl_shift_super("E"), hl.dsp.exec_cmd("hyprshutdown"))
hl.bind(super("P"), hl.dsp.exec_cmd("rofi -show drun"))
hl.bind(super("S"), hl.dsp.workspace.toggle_special())
hl.bind(super("G"), hl.dsp.group.toggle())

-- Sound-related keybinds
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pamixer -t"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true, long_press = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl position 5+"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true, long_press = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl position 5-"), { locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pamixer -d 2"), { locked = true, repeating = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pamixer -i 2"), { locked = true, repeating = true })

-- Tab to switch between windows, including floating
hl.bind(super("Tab"), hl.dsp.window.cycle_next())
hl.bind(shift_super("Tab"), hl.dsp.window.cycle_next({ next = false }))

-- Move focus with mainMod + arrow keys / vim keys
for dir, key in pairs({
    left = "H",
    down = "J",
    up = "K",
    right = "L",
}) do
    hl.bind(super(dir), hl.dsp.focus({ direction = dir }))
    hl.bind(super(key), hl.dsp.focus({ direction = dir }))
end

-- Switch workspaces / move windows with mainMod (+ SHIFT) + [1-5]
for i = 1, 5 do
    hl.bind(super(i), hl.dsp.focus({ workspace = i }))
    hl.bind(shift_super(i), hl.dsp.window.move({ workspace = i }))
end

-- Resize active window with mainMod + Ctrl
local repeating = { repeating = true }
hl.bind(ctrl_super("L"), hl.dsp.window.resize({ x = 20, y = 0, relative = true }), repeating)
hl.bind(ctrl_super("H"), hl.dsp.window.resize({ x = -20, y = 0, relative = true }), repeating)
hl.bind(ctrl_super("K"), hl.dsp.window.resize({ x = 0, y = 20, relative = true }), repeating)
hl.bind(ctrl_super("J"), hl.dsp.window.resize({ x = 0, y = -20, relative = true }), repeating)

-- Swap active window in specified direction
hl.bind(shift_super("L"), hl.dsp.window.swap({ direction = "right" }))
hl.bind(shift_super("H"), hl.dsp.window.swap({ direction = "left" }))
hl.bind(shift_super("K"), hl.dsp.window.swap({ direction = "up" }))
hl.bind(shift_super("J"), hl.dsp.window.swap({ direction = "down" }))

-- Master layout
hl.bind(super("A"), hl.dsp.layout("focusmaster previous"))
hl.bind(shift_super("A"), hl.dsp.layout("swapwithmaster"))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(super("mouse:272"), hl.dsp.window.drag(), { mouse = true })
hl.bind(super("mouse:273"), hl.dsp.window.resize(), { mouse = true })
hl.bind(alt_super("mouse:272"), hl.dsp.window.resize(), { mouse = true })

-------------------------------
---- WINDOWS AND WORKSPACES ----
-------------------------------

-- Launch chat programs on workspace 4
local chat = {
    "[Dd]iscord",
    "[Ee]lement",
    "[Ss]ignal",
    "[Ss]lack",
    "org.telegram.desktop",
}
for _, cls in ipairs(chat) do
    hl.window_rule({
        match = { initial_class = cls },
        workspace = "4 silent",
    })
end

-- Prevent Deluge from popping fullscreen when adding a torrent
hl.window_rule({
    match = { title = ".*Deluge.*" },
    suppress_event = "fullscreen maximize activate activatefocus fullscreenoutput",
})

-- Launch Freeplane tiled (it forces floating mode normally for some reason)
hl.window_rule({
    match = { title = ".*Freeplane.*" },
    tile = true,
})

-- Floating windows with image previews in terminal
hl.window_rule({
    name = "float-ueberzug",
    match = { class = "ueberzugpp_.*" },
    float = true,
    border_size = 0,
    decorate = false,
    no_anim = true,
    no_focus = true,
    no_initial_focus = true,
    move = { -1000, -1000 },
})
