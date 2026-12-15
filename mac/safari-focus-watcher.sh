#!/usr/bin/env bash
#
# Keeps a Focus mode in step with a Safari profile: the Focus turns on
# when the first window of that profile opens and off when the last one
# closes. Runs forever; started at login by
# com.jasonfeng.safari-focus-watcher.plist.
#
# Shortcuts has no per-window trigger, so this polls Safari's window
# titles (Safari prefixes each with "<profile> — ") and flips the Focus
# through two one-action shortcuts, since macOS has no command-line
# switch for Focus modes.

PROFILE="${SAFARI_FOCUS_PROFILE:-Coding}"
ON_SHORTCUT="${SAFARI_FOCUS_ON_SHORTCUT:-$PROFILE Focus On}"
OFF_SHORTCUT="${SAFARI_FOCUS_OFF_SHORTCUT:-$PROFILE Focus Off}"
INTERVAL="${SAFARI_FOCUS_INTERVAL:-3}"
RETRY_DELAY=60

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $1"
}

# Prints how many Safari windows belong to the profile. Never launches
# Safari; fails (non-zero) when Safari can't be queried, e.g. while it
# is quitting or before Automation access has been allowed.
count_profile_windows() {
    osascript - "$PROFILE — " <<'APPLESCRIPT'
on run argv
    set prefix to item 1 of argv
    if application "Safari" is not running then return 0
    set n to 0
    tell application "Safari"
        repeat with t in (get name of windows)
            if (t as text) starts with prefix then set n to n + 1
        end repeat
    end tell
    return n
end run
APPLESCRIPT
}

log "Watching Safari profile '$PROFILE' (on: '$ON_SHORTCUT', off: '$OFF_SHORTCUT')"

# Starts as "closed" so a profile window already open at login turns the
# Focus on, while a Focus set by hand is left alone until a profile
# window has come and gone.
open=false
query_failing=false

while true; do
    if ! count="$(count_profile_windows 2>&1)" || ! [[ "$count" =~ ^[0-9]+$ ]]; then
        # Logged once per outage, not every poll
        if [ "$query_failing" = false ]; then
            log "Cannot read Safari's windows: $count"
            query_failing=true
        fi
    else
        query_failing=false
        if [ "$count" -gt 0 ] && [ "$open" = false ]; then
            wanted=true shortcut="$ON_SHORTCUT"
        elif [ "$count" -eq 0 ] && [ "$open" = true ]; then
            wanted=false shortcut="$OFF_SHORTCUT"
        else
            shortcut=""
        fi

        if [ -n "$shortcut" ]; then
            if err="$(shortcuts run "$shortcut" 2>&1)"; then
                log "$PROFILE windows: $count → ran '$shortcut'"
                open="$wanted"
            else
                # State is left unchanged so the switch is retried
                log "Could not run '$shortcut': $err (retrying in ${RETRY_DELAY}s)"
                sleep "$RETRY_DELAY"
            fi
        fi
    fi
    sleep "$INTERVAL"
done
