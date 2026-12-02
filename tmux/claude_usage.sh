#!/usr/bin/env bash
# Claude Code weekly usage % and today's burn for tmux status bar.
# Queries the same OAuth endpoint as Claude Code's /usage command.
# Non-blocking: always prints the cached value instantly; refreshes the
# cache in a detached background job when older than TTL. flock prevents
# a refresh stampede from multiple status-line invocations.
#
# Color thresholds: green <50%, yellow 50-79%, red >=80%.
# A trailing ~ means the cache is stale (>30 min, e.g. API unreachable).
#
# Δ = weekly quota burned today, where the day starts at 5am local
# (most likely asleep then), computed from a sample history kept
# alongside the cache. Its color compares today's *projected* full-day
# burn (linear extrapolation over a 5am-midnight working day) against
# the sustainable daily share: the weekly % remaining at day start
# spread evenly over the days until the weekly reset.
# Green = projection under sustainable, yellow = up to 15% over, red = beyond.

CREDS="$HOME/.claude/.credentials.json"
CACHE_DIR="$HOME/.cache/tmux-claude-usage"
CACHE_FILE="$CACHE_DIR/status"
HIST_FILE="$CACHE_DIR/history"
LOCK_FILE="$CACHE_DIR/lock"
DAEMON_LOCK="$CACHE_DIR/daemon.lock"
TTL=60              # refresh interval; don't go much lower -- the endpoint
                    # 429s aggressive callers (60s is proven safe in the wild
                    # by tmux-agent-usage's 55s default)
STALE=1800          # mark output as stale beyond this age

mkdir -p "$CACHE_DIR"

# refresh_cache: hit the API and rewrite the cache file. Self-contained
# so both the on-demand path and the daemon reuse it. Caller owns locking.
refresh_cache() {
    [ -r "$CREDS" ] || return 0

    local token resp line
    # Expired token -> skip; Claude Code refreshes it itself on next use.
    # We do NOT refresh here: the console.anthropic.com/v1/oauth/token
    # endpoint 429s our refresh requests unconditionally (CC's own refresh
    # works, but the request shape it uses can't be reproduced from here
    # without tripping abuse rate-limiting). When the token is expired the
    # bar freezes with a ~ marker until CC next refreshes it. See git log.
    token=$(python3 -c "
import json, time, sys
o = json.load(open('$CREDS'))['claudeAiOauth']
if o.get('expiresAt', 0) / 1000 < time.time():
    sys.exit(1)
print(o['accessToken'])
") || return 0

    # User-Agent is required; anonymous clients land in an aggressively
    # rate-limited bucket and get persistent 429s.
    resp=$(curl -sf --max-time 10 \
        -H "Authorization: Bearer $token" \
        -H "anthropic-beta: oauth-2025-04-20" \
        -H "User-Agent: claude-code/2.1.0" \
        -H "Content-Type: application/json" \
        https://api.anthropic.com/api/oauth/usage) || return 0

    line=$(printf '%s' "$resp" | python3 -c "
import json, sys, time
from datetime import datetime, timedelta

DAY_START_HOUR = 5    # daily cutoff (local time); most likely asleep
DAY_HOURS = 19        # projected working day: 5am until midnight
YELLOW_OVER = 1.15    # yellow band: sustainable .. 15% over sustainable

def fmt(p, lo, hi, basis=None):
    b = p if basis is None else basis
    c = 'colour076' if b < lo else 'colour220' if b <= hi else 'colour160'
    return f'#[fg={c}]{round(p)}%#[default]'

# Plans now only have a weekly limit (five_hour comes back null). Read
# seven_day, falling back to the weekly_all entry of the newer limits list.
d = json.load(sys.stdin)
w = d.get('seven_day') or {}
wu = w.get('utilization')
if wu is None:
    for l in d.get('limits') or []:
        if l.get('kind') == 'weekly_all':
            wu = l.get('percent_precise', l.get('percent'))
            w = {'utilization': wu, 'resets_at': l.get('resets_at')}
            break
if wu is None:
    sys.exit(1)

now = int(time.time())
lt = datetime.fromtimestamp(now)
day_start = lt.replace(hour=DAY_START_HOUR, minute=0, second=0, microsecond=0)
if lt < day_start:
    day_start -= timedelta(days=1)
ds = int(day_start.timestamp())

# Today's burn: append current sample, prune history to today, sum
# positive increments between consecutive samples (a weekly reset shows
# up as a negative jump and is ignored, not subtracted). The newest
# sample *before* the day cutoff is kept; for the burn the baseline is
# linearly interpolated at the cutoff, so burn inside a sampling gap
# spanning 5am (evening work after the last sample, overnight agents)
# is split proportionally by time between yesterday and today instead
# of being attributed wholesale to either day.
# Account-switch / reset detection. Each account has its own weekly
# window, so a changed seven_day.resets_at means we're either past a
# reset or now reading a *different* account (the user juggles two Max
# subs to dodge caps). Both cases must restart today's burn: prior
# samples belong to a different quota. Keyed on resets_at (>1h change),
# this catches switches in BOTH directions -- unlike the drop>1 rule
# below, which only catches a switch to a *lower*-usage account.
WINDOW_FILE = '$CACHE_DIR/window'
cur_reset = (w.get('resets_at') or '')[:19]
try:
    prev_reset = open(WINDOW_FILE).read().strip()
except OSError:
    prev_reset = ''
switched = False
if cur_reset and prev_reset and cur_reset != prev_reset:
    try:
        dt = abs(datetime.fromisoformat(cur_reset).timestamp()
                 - datetime.fromisoformat(prev_reset).timestamp())
        switched = dt > 3600
    except ValueError:
        switched = True
if cur_reset:
    try:
        open(WINDOW_FILE, 'w').write(cur_reset)
    except OSError:
        pass

try:
    with open('$HIST_FILE') as f:
        hist = [(int(t), float(u)) for t, u in (l.split() for l in f if l.strip())]
except (OSError, ValueError):
    hist = []
if switched:
    hist = []   # drop the other account's samples; start this window fresh
hist.sort()
old = [x for x in hist if x[0] < ds]
new = [x for x in hist if x[0] >= ds] + [(now, wu)]
with open('$HIST_FILE', 'w') as f:
    f.writelines(f'{t} {u}\n' for t, u in old[-1:] + new)
calc = new
if old:
    (t0, u0), (t1, u1) = old[-1], new[0]
    if t1 > t0:
        calc = [(ds, u0 + (u1 - u0) * (ds - t0) / (t1 - t0))] + new
# Sum positive increments, but RESTART the accumulator at each weekly
# reset (a drop > 1pt -- weekly resets and mid-week admin resets both
# show as a sharp negative jump). Burn before a reset no longer counts
# against the new quota, so only consumption since the latest reset is
# the day's burn against the current week.
burn = 0.0
for a, b in zip(calc, calc[1:]):
    d = b[1] - a[1]
    if d < -1:
        burn = 0.0
    elif d > 0:
        burn += d

# Sustainable daily share: weekly % remaining at day start, spread
# evenly over the days until the weekly reset (falls back to a flat
# 7-day week if resets_at is missing or already passed).
rem_start = min(100.0, 100.0 - wu + burn)
days_left = 7.0
try:
    left = datetime.fromisoformat(w['resets_at']).timestamp() - ds
    if left > 0:
        days_left = max(left / 86400, 0.25)
except (KeyError, TypeError, ValueError):
    pass
sustain = rem_start / days_left

# Project today's burn to the full working day. Elapsed time is clamped
# to >=2h so the extrapolation doesn't explode right after the cutoff.
elapsed = max(now - ds, 2 * 3600)
proj = burn * (DAY_HOURS * 3600 / elapsed) if elapsed < DAY_HOURS * 3600 else burn

print(f'Claude: W {fmt(wu, 50, 80)} Δ {fmt(burn, sustain, sustain * YELLOW_OVER, basis=proj)}')
") || return 0

    printf '%s\n' "$line" > "$CACHE_FILE.tmp" && mv "$CACHE_FILE.tmp" "$CACHE_FILE"

    # Push the value into a tmux user option and force every client to
    # redraw its status line. The bar reads #{@claude_usage}, NOT #(...),
    # because tmux caches #() output and only re-runs it on its own
    # status-interval timer -- which stalls while L1 is disabled/nested,
    # so a forced redraw would only repaint stale cached output. A user
    # option is re-expanded on every redraw, so this updates the display
    # even when buried under a passed-through nested session.
    command -v tmux >/dev/null || return 0
    tmux set -gq @claude_usage "$line" 2>/dev/null
    local c
    for c in $(tmux list-clients -F '#{client_name}' 2>/dev/null); do
        tmux refresh-client -S -t "$c" 2>/dev/null
    done
}

# === daemon mode ===
# Refresh on our own timer, independent of tmux status redraws (which
# stall while L1 is buried under / passed through to a nested session),
# then poke every attached client to redraw so the bar reflects it.
# flock keeps a single daemon even across config reloads.
if [ "$1" = "daemon" ]; then
    exec 8>"$DAEMON_LOCK"
    flock -n 8 || exit 0
    # Only this bash process should hold the singleton lock (fd 8). Close
    # it in every child (the refresh subshell, sleep) with 8>&-, so if the
    # daemon is killed the lock frees instantly -- otherwise an orphaned
    # `sleep` keeps the inherited fd and blocks restart for up to TTL.
    while tmux list-sessions >/dev/null 2>&1; do
        ( flock -n 9 && refresh_cache ) 9>"$LOCK_FILE" 8>&-
        # refresh_cache updates the option on success. If it keeps failing
        # -- almost always because the OAuth token expired while Claude
        # Code was idle (we must NOT refresh it ourselves: the refresh
        # token is single-use and rotating it races CC, risking a logout)
        # -- the value is frozen and possibly wrong (a reset may have
        # happened). Flag it with a dim trailing ~ so it isn't trusted as
        # live. It clears automatically once CC refreshes the token and a
        # query succeeds.
        age=$(( $(date +%s) - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || echo 0) ))
        if [ "$age" -gt "$STALE" ] && [ -s "$CACHE_FILE" ]; then
            tmux set -gq @claude_usage "$(cat "$CACHE_FILE") #[fg=colour245]~#[default]"
            for c in $(tmux list-clients -F '#{client_name}' 2>/dev/null); do
                tmux refresh-client -S -t "$c" 2>/dev/null
            done
        fi
        sleep "$TTL" 8>&-
    done
    exit 0
fi

# === status-line mode (default) ===
now=$(date +%s)
age=$((now - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || echo 0)))

# 1) Print whatever we have, immediately
if [ -s "$CACHE_FILE" ]; then
    if [ "$age" -gt "$STALE" ]; then
        printf '%s~\n' "$(cat "$CACHE_FILE")"
    else
        cat "$CACHE_FILE"
    fi
else
    echo "Claude: --"
fi

# 2) Fallback on-demand refresh if the cache is stale (e.g. daemon not
# running). stdout/stderr MUST be detached, else tmux's #() blocks on the
# open pipe until the refresh finishes.
[ "$age" -le "$TTL" ] && exit 0
( flock -n 9 && refresh_cache ) </dev/null >/dev/null 2>&1 9>"$LOCK_FILE" &

exit 0
