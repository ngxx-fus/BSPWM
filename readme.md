# BSPWM Desktop: Backup Audit & Ubuntu Reinstall Guide

Complete system audit and step-by-step reinstallation guide for migrating this **BSPWM** desktop environment and development setup from **Void Linux** to **Ubuntu**.

---

## Table of Contents

1. [Backup Completeness Audit](#1-backup-completeness-audit)
   - [Pre-Wipe Checklist (Missing from `PathLists.txt`)](#pre-wipe-checklist-missing-from-pathliststxt)
   - [Uncommitted Changes in Repo](#uncommitted-changes-in-repo)
   - [Void Linux vs. Ubuntu Differences](#void-linux-vs-ubuntu-differences)
2. [Fresh Ubuntu Installation](#2-fresh-ubuntu-installation)
   - [Base System & APT Packages](#base-system--apt-packages)
   - [Custom Binaries & Tools Not in APT](#custom-binaries--tools-not-in-apt)
   - [Fonts & Themes](#fonts--themes)
3. [Restore Dotfiles & System Configs](#3-restore-dotfiles--system-configs)
   - [Restore via `CopyToLocal.sh`](#restore-via-copytolocalsh)
   - [Restore Manual / Unmanaged Items](#restore-manual--unmanaged-items)
4. [Development & App Environments](#4-development--app-environments)
   - [Shell (Zsh + Oh My Zsh + Custom Theme)](#shell-zsh--oh-my-zsh--custom-theme)
   - [Git & SSH Signing](#git--ssh-signing)
   - [Neovim, VS Code & Sublime Text](#neovim-vs-code--sublime-text)
   - [Rust, Python, Node.js, ESP-IDF & Android](#rust-python-nodejs-esp-idf--android)
   - [Flatpak & AppImages](#flatpak--appimages)
5. [Ubuntu-Specific Post-Install Adjustments](#5-ubuntu-specific-post-install-adjustments)
6. [Verification Checklist](#6-verification-checklist)

---

## 1. Backup Completeness Audit

### Pre-Wipe Checklist (Missing from `PathLists.txt`)

`PathLists.txt` covers core BSPWM, X11, Polybar, Dunst, Alacritty, Fcitx5, PipeWire, Touchegg, Thunar, CopyQ, Flameshot, and shell startup files. However, a full system scan found the following items on this machine that are **not** backed up by `PathLists.txt` (or are skipped due to the 90 MiB GitHub limit):

#### Critical (Must Back Up Manually Before Formatting)
- **SSH & GPG Keys (for Git auth & commit signing):**
  - `~/.ssh/` (contains `id_ed25519` and `allowed_signers` used by `.gitconfig`)
  - `~/.gnupg/`
  - `~/.local/share/keyrings/` (GNOME Keyring secrets)
- **Git & GitHub CLI Config:**
  - `~/.gitconfig` (has `user.name`, `user.email`, `signingkey`, `gpg.format = ssh`, `commit.gpgsign = true`)
  - `~/.config/gh/` (GitHub CLI auth/hosts)
- **Oh My Zsh Custom Theme & Plugins:**
  - `~/.oh-my-zsh/custom/themes/ngxxfus.zsh-theme` (`.zshrc` sets `ZSH_THEME="ngxxfus"`)
  - `~/.oh-my-zsh/custom/plugins/` (`zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-z`)
- **Custom Local Scripts & Oversized Binaries:**
  - `~/.local/bin/gnome-theme-switcher` (referenced by `org.gnome.GTK4ThemeSwitcher.desktop`)
  - `~/.local/bin/arke` (215 MiB — skipped by `CopyFromLocal.sh`'s 90 MiB limit)
  - `~/.local/bin/DesktopEditors-x86_64.AppImage` (425 MiB — ONLYOFFICE)
  - `~/.local/bin/zalux.AppImage` (35 MiB)
  - `/usr/local/bin/otd`, `/usr/local/bin/otd-gui`, `/usr/local/bin/pentablet` (only `otd-daemon` is in `PathLists.txt`)

#### Editors, Apps & Tooling Configs
- **Neovim:** `~/.config/nvim/` (separate git repo: `https://github.com/ngxx-fus/neovim-conf`)
- **VS Code:** `~/.config/Code/User/settings.json`, `keybindings.json`, `snippets/`, plus extensions list (see [VS Code section](#neovim-vs-code--sublime-text))
- **Sublime Text:** `~/.config/sublime-text/Packages/User/` (includes `c_comment_helper.py`, `toggle_vim_mode.py`, keymaps, Package Control)
- **OpenTabletDriver:** `~/.config/OpenTabletDriver/Presets/` and `Plugins/` (only `settings.json` is in `PathLists.txt`)
- **Desktop & Hardware Apps:**
  - `~/.config/gtk-4.0/`, `~/.config/QtProject.conf`, `~/.config/pavucontrol.ini`, `~/.config/fontconfig/`, `~/.config/font-manager/`, `~/.config/environment.d/` (`90-arke-portal.conf` for `GTK_USE_PORTAL=1`)
  - `~/.config/btop/`, `~/.config/htop/`, `~/.config/obs-studio/`, `~/.config/remmina/`, `~/.local/share/remmina/`, `~/.config/rustdesk/`, `~/.config/kicad/`, `~/.config/xournalpp/`, `~/.config/vlc/`, `~/.config/nomacs/`, `~/.config/shotwell/`
- **Browsers:** `PathLists.txt` notes Firefox has no profile here; actual browser profiles on disk are `~/.config/BraveSoftware/`, `~/.config/google-chrome/`, and `~/.config/chromium/`.
- **Personal / Project Data:** `~/Documents/`, `~/Pictures/`, `~/Videos/`, `~/Downloads/`, `~/.fus/esp/`, `~/.fus/KiCAD-MCP-Server/`, `~/.fus/ngxx-fus/`, `~/Android/`, `~/vmware/`.

> [!TIP]
> Run a quick tarball backup of the missing configs & secrets onto an external drive (encrypted if it includes `~/.ssh` and `~/.gnupg`):
> ```bash
> tar -czvf ~/manual-migration-backup.tar.gz \
>   ~/.ssh ~/.gnupg ~/.gitconfig ~/.config/gh \
>   ~/.oh-my-zsh/custom \
>   ~/.local/bin/gnome-theme-switcher \
>   ~/.config/Code/User/settings.json ~/.config/Code/User/snippets \
>   ~/.config/sublime-text/Packages/User \
>   ~/.config/OpenTabletDriver/Presets ~/.config/OpenTabletDriver/Plugins \
>   ~/.config/gtk-4.0 ~/.config/QtProject.conf ~/.config/pavucontrol.ini \
>   ~/.config/fontconfig ~/.config/btop ~/.config/obs-studio \
>   ~/.config/remmina ~/.local/share/remmina ~/.config/rustdesk \
>   ~/.config/kicad ~/.config/xournalpp
> ```

---

### Uncommitted Changes in Repo

Before wiping Void Linux, commit or export the uncommitted changes currently in `/home/fus/Downloads/BSPWM`:
- `root/home/fus/.config/bspwm/bspwmrc`
- `root/home/fus/.config/bspwm/picom/picom.conf`
- `root/home/fus/.config/bspwm/polybar/config.ini`
- `root/home/fus/.config/bspwm/scripts/Helper-DisplaySwitching`

Also note that `PackagesManual.txt` was exported on Dec 13 and is missing `scrcpy` (installed later).

---

### Void Linux vs. Ubuntu Differences

| Component | Void Linux (Current) | Ubuntu (Target) |
| :--- | :--- | :--- |
| **Package Manager** | `xbps-install` (`PackagesManual.txt`) | `apt` (package names differ, e.g. `*-devel` -> `*-dev`) |
| **Init & Power** | `runit` + `elogind` (`/etc/elogind/logind.conf`) | `systemd` (`/etc/systemd/logind.conf`) |
| **Audio Stack** | Manually started in `bspwmrc` (`pipewire`, `pipewire-pulse`, `wireplumber`) | Managed automatically by `systemd --user` units |
| **Session Startup** | `startx` via `~/.xinitrc` (with manual `XDG_RUNTIME_DIR` fallback) | Display Manager (`lightdm`/`gdm3` -> `bspwm` session) or `startx` |
| **Shell Aliases** | `~/.fus/UserAlias.sh` has `xbps-install` aliases (`s`, `i`, `u`, `r`, `q`) | Update those aliases to `apt` |
| **ACPI Handler** | `/etc/acpi/handler.sh` | Check `/etc/acpi/` vs `systemd-logind` to avoid duplicate lid/power triggers |

---

## 2. Fresh Ubuntu Installation

### Base System & APT Packages

Install Ubuntu (24.04 LTS or newer recommended) and update the system:

```bash
sudo apt update && sudo apt upgrade -y
```

Install the core BSPWM desktop, X11, audio, input, and utility packages (mapped from `PackagesManual.txt`):

```bash
# 1. Core BSPWM & X11 Desktop
sudo apt install -y \
  bspwm sxhkd polybar rofi dunst picom feh \
  alacritty thunar thunar-archive-plugin thunar-media-tags-plugin thunar-volman tumbler \
  xorg xinit x11-xserver-utils x11-utils xdotool xclip xsel xcape xsettingsd \
  lxappearance lxpolkit arandr maim scrot flameshot copyq \
  brightnessctl pamixer pavucontrol playerctl \
  network-manager network-manager-gnome blueman bluez \
  gvfs gvfs-backends udisks2 acpid \
  arc-theme papirus-icon-theme qt5ct qt6ct \
  xdg-desktop-portal-gtk xdg-user-dirs xdg-utils \
  libnotify-bin yad

# 2. Audio (PipeWire)
sudo apt install -y pipewire pipewire-audio pipewire-pulse wireplumber libspa-0.2-bluetooth

# 3. Vietnamese Input Method (Fcitx5)
sudo apt install -y fcitx5 fcitx5-config-qt fcitx5-frontend-gtk3 fcitx5-frontend-gtk4 fcitx5-frontend-qt5 fcitx5-unikey

# 4. Touchpad Gestures (Touchegg)
# If touchegg is not in default Ubuntu repos, add its official PPA:
sudo add-apt-repository -y ppa:touchegg/stable
sudo apt update && sudo apt install -y touchegg

# 5. CLI, Shell & Core Dev Tools
sudo apt install -y \
  zsh git gh curl wget tmux neovim vim btop htop tree fd-find ripgrep fzf \
  plocate p7zip-full unzip zip fastfetch duf iotop lm-sensors ccache \
  build-essential cmake meson ninja-build pkg-config gdb doxygen graphviz \
  python3 python3-pip python3-venv python3-dev \
  ffmpeg ffmpegthumbnailer imagemagick

# 6. Apps & Hardware Tools (from PackagesManual.txt)
sudo apt install -y \
  vlc obs-studio remmina shotwell nomacs xournalpp xarchiver \
  guvcview gnome-calculator gnome-keyring \
  kicad scrcpy openocd stlink-tools dfu-util can-utils pulseview \
  qemu-system-arm gcc-arm-none-eabi
```

> [!NOTE]
> On Ubuntu, `fd-find` installs as `fdfind`. Add `alias fd=fdfind` in `~/.fus/UserAlias.sh` if needed.

---

### Custom Binaries & Tools Not in APT

These tools were installed outside `xbps` and must be installed manually on Ubuntu:

1. **Screen Locker (`betterlockscreen` + `i3lock-color` + `xidlehook`):**
   - Install build dependencies and build `i3lock-color` from source (Ubuntu's `i3lock` package does not support `betterlockscreen` color flags).
   - Install `betterlockscreen` (or restore `/usr/local/bin/betterlockscreen`).
   - Install `xidlehook` via Cargo (see [Rust section](#rust-python-nodejs-esp-idf--android)).

2. **Window Switcher (`skippy-xd`):**
   - Either restore `/usr/local/bin/skippy-xd` or build from source (`libx11-dev libxcomposite-dev libxdamage-dev libxfixes-dev libxrender-dev libxext-dev libxinerama-dev libjpeg-dev libpng-dev libgif-dev`).

3. **OpenTabletDriver (`otd-daemon`, `otd`, `otd-gui`):**
   - Download the `.deb` release from the [OpenTabletDriver GitHub Releases](https://github.com/OpenTabletDriver/OpenTabletDriver/releases) and install with `sudo apt install ./OpenTabletDriver.deb`.

4. **Desktop & CLI Apps:**
   - **VS Code:** Download `.deb` from [code.visualstudio.com](https://code.visualstudio.com/)
   - **Sublime Text:** Follow official APT repo instructions at [sublimetext.com/docs/linux_repositories.html](https://www.sublimetext.com/docs/linux_repositories.html)
   - **Brave / Google Chrome:** Install via official `.deb` / APT repositories
   - **Free Download Manager, RustDesk, PowerShell (`pwsh`), Tailscale:** Install via official `.deb` packages / install scripts (`curl -fsSL https://tailscale.com/install.sh | sh`)
   - **uv / uvx:** `curl -LsSf https://astral.sh/uv/install.sh | sh`
   - **CodeRabbit CLI:** `curl -fsSL https://cli.coderabbit.ai/install.sh | sh`

---

### Fonts & Themes

Install Nerd Fonts, Noto Fonts (including CJK & Emoji), and Font Awesome:

```bash
sudo apt install -y fonts-noto fonts-noto-cjk fonts-noto-color-emoji fonts-font-awesome fonts-dejavu
```

For **Nerd Fonts** (e.g., `JetBrainsMono`, `SymbolsOnly`, etc.):
- Download from [nerdfonts.com](https://www.nerdfonts.com/font-downloads) and extract into `~/.local/share/fonts/`, then run:
  ```bash
  fc-cache -fv
  ```

For **WhiteSur / GTK / Icon Themes**:
- Restoring `~/.themes/`, `~/.icons/`, and `~/.local/share/icons/` via `CopyToLocal.sh` will restore your existing themes and `WhiteSur-cursors`.

---

## 3. Restore Dotfiles & System Configs

### Restore via `CopyToLocal.sh`

```bash
git clone -b VoidLinux https://github.com/ngxx-fus/BSPWM.git ~/UbuntuBSPWM
cd ~/UbuntuBSPWM

# Preview first
./CopyToLocal.sh --dry-run

# Restore dotfiles and system configs (skip Void xbps package install!)
./CopyToLocal.sh --skip-packages
```

> [!WARNING]
> Always pass `--skip-packages` on Ubuntu because `PackagesManual.txt` contains Void Linux `xbps` package names, not Ubuntu `apt` packages.

### Restore Manual / Unmanaged Items

Restore the items from your manual backup tarball (`manual-migration-backup.tar.gz`) that were outside `PathLists.txt`:

```bash
tar -xzvf manual-migration-backup.tar.gz -C /
chmod 700 ~/.ssh ~/.gnupg
chmod 600 ~/.ssh/id_*
```

---

## 4. Development & App Environments

### Shell (Zsh + Oh My Zsh + Custom Theme)

```bash
# Set Zsh as default shell
chsh -s "$(which zsh)"

# Install Oh My Zsh (unattended, preserves existing .zshrc)
RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

# Install custom plugins (if not restored from backup)
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
git clone https://github.com/agkozak/zsh-z "$ZSH_CUSTOM/plugins/zsh-z"
```

Verify `~/.oh-my-zsh/custom/themes/ngxxfus.zsh-theme` is present, and update `~/.fus/UserAlias.sh` to replace `xbps-install` / `xbps-remove` / `xbps-query` aliases with `apt`:

```bash
alias s="sudo apt update"
alias i="sudo apt install -y"
alias u="sudo apt update && sudo apt upgrade -y"
alias r="sudo apt remove -y"
alias q="apt search"
```

---

### Git & SSH Signing

After restoring `~/.gitconfig` and `~/.ssh/`:

```bash
# Test SSH authentication to GitHub
ssh -T git@github.com

# Re-authenticate GitHub CLI (used by git credential helper)
gh auth login
```

---

### Neovim, VS Code & Sublime Text

- **Neovim:**
  ```bash
  git clone https://github.com/ngxx-fus/neovim-conf ~/.config/nvim
  ```
- **VS Code Extensions** (38 extensions detected on current system):
  ```bash
  for ext in \
    bbenoist.doxygen coderabbit.coderabbit-vscode davidanson.vscode-markdownlint \
    divyanshuagrawal.competitive-programming-helper donjayamanne.githistory \
    github.remotehub github.vscode-github-actions google.google-antigravity \
    hediet.vscode-drawio jeff-hykin.better-cpp-syntax juandiazan.bash-lsp \
    llvm-vs-code-extensions.vscode-clangd mads-hartmann.bash-ide-vscode \
    mechatroner.rainbow-csv mhutchie.git-graph ms-python.debugpy ms-python.python \
    ms-python.vscode-pylance ms-python.vscode-python-envs ms-toolsai.jupyter \
    ms-vscode-remote.remote-ssh ms-vscode-remote.remote-ssh-edit \
    ms-vscode.azure-repos ms-vscode.cmake-tools ms-vscode.cpptools \
    ms-vscode.cpptools-extension-pack ms-vscode.cpptools-themes \
    ms-vscode.makefile-tools ms-vscode.powershell ms-vscode.remote-repositories \
    ms-vsliveshare.vsliveshare ngxx-fus.c-comment-fold-helper \
    pkief.material-icon-theme redhat.vscode-xml ritwickdey.liveserver \
    tomoki1207.pdf usernamehw.errorlens vscjava.vscode-gradle; do
    code --install-extension "$ext"
  done
  ```
- **Sublime Text:** Restore `~/.config/sublime-text/Packages/User/` and install Package Control on first launch.

---

### Rust, Python, Node.js, ESP-IDF & Android

- **Rust & Cargo binaries:**
  ```bash
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
  source "$HOME/.cargo/env"
  cargo install xidlehook cargo-nextest cargo-shear typos-cli
  ```
- **Node.js & npm:**
  ```bash
  sudo apt install -y nodejs npm
  sudo npm install -g corepack
  ```
- **ESP-IDF:**
  - Restore `~/.fus/esp` (or re-clone `esp-idf` to `~/.fus/esp` and run `./install.sh`).
  - Ensure `/etc/udev/rules.d/99-esp32.rules` is restored and reload udev:
    ```bash
    sudo udevadm control --reload-rules && sudo udevadm trigger
    ```
- **User Groups (Serial / Audio / Input / Bluetooth):**
  ```bash
  sudo usermod -aG dialout,audio,video,input,plugdev,bluetooth "$USER"
  ```

---

### Flatpak & AppImages

```bash
sudo apt install -y flatpak
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y flathub org.pintaproject.Pinta com.spotify.Client
```

Re-download AppImages to `~/.local/bin/` if needed:
- `DesktopEditors-x86_64.AppImage` (ONLYOFFICE)
- `zalux.AppImage`
- `arke`

---

## 5. Ubuntu-Specific Post-Install Adjustments

### System Services (`/var/service` -> `systemd`)

On Void Linux, `/var/service` runs these daemons via `runit`. Below is the exact mapping to Ubuntu's `systemd` so nothing is forgotten later:

| Void `/var/service` | Ubuntu `systemd` Equivalent | Action Needed on Ubuntu |
| :--- | :--- | :--- |
| `NetworkManager` | `NetworkManager.service` | Enabled by default |
| `acpid` | `acpid.service` | `sudo systemctl enable --now acpid` |
| `alsa` | PipeWire + `alsa-restore.service` | Handled automatically |
| `bluetoothd` | `bluetooth.service` | `sudo systemctl enable --now bluetooth` |
| `chronyd` | `systemd-timesyncd` (or `chrony`) | Enabled by default |
| `dbus` | `dbus.service` | Enabled by default |
| `dhcpcd-eth0` | `NetworkManager.service` | Handled by NetworkManager |
| `elogind` | `systemd-logind.service` | Enabled by default |
| `haveged` | Kernel/systemd entropy | Not needed on Ubuntu |
| `iptables` / `ip6tables` | `ufw.service` | `sudo ufw enable` (optional) |
| `nanoklogd` / `socklog-unix` | `systemd-journald` | Enabled by default |
| `polkitd` | `polkit.service` | Enabled by default |
| `power-profiles-daemon` | `power-profiles-daemon.service` | `sudo systemctl enable --now power-profiles-daemon` |
| `sshd` | `ssh.service` (`openssh-server`) | Install `openssh-server` if SSH access is needed |
| `tailscaled` | `tailscaled.service` | `sudo systemctl enable --now tailscaled && sudo tailscale up` |
| `touchegg` | `touchegg.service` | `sudo systemctl enable --now touchegg` |
| `udevd` | `systemd-udevd.service` | Enabled by default |

Quick command to enable the non-default services on Ubuntu:
```bash
sudo systemctl enable --now acpid bluetooth power-profiles-daemon touchegg tailscaled
```

### Fcitx5 Vietnamese Input (`fcitx5` + `unikey`)

Ubuntu defaults to `ibus` via `im-config`, which will override `.xprofile` unless switched:

1. Switch input method framework to `fcitx5`:
   ```bash
   im-config -n fcitx5
   ```
2. Ensure these environment variables are in `~/.xprofile` (for Display Managers like LightDM/GDM) or `/etc/environment`:
   ```bash
   export GTK_IM_MODULE=fcitx
   export QT_IM_MODULE=fcitx
   export XMODIFIERS=@im=fcitx
   export QT_QPA_PLATFORMTHEME=qt5ct
   export GTK_USE_PORTAL=1
   ```
3. Your restored `~/.config/fcitx5/profile` already configures `keyboard-us` + `unikey` (`DefaultIM=unikey`), and `bspwmrc` auto-starts `fcitx5 -d &`.

### Power, Lid Switch & ACPI (`logind.conf` & `/etc/acpi/handler.sh`)

1. **Systemd Logind (replaces `/etc/elogind/logind.conf`):**
   Apply your custom Void `elogind` settings into `/etc/systemd/logind.conf` (do not copy `/etc/elogind/`):
   ```ini
   [Login]
   HandlePowerKey=poweroff
   HandlePowerKeyLongPress=ignore
   HandleRebootKey=reboot
   HandleSuspendKey=suspend
   HandleHibernateKey=hibernate
   HandleLidSwitch=suspend
   HandleLidSwitchExternalPower=suspend
   HandleLidSwitchDocked=ignore
   LidSwitchIgnoreInhibited=yes
   HoldoffTimeoutSec=30s
   IdleAction=ignore
   IdleActionSec=30min
   RuntimeDirectorySize=10%
   RemoveIPC=yes
   ```
   Then restart logind (or reboot): `sudo systemctl restart systemd-logind`.
2. **ACPI WMI Handler (`/etc/acpi/handler.sh`):**
   Note that `/etc/acpi/handler.sh` has `TARGET_USER="fus"` hardcoded for `notify-send` alerts—update `TARGET_USER` if your Ubuntu username changes.

### PipeWire, Display Manager & Udev Rules

1. **PipeWire in `bspwmrc`:**
   Ubuntu runs `pipewire`, `pipewire-pulse`, and `wireplumber` as `systemd --user` services. The `pgrep` guards in `bspwmrc` prevent duplicates, or you can remove those 3 lines on Ubuntu.
2. **Display Manager vs `startx`:**
   If using LightDM/GDM, select **bspwm** on the login screen (Ubuntu's `bspwm` package installs `/usr/share/xsessions/bspwm.desktop`). Remember `.xinitrc` is only read by `startx`, while Display Managers read `~/.xprofile`.
3. **Touchpad & Udev Rules:**
   Verify `/etc/X11/xorg.conf.d/30-touchpad.conf`, `/etc/udev/rules.d/50-sound-permissions.rules`, and `/etc/udev/rules.d/99-esp32.rules` are restored, then reload udev:
   ```bash
   sudo udevadm control --reload-rules && sudo udevadm trigger
   ```

---

## 6. Verification Checklist

- [ ] `bspwm` + `sxhkd` + `polybar` + `picom` + `dunst` start cleanly on login
- [ ] Touchpad tap-to-click, natural scrolling (`30-touchpad.conf`), and `touchegg` gestures work
- [ ] `fcitx5` Vietnamese input (`Unikey`) works in GTK, Qt, and Electron apps
- [ ] Audio output/input & Bluetooth work via PipeWire (`pavucontrol`)
- [ ] Screen lock (`betterlockscreen`) and `xidlehook` auto-suspend (`loginctl suspend`) work
- [ ] `zsh` loads `ngxxfus` theme, `UserAlias.sh` (updated for `apt`), and plugins without errors
- [ ] `git commit -S` and `ssh -T git@github.com` succeed
- [ ] `esptool` / ESP32 serial devices (`/dev/ttyUSB*` / `/dev/ttyACM*`) are accessible without `sudo`
