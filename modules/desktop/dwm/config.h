#include <X11/XF86keysym.h>

static const unsigned int borderpx = 2;
static const unsigned int snap = 32;
static const int showbar = 1;
static const int topbar = 1;
static const char *fonts[] = {"JetBrainsMono Nerd Font:size=11"};
static const char dmenufont[] = "JetBrainsMono Nerd Font:size=11";

static char dmenumon[2] = "0";
static const char *dmenucmd[] = {
    "dmenu_run", "-m",  dmenumon,   "-fn", dmenufont, "-nb", col_base,
    "-nf",       col_text, "-sb", col_accent, "-sf", col_base, NULL};

static const char *colors[][3] = {
    [SchemeNorm] = {col_text, col_base, col_surface},
    [SchemeSel] = {col_base, col_accent, col_accent},
};

static const char *tags[] = {"1", "2", "3", "4", "5", "6", "7", "8", "9"};

static const Rule rules[] = {
    {"Gimp", NULL, NULL, 0, 1, -1},
};

static const float mfact = 0.55;
static const int nmaster = 1;
static const int resizehints = 1;
static const int lockfullscreen = 1;
static const int refreshrate = 120;

static const Layout layouts[] = {
    {"3==D", tile},
    {"><>", NULL},
    {"[M]", monocle},
};

#define MODKEY Mod4Mask
#define TAGKEYS(KEY, TAG)                                                      \
  {MODKEY, KEY, view, {.ui = 1 << TAG}},                                       \
      {MODKEY | ControlMask, KEY, toggleview, {.ui = 1 << TAG}},               \
      {MODKEY | ShiftMask, KEY, tag, {.ui = 1 << TAG}},                        \
      {MODKEY | ControlMask | ShiftMask, KEY, toggletag, {.ui = 1 << TAG}},

#define SHCMD(cmd)                                                             \
  {                                                                            \
    .v = (const char *[]) { "/bin/sh", "-c", cmd, NULL }                       \
  }

/* falls back to a plain window when the alacritty daemon is not running */
static const char *termcmd[] = {
    "/bin/sh", "-c", "alacritty msg create-window || exec alacritty", NULL};
static const char *launchcmd[] = {"rofi", "-show", "drun", NULL};
static const char *filecmd[] = {"nautilus", "--new-window", NULL};
static const char *browser[] = {"zen-beta", NULL};
static const char *flameshot[] = {"flameshot", "gui", NULL};
static const char *flameshotFull[] = {"flameshot", "full", "-c", NULL};

/* -n1 stops the screen from going fully black at 0% */
static const char *brightup[] = {"brightnessctl", "-n1", "set", "5%+", NULL};
static const char *brightdown[] = {"brightnessctl", "-n1", "set", "5%-", NULL};

static const char *notif_close[] = {"dunstctl", "close", NULL};
static const char *notif_close_all[] = {"dunstctl", "close-all", NULL};
static const char *notif_history[] = {"dunstctl", "history-pop", NULL};
static const char *notif_dnd[] = {"dunstctl", "set-paused", "toggle", NULL};

static const char *music_play[] = {"playerctl", "play-pause", NULL};
static const char *music_next[] = {"playerctl", "next", NULL};
static const char *music_prev[] = {"playerctl", "previous", NULL};

static const Key keys[] = {
    {MODKEY, XK_d, spawn, {.v = launchcmd}},
    {MODKEY | ShiftMask, XK_d, spawn, {.v = dmenucmd}},
    {MODKEY, XK_e, spawn, {.v = filecmd}},
    {MODKEY, XK_Return, spawn, {.v = termcmd}},
    {MODKEY | ShiftMask, XK_f, spawn, {.v = browser}},
    {MODKEY, XK_Print, spawn, {.v = flameshot}},
    {MODKEY | ShiftMask, XK_Print, spawn, {.v = flameshotFull}},

    {MODKEY, XK_n, spawn, {.v = notif_close}},
    {MODKEY | ShiftMask, XK_n, spawn, {.v = notif_close_all}},
    {MODKEY | ControlMask, XK_n, spawn, {.v = notif_history}},
    {MODKEY | ControlMask | ShiftMask, XK_n, spawn, {.v = notif_dnd}},

    {MODKEY, XK_backslash, spawn, {.v = music_play}},
    {MODKEY, XK_bracketright, spawn, {.v = music_next}},
    {MODKEY, XK_bracketleft, spawn, {.v = music_prev}},
    {0, XF86XK_AudioPlay, spawn, {.v = music_play}},
    {0, XF86XK_AudioNext, spawn, {.v = music_next}},
    {0, XF86XK_AudioPrev, spawn, {.v = music_prev}},

    {0, XF86XK_AudioRaiseVolume, spawn, SHCMD(VOLUME_UP)},
    {0, XF86XK_AudioLowerVolume, spawn, SHCMD(VOLUME_DOWN)},
    {0, XF86XK_AudioMute, spawn, SHCMD(VOLUME_MUTE)},
    {0, XF86XK_MonBrightnessUp, spawn, {.v = brightup}},
    {0, XF86XK_MonBrightnessDown, spawn, {.v = brightdown}},

    {MODKEY, XK_b, togglebar, {0}},
    {MODKEY, XK_j, focusstack, {.i = +1}},
    {MODKEY, XK_k, focusstack, {.i = -1}},
    {MODKEY, XK_i, incnmaster, {.i = +1}},
    {MODKEY | ShiftMask, XK_i, incnmaster, {.i = -1}},
    {MODKEY, XK_h, setmfact, {.f = -0.05}},
    {MODKEY, XK_l, setmfact, {.f = +0.05}},
    {MODKEY | ShiftMask, XK_Return, zoom, {0}},
    {MODKEY, XK_Tab, view, {0}},
    {MODKEY, XK_q, killclient, {0}},
    {MODKEY, XK_t, setlayout, {.v = &layouts[0]}},
    {MODKEY, XK_f, setlayout, {.v = &layouts[1]}},
    {MODKEY, XK_m, setlayout, {.v = &layouts[2]}},
    {MODKEY, XK_space, setlayout, {0}},
    {MODKEY | ShiftMask, XK_space, togglefloating, {0}},

    {MODKEY, XK_0, view, {.ui = ~0}},
    {MODKEY | ShiftMask, XK_0, tag, {.ui = ~0}},
    {MODKEY, XK_comma, focusmon, {.i = -1}},
    {MODKEY, XK_period, focusmon, {.i = +1}},
    {MODKEY | ShiftMask, XK_comma, tagmon, {.i = -1}},
    {MODKEY | ShiftMask, XK_period, tagmon, {.i = +1}},
    TAGKEYS(XK_1, 0)
    TAGKEYS(XK_2, 1)
    TAGKEYS(XK_3, 2)
    TAGKEYS(XK_4, 3)
    TAGKEYS(XK_5, 4)
    TAGKEYS(XK_6, 5)
    TAGKEYS(XK_7, 6)
    TAGKEYS(XK_8, 7)
    TAGKEYS(XK_9, 8)
    {MODKEY | ShiftMask, XK_q, quit, {0}},
};

static const Button buttons[] = {
    {ClkLtSymbol, 0, Button1, setlayout, {0}},
    {ClkLtSymbol, 0, Button3, setlayout, {.v = &layouts[2]}},
    {ClkWinTitle, 0, Button2, zoom, {0}},
    {ClkStatusText, 0, Button2, spawn, {.v = termcmd}},
    {ClkClientWin, MODKEY, Button1, movemouse, {0}},
    {ClkClientWin, MODKEY, Button2, togglefloating, {0}},
    {ClkClientWin, MODKEY, Button3, resizemouse, {0}},
    {ClkTagBar, 0, Button1, view, {0}},
    {ClkTagBar, 0, Button3, toggleview, {0}},
    {ClkTagBar, MODKEY, Button1, tag, {0}},
    {ClkTagBar, MODKEY, Button3, toggletag, {0}},
};
