-- HandlerStack tests. Callback counts observed via closures on the
-- handler tables; Log.* captured via monkey-patch.

local T = require("support")
local M = {}

local warns, errors

local function setup()
    warns, errors = {}, {}
    Log.warn = function(msg)
        warns[#warns + 1] = msg
    end
    Log.error = function(msg)
        errors[#errors + 1] = msg
    end
    Log.debug = function() end
    dofile("src/dlc/UI/Shared/CivVAccess_HandlerStack.lua")
    HandlerStack._reset()
    -- Tests in this suite assert per-handler help-entry counts. The
    -- production module ships with a non-empty commonHelpEntries (F12 →
    -- Settings); reset to empty here so each test sees only what it
    -- explicitly pushes. Tests that exercise commonHelpEntries set it
    -- themselves and reset to {} on the way out.
    HandlerStack.commonHelpEntries = {}
end

local nextFakeKey = 1000

local function makeHandler(name, opts)
    opts = opts or {}
    local h = { name = name, activate = 0, deactivate = 0, suspend = 0 }
    h.capturesAllInput = opts.capturesAllInput or false
    h.exclusivePicker = opts.exclusivePicker or nil
    h.bindings = opts.bindings
    -- opts.help: one keyed binding per help line, in order, each on a chord
    -- no other test handler binds so none shadows another.
    if opts.help ~= nil then
        h.bindings = {}
        for i, line in ipairs(opts.help) do
            nextFakeKey = nextFakeKey + 1
            h.bindings[i] = HandlerStack.bind(nextFakeKey, 0, function() end, line)
        end
    end
    h.onActivate = function(self)
        self.activate = self.activate + 1
    end
    h.onDeactivate = function(self)
        self.deactivate = self.deactivate + 1
    end
    h.onSuspend = function(self)
        self.suspend = self.suspend + 1
    end
    if opts.activateError then
        h.onActivate = function()
            error("boom")
        end
    end
    return h
end

-- Basic push/pop --------------------------------------------------------

function M.test_push_appends_and_activates()
    setup()
    local a = makeHandler("a")
    T.truthy(HandlerStack.push(a))
    T.eq(HandlerStack.count(), 1)
    T.eq(HandlerStack.active(), a)
    T.eq(a.activate, 1)
end

function M.test_pop_removes_and_deactivates_top()
    setup()
    local a = makeHandler("a")
    local b = makeHandler("b")
    HandlerStack.push(a)
    HandlerStack.push(b)
    HandlerStack.pop()
    T.eq(HandlerStack.count(), 1)
    T.eq(b.deactivate, 1)
    T.eq(a.activate, 2, "newly exposed top reactivates")
end

function M.test_push_suspends_previous_top()
    -- New onSuspend hook fires when a handler stops being top because
    -- something is pushed above it. Distinct from onDeactivate (handler
    -- is removed from the stack); the suspended handler is still on the
    -- stack and will receive onActivate again when re-exposed.
    setup()
    local a = makeHandler("a")
    local b = makeHandler("b")
    HandlerStack.push(a)
    T.eq(a.suspend, 0, "no suspend on first push -- nothing to bury")
    HandlerStack.push(b)
    T.eq(a.suspend, 1, "previous top suspends when something pushes above it")
    T.eq(a.deactivate, 0, "suspend is not deactivate -- handler stays on the stack")
    T.eq(b.activate, 1)
end

function M.test_pop_reactivates_without_resuspending()
    -- Re-exposure on pop fires onActivate; it does not fire onSuspend
    -- again. Suspend is push-driven; pop is the inverse path.
    setup()
    local a = makeHandler("a")
    local b = makeHandler("b")
    HandlerStack.push(a)
    HandlerStack.push(b)
    HandlerStack.pop()
    T.eq(a.activate, 2, "re-exposed handler reactivates")
    T.eq(a.suspend, 1, "suspend fires only on the bury, not the re-expose")
end

function M.test_insertAt_at_top_suspends_previous_top()
    -- insertAt at idx == count+1 is the equivalent of push, including
    -- the bury notification on the previous top.
    setup()
    local a = makeHandler("a")
    HandlerStack.push(a)
    local b = makeHandler("b")
    HandlerStack.insertAt(b, 2)
    T.eq(a.suspend, 1, "insertAt-at-top must suspend previous top")
end

function M.test_insertAt_below_top_does_not_suspend_top()
    -- Inserting below the top does not change who is responsible for
    -- input, so no suspend on the still-top handler.
    setup()
    local existing = makeHandler("existing")
    HandlerStack.push(existing)
    local floor = makeHandler("floor")
    HandlerStack.insertAt(floor, 1)
    T.eq(existing.suspend, 0, "below-top insert must not suspend the top")
end

function M.test_pop_empty_warns_does_not_error()
    setup()
    local got = HandlerStack.pop()
    T.eq(got, nil)
    T.truthy(#warns >= 1)
end

function M.test_push_nil_warns()
    setup()
    T.falsy(HandlerStack.push(nil))
    T.truthy(#warns >= 1)
end

function M.test_push_onactivate_failure_does_not_add()
    setup()
    local a = makeHandler("a", { activateError = true })
    local pushed = HandlerStack.push(a)
    T.falsy(pushed)
    T.eq(HandlerStack.count(), 0)
    T.truthy(#errors >= 1)
end

-- insertAt --------------------------------------------------------------

function M.test_insertAt_into_empty_stack_activates()
    setup()
    local a = makeHandler("a")
    T.truthy(HandlerStack.insertAt(a, 1))
    T.eq(HandlerStack.count(), 1)
    T.eq(HandlerStack.active(), a)
    T.eq(a.activate, 1, "becoming top fires onActivate")
end

function M.test_insertAt_below_top_does_not_activate()
    setup()
    local existing = makeHandler("existing")
    HandlerStack.push(existing)
    local floor = makeHandler("floor")
    T.truthy(HandlerStack.insertAt(floor, 1))
    T.eq(HandlerStack.count(), 2)
    T.eq(HandlerStack.active(), existing, "top unchanged")
    T.eq(floor.activate, 0, "below-top insert does not fire onActivate")
    T.eq(existing.activate, 1, "previous top not re-fired")
    T.eq(HandlerStack.at(1), floor)
    T.eq(HandlerStack.at(2), existing)
end

function M.test_insertAt_middle_position_does_not_activate()
    setup()
    local a, c = makeHandler("a"), makeHandler("c")
    HandlerStack.push(a)
    HandlerStack.push(c)
    local b = makeHandler("b")
    T.truthy(HandlerStack.insertAt(b, 2))
    T.eq(HandlerStack.count(), 3)
    T.eq(HandlerStack.at(1), a)
    T.eq(HandlerStack.at(2), b)
    T.eq(HandlerStack.at(3), c)
    T.eq(b.activate, 0, "middle insert does not activate")
    T.eq(c.activate, 1, "previous top not re-fired")
end

function M.test_insertAt_count_plus_one_acts_like_push()
    setup()
    local a = makeHandler("a")
    HandlerStack.push(a)
    local b = makeHandler("b")
    T.truthy(HandlerStack.insertAt(b, 2))
    T.eq(HandlerStack.active(), b)
    T.eq(b.activate, 1, "top-equivalent insert fires onActivate")
end

function M.test_insertAt_idx_out_of_range_warns_and_refuses()
    setup()
    local a = makeHandler("a")
    T.falsy(HandlerStack.insertAt(a, 0), "idx 0 rejected")
    T.falsy(HandlerStack.insertAt(a, 2), "idx beyond count+1 rejected")
    T.eq(HandlerStack.count(), 0)
    T.truthy(#warns >= 2)
end

function M.test_insertAt_nil_handler_warns()
    setup()
    T.falsy(HandlerStack.insertAt(nil, 1))
    T.truthy(#warns >= 1)
end

function M.test_insertAt_onactivate_failure_does_not_add()
    setup()
    local a = makeHandler("a", { activateError = true })
    T.falsy(HandlerStack.insertAt(a, 1))
    T.eq(HandlerStack.count(), 0)
    T.truthy(#errors >= 1)
end

function M.test_insertAt_below_existing_popup_preserves_popup_active()
    -- Mirrors the hotseat-boot scenario: a popup (PlayerChange) is on the
    -- stack when Boot runs; inserting Baseline/Scanner at the bottom must
    -- leave the popup as the active handler with no spurious activations.
    setup()
    local popup = makeHandler("popup")
    HandlerStack.push(popup)
    T.eq(popup.activate, 1)
    local baseline = makeHandler("baseline")
    local scanner = makeHandler("scanner")
    T.truthy(HandlerStack.insertAt(baseline, 1))
    T.truthy(HandlerStack.insertAt(scanner, 2))
    T.eq(HandlerStack.count(), 3)
    T.eq(HandlerStack.at(1), baseline)
    T.eq(HandlerStack.at(2), scanner)
    T.eq(HandlerStack.at(3), popup)
    T.eq(HandlerStack.active(), popup, "popup still active")
    T.eq(baseline.activate, 0)
    T.eq(scanner.activate, 0)
    T.eq(popup.activate, 1, "popup not re-fired by inserts beneath it")
end

-- replace ---------------------------------------------------------------

function M.test_replace_deactivates_then_activates()
    setup()
    local a = makeHandler("a")
    local b = makeHandler("b")
    HandlerStack.push(a)
    HandlerStack.replace(b)
    T.eq(HandlerStack.count(), 1)
    T.eq(a.deactivate, 1)
    T.eq(b.activate, 1)
    T.eq(a.activate, 1, "no intermediate reactivation")
end

-- popAbove --------------------------------------------------------------

function M.test_popAbove_removes_only_above_target()
    setup()
    local a, b, c = makeHandler("a"), makeHandler("b"), makeHandler("c")
    HandlerStack.push(a)
    HandlerStack.push(b)
    HandlerStack.push(c)
    T.truthy(HandlerStack.popAbove(a))
    T.eq(HandlerStack.count(), 1)
    T.eq(HandlerStack.active(), a)
    T.eq(b.deactivate, 1)
    T.eq(c.deactivate, 1)
    T.eq(a.activate, 2, "target reactivated on re-exposure")
end

function M.test_popAbove_missing_target_returns_false()
    setup()
    local a = makeHandler("a")
    local b = makeHandler("b")
    HandlerStack.push(a)
    T.falsy(HandlerStack.popAbove(b))
    T.eq(HandlerStack.count(), 1)
end

-- removeByName ----------------------------------------------------------

function M.test_removeByName_top_reactivates_new_top()
    setup()
    local a, b = makeHandler("a"), makeHandler("b")
    HandlerStack.push(a)
    HandlerStack.push(b)
    T.truthy(HandlerStack.removeByName("b"))
    T.eq(b.deactivate, 1)
    T.eq(a.activate, 2)
end

function M.test_removeByName_middle_does_not_reactivate()
    setup()
    local a, b, c = makeHandler("a"), makeHandler("b"), makeHandler("c")
    HandlerStack.push(a)
    HandlerStack.push(b)
    HandlerStack.push(c)
    T.truthy(HandlerStack.removeByName("b"))
    T.eq(b.deactivate, 1)
    T.eq(c.activate, 1, "top unchanged, no reactivation")
    T.eq(a.activate, 1)
end

function M.test_removeByName_absent_returns_false()
    setup()
    T.falsy(HandlerStack.removeByName("ghost"))
end

-- drainAndRemove --------------------------------------------------------

local function makeEscSub(name, escFn)
    return {
        name = name,
        bindings = {
            { key = Keys.VK_ESCAPE, mods = 0, fn = escFn, help = false },
        },
    }
end

function M.test_drainAndRemove_finds_and_removes_named()
    setup()
    local a = makeHandler("a")
    local target = makeHandler("target")
    HandlerStack.push(a)
    HandlerStack.push(target)
    T.truthy(HandlerStack.drainAndRemove("target"))
    T.eq(HandlerStack.count(), 1)
    T.eq(a.activate, 2, "underneath reactivates after target removed")
end

function M.test_drainAndRemove_drains_subs_via_their_esc()
    setup()
    local target = makeHandler("target")
    local subEscCalls = 0
    -- Sub Esc pops itself, mirroring how BaseMenuEditMode's exit binding
    -- actually behaves: it removes the sub from the stack, leaving the
    -- host as the new top.
    local sub = makeEscSub("sub", function()
        subEscCalls = subEscCalls + 1
        HandlerStack.pop()
    end)
    HandlerStack.push(target)
    HandlerStack.push(sub)
    T.truthy(HandlerStack.drainAndRemove("target"))
    T.eq(subEscCalls, 1, "sub's Esc binding ran once")
    T.eq(HandlerStack.count(), 0)
end

function M.test_drainAndRemove_hard_pops_when_sub_has_no_esc()
    setup()
    local target = makeHandler("target")
    local sub = makeHandler("sub") -- no bindings table
    HandlerStack.push(target)
    HandlerStack.push(sub)
    T.truthy(HandlerStack.drainAndRemove("target"))
    T.eq(sub.deactivate, 1, "sub deactivated via hard pop fallback")
    T.eq(HandlerStack.count(), 0)
end

function M.test_drainAndRemove_hard_pops_when_sub_esc_throws()
    setup()
    local target = makeHandler("target")
    local sub = makeEscSub("sub", function()
        error("boom")
    end)
    HandlerStack.push(target)
    HandlerStack.push(sub)
    T.truthy(HandlerStack.drainAndRemove("target"))
    T.eq(HandlerStack.count(), 0)
    T.truthy(#errors >= 1, "throw logged via Log.error")
end

function M.test_drainAndRemove_absent_returns_false()
    setup()
    local a = makeHandler("a")
    HandlerStack.push(a)
    T.falsy(HandlerStack.drainAndRemove("ghost"))
    T.eq(HandlerStack.count(), 1, "stack untouched on miss")
end

function M.test_drainAndRemove_no_reactivate()
    setup()
    local a = makeHandler("a")
    local target = makeHandler("target")
    HandlerStack.push(a)
    HandlerStack.push(target)
    T.truthy(HandlerStack.drainAndRemove("target", false))
    T.eq(a.activate, 1, "underneath does not reactivate when reactivate=false")
end

-- deactivateAll ---------------------------------------------------------

function M.test_deactivateAll_clears_and_deactivates_each()
    setup()
    local a, b = makeHandler("a"), makeHandler("b")
    HandlerStack.push(a)
    HandlerStack.push(b)
    HandlerStack.deactivateAll()
    T.eq(HandlerStack.count(), 0)
    T.eq(a.deactivate, 1)
    T.eq(b.deactivate, 1)
end

-- collectHelpEntries ----------------------------------------------------

function M.test_collectHelpEntries_reads_binding_help_lines()
    setup()
    local a = makeHandler("a", {
        help = {
            { keyLabel = "Up/Down", description = "Navigate" },
            { keyLabel = "Enter", description = "Activate" },
        },
    })
    HandlerStack.push(a)
    local entries = HandlerStack.collectHelpEntries()
    T.eq(#entries, 2)
    T.eq(entries[1].keyLabel, "Up/Down")
    T.eq(entries[2].description, "Activate")
end

function M.test_collectHelpEntries_shared_line_lists_once()
    setup()
    local nav = { keyLabel = "Up/Down", description = "Navigate" }
    local a = makeHandler("a", {
        bindings = {
            HandlerStack.bind(1, 0, function() end, nav),
            HandlerStack.bind(2, 0, function() end, nav),
        },
    })
    HandlerStack.push(a)
    local entries = HandlerStack.collectHelpEntries()
    T.eq(#entries, 1, "two bindings naming one line make one row")
end

function M.test_collectHelpEntries_skips_bindings_opted_out_with_false()
    setup()
    local a = makeHandler("a", { bindings = {
        HandlerStack.bind(1, 0, function() end, false),
    } })
    HandlerStack.push(a)
    T.eq(#HandlerStack.collectHelpEntries(), 0, "help = false leaves the key out")
    T.eq(#warns, 0, "an explicit opt-out is not a missing help line")
end

function M.test_collectHelpEntries_helpOnly_row_keeps_its_place()
    setup()
    local a = makeHandler("a", {
        bindings = {
            HandlerStack.bind(1, 0, function() end, { keyLabel = "A", description = "a" }),
            HandlerStack.helpOnly({ keyLabel = "Letters", description = "search" }),
            HandlerStack.bind(2, 0, function() end, { keyLabel = "B", description = "b" }),
        },
    })
    HandlerStack.push(a)
    local entries = HandlerStack.collectHelpEntries()
    T.eq(#entries, 3)
    T.eq(entries[2].keyLabel, "Letters", "a help-only row is listed in bindings order")
end

function M.test_helpOnly_row_never_dispatches_and_never_warns()
    setup()
    local a = makeHandler(
        "a",
        { bindings = {
            HandlerStack.helpOnly({ keyLabel = "Letters", description = "search" }),
        } }
    )
    HandlerStack.push(a)
    T.eq(#warns, 0)
    T.eq(#HandlerStack.bindingsMissingHelp(a), 0)
    T.eq(a.bindings[1].key, nil, "no key, so the dispatch walk can never match it")
end

function M.test_collectHelpEntries_helpSlot_splices_upper_handler_lines()
    setup()
    local floor = makeHandler("Floor", {
        capturesAllInput = true,
        bindings = {
            HandlerStack.bind(1, 0, function() end, { keyLabel = "First", description = "f" }),
            HandlerStack.helpSlot("Upper"),
            HandlerStack.bind(2, 0, function() end, { keyLabel = "Last", description = "l" }),
        },
    })
    local upper = makeHandler("Upper", { help = { { keyLabel = "Mid", description = "m" } } })
    HandlerStack.push(floor)
    HandlerStack.push(upper)
    local entries = HandlerStack.collectHelpEntries()
    T.eq(#entries, 3, "the slotted handler's lines are listed once")
    T.eq(entries[1].keyLabel, "First")
    T.eq(entries[2].keyLabel, "Mid", "listed at the slot, not at its own stack position")
    T.eq(entries[3].keyLabel, "Last")
end

function M.test_collectHelpEntries_helpSlot_without_target_is_skipped()
    setup()
    local floor = makeHandler("Floor", {
        bindings = {
            HandlerStack.helpSlot("Absent"),
            HandlerStack.bind(1, 0, function() end, { keyLabel = "A", description = "a" }),
        },
    })
    HandlerStack.push(floor)
    local entries = HandlerStack.collectHelpEntries()
    T.eq(#entries, 1)
end

function M.test_collectHelpEntries_resolves_function_description_per_open()
    setup()
    local mode = "grid"
    local a = makeHandler("a", {
        help = {
            {
                keyLabel = "Arrows",
                description = function()
                    return mode == "grid" and "DESC_GRID" or "DESC_TREE"
                end,
            },
        },
    })
    HandlerStack.push(a)
    T.eq(HandlerStack.collectHelpEntries()[1].description, "DESC_GRID")
    mode = "tree"
    T.eq(HandlerStack.collectHelpEntries()[1].description, "DESC_TREE", "read live at each open")
end

function M.test_collectHelpEntries_throwing_description_drops_row_and_logs()
    setup()
    local a = makeHandler("a", {
        help = {
            {
                keyLabel = "Arrows",
                description = function()
                    error("resolver blew up")
                end,
            },
        },
    })
    HandlerStack.push(a)
    T.eq(#HandlerStack.collectHelpEntries(), 0)
    T.truthy(#errors > 0, "the failure is logged rather than swallowed")
end

local function labelsOf(entries)
    local out = {}
    for _, e in ipairs(entries) do
        out[e.keyLabel] = true
    end
    return out
end

function M.test_collectHelpEntries_drops_line_whose_chords_are_all_bound_above()
    setup()
    local nav = { keyLabel = "Up/Down", description = "nav" }
    local lower = makeHandler("lower", {
        bindings = {
            HandlerStack.bind(1, 0, function() end, nav),
            HandlerStack.bind(2, 0, function() end, nav),
        },
    })
    -- help = false no-ops still take the keys, so they shadow too.
    local upper = makeHandler("upper", {
        bindings = {
            HandlerStack.bind(1, 0, function() end, false),
            HandlerStack.bind(2, 0, function() end, false),
        },
    })
    HandlerStack.push(lower)
    HandlerStack.push(upper)
    T.falsy(labelsOf(HandlerStack.collectHelpEntries())["Up/Down"], "neither key reaches the lower handler")
end

function M.test_collectHelpEntries_keeps_line_with_one_chord_still_reaching_it()
    setup()
    local activate = { keyLabel = "Enter/Space", description = "activate" }
    local lower = makeHandler("lower", {
        bindings = {
            HandlerStack.bind(1, 0, function() end, activate),
            HandlerStack.bind(2, 0, function() end, activate),
        },
    })
    local upper = makeHandler("upper", { bindings = { HandlerStack.bind(1, 0, function() end, false) } })
    HandlerStack.push(lower)
    HandlerStack.push(upper)
    T.truthy(labelsOf(HandlerStack.collectHelpEntries())["Enter/Space"], "key 2 still reaches it")
end

function M.test_collectHelpEntries_drops_later_duplicate_chord_in_same_handler()
    setup()
    local a = makeHandler("a", {
        bindings = {
            HandlerStack.bind(1, 0, function() end, { keyLabel = "First", description = "f" }),
            HandlerStack.bind(1, 0, function() end, { keyLabel = "Dead", description = "d" }),
        },
    })
    HandlerStack.push(a)
    local labels = labelsOf(HandlerStack.collectHelpEntries())
    T.truthy(labels["First"])
    T.falsy(labels["Dead"], "the first binding for a chord wins dispatch")
end

function M.test_collectHelpEntries_helpOnly_chord_is_shadowed_but_chordless_row_is_not()
    setup()
    local lower = makeHandler("lower", {
        bindings = {
            HandlerStack.helpOnly({ keyLabel = "Escape", description = "close" }, 27, 0),
            HandlerStack.helpOnly({ keyLabel = "Numpad", description = "mirror" }),
        },
    })
    local upper = makeHandler("upper", { bindings = { HandlerStack.bind(27, 0, function() end, false) } })
    HandlerStack.push(lower)
    HandlerStack.push(upper)
    local labels = labelsOf(HandlerStack.collectHelpEntries())
    T.falsy(labels["Escape"])
    T.truthy(labels["Numpad"])
end

function M.test_collectHelpEntries_typeAhead_row_only_for_top_handler()
    setup()
    local search = { keyLabel = "Letters", description = "search" }
    local lower = makeHandler("lower", { bindings = { HandlerStack.typeAheadHelp(search) } })
    HandlerStack.push(lower)
    T.truthy(labelsOf(HandlerStack.collectHelpEntries())["Letters"], "listed while on top")
    HandlerStack.push(makeHandler("upper", { bindings = {} }))
    T.falsy(labelsOf(HandlerStack.collectHelpEntries())["Letters"], "type-ahead reaches only the top handler")
end

function M.test_push_warns_when_binding_has_no_help_decision()
    setup()
    local a = makeHandler("a", { bindings = {
        { key = 1, mods = 0, fn = function() end },
    } })
    HandlerStack.push(a)
    T.truthy(#warns >= 1, "a binding with help = nil logs a warning")
    T.eq(#HandlerStack.bindingsMissingHelp(a), 1)
end

function M.test_collectHelpEntries_dedups_by_keyLabel_top_wins()
    setup()
    local a = makeHandler(
        "a",
        { help = {
            { keyLabel = "Escape", description = "Back to previous screen" },
        } }
    )
    local b = makeHandler("b", {
        help = {
            { keyLabel = "Escape", description = "Close" },
            { keyLabel = "Enter", description = "Activate" },
        },
    })
    HandlerStack.push(a)
    HandlerStack.push(b)
    local entries = HandlerStack.collectHelpEntries()
    T.eq(#entries, 2)
    T.eq(entries[1].description, "Close", "topmost keyLabel wins")
end

function M.test_collectHelpEntries_stops_after_capture_barrier()
    setup()
    local a = makeHandler("a", { help = {
        { keyLabel = "A", description = "a" },
    } })
    local b = makeHandler("b", {
        capturesAllInput = true,
        help = { { keyLabel = "B", description = "b" } },
    })
    local c = makeHandler("c", { help = {
        { keyLabel = "C", description = "c" },
    } })
    HandlerStack.push(a)
    HandlerStack.push(b)
    HandlerStack.push(c)
    local entries = HandlerStack.collectHelpEntries()
    -- c (top) and b (barrier, inclusive) contribute; a is masked.
    T.eq(#entries, 2)
end

function M.test_collectHelpEntries_appends_commonHelpEntries()
    setup()
    HandlerStack.commonHelpEntries = {
        { keyLabel = "F12", description = "global toggle" },
    }
    local a = makeHandler("a", { help = {
        { keyLabel = "Up/Down", description = "nav" },
    } })
    HandlerStack.push(a)
    local entries = HandlerStack.collectHelpEntries()
    T.eq(#entries, 2)
    T.eq(entries[2].keyLabel, "F12", "common entries append at tail")
    HandlerStack.commonHelpEntries = {}
end

function M.test_collectHelpEntries_common_does_not_duplicate_handler_label()
    setup()
    HandlerStack.commonHelpEntries = {
        { keyLabel = "Escape", description = "global esc" },
    }
    local a = makeHandler("a", { help = {
        { keyLabel = "Escape", description = "handler esc" },
    } })
    HandlerStack.push(a)
    local entries = HandlerStack.collectHelpEntries()
    T.eq(#entries, 1)
    T.eq(entries[1].description, "handler esc", "handler wins over common")
    HandlerStack.commonHelpEntries = {}
end

function M.test_collectHelpEntries_when_predicate_gates_the_row()
    setup()
    local enabled = false
    local a = makeHandler("a", {
        help = {
            { keyLabel = "Up/Down", description = "nav" },
            {
                keyLabel = "Ctrl+Arrows",
                description = "opt-in feature",
                when = function()
                    return enabled
                end,
            },
        },
    })
    HandlerStack.push(a)
    T.eq(#HandlerStack.collectHelpEntries(), 1, "a declined entry is not listed")
    -- Evaluated per open, so flipping the setting mid-session is reflected
    -- without re-creating the handler.
    enabled = true
    local entries = HandlerStack.collectHelpEntries()
    T.eq(#entries, 2)
    T.eq(entries[2].keyLabel, "Ctrl+Arrows")
end

function M.test_collectHelpEntries_declined_entry_leaves_label_to_lower_handler()
    setup()
    local a = makeHandler("a", { help = {
        { keyLabel = "Escape", description = "lower meaning" },
    } })
    local b = makeHandler("b", {
        help = {
            {
                keyLabel = "Escape",
                description = "gated meaning",
                when = function()
                    return false
                end,
            },
        },
    })
    HandlerStack.push(a)
    HandlerStack.push(b)
    local entries = HandlerStack.collectHelpEntries()
    T.eq(#entries, 1)
    T.eq(entries[1].description, "lower meaning", "a declined entry must not claim its keyLabel")
end

function M.test_collectHelpEntries_throwing_when_drops_row_and_logs()
    setup()
    local a = makeHandler("a", {
        help = {
            {
                keyLabel = "Ctrl+Arrows",
                description = "opt-in feature",
                when = function()
                    error("predicate blew up")
                end,
            },
        },
    })
    HandlerStack.push(a)
    T.eq(#HandlerStack.collectHelpEntries(), 0, "a throwing predicate drops the row")
    T.truthy(#errors > 0, "and the failure is logged rather than swallowed")
end

-- purgeDeadEnv ----------------------------------------------------------
--
-- Reproduces the FrontEnd-to-InGame skin transition that wipes the
-- WaitingForPlayers Context env: the handler's _envProbe closure was
-- captured in that env, so once the env's globals go nil the probe
-- returns nil/false and the handler is dead.

function M.test_purgeDeadEnv_removes_dead_top()
    setup()
    local alive = makeHandler("alive")
    alive._envProbe = function()
        return true
    end
    local dead = makeHandler("dead")
    dead._envProbe = function()
        return nil
    end
    HandlerStack.push(alive)
    HandlerStack.push(dead)
    local removed = HandlerStack.purgeDeadEnv()
    T.eq(removed, 1)
    T.eq(HandlerStack.count(), 1)
    T.eq(HandlerStack.active(), alive)
end

function M.test_purgeDeadEnv_removes_buried_dead_entry()
    setup()
    local dead = makeHandler("dead")
    dead._envProbe = function()
        return false
    end
    local alive = makeHandler("alive")
    alive._envProbe = function()
        return true
    end
    HandlerStack.push(dead)
    HandlerStack.push(alive)
    local removed = HandlerStack.purgeDeadEnv()
    T.eq(removed, 1)
    T.eq(HandlerStack.count(), 1)
    T.eq(HandlerStack.active(), alive)
end

function M.test_purgeDeadEnv_no_probe_treated_as_alive()
    setup()
    local h = makeHandler("noprobe")
    HandlerStack.push(h)
    T.eq(HandlerStack.purgeDeadEnv(), 0)
    T.eq(HandlerStack.count(), 1)
end

function M.test_purgeDeadEnv_probe_throws_treated_as_dead()
    setup()
    local h = makeHandler("throws")
    h._envProbe = function()
        error("dead env")
    end
    HandlerStack.push(h)
    T.eq(HandlerStack.purgeDeadEnv(), 1)
    T.eq(HandlerStack.count(), 0)
end

function M.test_purgeDeadEnv_skips_onDeactivate_on_dead()
    -- onDeactivate is itself a closure in the dead env; invoking it would
    -- throw on its first global access. purgeDeadEnv must NOT call it.
    setup()
    local h = makeHandler("dead")
    h._envProbe = function()
        return false
    end
    h.onDeactivate = function()
        error("would crash in dead env")
    end
    HandlerStack.push(h)
    HandlerStack.purgeDeadEnv()
    T.eq(HandlerStack.count(), 0)
    T.eq(#errors, 0, "onDeactivate must not run on dead-env handlers")
end

function M.test_purgeDeadEnv_logs_warning_per_eviction()
    setup()
    local d1 = makeHandler("d1")
    d1._envProbe = function()
        return false
    end
    local d2 = makeHandler("d2")
    d2._envProbe = function()
        return false
    end
    HandlerStack.push(d1)
    HandlerStack.push(d2)
    HandlerStack.purgeDeadEnv()
    T.eq(#warns, 2)
end

-- dead-env callback guard -----------------------------------------------
--
-- A floor handler (Scanner) stranded from a prior game sits buried under
-- the front-end screens that drive the same cross-Context stack. Mutations
-- from those screens must never call a dead-env handler's callbacks -- the
-- closures throw on their first global access in the wiped env.

function M.test_removeByName_skips_onActivate_on_dead_reexposed_top()
    setup()
    local dead = makeHandler("dead")
    dead._envProbe = function()
        return false
    end
    dead.onActivate = function()
        error("would crash in dead env")
    end
    local top = makeHandler("top")
    HandlerStack.push(dead)
    HandlerStack.push(top)
    HandlerStack.removeByName("top")
    T.eq(HandlerStack.active(), dead)
    T.eq(#errors, 0, "dead handler onActivate must not run on re-exposure")
end

function M.test_onMutated_dead_registration_does_not_fire()
    setup()
    local called = 0
    HandlerStack.setOnMutated(function()
        called = called + 1
    end, function()
        return false
    end)
    -- Any mutation notifies; the dead probe must short-circuit the call.
    HandlerStack.push(makeHandler("a"))
    T.eq(called, 0, "dead-env onMutated must not fire")
end

function M.test_onMutated_live_registration_fires()
    setup()
    local called = 0
    HandlerStack.setOnMutated(function()
        called = called + 1
    end, function()
        return true
    end)
    HandlerStack.push(makeHandler("a"))
    T.truthy(called > 0, "live onMutated fires on mutation")
end

function M.test_onMutated_no_probe_fires()
    setup()
    local called = 0
    HandlerStack.setOnMutated(function()
        called = called + 1
    end)
    HandlerStack.push(makeHandler("a"))
    T.truthy(called > 0, "probe-less onMutated fires (back-compat)")
end

-- blocksPushAbove gate --------------------------------------------------

local function makeGate(name, permit)
    local h = makeHandler(name)
    h.blocksPushAbove = function(_, incoming)
        return not permit[incoming.name]
    end
    return h
end

function M.test_gate_tucks_blocked_handler_below_without_activating()
    setup()
    local gate = makeGate("gate", { allowed = true })
    local intruder = makeHandler("intruder")
    HandlerStack.push(gate)
    T.truthy(HandlerStack.push(intruder))
    T.eq(HandlerStack.active(), gate, "gate stays on top")
    T.eq(HandlerStack.at(1), intruder, "intruder tucked below the gate")
    T.eq(intruder.activate, 0, "blocked handler does not activate, so it stays silent")
    T.eq(gate.suspend, 0, "gate is not suspended -- it never left the top")
end

function M.test_gate_allows_permitted_handler_on_top()
    setup()
    local gate = makeGate("gate", { allowed = true })
    local child = makeHandler("allowed")
    HandlerStack.push(gate)
    HandlerStack.push(child)
    T.eq(HandlerStack.active(), child, "permitted handler lands on top")
    T.eq(child.activate, 1)
    T.eq(gate.suspend, 1, "gate suspends normally when something legitimately covers it")
end

function M.test_gate_tucked_handler_surfaces_when_gate_removed()
    setup()
    local base = makeHandler("base")
    local gate = makeGate("gate", {})
    local intruder = makeHandler("intruder")
    HandlerStack.push(base)
    HandlerStack.push(gate)
    HandlerStack.push(intruder)
    -- Stack is base, intruder, gate -- gate on top, intruder tucked under it.
    T.eq(intruder.activate, 0)
    HandlerStack.removeByName("gate", true)
    T.eq(HandlerStack.active(), intruder, "tucked handler becomes top once the gate is gone")
    T.eq(intruder.activate, 1, "it announces only now, after the gate is passed")
end

function M.test_gate_predicate_error_falls_through_to_normal_push()
    setup()
    local gate = makeHandler("gate")
    gate.blocksPushAbove = function()
        error("boom")
    end
    local other = makeHandler("other")
    HandlerStack.push(gate)
    HandlerStack.push(other)
    T.eq(HandlerStack.active(), other, "a throwing predicate must not strand the push")
    T.eq(#errors, 1, "the failure is logged, not swallowed")
end

-- Exclusive-picker mutual exclusion -------------------------------------

function M.test_exclusive_picker_refuses_second()
    setup()
    local first = makeHandler("first", { exclusivePicker = true })
    local second = makeHandler("second", { exclusivePicker = true })
    T.truthy(HandlerStack.push(first))
    T.truthy(not HandlerStack.push(second), "a second exclusive picker is refused")
    T.eq(HandlerStack.count(), 1, "the refused picker is not on the stack")
    T.eq(HandlerStack.active(), first, "the first picker stays active")
    T.eq(second.activate, 0, "the refused picker never activates")
end

function M.test_exclusive_picker_allows_nonpicker_above()
    -- A popup / menu (not an exclusive picker) may still open over a picker.
    setup()
    local picker = makeHandler("picker", { exclusivePicker = true })
    local menu = makeHandler("menu")
    HandlerStack.push(picker)
    T.truthy(HandlerStack.push(menu), "a non-picker handler is allowed above a picker")
    T.eq(HandlerStack.active(), menu)
end

function M.test_exclusive_picker_allowed_after_first_removed()
    setup()
    local first = makeHandler("first", { exclusivePicker = true })
    local second = makeHandler("second", { exclusivePicker = true })
    HandlerStack.push(first)
    HandlerStack.removeByName("first")
    T.truthy(HandlerStack.push(second), "an exclusive picker opens once the prior one is gone")
    T.eq(HandlerStack.active(), second)
end

function M.test_exclusive_picker_ignores_dead_env_holder()
    -- A picker stranded from a prior game (dead env) must not wedge the stack
    -- so no new picker can ever open.
    setup()
    local dead = makeHandler("dead", { exclusivePicker = true })
    dead._envProbe = function()
        return false
    end
    local fresh = makeHandler("fresh", { exclusivePicker = true })
    HandlerStack.push(dead)
    T.truthy(HandlerStack.push(fresh), "a dead-env picker does not block a fresh one")
    T.eq(HandlerStack.active(), fresh)
end

return M
