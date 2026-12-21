# .dotfiles
List of my UNIX configs. Desktops, terminals, editor, scripts, and notes.

### Fonts
In `.fonts/`:
- [Hack Nerd Font](https://www.nerdfonts.com) for foot, wezterm, and tern
- [Iosevka Nerd Font](https://www.nerdfonts.com)
- [Arimo Nerd Font](https://www.nerdfonts.com)
- [Noto Color Emoji](https://github.com/googlefonts/noto-emoji)
- [Google Material](https://github.com/google/material-design-icons)

Dunst wants Cantarell and Papirus-Dark. The light theme wants M+ Nerd Font. `fontconfig/discord.conf` wants Noto Sans, Noto Serif, and Noto Mono so Discord can show emoji.

### Terminals
- [wezterm](https://wezfurlong.org/wezterm/): `.config/.wezterm.lua`, Nord, Hack Nerd Font, Wayland off
- [foot](https://codeberg.org/dnkl/foot): `.config/foot/foot.ini`, Nord, Hack Nerd Font
- tern: `.config/tern/settings.json`, Nord, Hack Nerd Font, vim mode in the file view

### Shell
Bits of shell config live in `.localscript/bashrc/`. Source whichever file you want from bashrc or zshrc.
- `base.d`: NVIDIA prime, genie, Looking Glass, envycontrol, nix, `vim` as nvim, neovide, `z`
- `proton_modifier.d`: turns IME off in Wine (`XMODIFIERS=@im=null`)
- `tmux_serv.d`: on SSH, attach `ssh_tmux` or start it
- `wsl.d`: `wslgui` alias
- [starship](https://starship.rs/) prompt: `.config/starship.toml`

### Editor
[neovim](https://neovim.io/) in `.config/nvim`, with [lazy.nvim](https://github.com/folke/lazy.nvim) and [Nord](https://www.nordtheme.com/). How to install it is in `.config/nvim/README.md`.

Plugins it loads: lualine, bufferline, dropbar, tree-sitter-manager, which-key, gitsigns, mini.diff, fzf-lua, snacks, hop, grug-far, gitlinker, goerr, nvim-dap (codelldb), lspconfig + mason (clangd), hovercraft, nvim-cmp, trouble.

### Desktops
**Hyprland** (`.config/hypr/`): Wayland, dwindle, Nord borders. It starts waybar, foot, swaybg (`.wallpaper/misaki_nordic.png`), dunst dark, firewalld, lxpolkit, and swayidle. Keys open foot, wofi, ranger, swaylock, and grim/slurp.

**eww** (`.config/eww/`): widgets, app search, music through playerctl, calendar through osmo. Power buttons run slock, systemctl, and `openbox --exit`. `Mode/Home.sh` opens konsole.

**Plasma**: `plasmashortcut.kksrc` is a shortcut export for kwin, dolphin, konsole, spectacle, powerdevil, and plasmashell.

**xrdp** (`.config/xrdp/`): session start, plus ffmpeg/pulse audio forward. `.xrdpinit` has starters for KDE, XFCE, Awesome, and Qtile. `debian_startwm.sh` is the Debian one.

**Notifications**: dunst dark and light in `.config/dunst/`.

### Other configs
- [Limine](https://github.com/limine-bootloader/limine): `.config/limine.conf`, with rotation notes for the IdeaPad Duet 5i and Steam Deck
- [snapper](http://snapper.io/): `.config/snapper/configs/root`, plus a pacman hook in `.config/pacman.d/`
- [fastfetch](https://github.com/fastfetch-cli/fastfetch) and [albafetch](https://github.com/alba4k/albafetch)
- [ch57x-keyboard-tool](https://github.com/kriomant/ch57x-keyboard-tool): 3x4, 3 knobs
- fontconfig override so Discord gets emoji
- fprintd prompt in `.config/LC_MESSAGES/`
- gnupg in `.gnupg/gpg.conf`
- wallpapers in `.wallpaper/`

### Scripts
- `bin/aicli`: tmux window with a shell and an agent (`opencode`, `claude`, `agy`, `codex`, `omp`)
- `bin/mangkat.sh`: home backup with `tar`, `zstd`, and `pv`
- `bin/git_alias.sh`, `bin/ssh_agent.sh`, `bin/genie_start.sh`, `bin/wsl_start_server.sh`
- `bin/proton_prefix.sh` and `bin/proton_template.sh`: Proton helpers. The template pins GE-Proton7-55 from ProtonUp-Qt.
- `.localscript/`: brightness (`brightnessctl`), cpu, volume (`pamixer`), wifi (`nmcli`), and the task-done notification

### VM and notes
- `qemu-hooks/`: `idn-ubuntu` and `win10-gaming`. Both stop `warp-svc` on start. The gaming hook also unmounts `/dev/sda1`.
- `How_To/`: GTK theme install, ffmpeg audio stream, Intel+NVIDIA laptop passthrough (Looking Glass, envycontrol, virt-manager)
- `Troubleshooting/`: Tiger Lake audio, a KDE `apt-get` snippet, PulseAudio reset, Thunar "run script"
- `CheatSheet/DotNetCli.md`
