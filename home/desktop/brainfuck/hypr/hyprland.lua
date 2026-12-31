local mod = "SUPER"
local function run(key, cmd, opts) hl.bind(key, hl.dsp.exec_cmd(cmd), opts) end
local function panel(key, name) run(key, "qs -c brainfuck ipc call shell toggle " .. name) end

hl.on("hyprland.start", function()
  hl.exec_cmd("qs -c brainfuck")
  hl.exec_cmd("wl-paste --watch cliphist store")
  hl.exec_cmd("hypridle")
end)

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.config({
  general = { gaps_in = 5, gaps_out = 12, border_size = 2,
    col = { active_border = { colors = { "rgba(e8695aee)", "rgba(d9b677cc)" }, angle = 45 }, inactive_border = "rgba(2c403f88)" } },
  decoration = { rounding = 12, shadow = { enabled = false }, blur = { enabled = false } },
  input = { repeat_delay = 200, repeat_rate = 40, touchpad = { natural_scroll = true } },
  misc = { disable_hyprland_logo = true },
})

hl.curve("dive", { type = "bezier", points = { {0.05, 0.7}, {0.1, 1} } })
hl.curve("surface", { type = "bezier", points = { {0.3, 0}, {0.8, 0.15} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 5, bezier = "dive", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "surface", style = "popin 85%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "dive" })
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "dive" })
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "dive" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "dive", style = "slidefade 20%" })
-- the shell animates its own surfaces
hl.layer_rule({ match = { namespace = "^brainfuck-.*" }, no_anim = true })

run(mod .. " + Return", "kitty")
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + M", hl.dsp.exit())

panel(mod .. " + D", "Launcher")
panel(mod .. " + Tab", "Anatomy")
panel(mod .. " + I", "Detective")
panel(mod .. " + M", "Morgue")
panel(mod .. " + B", "Bench")
panel(mod .. " + W", "Walls")
panel(mod .. " + V", "Clip")
panel(mod .. " + A", "Control")
panel(mod .. " + slash", "Keys")
run(mod .. " + SHIFT + C", "qs -c brainfuck ipc call shell pick")
run(mod .. " + Escape", "loginctl lock-session")
run("Print", 'grim -g "$(slurp)" - | wl-copy')

for key, dir in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
  hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
  hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end
for i = 1, 6 do
  hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
  hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

local held = { locked = true, repeating = true }
run("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", held)
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", held)
run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
run("XF86MonBrightnessUp", "brightnessctl set 5%+ && qs -c brainfuck ipc call shell brightness", held)
run("XF86MonBrightnessDown", "brightnessctl set 5%- && qs -c brainfuck ipc call shell brightness", held)
