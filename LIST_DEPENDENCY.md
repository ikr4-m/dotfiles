Programs these configs call. The name is the program, not a package from one distro.

## Shared
- dunst: dark and light themes in `.config/dunst/`
- notify-send: Hyprland screenshots and the task-done script
- Cantarell: both dunst themes
- Papirus-Dark: dunst icon path
- Noto Sans, Noto Serif, Noto Mono: `fontconfig/discord.conf`
- Noto Color Emoji: Discord emoji. The file is also in `.fonts/NotoColorEmoji.ttf`
- fontconfig: Discord emoji override
- nmcli: `.localscript/wifi/parser.sh`. Waybar's network module uses NetworkManager too.
- pavucontrol: Waybar audio click
- brightnessctl: Hyprland brightness keys and `.localscript/brightness/`
- pamixer: `.localscript/volume/simple.sh`
- playerctl: eww music widget
- py: eww, brightness, and cpu scripts call `py`
- git: `aicli`, `git_alias.sh`, gitsigns
- ssh-agent: `bin/ssh_agent.sh`

## Terminals, shell, editor
- wezterm: `.config/.wezterm.lua`
- foot: `.config/foot/`, and the Hyprland terminal key
- starship: `.config/starship.toml`
- neovim: `.config/nvim`. Put the fonts in `.fonts/` on the system first.
- tmux: `aicli` and the SSH auto-attach
- fzf: `aicli` agent picker
- lazygit: Snacks keymap `<leader>lg`
- zstd: `bin/mangkat.sh`
- pv: `bin/mangkat.sh`
- mpstat: `.localscript/cpu/pretty.sh` (from sysstat)

Mason pulls `clangd` and `codelldb` on its own.

`z` is already in the repo: `.localscript/bashrc/exec/z.sh` and `bin/z.sh`.

## Hyprland
- hyprland
- waybar
- wofi
- ranger: `foot ranger`
- swaybg
- swaylock
- swayidle
- grim
- slurp
- wl-copy
- convert: lockscreen blur (ImageMagick)
- firewalld
- lxpolkit: `/usr/bin/lxpolkit`

## eww
- eww
- osmo: calendar click
- slock: lock button
- konsole: `Mode/Home.sh`
- openbox: exit button runs `openbox --exit`

## Plasma
Apps in `plasmashortcut.kksrc`: dolphin, konsole, spectacle, kcalc, krunner, systemsettings, plasmashell, powerdevil.

## xrdp and audio forward
- xrdp
- ffmpeg: `.config/xrdp/debian_startwm.sh` and `How_To/ffmpeg_server_stream.md`
- pactl: same files. PipeWire or PulseAudio.
- ffplay: client side of the ffmpeg how-to

## Other configs
- limine: `.config/limine.conf`
- snapper: `.config/snapper/configs/root`
- fastfetch
- gpg
- fprintd: prompt in `.config/LC_MESSAGES/`

## Install by hand
- albafetch: `.config/albafetch.conf`
- ch57x-keyboard-tool: `.config/ch57x-keyboard-tool/`
- envycontrol: GPU aliases in `bashrc/base.d`, and the passthrough how-to
- looking-glass-client: alias in `bashrc/base.d`, and the passthrough how-to
- genie: WSL helper in `bin/genie_start.sh`

## VM, Wine, and other scripts
- libvirt and qemu: `qemu-hooks/` (`idn-ubuntu`, `win10-gaming`)
- warp-svc: both hooks stop it
- virt-manager: named in the passthrough how-to
- nix: `nix-prune` alias
- ProtonUp-Qt: `bin/proton_template.sh` pins `GE-Proton7-55`
- pw-play, paplay, or mpv: the task-done notification tries them in that order

## Files tied to one distro
- `.config/pacman.d/`: pacman hook. It snapshots before kernel, NVIDIA, mesa, and Limine transactions.
- `.config/xrdp/debian_startwm.sh`: Debian xrdp starter. `bin/wsl_start_server.sh` also calls `/etc/init.d`.
- `Troubleshooting/kde_all_fixer.sh`: `apt-get` line for `libqt5gui5`.
