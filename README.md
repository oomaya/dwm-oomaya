<div align="center">
  <img width="240" height="240" alt="DWM-Oomaya Logo" src="./assets/dwm-oomaya.png" />
  <h1>DWM-OOMAYA</h1>
  <p><strong>A high-performance, keyboard-driven suckless X11 desktop environment engineered for speed, sharp-corner aesthetics, and zero bloat.</strong></p>

  <p>
    <a href="https://github.com/oomaya/dwm-oomaya/releases"><img src="https://img.shields.io/badge/version-0.8.0--oomaya-7aa2f7?style=flat-square" alt="Version 0.8.0-oomaya" /></a>
    <a href="https://github.com/oomaya/dwm-oomaya/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-7dcfff?style=flat-square" alt="License" /></a>
    <a href="#installation--quickstart"><img src="https://img.shields.io/badge/platform-Fedora%20%7C%20Arch%20%7C%20Debian%20%7C%20Ubuntu-bb9af7?style=flat-square" alt="Platform" /></a>
    <a href="#aesthetic-standards"><img src="https://img.shields.io/badge/theme-Tokyo%20Night-24283b?style=flat-square" alt="Theme" /></a>
    <a href="#14-vanitygaps-layouts"><img src="https://img.shields.io/badge/layouts-14%20Vanitygaps-9ece6a?style=flat-square" alt="Layouts" /></a>
  </p>

  <p>
    <a href="./docs/USER-GUIDE.md"><strong>📖 User Guide & Manual</strong></a> •
    <a href="./docs/SMOKE-TEST.md"><strong>🧪 Smoke Test Matrix</strong></a> •
    <a href="#key-features">Key Features</a> •
    <a href="#keyboard-mastery">Keybindings</a> •
    <a href="#installation--quickstart">Installation</a> •
    <a href="./docs/ARCHITECTURE.md">Architecture</a> •
    <a href="https://github.com/oomaya/quickshell-oomaya">Quickshell Companion</a>
  </p>
</div>

> [!NOTE]
> **Agent-first transition in progress** — keybindings, configuration, and documentation may not reflect the latest behavior yet.

---

## What is DWM-Oomaya?

**DWM-Oomaya** combines the microsecond speed of suckless `dwm` with the modern UI ergonomics of **ChadDWM**, the multi-distro resilience of **DWM-Titus**, and the sharp-cornered brutalist visual grammar of **Omarchy / OMACOM**. 

It eliminates desktop friction:
- **Zero bloat**: Pure C99 compiled with `-Os` (~150KB core binary) and zero Qt6 runtime dependencies.
- **Zero daemon overhead**: Sub-2ms POSIX shell utilities replacing heavy background daemons.
- **Zero restart friction**: Hot-reload dwm in RAM under the same PID without tearing down your X session or dropping open windows.
- **Universal compatibility**: 100% native build parity across **Fedora Linux**, **Arch Linux / CachyOS**, and the **Debian family** (Debian, Ubuntu, Linux Mint, Peppermint OS).
- **Optional Companion**: Pure suckless status2d topbar by default, with rich Qt6/QML widgets available via [`oomaya/quickshell-oomaya`](https://github.com/oomaya/quickshell-oomaya).

---

## Key Features

### 🌀 1. 14 Vanitygaps Layouts & Live Topbar Indicator
Dynamic window tiling with independent inner and outer pixel gaps (`gappih`, `gappiv`, `gappoh`, `gappov`). Cycle layouts dynamically with instant visual feedback exported via the `_DWM_CURRENT_LAYOUT` atom to the topbar.

| Symbol | Layout | Description | Gap-Aware |
| :---: | :--- | :--- | :---: |
| `[]=` | **Tile** | Master on left, vertical stack on right | Yes |
| `[M]` | **Monocle** | Maximized single window with focus tracking | N/A |
| `[@]` | **Spiral** | Fibonacci spiral arranging windows in golden-ratio increments | Yes |
| `[\\]`| **Dwindle** | Fibonacci dwindle tiled recursively | Yes |
| `H[]` | **Deck** | Master window beside stacked card deck | Yes |
| `TTT` | **Bottomstack** | Master on top, vertical columns underneath | Yes |
| `===` | **Bottomstack Horiz** | Master on top, horizontal rows underneath | Yes |
| `HHH` | **Grid** | Equal-ratio responsive grid layout | Yes |
| `###` | **Nrowgrid** | Configurable N-row adaptive grid | Yes |
| `---` | **Horizgrid** | Horizontal grid partition | Yes |
| `:::` | **Gaplessgrid** | Pure edge-to-edge gapless grid | Yes |
| `\|M\|`| **Centered Master** | Focused master window flanked by stack columns | Yes |
| `>M>` | **Centered Float Master** | Floating master window centered above background stack | Yes |
| `><>` | **Floating** | Free-floating X11 window placement | N/A |

### ⚡ 2. Seamless In-Place Self-Restart
Pressing **<kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>R</kbd>** performs an atomic in-place restart (`execvp("dwm", argv)`). dwm unmanages clients, closes display connections, and replaces its executable in memory under the same PID—reloading changes without session termination or losing your work!

### 🎯 3. `focusonnetactive` Window Navigation
Full EWMH `_NET_ACTIVE_WINDOW` compliance: when an external tool (such as `dmenu-windows` or `wmctrl`) requests focus, dwm automatically switches the workspace view, unhides hidden clients, raises the window, and warps the pointer smoothly.

### 🎨 4. Sharp-Corner Aesthetic Law & 16pt Typography
- **2px crisp square borders** (`#7aa2f7` Tokyo Night accent blue). Zero artificial rounding or blur gimmicks.
- **16pt Typography Floor**: JetBrains Mono & Meslo Nerd Font standard with proportional line heights (`-h 34`) to ensure zero glyph or icon clipping across terminals, menus, and status panels.

### ⚙️ 5. Live-Reloading TOML Runtime Configuration
Personal settings live in standard XDG user paths:
- `~/.config/dwm-oomaya/hotkeys.toml`: Keybindings reload on save.
- `~/.config/dwm-oomaya/themes.toml`: Tokyo Night color roles and palette hot-reload.
- `~/.config/dwm-oomaya/window-rules.toml`: Application tag assignment and floating rules.

---

## Visual Showcase

<div align="center">
  <h3>Real-Time Topbar Mode Pill (Spiral Layout)</h3>
  <img alt="Topbar with Mode Indicator" src="./assets/topbar_mode_pill.png" width="90%" />
</div>

<br/>

<div align="center">
  <table>
    <tr>
      <td align="center" width="50%">
        <strong>Centered App Launcher (<code>dmenu-desktop</code>)</strong><br/><br/>
        <img alt="Dmenu Desktop" src="./assets/dmenu_desktop.png" />
      </td>
      <td align="center" width="50%">
        <strong>Interactive Window Switcher (<code>dmenu-windows</code>)</strong><br/><br/>
        <img alt="Dmenu Windows" src="./assets/dmenu_windows.png" />
      </td>
    </tr>
    <tr>
      <td align="center" width="50%">
        <strong>Session & Power Menu (<code>dmenu-power</code>)</strong><br/><br/>
        <img alt="Dmenu Power" src="./assets/dmenu_power.png" />
      </td>
      <td align="center" width="50%">
        <strong>Master Action Hub (<code>dmenu-hub</code>)</strong><br/><br/>
        <img alt="Dmenu Hub" src="./assets/dmenu_hub.png" />
      </td>
    </tr>
  </table>
</div>

---

## Centered Dmenu Ecosystem

DWM-Oomaya pairs with [`dmenu-oomaya`](https://github.com/oomaya/dmenu-oomaya), a centered, border-aware, fuzzy-matching suckless dmenu engine with a dedicated POSIX scripting suite:

- **`dmenu-desktop`**: Sub-millisecond XDG `.desktop` launcher with category tagging (🌐 Web, 💻 Terminal, 📝 Code, 📁 Files, ⚙️ Settings, 📊 Monitor), elegant vertical dividers `│`, and terminal auto-wrapping.
- **`dmenu-windows`**: Interactive workspace tag window switcher querying `wmctrl -l` and switching tags instantly.
- **`dmenu-power`**: Centered session management (Lock, Logout, Suspend, Reboot, Shutdown) with confirmation modals.
- **`dmenu-run`**: Fast `$PATH` command execution with distance-scored fuzzy search.
- **`dmenu-clip`**: Ultra-light clipboard history manager supporting PRIMARY and CLIPBOARD selections.
- **`dmenu-scrot`**: Screenshot capture utility for Fullscreen, Area Select, and Active Window modes via `maim`.
- **`dmenu-hub`**: Master launcher linking all scripts and controls into a single palette.

---

## Quickshell Companion (Optional Add-on)

**DWM-Oomaya** is a pure suckless C core — zero Qt6 runtime dependencies by
design. All rich desktop-shell widgets (panels, QML chrome) live in a
separate repository:

👉 **[oomaya/quickshell-oomaya](https://github.com/oomaya/quickshell-oomaya)**
— *Optional Qt6/QML Desktop Shell and Widgets Companion for dwm-oomaya.*

- **Default**: a pure suckless `status2d` topbar. No Qt6 required.
- **With the companion**: install quickshell-oomaya, then toggle shell modes
  at runtime with <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>R</kbd>
  (Suckless ↔ Quickshell).
- **Philosophy**: the core stays lean and sovereign; decoration is opt-in,
  never bundled.

### Why separate?

Previously, dwm-oomaya shipped quickshell support in-tree: the installer
probed the distro and fell back to the dwm core where quickshell was
unavailable. That worked — but every install carried the full weight of
both stacks, wanted or not.

The split fixes that:

- **Lighter installs**: the core is pure suckless C with zero Qt6
  dependencies. Users on distros without quickshell support — notably
  **Linux Mint** (Ubuntu 24.04 base ships Qt 6.4, below quickshell's Qt 6.6
  minimum) and **Peppermint / Debian stable** (quickshell only via
  trixie-backports, not in default stable repos) — get a clean, fast
  install with no dead weight.
- **Cleaner maintenance**: core and companion evolve independently.
  Quickshell-side fixes ship without touching the core, and vice versa —
  faster response on both sides.

### Compatibility

**Core ↔ companion.** The companion follows the core's IPC contract (the
`_DWM_CURRENT_LAYOUT` X atom and the `dwm-shell-mode` CLI). Match versions
across both repos:

| dwm-oomaya | quickshell-oomaya       |
|:----------:|:-----------------------:|
| v0.8.x     | *first release pending* |

**Distro support for quickshell-oomaya.** What matters is the distro's Qt
version (≥ 6.6) and package availability — not the kernel version:

| Distro                       | Qt in repos | Install             |
|:-----------------------------|:-----------:|:-------------------:|
| Fedora (recent)              | 6.8+        | ✅ `dnf` / COPR     |
| Arch Linux                   | rolling     | ✅ `pacman` / AUR   |
| Debian testing / unstable    | 6.8+        | ✅ `apt`            |
| Debian 13 stable (Peppermint)| 6.8.2       | ✅ via trixie-backports |
| Ubuntu 24.04 / Linux Mint 22 | 6.4         | ❌ Qt too old       |
| NixOS / Gentoo / openSUSE    | —          | ✅ nixpkgs / GURU / OBS |

---

## Keyboard Mastery

### Launchers, Controls & Terminals
| Action | Keybinding | Command / Description |
| :--- | :--- | :--- |
| **Primary Terminal** | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>Enter</kbd> | `ghostty` \|\| `kitty` |
| **File Manager** | <kbd>Super</kbd> + <kbd>E</kbd> | `xdg-open ~` \|\| `thunar` \|\| `pcmanfm` |
| **Native Control Center** | <kbd>Super</kbd> + <kbd>F1</kbd> / <kbd>Super</kbd> + <kbd>C</kbd> | `dwm-controlcenter` (Wi-Fi, BT, Audio, Power) |
| **Settings Hub** | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>S</kbd> | `dwm-settings-hub` (Appearance, Display, Fonts) |
| **Keybindings Palette** | <kbd>Super</kbd> + <kbd>/</kbd> | `dwm-keybinds` (Searchable Cheatsheet) |
| **Application Launcher** | <kbd>Super</kbd> + <kbd>D</kbd> | `dmenu-desktop` |
| **Scratchpad Terminal** | <kbd>Super</kbd> + <kbd>S</kbd> | `dwm-scratchpad` (Floating pop-up) |
| **Command Runner** | <kbd>Alt</kbd> + <kbd>P</kbd> | `dmenu-run` |
| **Interactive Window Switcher** | <kbd>Alt</kbd> + <kbd>Tab</kbd> | `dmenu-windows` |
| **Power Menu** | <kbd>Alt</kbd> + <kbd>X</kbd> / <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>Q</kbd> | `dmenu-power` |
| **Master Action Hub** | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>H</kbd> | `dmenu-hub` |
| **Toggle Shell Mode** | <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>R</kbd> | `dwm-shell-mode toggle` (Suckless ↔ Quickshell) |
| **In-Place DWM Self-Restart** | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>R</kbd> | Atomic restart without closing windows |

### Window Management & Tiling
| Action | Keybinding |
| :--- | :--- |
| **Focus Next / Previous Window** | <kbd>Super</kbd> + <kbd>J</kbd> / <kbd>Super</kbd> + <kbd>K</kbd> |
| **Move Window Down / Up** | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>J</kbd> / <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>K</kbd> |
| **Promote to Master** | <kbd>Super</kbd> + <kbd>Enter</kbd> |
| **Master Client Count (+ / -)** | <kbd>Super</kbd> + <kbd>I</kbd> / <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>I</kbd> |
| **Master Area Shrink / Grow** | <kbd>Super</kbd> + <kbd>H</kbd> / <kbd>Super</kbd> + <kbd>L</kbd> |
| **Close Focused Window** | <kbd>Super</kbd> + <kbd>Q</kbd> |
| **Toggle Floating** | <kbd>Super</kbd> + <kbd>Space</kbd> |
| **Actual Fullscreen** | <kbd>Super</kbd> + <kbd>F</kbd> |
| **Hide Focused Window** | <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>E</kbd> |
| **Restore Hidden Window** | <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>E</kbd> |

### Layout & Gap Controls
| Action | Keybinding |
| :--- | :--- |
| **Cycle Layouts (Forward / Reverse)** | <kbd>Super</kbd> + <kbd>Tab</kbd> / <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>Tab</kbd> |
| **Switch to Tile Layout** | <kbd>Super</kbd> + <kbd>T</kbd> (`[]=`) |
| **Switch to Monocle Layout** | <kbd>Super</kbd> + <kbd>M</kbd> (`[M]`) |
| **Toggle All Gaps** | <kbd>Super</kbd> + <kbd>Alt</kbd> + <kbd>0</kbd> *(or <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>T</kbd>)* |
| **Increase / Decrease Gaps (+5px / -5px)** | <kbd>Super</kbd> + <kbd>Alt</kbd> + <kbd>=</kbd> / <kbd>-</kbd> *(or <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>I</kbd> / <kbd>D</kbd>)* |
| **Reset Default Gaps** | <kbd>Super</kbd> + <kbd>Alt</kbd> + <kbd>Shift</kbd> + <kbd>=</kbd> *(or <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>D</kbd>)* |

### System & Session
| Action | Keybinding |
| :--- | :--- |
| **In-Place DWM Self-Restart** | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>R</kbd> |
| **Restart Quickshell Shell** | <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>R</kbd> |
| **Screenshot Menu** | <kbd>Print</kbd> (`dmenu-scrot`) |
| **Screenshot Area to Clipboard** | <kbd>Shift</kbd> + <kbd>Print</kbd> *(or <kbd>Super</kbd> + <kbd>U</kbd>)* |
| **Screenshot Full to Clipboard** | <kbd>Ctrl</kbd> + <kbd>Print</kbd> *(or <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>U</kbd>)* |
| **Screenshot Active Screen (File)** | <kbd>Super</kbd> + <kbd>P</kbd> (`dwm-screenshot screen`) |
| **Screenshot Area (File)** | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>P</kbd> (`dwm-screenshot gui`) |

---

## Installation & Quickstart

### 0. Minimal & Bare-Server Architecture (Zero Manual Prerequisites)

DWM-Oomaya is engineered to install cleanly on **bare-metal minimal servers** or minimal base installs (e.g. Debian netinst, Arch base, Fedora Minimal) with zero pre-existing desktop environment. All dependency resolution, package installation, and asset seeding are folded directly into deployment:

- **Automated Base Bootstrap**: `bootstrap.sh` detects `apt`, `dnf`, or `pacman` and automatically provisions the core toolchain (`git`, `curl`, `make`, `gcc` / `build-essential`) before repository initialization. Distribution-specific development headers (including X11) are mapped and installed by `./install.sh`.
- **Integrated Desktop Package Suite**: `./install.sh` (or `make install-deps`) maps and installs distribution packages across Debian, Fedora, and Arch:
  - **File Management**: `thunar` + `gvfs` (instant <kbd>Super</kbd> + <kbd>E</kbd> integration).
  - **Screenshot Stack**: `maim` + `slop` + `xclip` (with automated fallback cascade to `xfce4-screenshooter` or `scrot`).
  - **Desktop Services**: `dunst` (notifications), `feh` (wallpaper manager), `blueman` (Bluetooth manager), and `xsettingsd`.
  - **Terminals**: `ghostty` or `kitty`.
- **Automatic Asset & Directory Seeding**:
  - Unconditionally provisions `$HOME/Pictures/Screenshots` and `$HOME/Pictures/backgrounds`.
  - Seeds default Tokyo Night wallpaper (`dwm-oomaya-wallpaper.jpg`).
  - Automatically downloads and installs verified Nerd Fonts (`MesloLGS Nerd Font Mono`, `JetBrains Mono`) into `~/.local/share/fonts/`.
- **Dependency Audit**: Run `./scripts/check-deps.sh` or `make check-deps` at any time to verify installed tools and available fallbacks.

### 1. The Frictionless Remote One-Liner (Recommended)

For fresh systems or instant onboarding across the fleet, the remote bootstrapper automatically resolves prerequisites, synchronizes both `dwm-oomaya` and `dmenu-oomaya` into canonical paths (`~/.local/src/`), and runs the consolidated installer:

**Fleet Remote One-Liner (Authenticated via SSH / GitHub CLI):**
```bash
# Stream directly via GitHub CLI on authenticated fleet nodes
gh api repos/oomaya/dwm-oomaya/contents/bootstrap.sh -H "Accept: application/vnd.github.raw" | bash
```

**Alternative SSH Git One-Liner:**
```bash
# Clone with SSH and run consolidated installer
git clone git@github.com:oomaya/dwm-oomaya.git ~/.local/src/dwm-oomaya && ~/.local/src/dwm-oomaya/install.sh
```

**Public / Open Access (when repo is public or token is supplied):**
```bash
curl -fsSL https://raw.githubusercontent.com/oomaya/dwm-oomaya/main/bootstrap.sh | bash
```

> [!TIP]
> **Piped Stream Safety**:
> When piped through `gh api ... | bash -s -- [args]` or process substitution `bash <(...) [args]`, the bootstrapper isolates all child process inputs (`< /dev/null`) and handles non-interactive dry-runs cleanly without draining the incoming script stream.

---

### 2. Canonical Source Architecture & Sibling Discovery

`dwm-oomaya` and `dmenu-oomaya` standardize on canonical user-space source directories:
- **`~/.local/src/dwm-oomaya/`**: Window manager C core, layouts, and desktop scripts suite.
- **`~/.local/src/dmenu-oomaya/`**: Centered Tokyo Night dmenu C core and POSIX launchers.

When running `./install.sh` from any location, the installer automatically checks:
1. Custom `--dmenu-dir=PATH` if specified.
2. Adjacent developer checkouts (`../dmenu-oomaya`).
3. Canonical checkout (`~/.local/src/dmenu-oomaya`).
4. Clones missing components on-demand using the **Smart Git Transport**.

---

### 3. Smart Git Transport & `insteadOf` Immunity Shield

Many developers configure Git to automatically rewrite HTTPS URLs to SSH:
```gitconfig
[url "git@github.com:"]
    insteadOf = https://github.com/
```

In naive scripts, this causes severe friction:
1. **The Infinite Rewrite Loop**: If an installer attempts an inverse `-c url."https://github.com/".insteadOf=...` rewrite, Git aborts with `fatal: infinite loop in insteadOf substitution detected!`.
2. **Missing SSH Keys**: On fresh machines lacking an SSH key, rewriting public clones to SSH fails with `Permission denied (publickey)`.
3. **Third-Party Assets**: Public assets like Nordic GTK theme and Nord wallpapers fail if redirected to SSH.

**The Solution (`--git-protocol={auto,ssh,https}`)**:
- **Auto-Probe Protocol (`auto`, default)**: Probes GitHub SSH authentication non-interactively (`ssh -o BatchMode=yes -T git@github.com`). If active, configures `oomaya/*` remotes with SSH (`git@github.com:...`) so you can `git push` immediately. If unauthenticated, cleanly clones via HTTPS.
- **Isolation Shield**: Clones third-party public assets and HTTPS fallbacks under an isolated Git config environment (`GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`), completely immunizing the installation from circular rewrite loops or host-key prompt deadlocks.

---

### 4. Consolidated Local Installation & Profiles

If you already have cloned `dwm-oomaya`:

```bash
cd ~/.local/src/dwm-oomaya

# Recommended install (Lean desktop, lockstep DWM + Dmenu build, zero bloat)
./install.sh

# Advanced profiles & options:
./install.sh                         # Default: --profile=recommended (Lean Desktop)
./install.sh --profile=core          # Pure suckless core: C compiler, X11 libs & dmenu only
./install.sh --profile=full          # Full bare-metal kickstart (optional daemons, print, gaming)
./install.sh --git-protocol=ssh      # Force SSH remotes (or --git-protocol=https)
./install.sh --skip-dmenu            # Skip dmenu installation if managed separately
./install.sh --dry-run               # Inspect resolved plan without making changes
```

#### 🛡️ Priority 0: Zero-Friction Desktop Preservation

When deploying `dwm-oomaya` onto an active desktop installation (e.g. CachyOS Niri, Fedora Workstation, Pop!_OS):
- **Display Manager Immunity**: The installer automatically detects active greeters and display managers (`sddm`, `gdm`, `greetd`, `ly`, `lxdm`, `lightdm`). Under `recommended` (default), it **never clobbers or forces LightDM**, keeping your existing Wayland and X11 sessions completely intact.
- **Zero Distro Bloat**: CUPS print spoolers, PackageKit background daemons, Steam/Gamescope, and legacy GTK themes are completely bypassed in default runs.
- **Typography Standard**: Automatically downloads and verifies SHA-256 checksums for both **JetBrains Mono Nerd Font** and **Meslo Nerd Font** into `~/.local/share/fonts/`, ensuring Tokyo Night sharpness and zero glyph clipping without polluting system package repositories.

---

### 5. Manual Build (Dual-Path Deployment for Purists)

Display managers (LightDM/SDDM) execute `/usr/local/bin/dwm` before user profiles are loaded. To prevent session termination and ensure live desktop upgrades do not collide with running binaries, deploy both system-wide and user-locally:

```bash
# 1. Clean build & deploy DWM
make clean
make -j$(nproc) dwm
make install-local         # Deploys user binary, configs, and autostarts to ~/.local/bin/
sudo make install-system   # Deploys system binary, scripts, and desktop session to /usr/local/bin/

# 2. Build & deploy Dmenu companion ecosystem
make install-dmenu         # Auto-discovers and deploys ../dmenu-oomaya or ~/.local/src/dmenu-oomaya
```

Verify binary checksum parity:
```bash
sha256sum ~/.local/bin/dwm /usr/local/bin/dwm ~/.local/bin/dmenu /usr/local/bin/dmenu
```

Ensure `~/.local/bin` is in your `$PATH` (e.g. in `~/.bashrc` or `~/.profile`):
```bash
export PATH="$HOME/.local/bin:$PATH"
```

---

## Systems Guides & Architecture References

- 👉 **[Systems Engineering & Architecture Reference](./docs/ARCHITECTURE.md)**: Deep dive into C patches, vanitygaps geometry mathematics, X11 atom IPC (`_DWM_CURRENT_LAYOUT`), and process-aware file replacement.
- 👉 **[Compressed Application Downloads & Suite Runbook](./docs/runbooks/compressed_apps_linux_guide.md)**: Standardized guide on cleanly deploying unpackaged archives (JetBrains IDEs, VMware Workstation, AppImages) into Linux.

---

## Architectural Lineage

DWM-Oomaya stands on the shoulders of the suckless and open-source Unix community:

```
                  ┌──────────────────────┐
                  │     Suckless DWM     │  (Pure microsecond C window manager)
                  └──────────┬───────────┘
                             │
            ┌────────────────┴────────────────┐
            ▼                                 ▼
┌──────────────────────┐            ┌──────────────────────┐
│       ChadDWM        │            │      DWM-Titus       │
│  (Vanitygaps, Cfacts,│            │ (Fedora integration, │
│   ergonomic layouts) │            │  Quickshell panel)   │
└───────────┬──────────┘            └──────────┬───────────┘
            │                                  │
            │      ┌────────────────────┐      │
            └─────►│   Omarchy / OMA    ├──────┘
                   │(Brutalist grammar, │
                   │ Tokyo Night design)│
                   └─────────┬──────────┘
                             ▼
                  ┌──────────────────────┐
                  │      DWM-OOMAYA      │  (The synthesized masterpiece)
                  └──────────────────────┘
```

- **[suckless.org](https://suckless.org/)**: The elegant, minimal C core and dynamic window management foundation.
- **[ChadDWM](https://github.com/siduck/chadwm)**: Vanitygaps architecture, layout matrix, and ergonomic mouse drag resize controls.
- **[DWM-Titus](https://github.com/ChrisTitusTech/dwm-titus)**: Chris Titus's desktop framework, multi-distro setup orchestration, and live TOML parser.
- **[Omarchy](https://omarchy.org/)**: DHH & 37signals' brutalist visual grammar, sharp-corner discipline, and elegant window-launcher conventions.
- **[Tony Banters Dmenu](https://github.com/tonybanters/dmenu)**: Centered geometry, crisp border patch, and Tokyo Night aesthetic.

---

## License

DWM-Oomaya is released under the **MIT / X Consortium License**. See [LICENSE](./LICENSE) for details.
