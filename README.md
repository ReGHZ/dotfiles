# dotfiles

Minimal Hyprland rice with **dynamic Material You colors**: every color in every
component is generated from the current wallpaper by matugen (+ pywal). Nothing
is hardcoded — change the wallpaper and the whole desktop follows.

Style: JetBrainsMono Nerd Font, square corners, no borders, uppercase labels in
brackets (`[ SYS ]`, `[PWR]`, `[07:35]`), braille bars `[⣿⣿⣿⡿⠀⠀]`.

Managed with GNU Stow. Built for **Arch / CachyOS** with **Hyprland 0.57+ (Lua config)**.

## what's inside

```
bin/        -> ~/.local/bin   walset (wallpaper picker), walset-backend, togglebar.sh,
                              hypr-exit, eww-panel-toggle, night-mode.sh,
                              media-focus (audio focus: a player starts -> others pause)
eww/        -> ~/.config/eww  left sysinfo panel shown on empty workspaces
hypr/       -> ~/.config/hypr hyprland (Lua), hyprlock, hypridle
kitty/      -> ~/.config/kitty
matugen/    -> ~/.config/matugen   color templates for every component
pipewire/   -> ~/.config/pipewire  hi-res: DAC rate follows the playing stream
                                   (allowed-rates + node.force-rate, notifications excluded)
rofi/       -> ~/.config/rofi      launcher, power menu, screenshot, clipboard,
                                   notes, wallpaper grid, waybar popups
swaync/     -> ~/.config/swaync    notification center
tests/      -> not stowed           bash tests for media-focus, dac indicator, force-rate, eww media/spectrum
waybar/     -> ~/.config/waybar    top bar (only when windows are open)
wireplumber/-> ~/.config/wireplumber  SNOWSKY Melody: all rates, hardware volume
xdg/        -> ~/.config/xdg-desktop-portal
wallpapers/ -> default wallpaper (not stowed, used as fallback)

legacy (not used anymore, don't stow): systemd/ uwsm/ autostart/
```

### how the desktop behaves

- **Empty workspace** → only the eww side panel (`[ SYS ]`: clock, stats, media,
  workspaces). `Super+W` hides it for a clean wallpaper view.
- **Window open** → eww closes, waybar appears.
- Waybar and eww are never shown together. `bin/.local/bin/togglebar.sh`
  (started by Hyprland) is the **only** thing that starts waybar; other scripts
  just `pkill waybar` and togglebar brings it back.
- Rofi menus opened from waybar drop down under the bar; the power menu
  (`Super+M`) opens in the screen center when there is no waybar.

## dependencies

**core**

```
hyprland hyprlock hypridle hyprsunset hyprpolkitagent hyprshutdown
waybar rofi swaync kitty
xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
```

`eww` (AUR) — the sysinfo panel.

**theming**

```
matugen awww imagemagick qt5ct qt6ct nwg-look
ttf-jetbrains-mono-nerd opendesktop-fonts papirus-icon-theme
```

`python-pywal16` (AUR) — provides `wal`. `opendesktop-fonts` is only for the
quote font in the eww panel (AR PL New Sung).

**scripts & widgets**

```
python python-gobject playerctl cava
jq curl libnotify
wl-clipboard cliphist grim slurp
brightnessctl wireplumber alsa-utils pipewire-pulse
networkmanager power-profiles-daemon upower udiskie pacman-contrib
```

**optional**

```
thunar neovim librewolf easyeffects ly
```

`swaylock-effects` (AUR, backup locker), `python-pywalfox` (AUR, browser colors).
Keybinds also launch `code` (VS Code) — change it in `hypr/.config/hypr/hyprland/keybinds.lua`.

### one-shot install

```bash
sudo pacman -S --needed \
  hyprland hyprlock hypridle hyprsunset hyprpolkitagent hyprshutdown \
  waybar rofi swaync kitty xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  matugen awww imagemagick qt5ct qt6ct nwg-look \
  ttf-jetbrains-mono-nerd opendesktop-fonts papirus-icon-theme \
  python python-gobject playerctl cava jq curl libnotify \
  wl-clipboard cliphist grim slurp brightnessctl wireplumber alsa-utils pipewire-pulse \
  networkmanager power-profiles-daemon upower udiskie pacman-contrib \
  stow git

paru -S --needed eww python-pywal16
```

## install

```bash
git clone https://github.com/ReGHZ/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

Back up anything that already exists (stow refuses to overwrite real files):

```bash
for d in eww hypr kitty matugen rofi swaync waybar; do
  [ -e ~/.config/$d ] && mv ~/.config/$d ~/.config/$d.bak
done
```

Stow the modules:

```bash
stow eww hypr kitty matugen rofi swaync waybar xdg
stow --no-folding bin pipewire wireplumber
```

For `pipewire` and `wireplumber`, move away any existing file with the same name
under `~/.config/pipewire/*.conf.d/` or `~/.config/wireplumber/wireplumber.conf.d/`
first, then `systemctl --user restart wireplumber pipewire pipewire-pulse`.

`--no-folding` for `bin` keeps `~/.local/bin` a real directory with one symlink
per script. Without it `~/.local/bin` itself becomes a symlink into the repo and
every program you install there (cargo, installers, ...) ends up inside your
dotfiles.

> Don't stow `systemd/`, `uwsm/` or `autostart/` — they are leftovers from older
> setups. `systemd/` in particular starts a second togglebar → two waybars.

### adjust for your machine

These files are specific to the original laptop (NVIDIA hybrid, two monitors):

- `hypr/.config/hypr/hyprland/monitors.lua` — set your outputs
  (`hyprctl monitors` lists them).
- `hypr/.config/hypr/hyprland/env.lua` — remove the NVIDIA lines
  (`LIBVA_DRIVER_NAME`, `__GLX_VENDOR_LIBRARY_NAME`, `NVD_BACKEND`) and
  `AQ_DRM_DEVICES` if you don't have that GPU setup, otherwise Hyprland may
  start on the wrong card or not at all.

## first run

Log into Hyprland, then press `Super+T` (or run `walset`).

`walset` shows a rofi grid of the images in `~/Pictures/Wallpapers/`. If that
folder is missing or empty, it falls back to the wallpaper shipped in
`wallpapers/`, so it works on a fresh install. Picking one runs
`walset-backend`, which:

1. sets the wallpaper on every monitor with awww
2. generates pywal colors (grayscale images get a monochrome scheme)
3. runs matugen → hyprland, waybar, eww, kitty, rofi, swaync, gtk, qt6ct,
   hyprlock, swaylock, ly and pywalfox colors are regenerated
4. reloads waybar/swaync

The generated color files are committed too, so everything works before the
first `walset` — the colors just won't match your wallpaper yet.

Add your own wallpapers to `~/Pictures/Wallpapers/` (jpg, png, webp).

## keybinds

| key | action |
| --- | --- |
| `Super+Return` | kitty |
| `Super+D` | app launcher (rofi) |
| `Super+E` | thunar |
| `Super+B` | librewolf |
| `Super+A` | clipboard history |
| `Super+X` | sticky note |
| `Super+T` | wallpaper picker / retheme |
| `Super+M` | power menu |
| `Super+L` | lock (hyprlock) |
| `Super+W` | hide/show eww panel |
| `Super+R` | restart waybar |
| `Super+N` | night mode (hyprsunset) |
| `Super+C` | close window |
| `Super+F` / `Super+V` | fullscreen / float |
| `Super+1..0` | workspace 1–10 (`+Shift` moves the window) |
| `Super+S` | scratchpad (`+Shift` moves the window) |
| `Print` | screenshot area (`Shift` full, `Ctrl` active window, `Alt` pick window, `Super` menu) |
| `Ctrl+Alt+arrows` | resize window |
| `Super+Shift+P` | force the screen back on (when stuck black) |

## extras

- **weather** — waybar `WTH:` uses wttr.in (location by IP, cached 30 min).
- **lockscreen** — hyprlock, colors from matugen; `swaylock-effects` as backup.
- **idle** — hypridle: dim at 2.5 min, lock at 5 min, backlight off at 6 min.
- **logout/poweroff** — `hypr-exit [logout|poweroff|reboot]` stops the
  daemons cleanly, then calls hyprshutdown.
- **ly greeter colors** (optional, system-level) — matugen writes
  `~/.config/ly-colors`; the greeter only picks it up if `/etc/ly/startup.sh` is
  edited to read that file. That file lives outside this repo.

## credits

Default wallpaper: *Farewell* by Oriana Solstair (`wallpapers/oriana-solstair-farewell.png`).

## license

Configs and scripts: [MIT](LICENSE.md). The wallpaper in `wallpapers/` is not
covered by MIT — see [LICENSE.md](LICENSE.md#third-party-content).
