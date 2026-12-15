# macOS Configuration

macOS system settings, preferences, and configuration files.

## File Structure

- **`macos.sh`** - macOS system configuration script
- **`export-shortcuts.sh`** - Export keyboard shortcuts from system
- **`keyboard-shortcuts.json`** - Custom keyboard shortcuts
- **`hushlogin`** - Terminal startup message control
- **`safari-focus-watcher.sh`** - Turns the Coding Focus on/off with Safari's Coding profile windows
- **`com.jasonfeng.safari-focus-watcher.plist`** - Launch agent that runs the watcher at login
- **`README.md`** - This documentation

> iTerm2 settings have moved to [app/iterm2/](../app/iterm2/)

## Quick Start

### Apply System Settings
```bash
# Run macOS configuration script
bash mac/macos.sh
```

The script automatically restarts affected applications (Finder, Dock, Mail, System UI Server). Some settings only take effect after logging out and back in, or restarting.

## Configuration Files Explained

### keyboard-shortcuts.json
**Purpose:** System-wide keyboard shortcuts

**Contains:**
- System shortcuts (`com.apple.symbolichotkeys` → `AppleSymbolicHotKeys`)
- Application-specific shortcuts (per-app `NSUserKeyEquivalents`)

**Format:** JSON configuration file

**How to use:**
- Restored automatically by `./install.sh` (the "Restore keyboard shortcuts" step, also run with `--system-only`)
- Or set shortcuts manually in System Settings

**macOS Shortcut Location:**
```
System Settings → Keyboard → Keyboard Shortcuts
```

---

### hushlogin
**Purpose:** Control terminal startup messages

**What it does:**
- Suppresses "Last login" message on terminal startup
- Cleans up terminal appearance on new sessions
- Simply by existing (empty file)

**Usage:**
```bash
# Already symlinked by install.sh
ls -la ~/.hushlogin
```

---

### safari-focus-watcher.sh
**Purpose:** Keep the Coding Focus in step with Safari's Coding profile

**What it does:**
- Turns the Coding Focus on when the first Coding profile window opens
- Turns it off when the last Coding profile window closes (or Safari quits)
- Polls Safari's window titles every 3 seconds — Shortcuts has no per-window trigger; Safari prefixes each title with `<profile> — `

`install.sh` symlinks the script to `~/.safari-focus-watcher.sh` and loads the launch agent `com.jasonfeng.safari-focus-watcher`. Two things live outside this repo:

1. The two shortcuts it runs, each a single **Set Focus** action: `Coding Focus On` (turn Coding **On**) and `Coding Focus Off` (turn Coding **Off**). They sync through iCloud along with the Coding Focus itself, so a new Mac only needs them recreated if iCloud sync for Shortcuts is off
2. Automation access — click **Allow** when macOS asks to let the watcher control Safari

```bash
# Is it running, and what has it done?
launchctl print gui/$(id -u)/com.jasonfeng.safari-focus-watcher | grep state
tail ~/Library/Logs/safari-focus-watcher.log
```

The profile and shortcut names can be overridden with `SAFARI_FOCUS_PROFILE`, `SAFARI_FOCUS_ON_SHORTCUT` and `SAFARI_FOCUS_OFF_SHORTCUT`.

---

### macos.sh
**Purpose:** Automated macOS system configuration

Applies customised system preferences to optimise the macOS environment for development. See [What Each Setting Does](#what-each-setting-does) below for details.

**Usage:**
```bash
# Run configuration script
bash mac/macos.sh

# May require sudo authentication
# Some settings require restart
```

**Important Notes:**
- Backup system settings before running
- Test in safe environment first
- Safari tweaks are deliberately absent: Safari preferences are TCC-protected and would require granting the terminal Full Disk Access — set Safari options in Safari itself

---

### export-shortcuts.sh
**Purpose:** Export keyboard shortcuts from system configuration

**What it does:**
1. Reads current system keyboard shortcuts
2. Exports to JSON format
3. Stores configuration for backup/sharing

**Usage:**
```bash
# Export current keyboard shortcuts
bash mac/export-shortcuts.sh

# Output: mac/keyboard-shortcuts.json
```

**Use cases:**
- Backup current shortcuts
- Share configuration with team
- Migrate shortcuts to new Mac
- Version control shortcuts in dotfiles

**Important Notes:**
- Run after customising keyboard shortcuts
- Updates existing `keyboard-shortcuts.json`
- Can be run periodically to capture changes

## What Each Setting Does

Detailed explanations of the settings applied by `macos.sh`.

### General UI & System

**Tile windows edge-to-edge**
```bash
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false
```
Removes the gap macOS window tiling leaves between tiled windows, so they butt against each other and the screen edges.

**Expand save dialog**
```bash
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
```
Automatically expands the file browser when opening "Save As" dialogs.

**Full keyboard access**
```bash
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3
```
Enables full keyboard navigation for all controls, allowing Tab to move through modal dialogs and menus. Essential for keyboard-driven workflows.

**Subpixel font rendering**
```bash
defaults write NSGlobalDomain AppleFontSmoothing -int 2
```
Enables subpixel font rendering on non-Apple displays for smoother text appearance on external monitors.

**Disable app opening dialog**
```bash
defaults write com.apple.LaunchServices LSQuarantine -bool false
```
Disables the "Are you sure you want to open this application?" dialog for downloaded apps.

### Finder

**Hide hidden files**
```bash
defaults write com.apple.Finder AppleShowAllFiles -bool false
```
Hides hidden files by default in Finder. Toggle with `Cmd + Shift + .` in Finder.

**Use current directory as default search scope**
```bash
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
```
Makes Finder search the current directory by default instead of all locations.

**Hide path bar**
```bash
defaults write com.apple.finder ShowPathbar -bool false
```
Hides the path bar in Finder (the full directory path at the bottom of the window).

**Hide status bar**
```bash
defaults write com.apple.finder ShowStatusBar -bool false
```
Hides the status bar in Finder (the file count and size info).

### Dock

**Auto-hide Dock**
```bash
defaults write com.apple.dock autohide -bool true
```
Automatically hides the Dock when not in use, providing more screen space. Move the mouse to the Dock's edge of the screen to reveal it.

**Dock position**
```bash
defaults write com.apple.dock orientation -string "right"
```
Positions the Dock on the right side of the screen.

**Icon size and hover magnification**
```bash
defaults write com.apple.dock tilesize -int 43
defaults write com.apple.dock magnification -bool true
defaults write com.apple.dock largesize -int 58
```
Resting icon size 43, growing to 58 under the pointer.

**Pinned Dock apps**

The `DOCK_APPS` array in `macos.sh` lists the pinned apps in order
(Calendar, Mail, Safari, Chrome, Slack, VS Code, Claude, GitHub
Copilot, iTerm). `dockutil` (from the Brewfile) rebuilds the Dock to
match — but only when the current pins differ, so re-runs don't touch
it; apps not yet installed are skipped with a warning. To change the
lineup, edit the array and re-run `macos.sh` (or rearrange the Dock by
hand and mirror the change into the array).

### Keyboard & Input

**Disable press-and-hold for keys**
```bash
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
```
Disables the character selection popup when holding keys, preferring key repeat instead. Better for developers using keyboard shortcuts.

**Fast keyboard repeat rate**
```bash
defaults write NSGlobalDomain KeyRepeat -int 1
```
Sets keyboard repeat rate to maximum (1 = fastest). Improves responsiveness when holding keys for navigation.

**Short key repeat delay**
```bash
defaults write NSGlobalDomain InitialKeyRepeat -int 15
```
Reduces delay before key repeat starts (15 = 225ms). Enables faster key repeat activation.

### Trackpad

**Tap to click**
```bash
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
```
Enables tapping on trackpad to register as a click instead of requiring physical click.

### Remote access (ssh / mosh)

**Remote Login (sshd)**
```bash
sudo systemsetup -setremotelogin on
```
mosh has no daemon of its own — each connection starts over ssh, which spawns a per-session `mosh-server` (found via the PATH set in `terminal/zshenv`). Remote Login is a launchd system service, so once enabled it starts on every boot automatically. The script checks port 22 first and only asks for sudo when sshd isn't already on.

**Firewall allowance for mosh-server**
mosh switches to UDP (ports 60000–61000) after the ssh handshake; the application firewall must allow the `mosh-server` binary or connections hang right after login. Rules bind to the real Cellar binary — which carries only an ad-hoc signature, so "automatically allow signed software" never covers it — meaning every brew upgrade of mosh stales the entry. `macos.sh` tries `socketfilterfw --add`, but on an MDM-managed Mac (firewall locked by a `com.apple.security.firewall` profile) manual edits are refused, CLI and Settings pane alike. The path that always works, managed or not: make a mosh connection from a remote device while at the Mac and click **Allow** on the popup — that's how entries land in the list. `install.sh --validate` flags when the current binary is missing.

Note: `systemsetup -setremotelogin on` is TCC-gated (the terminal needs Full Disk Access). Without that grant, toggle **System Settings → General → Sharing → Remote Login** instead — `macos.sh` detects the failure and opens that pane.

Reachability notes:
- **MDM re-disables Remote Login:** on the managed work Mac, Iru (Kandji) reverts the Remote Login toggle on its periodic check-in — observed on 2026-10-30: enabled manually, confirmed working, disabled again within the hour by `kandji-library-manager`. The toggle only sticks until the next sync, so persistent ssh/mosh access needs an exception from IT (a blueprint change for this device). `install.sh --validate`'s port-22 check surfaces when it has been flipped off again.
- **FileVault:** after a normal restart the Mac waits at the unlock screen — nothing runs (sshd, Tailscale) until a local login. For a planned remote reboot use `sudo fdesetup authrestart`, which stashes a one-time unlock so the machine boots straight back up remote-accessible.
- **Sleep:** on AC power the machine never sleeps and wakes for network access (`pmset`: `sleep 0`, `womp 1`), so it stays reachable. On battery it sleeps normally and goes unreachable until woken locally.
- The network path is Tailscale (`jasons-macbook-pro`), whose daemon is a root LaunchDaemon (`brew services`) that also starts at boot.

### Commented Out Settings

The `macos.sh` script includes many commented-out settings, grouped under the same section headings as the active ones. These are disabled by default but can be uncommented if desired:

- **General UI & system:** expand print panel by default, always show scrollbars, disable window open/close animations, faster Cocoa window resizing, display ASCII control characters, disable Resume system-wide, disable "reopen windows when logging back in", require password immediately after sleep, disable shadow in screenshots, skip disk image verification, auto-open volumes when mounted
- **Finder:** show all filename extensions, show the ~/Library folder, allow quitting Finder via Cmd+Q, disable window and Get Info animations, display full POSIX path as window title, avoid .DS_Store files on network volumes, disable the file-extension-change warning, show item info below desktop icons, snap-to-grid for desktop icons, disable the empty-Trash warning, empty Trash securely
- **Dock:** 2D Dock, translucent icons for hidden apps, highlight hover effect for stacks, spring loading for all Dock items, indicator lights for open applications, don't animate opening applications
- **Keyboard & input:** disable auto-correct
- **Trackpad:** map bottom-right corner to right-click
- **Safari & Mail:** Safari thumbnail cache, Contains search banners and Web Inspector context menu (left disabled — see the TCC note above), Mail send/reply animations

## Customisation

To modify these settings:

1. Edit `mac/macos.sh`
2. Uncomment desired settings or add new ones
3. Run `bash mac/macos.sh`
4. Restart affected applications or log out/in

### Finding New Settings

To discover other macOS settings you can configure:

```bash
# List all defaults
defaults read

# List specific app defaults
defaults read com.apple.Finder

# Search for specific settings
defaults read | grep -i "searchterm"
```

### Testing Settings

Before applying globally, test a single setting:

```bash
# Read current value
defaults read NSGlobalDomain KeyRepeat

# Set new value
defaults write NSGlobalDomain KeyRepeat -int 2

# Test and revert if needed
defaults delete NSGlobalDomain KeyRepeat
```

## Reverting Settings

To revert to macOS defaults, run:
```bash
# Restore specific settings
defaults delete NSGlobalDomain AppleKeyboardUIMode

# Remove all custom settings (NSGlobalDomain deletes ALL global preferences, not just these)
defaults delete NSGlobalDomain
defaults delete com.apple.Finder
defaults delete com.apple.dock
defaults delete com.apple.LaunchServices
defaults delete com.apple.driver.AppleBluetoothMultitouch.trackpad
```

Then restart applications:
```bash
killall Finder Dock Mail SystemUIServer
```

## Troubleshooting

### Keyboard shortcuts not working
```bash
# Check shortcuts file
cat mac/keyboard-shortcuts.json

# Verify JSON format
python3 -m json.tool mac/keyboard-shortcuts.json

# Re-apply shortcuts from the repo
./install.sh --system-only

# Refresh the preferences daemon cache
killall cfprefsd
```

### Terminal startup messages still showing
```bash
# Verify hushlogin exists
ls -la ~/.hushlogin

# If missing, create symlink (from the repo root)
ln -s "$(pwd)/mac/hushlogin" ~/.hushlogin
```

## Advanced Configuration

### Export Current Settings
```bash
# Export keyboard shortcuts
defaults export com.apple.symbolichotkeys - > shortcuts-backup.plist
```

### Reset to Defaults
```bash
# Reset keyboard shortcuts
defaults delete com.apple.symbolichotkeys

# Log out and back in, or restart
```

### List All Settings
```bash
# View all keyboard shortcuts
defaults read com.apple.symbolichotkeys
```

## Version Compatibility

These settings are compatible with macOS 26.3+, and most work on older versions. Some settings may not apply or work differently on older macOS versions — test before deploying to critical machines.

## See Also

- **[Main README](../README.md)** - Full dotfiles installation
- [iTerm2 configuration](../app/iterm2/) (moved to app/iterm2)
- [macOS Defaults Documentation](https://macos-defaults.com/)
- [Awesome macOS Defaults](https://github.com/kevinSuttle/macOS-Defaults)
- `defaults` man page: `man defaults`
- [System Settings](https://support.apple.com/en-au/guide/mac-help/mh15217/mac)
