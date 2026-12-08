# Focus Queue — Design

Date: 2026-12-08 · Mod: Florian Friends United (FFU), HOI4 1.20.x · Status: draft for approval

## Intent

Players want to line up the next ~5 focuses (like pre-picking MIO traits) so they don't
have to open the focus tree every time a focus finishes. FFU is played mostly in
multiplayer (Rise of Paradox community), so timing must be identical to normal focusing.

## Engine facts this design rests on (verified in 1.20 docs / vanilla files)

- There is **no effect that starts a focus**. Only `complete_national_focus` (instant,
  fires `completion_reward`, ignores prerequisites/available).
- No trigger reports "currently focusing X" except per-focus
  `focus_progress = { focus = X progress > 0 }`.
- Focus duration is exactly `cost × NFocus.FOCUS_POINT_DAYS (7)`; progress is 1/day in
  war and peace; no focus-speed modifier exists.
- `on_daily` exists (country scope).
- A scripted GUI can attach to the focus window: `parent_window_name = "nationalfocusview"`
  (FFU already does this in `common/scripted_guis/SWOA_focus_background.txt`).
- Focus inlay windows (vanilla Inner Circle) only offer images, buttons and progress
  bars — no way to start a focus either.

## Approaches considered

1. **Plan panel + notify** — panel lists your planned focuses, you still click each one
   to start it. Safe, but doesn't remove the clicking. *Rejected by user.*
2. **Inlay window per tree** with own countdown — scrolls with the tree, must be added
   to all ~34 trees. *Rejected: worse to use, more files.*
3. **Fixed panel on the focus window with own countdown** — *chosen by user.*

## Goals

- Panel in the focus view with up to **5** queued focuses.
- Queue runs its own countdown of `cost × 7` days per focus, then calls
  `complete_national_focus` and moves on.
- Queue only advances while the player is **not** focusing something manually
  (no double progress in MP).
- Player can queue a focus whose prerequisites are completed **or earlier in the queue**.
- Works for every FFU focus tree (~34 trees, ~3000 focuses) without hand-writing per-focus code.

## Non-goals

- AI never uses it (`is_ai = no` only).
- No clicking on the real focus icons to queue (engine can't).
- No re-ordering in v1 (remove + re-add instead).
- Continuous focuses are not queueable.

## Anti-goals (failure even if it "works")

- Any way to gain focus progress faster than vanilla (queue + manual in parallel).
- Noticeable lag in the focus view or daily tick.
- Breaking existing trees/saves if the queue is never used.

## Design

### Player view

```
┌ Focus Queue ───────────────────[–]┐
│ Running · 23 days left            │
│ 1. Reichsautobahn   ███████░░ 23d ✕│
│ 2. Hard Rubber              70d  ✕│
│ 3. Four-Year Plan           70d  ✕│
│ 4. —                              │
│ 5. —                              │
│ [ + Add focus ]        [ Clear ]  │
└───────────────────────────────────┘
```
"+ Add focus" opens a scrollable list of focuses that can be queued right now
(name + days); clicking one appends it. Status line shows one of:
`Running · N days left` / `Paused – you are focusing manually` /
`Waiting – <focus> is not available yet` / `Empty`.

### Generator (source of truth)

`tools/focus_queue/generate_focus_queue.py` parses `common/national_focus/*.txt`
(focus_tree, shared_focus, focus blocks; keys `prerequisite`, `mutually_exclusive`,
`available`, `allow_branch`, `cost`, `id`) and writes generated files (header
"GENERATED – do not edit"). Each focus gets a numeric index **N** (stable order:
file name, then position). Re-run after any focus tree change.

Generated output:
- `common/scripted_effects/FQ_generated_effects.txt`
  - `FQ_build_candidates` — clears `FQ_candidates`; under `has_focus_tree = <tree>`
    checks each focus of that tree (incl. shared focuses it pulls in) for "queueable"
    and `add_to_array`s its N.
  - `FQ_complete_head` — dispatch N → `complete_national_focus = <id>` (range-split ifs).
  - `FQ_set_queued_flag` / `FQ_clr_queued_flag` — N → country flag `FQ_q_<id>`.
  - `FQ_set_cost` — N → `FQ_cost_days` (= cost × 7).
- `common/scripted_triggers/FQ_generated_triggers.txt`
  - `FQ_focusing_manually` — per tree: OR of
    `focus_progress > 0 AND NOT has_completed_focus` for its focuses.
  - `FQ_head_startable` / `FQ_head_dead` — dispatch on head N (see daily tick).
- `common/scripted_localisation/FQ_generated_loc.txt` — N → focus name (loc key =
  focus id), range-split into nested blocks so each lookup checks ≤ ~64 entries.

**Queueable(X)** = not completed, not already queued, `allow_branch` true, every
`prerequisite` block has at least one focus completed-or-queued, no
`mutually_exclusive` focus completed-or-queued, queue has < 5 entries.
`available` is **not** checked at queue time (may become true later).

### Hand-written files

- `common/scripted_guis/FQ_focus_queue.txt` — panel + picker (dynamic lists over
  `FQ_queue` and `FQ_candidates`), button effects: add, remove slot k, clear, toggle.
- `interface/FQ_focus_queue.gui` (+ `.gfx` reusing vanilla sprites) — layout above.
- `common/on_actions/FQ_on_actions.txt` — `on_daily` → `FQ_daily_tick` for
  `is_ai = no` with non-empty queue.
- `common/scripted_effects/FQ_effects.txt` — add/remove/clear/tick logic.
- `localisation/english/FQ_l_english.yml` — UI strings (UTF-8 BOM).

### State (country scope)

`FQ_queue` (array of N, max 5), `FQ_progress` (days on head), `FQ_cost_days`,
`FQ_candidates` (array), flags `FQ_q_<focus id>`, `FQ_panel_open`, `FQ_status`
(0 empty, 1 running, 2 paused, 3 waiting).

### Daily tick (player only)

1. Queue empty → status Empty, stop.
2. `FQ_focusing_manually` → status Paused, no progress.
3. Head dead (already completed, or a mutually-exclusive focus completed) → remove
   head, reset progress, next day continue.
4. Head not startable (`available` false or `allow_branch` false or prereq missing)
   → status Waiting, no progress.
5. Else progress += 1, status Running; when `FQ_progress >= FQ_cost_days`:
   `FQ_complete_head`, clear its flag, remove head, progress = 0.

Removing the head (✕) discards its progress (same as switching focus in vanilla).

### Saves / versions

Generator writes `FQ_GENERATOR_VERSION` (constant set by a scripted effect). On
`on_startup`, if the stored version differs, the queue is cleared (indices may have
shifted after a tree update).

## Known limits (accepted)

- The normal focus bar stays empty while the queue runs.
- Vanilla banks up to 21 days of progress (FFU define `MAX_SAVED_FOCUS_PROGRESS = 21`)
  while no focus is selected; that still happens during queue time, so switching from
  queue to manual gets the usual ≤21-day bank. Same as being idle in vanilla.
- `bypass` is ignored: a bypassable focus is treated like any other.
- Focuses whose cost is changed by `reduce_focus_completion_cost` use their base cost.
- Completing via queue shows no popup; the focus just appears completed in the tree.

## Left to the builder

- Exact panel position/size and sprites.
- Range-split granularity for dispatch/loc.
- Whether scripted-loc `check_variable = { v = N }` works inside dynamic-list entries —
  verify first in-game with a 3-focus prototype; fallback is to set a temp variable
  per entry via `entry_context`/properties.
