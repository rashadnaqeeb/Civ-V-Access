-- Mod-authored localized strings, in-game Context.
-- Looked up by Text.key / Text.format in CivVAccess_Text.lua. Sets a global
-- (rather than returning) so the offline test harness can dofile() it without
-- relying on Civ V's include() semantics. The front-end equivalent lives at
-- UI/FrontEnd/CivVAccess_FrontEndStrings_en_US.lua; the scanner and surveyor
-- subsystems extend this table from companion files in the same directory
-- (CivVAccess_ScannerStrings_en_US.lua and CivVAccess_SurveyorStrings_en_US.lua),
-- which Boot includes after this file.
--
-- Translator orientation:
-- - Every string in this file is spoken by a screen reader (Tolk into SAPI /
--   NVDA / JAWS), never displayed visually. There is no graphical fallback.
--   If a translation is missing or wrong the user has no way to recover, so
--   accuracy matters more than tone.
-- - Strings should read naturally as speech. Avoid emdashes, smart quotes,
--   ellipses, slashes that read as "slash", and decorative punctuation. Plain
--   hyphens, "to", "of", and short clauses are best. Screen readers announce
--   each non-letter character separately at default verbosity, so symbols add
--   noise without information.
-- - Lead with the distinguishing word. A screen-reader user can interrupt as
--   soon as they have what they need; putting the unique part first lets them
--   move on faster ("warrior, embarked" not "embarked unit, warrior").
-- - Concise but not lossy. Strip fluff and decorative framing; never strip
--   gameplay-relevant detail. The mod's house rule is that length is fine if
--   every word is earned.
-- - Game proper nouns (civilization names, leader names, unit names, building
--   names, technology names, policy names, resource names, etc.) come from
--   the base game's own TXT_KEY_* entries and are already localized by Firaxis.
--   They are NOT in this file. Strings here are the connective tissue: state
--   words ("razing", "queued"), labels ("Pause Menu", "Choose Production"),
--   composed templates ("{1_Cur} of {2_Max} hp"), and prose-only descriptions
--   (the leader-portrait block).
-- - Format placeholders are positional and explicit: {1_Name}, {2_Cur},
--   {3_Max}. The number is the 1-based argument index; the suffix is a hint
--   for translators about what the substituted value carries. Reorder freely
--   to fit target-language word order; do not change the index numbers.
-- - Plural-form bundles use CLDR keywords (one / few / many / other). Provide
--   the forms required by the target language; the runtime selects via the
--   active locale's PluralRules at format time. Where two clauses each pluralize
--   independently (e.g. "{tiles} tiles, {turns} turns"), each clause is its own
--   bundle and a parent template combines them.
-- - Some keys are mirrored across InGame and FrontEnd because each Context
--   is a sandboxed Lua state with its own CivVAccess_Strings table. Keep
--   the two sides in sync when adding or modifying mirrored keys (the help-
--   overlay, settings-overlay, generic widget, and icon-substitution blocks
--   are the main examples).
-- - Different keys with identical English values are intentional, not
--   redundant. The unit of identity is "the spot in the UI this string is
--   spoken from", not "the English word that fills it". Yields appear in
--   both CITYSTATS and CITYVIEW prefixes; status words ("occupied", "puppet",
--   "capital") sit on cursor / scanner / overview / choose-production paths;
--   per-screen help-key labels ("Enter", "Escape") repeat under each screen's
--   prefix. Each instance is owned by a different consumer that may want to
--   diverge in some target language even when English happens to coincide.
--   Before adding a new TXT_KEY, check whether the slot you need really is
--   the same gameplay concept on the same screen as an existing key (in
--   which case reuse the existing key); if it sits on a different screen or
--   serves a different consumer, give it its own key even if the English
--   value will match.
-- - Canonical Civ V terminology for the target locale lives in the base
--   game's own TXT_KEY data, shipped under
--   Sid Meier's Civilization V/Assets/.../GameText/<locale>/*.xml. When a
--   string in this file refers to a Civ V concept (tenet, great work,
--   embark, raze, golden age, social policy, ideology, civilization, ally,
--   etc.) match the word the base game already uses for that concept in
--   the target locale rather than inventing a fresh translation. This
--   keeps the accessibility layer's vocabulary consistent with the rest
--   of the game the player is already hearing.
-- - Many strings are tail tokens: single words or short phrases like
--   "selected", "filled", "queued", "host", "ready" that get appended
--   after a comma into a larger composed announcement. Source-side these
--   are written in lowercase with no trailing punctuation; preserve that
--   shape in translation. Strings written as full sentences (leading
--   capital, terminal punctuation) are spoken standalone and should stay
--   that shape. In short: match the source's casing and terminal-
--   punctuation pattern exactly.
-- - Be consistent across keys. The same English word should map to the
--   same target word everywhere it appears, even when the keys are
--   scattered across this file. Concept words like "blocked", "locked",
--   "queued", "ready", "filled", "available", "selected" are deliberate
--   vocabulary picks; if the target language has multiple candidate words
--   for one of them, choose one and use it for every occurrence.
-- - Preserve ASCII punctuation and symbols literally: percent signs,
--   parentheses, colons, the slash inside fractions like {1_Cur}/{2_Max},
--   and ASCII digits. These are spoken as-is by Tolk through the screen
--   reader; replacing them with target-locale equivalents (full-width
--   parentheses in CJK, Arabic comma, non-Arabic numerals) can change how
--   the TTS engine pronounces them.
-- - Substituted placeholder values are already-localized strings whose
--   surface form is fixed: nominative case, base-game grammatical gender,
--   singular or plural exactly as the engine produced them. The
--   translator cannot inflect the substituted value or write surrounding
--   text that demands grammatical agreement with it. Choose phrasings
--   that work regardless of the value's case or gender; if no neutral
--   phrasing exists, prefer wording that fails gracefully (mild
--   awkwardness for some values) over wording that is ungrammatical for
--   most values.
-- - Match the base game's register for the target locale. Languages with
--   a polite / familiar split (French tu/vous, German du/Sie, Spanish
--   tu/usted, etc.) have already had that choice made by Firaxis in the
--   base game's TXT keys; use the same register here. Stay consistent
--   across this file's strings.
-- - Keys whose name ends in "_ALT" or "_ALT_<SUFFIX>" (search the file
--   for ICON_*_ALT) are NOT user-facing speech. They are TextFilter
--   dedup targets: when the engine emits "[ICON_*] <some text>" and the
--   icon's primary spoken form would otherwise echo a word in <some
--   text>, an alias matching the start of <some text> drops the icon's
--   speech so the screen reader doesn't read the concept twice (e.g.
--   "combat strength Strength: 50" -> "Strength: 50"). The match is a
--   case-insensitive prefix check against the adjacent text. Therefore
--   the right value per locale is the literal phrase the ENGINE prints
--   in that locale, NOT a translation of the en_US value. Each _ALT key
--   below carries a comment naming the engine TXT_KEY that drives it;
--   grep that TXT_KEY in
--   Assets/Gameplay/XML/NewText/<LOCALE>/CIV5GameTextInfos*.xml (and
--   ..._Objects.xml for specialist titles) and use whatever the engine
--   prints. If the engine's emission already starts with the icon's
--   primary spoken form word-for-word, the alias is dormant in that
--   locale -- "" is fine, the matcher skips empty aliases.
CivVAccess_Strings = CivVAccess_Strings or {}
-- Spoken once, after the in-game Boot Lua finishes installing handlers, so
-- the user knows the mod attached.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOT_INGAME"] = "Civilization V accessibility loaded in-game."
-- Hotseat-mute toggle (Ctrl+Shift+F12). The pause announcement speaks
-- before the flag flips so the screen reader hears it; the resume speaks
-- after the flag clears so SpeechPipeline's gate doesn't swallow it.
-- Mirrored in the FrontEnd strings file because InputRouter routes both
-- front-end and in-game dispatch.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MUTE_PAUSED"] = "mod paused"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MUTE_RESUMED"] = "mod resumed"
-- Unit speech. Selection, info dump, action result, and target preview
-- strings. Moves and HP follow an "<current>/<max>" fraction form; the
-- embarked prefix is a lowercase glue token (base TXT_KEY_UNIT_STATUS_EMBARKED
-- is capitalised, so we supply our own to keep it inside a compound phrase
-- like "embarked warrior"). Upgrade / level / promotion-available are mod-
-- authored because base strings bundle them into tooltip markup we'd have
-- to strip anyway.
-- Tile recommendation announcement prefix. Paired with the rec's name
-- (settler "City site" / worker build description) in the glance, then
-- the composer follows with the rec's reason tooltip as a separate
-- comma-joined token.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RECOMMENDATION_PREFIX"] = "recommendation: {1_Name}"
-- Settler recs have no per-build name (unlike worker recs, which reuse
-- the build's Description); every settler-rec plot groups under this
-- label as one item with many instances. Used by the scanner category
-- and by the cursor glance section, so it lives in the shared InGame
-- strings file rather than the scanner-only strings file.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCANNER_RECOMMENDATION_CITY_SITE"] = "City site"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_EMBARKED_NAMED"] = "embarked {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_FRACTION"] = "{1_Cur}/{2_Max} hp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVES_FRACTION"] = "{1_Cur}/{2_Max} moves"
-- Cargo / stationed aircraft count. Speaks the same X/Y the carrier and
-- city-flag dropdowns show in UnitFlagManager. "Aircraft" matches the
-- game's TXT_KEY_STATIONED_AIRCRAFT noun, which covers fighters, bombers,
-- and missiles (all DOMAIN_AIR). Carrier sites speak the token whenever
-- the unit has cargo capacity (so empty carriers still announce 0/3);
-- city sites suppress when X is 0 to avoid spamming every city.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_AIRCRAFT_COUNT"] = "{1_Cur}/{2_Max} aircraft"
-- Trailing token on the unit info line when the unit has earned enough
-- experience to take a new promotion (CanPromote is true).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PROMOTION_AVAILABLE"] = "promotion available"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_BUILDING"] = {
    one = "{1_What} {2_Turns} turn",
    other = "{1_What} {2_Turns} turns",
}
-- Bare fallback for a unit mid-execution on ACTIVITY_MISSION whose queued
-- path can't be described as segments: a foreign unit (we don't price
-- another player's queue) or a unit whose path the pathfinder can't
-- compute (e.g. the engine-fork binding is absent). Own units with a
-- computable path get the per-leg detail rung below instead, whether or
-- not they are the selected unit. Multi-turn movement is the usual case
-- that reaches here -- build missions are caught by the build rung above,
-- automated units by the automate rung, and one-shot missions (attack,
-- embark, found, airstrike, etc.) resolve within the turn.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED"] = "queued move"
-- Engine-fork form of the queued rung: when WaypointsCore can compute
-- per-leg chunks for an own unit's queued action, the rung
-- becomes one or more chunks joined by "then", followed by ", arrive"
-- once at the end. A pure-move queue produces a single move chunk
-- ("queued move, 3 turns: 1ne, then 2e, then 1ne, arrive"); a pure
-- route-to queue produces a single route chunk with the localized route
-- name ("queued road, 9 turns: 1e, then 1e, then 1e, arrive"); a
-- mixed queue (rare -- requires deliberate interface-mode switching by
-- the player) joins chunks with the same "then" the segments use.
-- Segments come pre-joined as {1_Segments} so a translation can change
-- the segment separator independent of the joiner.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED_MOVE_CHUNK"] = {
    one = "queued move, {2_Turns} turn: {1_Segments}",
    other = "queued move, {2_Turns} turns: {1_Segments}",
}
-- Route-to chunk: {3_RouteName} is the lowercased route the worker will
-- lay ("road", "railroad", or a modded route's localized name), and
-- {2_Turns} is the summed build-turns across tiles that still need
-- work. Walked-through tiles (already at the target route tier) don't
-- appear as their own segments -- their direction folds into the next
-- build stop -- so {1_Segments} always lists real build pauses only.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED_ROUTE_CHUNK"] = {
    one = "queued {3_RouteName}, {2_Turns} turn: {1_Segments}",
    other = "queued {3_RouteName}, {2_Turns} turns: {1_Segments}",
}
-- Joiner inserted between successive direction segments inside a chunk
-- and between successive chunks in a mixed queue. Each "then" marks the
-- next thing the unit will do; chunk boundaries differ from segment
-- boundaries only in that they restart the label / turn count.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED_TO_JOINER"] = ", then "
-- Trailing tag on the queued rung, appended once at the very end of the
-- composed chunk list. Marks the final stop as the arrival point so the
-- player can hear the queue terminate rather than guess from a missing
-- "then".
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED_ARRIVE"] = ", arrive"
-- Leading "here" segment used when a worker is actively building a
-- route tile that's also the head of its queued route-to. The build
-- and queued rungs fold into one announcement -- "queued road, 9 turns:
-- 3 turns here, then 2e, then 1e, arrive" -- with this template
-- carrying the current build's remaining turn count as the first
-- segment. The rest of the route's segments stay plain direction
-- strings (the user already opted out of per-tile turn counts for
-- queued tiles); the current-tile time is surfaced because it's the
-- one tile being actively worked, so its remaining turns are
-- actionable ("when will the worker move").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED_HERE"] = {
    one = "{1_Turns} turn here",
    other = "{1_Turns} turns here",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_COMBAT_STRENGTH"] = "{1_Num} melee"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_RANGED_STRENGTH"] = "{1_Num} ranged, range {2_Range}"
-- Enemy form of ranged strength: range distance is hidden to match base
-- EnemyUnitPanel.lua, which shows strength but omits the range tile count.
-- Also reused for friendly aircraft so the range tile count isn't said
-- twice -- aircraft surface range alongside rebase range in their own
-- token, see TXT_KEY_CIVVACCESS_UNIT_AIR_RANGE.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_RANGED_STRENGTH_ONLY"] = "{1_Num} ranged"
-- Aircraft replacement for the moves fraction. Strike range is GetRange();
-- rebase range is strike range * AIR_UNIT_REBASE_RANGE_MULTIPLIER / 100
-- (engine default 200, so rebase = strike * 2). Mirrors base UnitPanel.lua's
-- DOMAIN_AIR branch which swaps the movement stat for the strike range and
-- surfaces the strike/rebase pair in the tooltip via TXT_KEY_UPANEL_UNIT_MAY_STRIKE_REBASE.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_AIR_RANGE"] = "range {1_Strike}, rebase range {2_Rebase}"
-- Spoken on a friendly combat unit that has used its per-turn attack budget
-- (1 attack, or 2 with Blitz) but still has movement points. The actionable
-- distinction is "you have moves but can't strike with them, only reposition";
-- a 0-moves unit can't attack regardless, so the moves fraction already
-- conveys the answer and this token suppresses to avoid repeating it.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_OUT_OF_ATTACKS"] = "out of attacks"
-- Aircraft "done for the turn" signal. Every aircraft action (strike,
-- rebase, sweep) ends in CvUnit::finishMoves so MovesLeft == 0 is the
-- reliable "no active actions left this turn" state -- interception is
-- still possible, but the player can't initiate anything else. Friendly
-- aircraft only; non-aircraft already convey this via the moves fraction
-- and the engine doesn't expose foreign aircraft moves on the unit flag.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_OUT_OF_MOVES"] = "out of moves"
-- Enemy HP speaks as a color band instead of an exact fraction. The band
-- thresholds mirror UnitFlagManager.lua:412 so blind players hear what
-- sighted players see on the unit flag: over 66% green, over 33% yellow,
-- else red. At 100% the game hides the bar; we speak "full" so the HP
-- slot is always present in the info line.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_COLOR"] = "hp {1_Color}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_GREEN"] = "green"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_YELLOW"] = "yellow"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_RED"] = "red"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_FULL"] = "full"
-- Unit info-line tokens. Spoken in the cursor's tile glance and on the
-- "/" info-dump key. Level / XP and upgrade-cost are surfaced because the
-- sighted UI pairs them with icons that get stripped; promotions list
-- joins all earned promotion names. The MOVED_TO and STOPPED_SHORT pairs
-- are post-move feedback after a single Alt+key step: MOVED_TO speaks the
-- remaining moves left after a successful step, STOPPED_SHORT fires when
-- the path was longer than the budget allowed.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_LEVEL_XP"] = "level {1_Lvl}, {2_Cur}/{3_Next} xp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_UPGRADE"] = "upgrade to {1_Name}, {2_Gold} gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PROMOTIONS_LABEL"] = "promotions: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVED_TO"] = {
    one = "moved, {1_Num} move left",
    other = "moved, {1_Num} moves left",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STOPPED_SHORT"] = "stopped short"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STOPPED_SHORT_TURNS"] = {
    one = "stopped short, {1_Num} turn till arrival",
    other = "stopped short, {1_Num} turns till arrival",
}
-- Generic "the action you tried did not happen" tail spoken when an Alt+key
-- attempt completes without effect (engine refused but did not fire a
-- specific reason). QUEUED_NEXT_TURN fires when shift+enter on a path
-- successfully appends the leg but the unit is already out of moves so the
-- mission won't actually start until the next turn.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_ACTION_FAILED"] = "action failed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_QUEUED_NEXT_TURN"] = "queued for next turn"
-- Alt+QAZEDC prechecks. Spoken before the combat preview / move commit
-- when the engine would refuse the action so the user hears a specific
-- reason instead of waiting for the generic timeout.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_RANGED"] = "ranged unit, use ranged attack"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_AIR"] = "air unit, use ranged attack"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_CANT_ATTACK"] = "cannot attack"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_OUT_OF_ATTACKS"] = "out of attacks"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_OUT_OF_MOVES"] = "out of moves"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_AIR_NO_DIRECT_MOVE"] =
    "aircraft can't be moved this way, use rebase"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_NOT_ADJACENT"] = "not adjacent"
-- Target-specific attack refusals. Spoken when the unit could attack in
-- principle (preflightAttack passes) but the engine would refuse this
-- specific target. CITY_ATTACK_ONLY covers Battering Ram and other units
-- with PROMOTION_ONLY_ATTACKS_CITIES; NAVAL_VS_LAND covers naval melee
-- (Trireme, Caravel, Ironclad, etc.) against a land tile -- naval melee
-- can capture coastal cities but cannot strike land units on land tiles.
-- CANT_ATTACK_TARGET is the generic fallback for engine refusals not
-- covered by the specific drills (combat-limit reached, only-defensive
-- advancing into a city, etc.).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_CITY_ATTACK_ONLY"] = "only attacks cities"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_NAVAL_VS_LAND"] = "naval unit cannot attack land"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_CANT_ATTACK_TARGET"] = "cannot attack this target"
-- Empty-state tokens spoken when a unit-related key fires with nothing to
-- act on: NO_UNITS when the active player owns zero selectable units,
-- NO_ACTIONS when the unit-action menu has no entries to show.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_NO_UNITS"] = "no units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_NO_ACTIONS"] = "no actions"
-- Suffix appended to action / move announcements when committing the action
-- would trigger a war declaration with the target's owner. Spoken before
-- the final confirm so the user can cancel.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_WILL_DECLARE_WAR"] = "will declare war"
-- Display names for the in-place menus pushed by Tab and Enter on the hex
-- cursor. UNIT_MENU_NAME is the unit-action menu pushed by Tab on a
-- selected unit; CURSOR_ACTIVATE_MENU_NAME is the multi-target menu pushed
-- by Enter on a tile holding more than one activatable thing. The two
-- _MENU_PROMOTIONS / _BUILDS labels are sub-menu group names within those
-- menus.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MENU_NAME"] = "Unit actions"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_ACTIVATE_MENU_NAME"] = "Activate tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MENU_PROMOTIONS"] = "Promotions"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MENU_BUILDS"] = "Build improvements"
-- Label format for a visible-but-disabled build entry under Build
-- improvements. Status word leads so the user knows immediately the entry
-- is unselectable without hearing the build name first; the build name and
-- engine reason follow. WITH_REASON is used when the disabled-reason logic
-- (mirrors UnitPanel.lua disabled-tooltip cases) finds a specific message;
-- the bare form covers builds the engine rejects for reasons outside that
-- named set.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BUILD_UNAVAILABLE_WITH_REASON"] = "unavailable, {1_BuildName}, {2_Reason}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BUILD_UNAVAILABLE"] = "unavailable, {1_BuildName}"
-- Label for a visible-but-blocked single action (e.g. an upgrade the player
-- can't yet afford); leads with the status word, the tooltip carries the why.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_ACTION_UNAVAILABLE"] = "unavailable, {1_Action}"
-- Appends the mod's Alt+letter shortcut after a Tab-menu action's label.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_ACTION_WITH_KEY"] = "{1_Action}, {2_Key}"
-- One strategic-resource shortfall line in an upgrade's blocker breakdown.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UPGRADE_RESOURCE_NEED"] = "{1_Num} {2_Name}"
-- Spoken on entering a target-picker mode (ranged attack, paradrop, etc.)
-- as the audible confirmation that the cursor's keys are now picking a
-- target rather than navigating freely.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_TARGET_MODE"] = "target mode"
-- Confirms when shift+enter appends a leg to the unit's mission queue.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_TARGET_QUEUED"] = "queued"
-- Spoken when shift+enter is pressed in a non-queueable mode (melee
-- attack). The engine has no queued-attack semantics that resolve into
-- meaningful gameplay -- a queued attack pushes the mission and resolves
-- on the same turn the queue head reaches it, but we have no
-- pre-snapshot for the eventual combat -- so we reject.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_TARGET_NOT_QUEUEABLE"] = "cannot queue attack"
-- Help entries shared by every target-picker handler (unit target mode,
-- city ranged-strike mode, gift-unit / gift-improvement mode). Each one
-- pushes a non-capturesAllInput handler above Baseline whose Space, Enter,
-- and Escape mean the same thing across modes, so a single set of strings
-- spans all three. The QUEUE entry is only included by handlers that
-- actually accept Shift+Enter (UnitTargetMode -- gift and city-ranged
-- strikes have no meaningful queued semantics).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_PREVIEW"] = "Space"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_PREVIEW"] = "Preview the action against the target tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_WAYPOINT_PREVIEW"] = "Shift plus space"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_WAYPOINT_PREVIEW"] =
    "Preview the move from the last queued waypoint to the target tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_COMMIT"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_COMMIT"] = "Commit the action against the target tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_QUEUE"] = "Shift plus enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_QUEUE"] = "Queue the action onto the unit's mission list"
-- Vox Populi only, in the Move To picker: the keyboard form of VP's Ctrl +
-- right-click, a move followed by the unit's on-arrival order (alert for
-- military units, dig, repair or improve, spread religion, remove heresy,
-- diplomatic mission, a great person's special improvement).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_MOVE_ACT"] = "Control plus enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_MOVE_ACT"] =
    "Move there, then act on arrival: alert, dig, repair or improve, spread religion, remove heresy, diplomatic mission, or a great person's improvement"
-- Spoken on Ctrl+Enter once the move and its on-arrival order are sent.
-- {1_Action} is the order's game name ("Alert", "Mine").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVE_ACT_QUEUED"] = "moving, then {1_Action}"
-- Spoken on Ctrl+Enter when the unit has no on-arrival order for the tile
-- (a worker on a tile with nothing to repair or improve, an artist); nothing
-- moves.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVE_ACT_NONE"] = "nothing to do on arrival there"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVE_ACT_CANNOT_BUILD"] = "cannot build {1_Build} there"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_CANCEL"] = "Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_CANCEL"] = "Cancel target mode"
-- Generic "the action was abandoned" feedback. Spoken when a target-picker
-- or popup is dismissed with Escape; consumed by code paths that need to
-- speak any single word but for which "canceled" is the audible default.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CANCELED"] = "canceled"
-- Combat preview vocabulary. Spoken on Space inside a target-picker mode
-- (Alt+QAZEDC for melee, Alt+R for ranged, Alt+air-strike, etc.) before
-- the user commits with a second press / Enter. The PREVIEW_ATTACK and
-- PREVIEW_RANGED templates are the one-line full preview; SUPPORT_FIRE
-- and CAPTURE_CHANCE are appended clauses; MODS_MY / MODS_THEIR are
-- pre-amble lists composed from MOD_POS / MOD_NEG entries that name each
-- combat modifier as "plus N percent <reason>" or "minus N percent <reason>".
-- {4_Result} in the preview templates is the engine's verdict word
-- ("decisive victory", "stalemate", etc.) computed from CombatPrediction.
-- OUT_OF_RANGE fires when the cursor sits on a plot the active mode
-- cannot strike; preview is suppressed.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_OUT_OF_RANGE"] = "out of range"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ATTACK"] =
    "{1_Name}, {2_MyStr} vs {3_TheirStr}, {4_Result}, {5_DmgToMe} damage to me, {6_DmgToThem} to them"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_SUPPORT_FIRE"] = "support fire {1_Dmg}"
-- The attacker's own opening volley (ranged support fire, the Impi line),
-- already counted in the damage-to-them number; this clause names the
-- component. Distinct wording from SUPPORT_FIRE above, which is incoming
-- damage from the defender's ally.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_VOLLEY"] = "includes {1_Dmg} volley"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_CAPTURE_CHANCE"] = "capture chance {1_Pct} percent"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MODS_MY"] = "my bonuses {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MODS_THEIR"] = "their bonuses {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOD_POS"] = "plus {1_N} percent {2_Label}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOD_NEG"] = "minus {1_N} percent {2_Label}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_RANGED"] =
    "{1_Name}, {2_MyStr} vs {3_TheirStr}, {4_Result}, {5_DmgToThem} damage to them"
-- City-defender preview variants. Cities don't surface a combat
-- prediction (the engine's CombatPrediction is unit-vs-unit only) and
-- the modifier breakdowns are different enough that we drop them rather
-- than mislead. Damage numbers are still computed via the engine's own
-- GetCombatDamage with the city flags set, so they match what the
-- sighted EnemyUnitPanel reports.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ATTACK_CITY"] =
    "city {1_Name}, {2_MyStr} vs {3_TheirStr}, {4_DmgToMe} damage to me, {5_DmgToThem} to them"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_RANGED_CITY"] =
    "city {1_Name}, {2_MyStr} vs {3_TheirStr}, {4_DmgToThem} damage to them"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_RETALIATE"] = "{1_Dmg} to me"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_INTERCEPTORS"] = {
    one = "{1_N} interceptor",
    other = "{1_N} interceptors",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_TO"] = "move to {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_THIS_TURN"] = "{1_MP} MP, {2_Left} unspent"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_MULTI_TURN"] = {
    one = "{1_MP} MP, {2_Turns} turn, {3_Left} unspent",
    other = "{1_MP} MP, {2_Turns} turns, {3_Left} unspent",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_FOG_THIS_TURN"] = "this turn, unexplored area"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_FOG_MULTI_TURN"] = {
    one = "{1_Turns} turn, unexplored area",
    other = "{1_Turns} turns, unexplored area",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_FOG_PREFIX_THIS_TURN"] =
    "this turn, {1_Steps} then unexplored"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_FOG_PREFIX_MULTI_TURN"] = {
    one = "{1_Turns} turn, {2_Steps} then unexplored",
    other = "{1_Turns} turns, {2_Steps} then unexplored",
}
-- Combat-with-pathfinding suffix appended to the combat preview when an
-- attack target is reachable but not adjacent. The truncated step list
-- (start through the attack-from tile) names the route; "then attack"
-- marks the terminal step. Mirrors the FOG_PREFIX shape so localizers
-- already have the pattern. MP cost is omitted: the engine consumes all
-- remaining MP on attack and promotion bonuses can grant extra attacks,
-- so any predicted MP-after-attack number would be wrong.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ATTACK_AFTER_MOVE_THIS_TURN"] = "this turn, {1_Steps} then attack"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ATTACK_AFTER_MOVE_MULTI_TURN"] = {
    one = "{1_Turns} turn, {2_Steps} then attack",
    other = "{1_Turns} turns, {2_Steps} then attack",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_UNREACHABLE"] = "no path"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_TOO_FAR"] = "too far to compute"
-- Discriminative path-failure diagnostics. PathDiagnostic.discriminativePath
-- runs the strict pathfinder, then re-runs with progressively relaxed flag
-- combos; whichever relaxation recovers the path names the cause. Closest-
-- reachable is rendered as the cursor-relative direction string used by the
-- scanner / bookmarks / surveyor, so the spatial vocabulary stays uniform
-- across the mod. _NO_DIR variants fire when the closest-reachable tile is
-- the cursor itself (unit can't get any closer than where you're pointing,
-- e.g. unit already at start with no exit).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_BORDERS_CIV"] =
    "blocked by {1_Civ} borders, closest reachable {2_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_BORDERS_CIV_NO_DIR"] = "blocked by {1_Civ} borders"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_BORDERS"] = "blocked by closed borders, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_BORDERS_NO_DIR"] = "blocked by closed borders"
-- Stacking / enemy collapse to one shape: "blocked by [civ-adjective]
-- [unit name]" -- the adjective distinguishes your-own ("Roman Warrior")
-- from foreign ("Mongol Warrior") naturally. UNIT_DESCRIPTOR is the
-- adj+name combiner so the locale can reorder ({2_Name} {1_Adj}) without
-- touching the parent strings.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_UNIT_DESCRIPTOR"] = "{1_Adj} {2_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_UNIT"] = "blocked by {1_Unit}, closest reachable {2_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_UNIT_NO_DIR"] = "blocked by {1_Unit}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_UNIT_FALLBACK"] = "blocked by a unit, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_UNIT_FALLBACK_NO_DIR"] = "blocked by a unit"
-- Fog-of-war variants. When the blocker unit's plot isn't visible to the
-- active team, naming the unit would leak intelligence the sighted UI
-- doesn't expose either. The message says only that the path is blocked.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_FOGGED"] = "blocked, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_FOGGED_NO_DIR"] = "blocked"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_UNREACHABLE_CLOSEST"] = "no path, closest reachable {1_Dir}"
-- Unreachable-branch sub-causes. PathDiagnostic identifies these by
-- inspecting the unit's tech state (no embark / no astronomy), the
-- closest-reachable's neighbors toward target (mountain / natural
-- wonder), the destination's units (foreign-unit blocker for non-combat
-- units, sharing the existing BLOCKED_UNIT format), and the unit's
-- domain + target's water-area mismatch (naval no water connection).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NO_EMBARK_TECH"] = "no embark tech, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NO_EMBARK_TECH_NO_DIR"] = "no embark tech"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NEEDS_ASTRONOMY"] = "needs astronomy, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NEEDS_ASTRONOMY_NO_DIR"] = "needs astronomy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_MOUNTAIN"] = "blocked by mountains, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_MOUNTAIN_NO_DIR"] = "blocked by mountains"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_WONDER"] = "blocked by {1_Wonder}, closest reachable {2_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_WONDER_NO_DIR"] = "blocked by {1_Wonder}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NO_WATER_CONNECTION"] = "no water connection, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NO_WATER_CONNECTION_NO_DIR"] = "no water connection"
-- Domain-incompatible combat. Land warrior can't melee a trireme on
-- water (engine's ATTACK gate at CvUnit.cpp:2583 hard-rejects
-- domain==LAND + water plot regardless of embark state). Naval unit
-- can't enter non-city land tiles to attack land units. Surfacing
-- these as "cannot attack from [unit's domain]" tells the user the
-- block is fundamental, not a tech gap.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_ATTACK_FROM_LAND"] =
    "cannot attack from land, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_ATTACK_FROM_LAND_NO_DIR"] = "cannot attack from land"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_ATTACK_FROM_WATER"] =
    "cannot attack from water, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_ATTACK_FROM_WATER_NO_DIR"] = "cannot attack from water"
-- Naval unit targeting empty / peaceful-occupied non-city land. Same
-- engine block as cantAttackFromWater but no combat intent on the user
-- side, so the framing is "travel" not "attack".
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_TRAVEL_TO_LAND"] = "cannot travel to land, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_TRAVEL_TO_LAND_NO_DIR"] = "cannot travel to land"
-- Embark / disembark hint appended to a successful move-path preview
-- when the start and destination share a domain but the route crosses
-- the opposite one (land -> water -> land, or water -> land -> water).
-- Cross-domain endpoints (land -> water, water -> land) need no hint
-- because the destination's domain already implies the transition.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_REQUIRES_EMBARK"] = "requires embark"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_REQUIRES_DISEMBARK"] = "requires disembark"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_EMPTY"] = "no target here"
-- Route-to (auto-route) preview. Tile count is the path length excluding
-- the worker's start tile -- "the road will reach N tiles further from
-- where you are now." Build turns is the sum of GetBuildTurnsLeft over
-- plots that need a route built; tiles already routed at the target tier
-- (and city tiles) contribute zero. ALREADY_DONE fires when the path
-- exists but every tile already has the target route, so the mission
-- completes the moment the worker walks the chain.
-- Route preview is two independently-pluralized counts (tiles + turns).
-- A single bundle can't carry combinations like "1 tile, 5 turns" vs
-- "5 tiles, 1 turn", so each clause has its own bundle and the parent
-- key is a scalar combiner with positional placeholders. Translators
-- can reorder ({2_TurnsClause}, {1_TilesClause}) or change punctuation
-- in the combiner without touching plural rules.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ROUTE_TILES_CLAUSE"] = {
    one = "{1_N} tile",
    other = "{1_N} tiles",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ROUTE_TURNS_CLAUSE"] = {
    one = "{1_N} turn",
    other = "{1_N} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ROUTE"] = "{1_TilesClause}, {2_TurnsClause}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ROUTE_ALREADY_DONE"] = {
    one = "{1_Tiles} tile, no work needed",
    other = "{1_Tiles} tiles, no work needed",
}
-- Route-to water blocker. The only route-failure cause without a move-to
-- analog -- move-to handles water via embark/astronomy unlocks, whereas
-- BuildRouteValid rejects every water step outright. Mountain and
-- borders reuse PATH_BLOCKED_MOUNTAIN / PATH_BLOCKED_BORDERS_CIV; same
-- cause, same wording, no need for route-flavored duplicates.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_ROUTE_BLOCKED_WATER"] = "blocked by water, closest reachable {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_ROUTE_BLOCKED_WATER_NO_DIR"] = "blocked by water"
-- Per-mode "cannot X here" strings for the special interface modes whose
-- legality is the only sighted feedback (highlight tint). Spoken when the
-- engine's per-target Can*At check returns false; legal targets fall
-- through to the destination plot's glance summary instead.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_PARADROP_ILLEGAL"] = "cannot paradrop here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_AIRLIFT_ILLEGAL"] = "cannot airlift here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_REBASE_ILLEGAL"] = "cannot rebase here"
-- Rebase destination entry in the unit action menu's Rebase drill-in. The
-- menu replaces engine target mode (cursor probe) with a proximity-sorted
-- list of valid destinations so a blind player can pick by name; the
-- distance suffix is the salient distinguishing feature when several
-- candidates share a label (e.g. multiple unnamed Aircraft Carriers).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_DEST"] = {
    one = "{1_Name}, {2_N} tile",
    other = "{1_Name}, {2_N} tiles",
}
-- Spoken when the user activates the Rebase action menu entry but no
-- friendly cities or air-cargo units are within rebase range. The action
-- itself is available (the unit satisfies canRebase) but no destination
-- qualifies; surface that explicitly rather than letting the entry
-- silently disappear.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_NO_DESTINATIONS"] = "no rebase destinations in range"
-- Spoken on rebase resolution. The pending machinery normally speaks
-- moveResult ("moved, N moves left" / "stopped short"), but rebase calls
-- finishMoves before setXY so MovesLeft is always 0 -- the moveResult
-- phrasing would imply a partial / failed move. The user already picked
-- the destination by name from the action menu; the confirm names what
-- they picked.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASED_TO"] = "rebased to {1_Name}"
-- Vox Populi group aircraft commands in the unit action menu, which VP's own
-- screen binds only to Shift / Alt + right-click. They act on every aircraft
-- of the selected unit's type on its base. AIRCRAFT_COUNT is appended after a
-- comma to the massed strike entry, to each group rebase destination and to
-- the group rebase confirm ("rebased to Rome, 3 aircraft").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_AIRCRAFT_COUNT"] = {
    one = "{1_N} aircraft",
    other = "{1_N} aircraft",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE"] = "Massed strike"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_HELP"] =
    "Every aircraft of this type on the base strikes the target in turn, healthiest first, until each is out of attacks. Against a city it stops once the city is down to 1 hit point."
-- Spoken on Enter in the massed strike's target mode when the tile has no
-- enemy you are at war with. A single air strike there would ask to declare
-- war; the massed strike does not start one.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_NO_ENEMY"] = "no enemy at war with you here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_LAUNCHED"] = "massed strike launched"
-- Spoken once the last aircraft of the wave is done.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_DONE"] = "massed strike finished"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_ALL"] = "Rebase all of this type"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_ALL_HELP"] =
    "Every aircraft of this type on the base that can reach the destination rebases there."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_DAMAGED"] = "Rebase damaged of this type"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_DAMAGED_HELP"] =
    "Only the damaged aircraft of this type on the base rebase, most damaged first, so they can heal while the healthy ones stay."
-- Airlift sub-menu. Two-stage picker: pick a destination city from this
-- list (own-team cities with airports that have at least one valid hex
-- around them), then the cursor jumps there and target mode opens so the
-- user can pick the exact landing tile (the city plot or any of its six
-- neighbors). Preamble explains the two stages on menu open; DEST is the
-- per-city entry; NO_DESTINATIONS surfaces when the unit can't reach any
-- friendly airport from its current plot.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_AIRLIFT_PREAMBLE"] =
    "Pick a city to airlift this unit to. Once selected, pick the exact hex where the unit will land, cannot be more than 1 tile away from the city."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_AIRLIFT_DEST"] = {
    one = "{1_Name}, {2_N} tile",
    other = "{1_Name}, {2_N} tiles",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_AIRLIFT_NO_DESTINATIONS"] = "no airlift destinations available"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_EMBARK_ILLEGAL"] = "cannot embark here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_DISEMBARK_ILLEGAL"] = "cannot disembark here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_NUKE_ILLEGAL"] = "cannot nuke here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_GIFT_UNIT_ILLEGAL"] = "cannot gift unit here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_GIFT_IMPROVEMENT_ILLEGAL"] = "cannot improve here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_NO_INTERCEPTORS"] = "no visible interceptors"
-- Action-affirming legal previews. Spoken on Space when the cursor is on
-- a valid target hex for the active picker, in place of the cursor's
-- tile glance (which the user already heard while navigating). Each
-- mirrors its ILLEGAL counterpart but names what the action will do
-- rather than re-describing what's at the hex. NUKE additionally surfaces
-- the engine's NUKE_BLAST_RADIUS so the user can judge collateral. GIFT_*
-- name the recipient and the gifted unit / connected resource so the
-- Space probe answers "what will happen if I commit here" rather than
-- "what's at this hex."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_AIRLIFT_LEGAL"] = "airlift here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_PARADROP_LEGAL"] = "paradrop here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_NUKE_LEGAL"] = "nuke here, blast radius {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_GIFT_UNIT_LEGAL"] = "gift {1_Unit} to {2_Recipient}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_GIFT_IMPROVEMENT_LEGAL"] = "improve {1_Resource} for {2_Recipient}"
-- Unit control help overlay entries. Chord labels merge each binding
-- cluster into one line so the ? screen doesn't list six Alt+letter rows.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_CYCLE"] = "Period, comma"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_CYCLE_AZERTY"] = "Colon, semicolon"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_CYCLE"] = "Cycle to next or previous unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_CYCLE_ALL"] = "Control plus period or comma"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_CYCLE_ALL_AZERTY"] = "Control plus colon or semicolon"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_CYCLE_ALL"] =
    "Cycle to next or previous unit, including those that have already acted"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_INFO"] = "Slash"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_INFO_AZERTY"] = "Exclamation mark"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_INFO_QWERTZ"] = "Hyphen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_INFO_ITALIAN"] = "Hyphen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_INFO"] = "Read the selected unit's combat and promotion info"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_RECENTER"] = "Control plus slash"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_RECENTER_AZERTY"] = "Control plus exclamation mark"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_RECENTER_QWERTZ"] = "Control plus hyphen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_RECENTER_ITALIAN"] = "Control plus hyphen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_RECENTER"] = "Recenter the hex cursor on the selected unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_TAB"] = "Tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_TAB"] = "Open the unit action menu"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_MOVE"] = "Alt plus Q, E, A, D, Z, C"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_MOVE"] =
    "Move the selected unit one hex (double-press to confirm attack)"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_MOVE_TO"] = "Alt plus M"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_MOVE_TO"] =
    "Open the move target picker; aim with the cursor keys, space to preview, enter to commit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_SLEEP"] = "Alt plus S"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_SLEEP"] = "Fortify a military unit, or sleep a civilian"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_SENTRY"] = "Alt plus F"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_SENTRY"] = "Sentry, sleeping until an enemy comes into sight"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_WAKE"] = "Alt plus W"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_WAKE"] =
    "Wake a sleeping or fortified unit, or cancel a queued move or automation"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_SKIP"] = "Alt plus X"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_SKIP"] = "Skip the unit's turn"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_HEAL"] = "Alt plus H"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_HEAL"] = "Heal until full"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_RANGED"] = "Alt plus R"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_RANGED"] =
    "Open the ranged attack target picker; aim with the cursor keys, space to preview, enter to commit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_PILLAGE"] = "Alt plus P"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_PILLAGE"] = "Pillage the unit's tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_UPGRADE"] = "Alt plus U"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_UPGRADE"] = "Upgrade the unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_RENAME"] = "Alt plus N"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_RENAME"] = "Rename the unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_ACTION_NOT_AVAILABLE"] = "{1_Action} not available"
-- Combat-result payload from the engine fork's CombatResolved hook.
-- Damage values speak absolute-delta ("attacker -8 hp") rather than
-- before/after because the before is already known from the last
-- selection announce.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_ATTACKER_DAMAGE"] = "attacker {1_Name} -{2_Dmg} hp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_DEFENDER_DAMAGE"] = "defender {1_Name} -{2_Dmg} hp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_ATTACKER_UNHURT"] = "attacker {1_Name} unhurt"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_DEFENDER_UNHURT"] = "defender {1_Name} unhurt"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_KILLED"] = "{1_Name} killed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_CAPTURED"] = "{1_Name} captured"
-- Substituted for the attacker / defender name in AI-vs-AI combat on a
-- visible plot when one side is invisible to the active team (e.g., AI
-- submarine ambushing AI ship). Matches what sighted players perceive:
-- an unseen hit on a visible target. Active-player-involved combats
-- always use full names regardless of invisibility because attacks
-- reveal identity in base game's defender-side messages.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_UNKNOWN_COMBATANT"] = "unknown"
-- Air-strike intercept clause. Omitted unless the engine fork's hook
-- reports a landed intercept (interceptorDamage > 0); failed / evaded
-- intercepts surface no clause to match base game's UI.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_INTERCEPTED_BY"] = "intercepted by {1_Name}"
-- Air-sweep prefix. The engine reports combatKind = 1 for sweep into
-- ground AA (one-sided), combatKind = 2 for sweep into another fighter
-- (two-sided dogfight). The prefix lets the user know the combat result
-- they're about to hear came from a sweep they triggered.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_PREFIX_INTERCEPTION"] = "interception"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_PREFIX_DOGFIGHT"] = "dogfight"
-- Air-sweep no-target. Engine fork's CivVAccessAirSweepNoTarget hook
-- fires when the user issues a sweep but no interceptor is in range to
-- engage. Mirrors base game's TXT_KEY_AIR_PATROL_FOUND_NOTHING which
-- lands in the sighted notification log we don't subscribe to.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_AIR_SWEEP_NO_TARGET"] = "no interceptors"
-- Nuclear strike speech. Composed from the engine fork's NukeStart /
-- NukeUnitAffected / NukeCityAffected / NukeEnd hook stream. Sections
-- are elided when empty -- a nuke that finds nothing emits the header
-- + NO_TARGETS line; one with city damage but no unit damage drops
-- the units clause. Each entity entry is built from CIV_NAME +
-- HP_DELTA + optional pop / kill / destroy suffixes joined Lua-side.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_HEADER"] = "{1_Civ} nuclear strike"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_TARGET"] = "target {1_Target}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_CASUALTIES"] = "casualties {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_UNITS"] = "units {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_NO_TARGETS"] = "no targets hit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_HP_ENTRY"] = "{1_Name} -{2_Hp} hp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_POP_DELTA"] = "-{1_Pop} pop"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_KILLED"] = "killed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_DESTROYED"] = "destroyed"
-- City-capture announcements. SerialEventCityCaptured fires for empty
-- city captures (no combat resolution) and for capture-after-defender-
-- killed transitions; the active player's perspective decides which line
-- wins.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CAPTURED_BY_US"] = "captured {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_LOST"] = "lost {1_Name}"
-- Self-plot action confirms. Keyed by action hash token so the menu can
-- dispatch without a per-action if-ladder. FORTIFY / SLEEP / ALERT / WAKE /
-- AUTOMATE / DISBAND / BUILD / PROMOTION map 1:1 to the commit path.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_FORTIFY"] = "fortified"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_SLEEP"] = "sleeping"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_ALERT"] = "on alert"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_WAKE"] = "awake"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_AUTOMATE"] = "automated"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_DISBAND"] = "disbanded"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_HEAL"] = "healing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_PILLAGE"] = "pillaged"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_SKIP"] = "skipped"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_UPGRADE"] = "upgraded"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_CANCEL"] = "canceled"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_BUILD_START"] = "started {1_Build}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_PROMOTION"] = "promoted to {1_Name}"
-- Generic "this control is currently un-clickable" suffix appended to
-- button labels whose engine control reports IsDisabled. Mirrored from
-- the FrontEnd copy (the front-end Context has its own sandboxed table).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BUTTON_DISABLED"] = "disabled"
-- Compositional form: "<label>, disabled" for buttons that surface a
-- pre-composed label (an engine control's GetText / a built-up offer
-- string) plus the disabled marker. Positional template lets locales
-- swap the marker to lead the phrase or change the separator.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LABEL_DISABLED"] = "{1_Label}, disabled"
-- Cursor / hex-grid handler. Direction tokens are short forms (e, ne, ...)
-- because experienced screen-reader users prefer shorter speech and these
-- appear in tight contexts (per-move river edges, capital orientation).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_E"] = "e"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_NE"] = "ne"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_SE"] = "se"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_SW"] = "sw"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_W"] = "w"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_NW"] = "nw"
-- Compass-only tokens (no direct hex step lands due north or south, but
-- HexGeom.compassDirectionString reports those bearings when the endpoint
-- delta resolves there on the unit circle).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_N"] = "n"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_S"] = "s"
-- Compact "<count><dir>" glue used by HexGeom.directionString /
-- stepListString to assemble run-length step lists ("2e, 1se, 3nw").
-- Tight glue (no separator) is the EN form; positional template lets
-- locales insert a space or reorder count and direction.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIRECTION_STEP"] = "{1_Count}{2_Dir}"
-- Long-form direction tokens, spoken when the player enables "Long compass
-- directions" in Settings. Same six hex tokens plus the two compass-only
-- N/S; HexGeom selects these by appending _LONG to the short key. The long
-- glue inserts a space so the count and word don't run together ("2
-- northeast" rather than "2northeast").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_E_LONG"] = "east"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_NE_LONG"] = "northeast"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_SE_LONG"] = "southeast"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_SW_LONG"] = "southwest"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_W_LONG"] = "west"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_NW_LONG"] = "northwest"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_N_LONG"] = "north"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_S_LONG"] = "south"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIRECTION_STEP_LONG"] = "{1_Count} {2_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EDGE_OF_MAP"] = "edge of map"
-- Spoken by Cursor.move when civvaccess_shared.mapScope rejects the target.
-- Generic wording rather than CityView-specific so Phase 8's ranged-strike
-- target picker (scope = valid strike targets) reuses it verbatim.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EDGE_OF_SCOPE"] = "edge of range"
-- Tile-state words appended to the cursor glance when the plot is unowned
-- (UNCLAIMED), never seen by the active player (UNEXPLORED), or seen once
-- but currently outside view (FOG). UNEXPLORED hides every other plot detail
-- because the user does not yet have rights to know what is there.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNCLAIMED"] = "unclaimed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNEXPLORED"] = "unexplored"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOG"] = "fog"
-- Cursor prefix that fires while the engine is in a ranged-attack interface
-- mode (unit ranged, airstrike, city ranged) when the attacker has no
-- geometric line of sight to the target plot (mountain, hill chain, or
-- forest in the way). The companion "out of range" prefix reuses
-- TXT_KEY_CIVVACCESS_UNIT_PREVIEW_OUT_OF_RANGE so target-mode preview text
-- and cursor-prefix text stay in sync across locales.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_UNSEEN"] = "unseen"
-- Ranged-target reasons for units whose strike only works within their own
-- domain (the submarine torpedo). SEA_ONLY: the target is on land, a coastal
-- city included. OTHER_WATERS: the target is water the attacker isn't on,
-- such as a lake. Spoken as a cursor prefix in ranged mode, as the Space
-- preview, and as the commit failure.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_SEA_ONLY"] = "sea targets only"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_OTHER_WATERS"] = "different waters"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_AT_CAPITAL"] = "capital"
-- Spoken when the user presses Ctrl+S to jump to their capital before
-- founding a city. Mirrors the bookmark "no bookmark" pattern -- silence
-- is indistinguishable from a broken keystroke for a blind player, so we
-- close the loop with a short status word.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NO_CAPITAL"] = "no capital"
-- Modified-offset coordinate, capital-relative. {1_X} can be a half-integer
-- (NE / NW / SE / SW steps land on .5); {2_Y} is always an integer.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COORDINATE"] = "{1_X}, {2_Y}"
-- Mass naming (Ctrl+N). The prompt names what is being named so the user
-- knows which mass the typed text will land on; the rename prompt leads
-- with the current name for the same reason. MASS_NONE covers the one
-- tile state with no nameable mass (a lake -- lakes read as terrain, not
-- as bodies of water). MASS_MERGED is the one-time line when revealing a
-- connector shows two named masses were one all along; the older name
-- wins, so the retired name leads and the kept name follows.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_NAME_PROMPT_LAND"] = "Name landmass, type and press Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_NAME_PROMPT_OCEAN"] = "Name ocean, type and press Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_RENAME_PROMPT"] = "Rename {1_Name}, type and press Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_NAMED"] = "Named {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_NONE"] = "no landmass or ocean here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_MERGED"] = "{1_Retired} is part of {2_Kept}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MOVES_COST"] = {
    one = "{1_Moves} move",
    other = "{1_Moves} moves",
}
-- River and fresh-water tokens spoken in the cursor's tile glance.
-- {1_Directions} is a comma-joined run of short edge tokens (e.g. "ne, se, s")
-- naming the hex sides the river touches; ALL_SIDES is the degenerate
-- six-edge case. FRESH_WATER fires for tiles adjacent to a river or lake.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RIVER_DIRECTIONS"] = "river {1_Directions}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RIVER_ALL_SIDES"] = "river all sides"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FRESH_WATER"] = "fresh water"
-- Numbered step on the head-selected unit's queued path. Speaks on cursor
-- glance and as the scanner item name for the "waypoints" category.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PLOT_WAYPOINT"] = "waypoint {1_Index} of {2_Total}"
-- Unnumbered waypoint of a non-selected unit, named for its owner. Speaks
-- in the cursor glance when the all-unit waypoint setting is on; the unit
-- name disambiguates whose path crosses the tile.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PLOT_WAYPOINT_NAMED"] = "{1_Name} waypoint"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PILLAGED_NAMED"] = "{1_Name} pillaged"
-- Macro-terrain tokens. Spoken inside the cursor glance for plots the engine
-- does not give a per-terrain TXT key for (hills are a flag on top of base
-- terrain, lakes are technically a feature, mountains are a base-terrain
-- type but the engine's TXT key includes punctuation we strip).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HILLS"] = "hills"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MOUNTAIN"] = "mountain"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LAKE"] = "lake"
-- Generic HP format used wherever a single HP number is spoken without a
-- max (cursor glance for friendly units below full HP, etc.). The
-- max-bearing form is UNIT_HP_FRACTION above.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HP_FORMAT"] = "{1_Num} hp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BUILD_PROGRESS"] = {
    one = "{1_Build} {2_Turns} turn",
    other = "{1_Build} {2_Turns} turns",
}
-- Yield + count glue used by per-plot yields and the surveyor radius
-- sum. {2_Yield} is a pre-resolved noun ("food", "production"...);
-- positional template lets number-after-noun locales reorder.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_YIELD_COUNT"] = "{1_Count} {2_Yield}"
-- "Controlled" = plot:GetWorkingCity(): the tile is part of this city's
-- workable area (the engine's term is "working city," but no citizen need
-- be assigned). "Worked" elsewhere means IsWorkingPlot = a citizen is
-- actually there. Kept the wording distinct so the two never collide.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CONTROLLED_BY"] = "controlled by {1_City}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CONTROLLED"] = "controlled"
-- Fallback when the plot sits inside civ borders but no city is working
-- it (GetWorkingCity nil, GetRevealedOwner is a real civ). The cursor
-- prefix already announces ownership on entry; this clause lets the W
-- readout still answer "whose land am I standing in" on an unworked
-- tile. Active player's own land collapses to "in your territory" since
-- naming their own civ adds nothing.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_IN_CIV_TERRITORY"] = "in {1_CivAdjective} territory"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_IN_YOUR_TERRITORY"] = "in your territory"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEFENSE_MOD"] = "{1_Pct} percent defense"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ZONE_OF_CONTROL"] = "in enemy zone of control"
-- Water a land unit can walk over, spoken in the X-key combat readout.
-- LekMod's shallows become crossable once a pontoon bridge or a polder
-- stands on them, and stop being crossable the moment it is pillaged, so
-- this speaks the live state rather than the feature.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_WATER_CROSSABLE"] = "land units can cross"
-- Cursor-move prefix used by the optional adjacent-enemy warning (Settings
-- toggle). Counts visible enemy units across the six neighbor tiles; same
-- predicate as the X-key ZoC line but drops the IsCombatUnit filter so
-- workers / settlers / naval-on-coast all count, since this warning is
-- about presence not ZoC.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NEARBY_ENEMIES"] = {
    one = "{1_N} nearby enemy",
    other = "{1_N} nearby enemies",
}
-- Cursor help-overlay key labels: chord forms shared with the main letter
-- cluster. One TXT_KEY per chord because Help dedupes by keyLabel string and
-- the chords don't merge cleanly into a single label (Q is its own meaning).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_MOVE"] = "Q, W, E, A, S, D, Z, X, C cluster"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_MOVE"] = "Move cursor by hex (Q nw, E ne, A w, D e, Z sw, C se)"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_NUMPAD"] = "Numpad 7, 8, 9, 4, 5, 6, 1, 2, 3"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_NUMPAD"] =
    "Mirror Q, W, E, A, S, D, Z, X, C with the same modifiers (numpad 5 maps to S, with NumLock on)"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_UNIT_INFO"] = "S"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_UNIT_INFO"] = "Read unit on current tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_COORDINATES"] = "Shift plus S"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_COORDINATES"] =
    "Distance and direction from the cursor to your original capital, in the same form as other directional reads, or the capital-relative coordinate when the cursor coordinate setting is on"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_JUMP_CAPITAL"] = "Control plus S"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_JUMP_CAPITAL"] = "Jump cursor to your capital"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_ECONOMY"] = "W"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_ECONOMY"] = "Economy details for current tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_COMBAT"] = "X"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_COMBAT"] = "Combat details for current tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_PATH_PREVIEW"] = "Space"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_PATH_PREVIEW"] =
    "Preview the selected unit's path and movement cost to the current tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_ID"] = "1"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_ID"] = "City identity and combat"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_DEV"] = "2"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_DEV"] = "City production and growth"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_REL"] = "3"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_REL"] = "City religion"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_DIPLO"] = "4"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_DIPLO"] = "City diplomatic notes"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_ACTIVATE"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_ACTIVATE"] =
    "Select a unit, or open the city screen (annex popup for puppets, diplomacy with a met major civ), on the tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_PEDIA"] = "Control plus I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_PEDIA"] =
    "Open Civilopedia for everything at the cursor's tile (units, world wonders, improvement, resource, feature, river, lake, terrain, hills, mountain, route)"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_PEDIA_MENU_NAME"] = "Articles at tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_MASS_NAME"] = "Control plus N"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_MASS_NAME"] =
    "Name the landmass or ocean at the cursor's tile; the name is spoken when the cursor crosses onto the mass and in the scanner's geography category"
-- City-info speech tokens. Four keys (1 identity + combat, 2 development
-- or city-state influence, 3 religion breakdown, 4 diplomatic notes);
-- shape mirrors the BNW CityBannerManager per-ownership tier. Unmet
-- cities stop at one word across all four keys. Identity leads with
-- actionable signals (can-attack, capital or city-state trait+friendship),
-- then status flags, then pop/defense/HP, then garrison on team banners.
-- Enemy HP reuses the unit color-band keys so "hp full / green / yellow
-- / red" stays one vocabulary across unit and city queries.
-- Spoken alone (no further fields) for cities whose owner the active
-- player has not yet met; everything else in the city info line is
-- suppressed because the engine does not reveal those fields.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_UNMET"] = "unmet"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CAN_ATTACK"] = "can attack"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NO_CITY"] = "no city here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_CULTURED"] = "cultured"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_MILITARISTIC"] = "militaristic"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_MARITIME"] = "maritime"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_MERCANTILE"] = "mercantile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_RELIGIOUS"] = "religious"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_NEUTRAL"] = "neutral"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_FRIEND"] = "friend"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_ALLY"] = "ally"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_WAR"] = "war"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_PERMANENT_WAR"] = "permanent war"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RAZING"] = {
    one = "razing {1_Turns} turn",
    other = "razing {1_Turns} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RESISTANCE"] = {
    one = "resistance {1_Turns} turn",
    other = "resistance {1_Turns} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_OCCUPIED"] = "occupied"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_PUPPET"] = "puppet"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_BLOCKADED"] = "blockaded"
-- Community Patch only: a spy mission's sap replaces the blockade icon
-- and carries a turn countdown.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_SAPPED"] = {
    one = "sapped {1_Turns} turn",
    other = "sapped {1_Turns} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_POPULATION"] = "{1_Num} population"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_DEFENSE"] = "{1_Num} defense"
-- Community Patch only: cities have a separate ranged-strike strength,
-- shown on the defense number's hover.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RANGED_STRENGTH"] = "{1_Num} ranged strength"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_HP_FRACTION"] = "{1_Cur} of {2_Max} hp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_GARRISON"] = "garrisoned {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CONTROLLED_TILES"] = {
    one = "{1_Num} tile",
    other = "{1_Num} tiles",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_PRODUCING"] = {
    one = "producing {1_Name} {2_Turns} turn",
    other = "producing {1_Name} {2_Turns} turns",
}
-- Process production (Wealth / Research / etc.) has no completion turn or
-- progress fraction -- absence of the turn count is the audible signal that
-- this is a perpetual process rather than a buildable item.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_PRODUCING_PROCESS"] = "producing {1_Name}"
-- City development tokens (the "2" key, second tier of the city-info
-- triplet). Production block: NOT_PRODUCING when the queue is empty,
-- PRODUCTION_PROGRESS / PRODUCTION_PER_TURN to read the current item's
-- meter and rate. Growth block: GROWS_IN for next-pop ETA, STARVING when
-- food is negative and population will shrink, STOPPED_GROWING when food
-- is exactly zero and population holds, plus the FOOD_PROGRESS /
-- FOOD_PER_TURN / FOOD_LOSING readouts.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_NOT_PRODUCING"] = "not producing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_PRODUCTION_PROGRESS"] = "{1_Cur} of {2_Needed} production"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_PRODUCTION_PER_TURN"] = "{1_Num} per turn"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_GROWS_IN"] = {
    one = "grows in {1_Turns} turn",
    other = "grows in {1_Turns} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_STARVING"] = "starving"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_STOPPED_GROWING"] = "stopped growing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_FOOD_PROGRESS"] = "{1_Cur} of {2_Threshold} food"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_FOOD_PER_TURN"] = "{1_Num} per turn"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_FOOD_LOSING"] = "losing {1_Num} per turn"
-- Community Patch only: a city's own unhappiness contribution, spoken on
-- key 2 when nonzero.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_UNHAPPINESS"] = "unhappiness {1_N}"
-- Spoken when key 2 fires on a met foreign-major city: production and
-- growth aren't on the banner (and a spy in the city alone doesn't
-- expose them either), so we point at the Espionage Overview where
-- sighted players see what each foreign civ is producing.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_DEVELOPMENT_HIDDEN_FOREIGN"] = "production hidden, see Espionage Overview"
-- City religion tokens (the "3" key). Full breakdown matching the
-- banner's GetReligionTooltip iteration: every religion present, with
-- holy-city marker, follower count, pressure-per-turn, and trade-route
-- count when nonzero. NO_RELIGION_PRESENT speaks when religion is on but
-- this city has zero followers; STATUS_FAITH_OFF (defined elsewhere) is
-- reused for the GAMEOPTION_NO_RELIGION case.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_RELIGION_TRADE_PRESSURE"] = {
    one = "via {1_N} trade route",
    other = "via {1_N} trade routes",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_NO_RELIGION_PRESENT"] = "no religion present"
-- City diplomatic notes (the "4" key, miscellany the banner exposes that
-- isn't combat or trajectory). ORIGINALLY_CS fires whenever the city's
-- original founder was a city-state and the city has since changed
-- hands -- mirrors the banner's MinorIndicator ornament (persistent,
-- not war-gated). WARMONGER / LIBERATION previews fire only when at war,
-- matching the banner's tooltip gate. SPY / DIPLOMAT announce the active
-- foreign agent in the city; rank is the engine's tier name (Recruit,
-- Agent, Special Agent, etc.). NO_DIPLO_NOTES is the empty-state token
-- so the user knows key 4 fired but had no payload.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_ORIGINALLY_CS"] = "originally {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_WARMONGER_PREVIEW"] = "warmonger preview: {1_Text}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_LIBERATION_PREVIEW"] = "liberation preview: {1_Text}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_SPY"] = "spy {1_Name}, {2_Rank}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_DIPLOMAT"] = "diplomat {1_Name}, {2_Rank}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_NO_DIPLO_NOTES"] = "no diplomatic notes"
-- Spoken when Scanner becomes the top handler: on boot, after a popup
-- closes, after a sub-handler (ScannerInput, UnitActionMenu) pops. Gives
-- the user a consistent audible landmark that the hex-viewer cursor is
-- live again -- functioning as the "closed" confirmation that popup
-- dismissal would otherwise need case-by-case.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MAP_MODE"] = "map mode"
-- Type-ahead search feedback (see FrontEnd strings for the authoring
-- rationale). Mirrored here because TypeAheadSearch runs from in-game
-- BaseMenu contexts whose string table is sandboxed from the FrontEnd copy.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SEARCH_NO_MATCH"] = "no match for {1_Buffer}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SEARCH_CLEARED"] = "search cleared"
-- Help overlay strings (see FrontEnd strings for the authoring rationale).
-- Duplicated here because Contexts are sandboxed: in-game Contexts that
-- eventually wire SetInputHandler through InputRouter need their own copy.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_HELP"] = "Help"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_ENTRY"] = "{1_Key}, {2_Description}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_AZ09"] = "Letters"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_UP_DOWN"] = "Up or down"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_HOME_END"] = "Home or end"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ENTER_SPACE"] = "Enter or space"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_LEFT_RIGHT"] = "Left or right"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_SHIFT_LEFT_RIGHT"] = "Shift plus left or right"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_UP_DOWN"] = "Control plus up or down"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ALT_UP_DOWN"] = "Alt plus up or down"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ALT_HOME_END"] = "Alt plus home or end"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ALT_LEFT_RIGHT"] = "Alt plus left or right"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_TAB"] = "Tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_SHIFT_TAB"] = "Shift plus tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_F1"] = "F1"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_F2"] = "F2"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_I"] = "Control plus I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ESC"] = "Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ENTER"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_QUESTION"] = "Question mark"
-- Description tokens of the help overlay (paired with the KEY_* labels
-- above; the two halves combine via HELP_ENTRY = "{1_Key}, {2_Description}").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_SEARCH"] = "Type to search"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NAV_ITEMS"] = "Navigate items"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_JUMP_FIRST_LAST"] = "Jump to first or last"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ACTIVATE"] = "Activate"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ADJUST"] = "Adjust value or drill in"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ADJUST_BIG"] = "Adjust value in larger steps"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_JUMP_GROUP"] = "Jump to previous or next group"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_REVIEW_SECTIONS"] = "Review the current item in sections"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_REVIEW_FIRST_LAST"] = "First or last section"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NEXT_TAB"] = "Next tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_PREV_TAB"] = "Previous tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_READ_HEADER"] = "Read screen header"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CIVILOPEDIA"] = "Open Civilopedia entry for the current item"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CANCEL"] = "Cancel"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CLOSE"] = "Close"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CANCEL_EDIT"] = "Cancel edit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_COMMIT_EDIT"] = "Commit edit"
-- Shared by every F2 image-description binding (leader portraits, great
-- works of art, natural wonder portraits).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_IMAGE_DESC"] = "Describe image"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_F12"] = "F12"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_SHIFT_F12"] = "Control plus Shift plus F12"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_OPEN_SETTINGS"] = "Open settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CLOSE_SETTINGS"] = "Close settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_TOGGLE_MUTE"] = "Pause or resume mod"
-- More Help group: always-present links at the bottom of the help overlay
-- that open external pages in the system browser via the proxy's browser
-- binding.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_GROUP_MORE"] = "More help"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_OPEN_README"] = "Open mod read me"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_OPEN_DISCORD"] = "Join mod Discord server"
-- BaseTable: 2D table viewer (used by F2 cities, future demographics, etc.).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_SORT_DESC"] = "{1_Col}, descending"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_SORT_ASC"] = "{1_Col}, ascending"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_SORT_CLEARED"] = "{1_Col}, sort cleared"
-- Verbosity-gated header-row affordance. Appended to the spoken column
-- name when the cursor sits on the header row of a sortable column and
-- Verbosity is on, so the user knows Enter cycles the sort direction.
-- Non-sortable columns get no suffix (no sortKey means Enter on the
-- header is a no-op).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_SORT_BUTTON"] = "sort button"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_HELP_DESC_NAV_ROWS"] = "Move between rows"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_HELP_DESC_NAV_COLS"] = "Move between columns"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_HELP_DESC_HOME_END"] = "First or last row"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_HELP_DESC_ENTER"] = "Activate cell or sort by column"
-- Settings overlay strings. Reachable from every Context that routes
-- through InputRouter, so duplicated in the FrontEnd copy as well.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_SETTINGS"] = "Settings"
-- Top-level drillable labels. The Settings menu groups individual prefs
-- into five buckets so the list isn't a flat wall of toggles.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_GENERAL"] = "General settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_CURSOR"] = "Cursor settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_AUDIO"] = "Audio settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_SCANNER"] = "Scanner settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_NOTIFICATIONS"] = "Notifications"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_CUE_MODE"] = "Terrain audio earcons"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_SPEECH_ONLY"] = "Speech only"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_SPEECH_PLUS_CUES"] = "Speech and audio cues"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_VERBOSE_UI"] = "Verbose UI"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEEP_FOCUS"] = "Keep game running in background"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_MAP_HIGHLIGHT"] = "Highlight cursor and scanner on screen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_DIRECTION_LONG_FORM"] = "Long compass directions"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_LAYOUT"] = "Keyboard layout"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_AUTO"] = "Automatic"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_QWERTY"] = "QWERTY"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_AZERTY"] = "AZERTY"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_QWERTZ"] = "QWERTZ"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_ITALIAN"] = "Italian"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_CUES_ONLY"] = "Audio cues only"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_MASTER_VOLUME"] = "Terrain earcon volume"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_VOLUME_VALUE"] = "Terrain earcon volume, {1_Num} percent"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_VOLUME"] = "Beacon volume"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_VOLUME_VALUE"] = "Beacon volume, {1_Num} percent"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_RANGE"] = "Beacon audible distance"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_RANGE_VALUE"] = "Beacon audible distance, {1_Num} hexes"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_AUTO_MOVE"] = "Scanner auto-move cursor"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_FOLLOWS_SELECTION"] = "Cursor follows selected unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_MODE"] = "Cursor coordinates while moving"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_OFF"] = "Off"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_PREPEND"] = "Speak before move announcement"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_APPEND"] = "Speak after move announcement"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BORDER_ALWAYS_ANNOUNCE"] = "Always announce territory in tile readout"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_ENEMY_ADJACENT_WARN"] = "Warn when adjacent to enemy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_COORDS"] = "Scanner shows coordinates"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_COMPASS_DIRECTION"] = "Scanner uses compass direction"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_GROUP_CITIES"] = "Scanner groups cities by civilization"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_GROUP_NAMED_UNITS"] =
    "Scanner groups named units with their type"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_DIRECTION_BEEP"] = "Scanner plays directional beep"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_WAYPOINTS_SELECTED_ONLY"] =
    "Show only selected unit waypoints in scanner"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_DIRECTION_SCOPE"] = "Scanner can limit entries to one direction"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_WAYPOINTS_SELECTED_ONLY"] =
    "Show only selected unit waypoints in tile readout"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_READ_SUBTITLES"] = "Read subtitles"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_REVEAL_ANNOUNCE"] = "Announce visibility changes while moving"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AI_COMBAT_ANNOUNCE"] = "Announce AI combat resolution"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_FOREIGN_UNIT_WATCH_ANNOUNCE"] =
    "Announce visibility changes at turn start"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_FOREIGN_CLEAR_ANNOUNCE"] =
    "Announce camps and ruins others claimed in view"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_TURN_START_SOUND"] = "Play turn-start sound in single player"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_TURN_TIMER_TICK"] =
    "Tick each second in the last 15 seconds of the turn timer"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_MP_TURN_REMINDER"] =
    "Remind me if my turn end is canceled in multiplayer"
-- Per-owner unit-movement announcement toggles, under one drillable. Each
-- gates speech for its owner bucket only, split military / civilian; the
-- F7 Unit Moves log populates regardless.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES"] = "Announce unit movements"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_OWN_MILITARY"] = "Your queued military moves"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_OWN_CIVILIAN"] = "Your queued civilian moves"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_HOSTILE_MILITARY"] = "Hostile military units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_HOSTILE_CIVILIAN"] = "Hostile civilians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_NEUTRAL_MILITARY"] = "Neutral military units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_NEUTRAL_CIVILIAN"] = "Neutral civilians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_CITY_STATE_MILITARY"] = "City-State military units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_CITY_STATE_CIVILIAN"] = "City-State civilians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_BARBARIAN_MILITARY"] = "Barbarian military units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_BARBARIAN_CIVILIAN"] = "Barbarian-held civilians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_TEAMMATE_MILITARY"] = "Teammate military units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_TEAMMATE_CIVILIAN"] = "Teammate civilians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_RESET"] = "Reset all settings to defaults"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_RESET_CONFIRM"] = "Reset all settings to defaults?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_RESET_DONE"] = "Settings reset."
-- Widget-generic strings spoken by BaseMenuItems Choice / Checkbox /
-- Textfield and BaseMenuEditMode. Mirrored from the FrontEnd copy because
-- Contexts are sandboxed: an in-game screen that uses these item kinds
-- needs them present in the InGame Context's string table.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOICE_SELECTED"] = "selected"
-- Compositional form: "selected, <label>" for Choice items that surface
-- the selection marker as a prefix on the entry's own text.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOICE_SELECTED_NAMED"] = "selected, {1_Label}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHECK_ON"] = "on"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHECK_OFF"] = "off"
-- Compositional form: "<label>, <state>" for VirtualToggle items that
-- assemble a label and a CHECK_ON / CHECK_OFF (or other) state token.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LABEL_STATE"] = "{1_Label}, {2_State}"
-- Generic "<label> <value>" template for label-and-bare-number lines
-- (POP_SCORE / DEMOGRAPHICS_RANK on Hall of Fame and Leaderboard rows).
-- Positional args expose label and value separately so locales can drop
-- the space, add a particle, or reverse order.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LABEL_VALUE"] = "{1_Label} {2_Value}"
-- Generic "<label> <list>" template for header-then-list lines (e.g.
-- the ReligionOverview "Possible Great People" row, with either the
-- list or a "none" fallback as the second arg).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LABELED_LIST"] = "{1_Label} {2_List}"
-- Diplomacy gold offer in read-only deal description: "<gold>, <amount>".
-- Comma form is distinct from LABEL_VALUE's space form so the existing
-- speech cadence is preserved; locales can collapse to one shape if
-- desired.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_GOLD_AMOUNT"] = "{1_Label}, {2_Amount}"
-- Diplomacy gold-per-turn read-only line: "<label>, <amount>, <turns>".
-- {3_TurnsLine} is the already-localized turns clause from
-- TXT_KEY_DIPLO_TURNS so the template holds only the separator pattern.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_GOLD_PER_TURN_LINE"] = "{1_Label}, {2_Amount}, {3_TurnsLine}"
-- Turns remaining on a timed item in an active deal (gold-per-turn, open
-- borders, a current peace treaty, etc.). Distinct from TXT_KEY_DIPLO_TURNS,
-- which states the duration a historic deal ran for.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_TURNS_LEFT"] = {
    one = "{1_Num} turn left",
    other = "{1_Num} turns left",
}
-- Bare "Peace Treaty" label. The game's TXT_KEY_DIPLO_PEACE_TREATY embeds a
-- turn count in the string; for an active treaty we append the turns-left
-- clause instead, so we need the label without a count baked in.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_PEACE_TREATY"] = "Peace Treaty"
-- Compact "<value> <unit>" template used by Demographics rows that
-- append a measurement noun (Bushels, Soldiers, Tons) to the active
-- player's value.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_VALUE_UNIT"] = "{1_Value} {2_Unit}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_EDIT"] = "edit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_BLANK"] = "blank"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_EDITING"] = "editing {1_Label}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_RESTORED"] = "{1_Label} restored"
-- Verbosity-gated control-type tags. Spoken at the END of an item's
-- announcement when the Verbosity setting is on, so the leading
-- distinguishing word is unaffected. Kind names follow screen-reader
-- convention rather than the BaseMenuItems internal `kind` field
-- (pulldown announces as "combo box"; group announces as "submenu";
-- checkbox announces as "toggle").
-- Choice and Text items have no tag by default (a flat list entry has no
-- clean screen-reader name; informational rows are silent). Individual
-- Choice instances can opt in via spec.verboseKindKey -- the Civilopedia's
-- relationship links do that with TXT_KEY_CIVVACCESS_KIND_LINK below so
-- followable links speak "link" while the article body's plain entries
-- stay tag-less. Textfield predates this setting and speaks
-- TXT_KEY_CIVVACCESS_TEXTFIELD_EDIT inline in its announce, so it has no
-- entry here.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_BUTTON"] = "button"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_CHECKBOX"] = "toggle"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_SLIDER"] = "slider"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_PULLDOWN"] = "combo box"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_GROUP"] = "submenu"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_TABLE"] = "table"
-- "link" here is the hyperlink sense (a clickable cross-reference to another
-- Civilopedia article), not a chain link or a connection. Translate with the
-- same word a web browser or screen reader would use for a hyperlink in your
-- locale.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_LINK"] = "link"
-- Verbosity-gated position template. Appended after a BaseMenu item's
-- full announcement (label, value, kind tag, disabled, tooltip) so the
-- user hears where the cursor sits in the current level after the
-- meaningful content. {1_Num} is the cursor's 1-based rank among
-- navigable siblings; {2_Num} is the count of navigable siblings.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VERBOSE_POSITION"] = "{1_Num} of {2_Num}"
-- Verbosity-gated row/column templates appended to BaseTable cell
-- announcements. Header rows speak only the column form.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VERBOSE_ROW_OF"] = "row {1_Num} of {2_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VERBOSE_COLUMN_OF"] = "column {1_Num} of {2_Num}"
-- GameMenu (Esc pause menu) strings. Details tab reuses the base game's
-- TXT_KEY_POPUP_GAME_DETAILS, so no mod-authored tab label here.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_GAME_MENU"] = "Pause Menu"
-- GenericPopup (the shared Context behind AnnexCity / PuppetCity /
-- ConfirmCommand / DeclareWar / BarbarianRansom / etc.). One display name
-- for all of them; the per-popup text comes from the base via preamble.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_GENERIC_POPUP"] = "Popup"
-- Informational popups that have no engine-side title to reuse: TextPopup
-- is a generic notification, WonderPopup only carries the wonder name
-- (dynamic), LeagueSplash's title is dynamic per-session.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_TEXT_POPUP"] = "Notification"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_WONDER_POPUP"] = "Wonder Completed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_LEAGUE_SPLASH"] = "World Congress"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_END_GAME"] = "End of Game"
-- Ranking tab row labels. The HistoricRankings table is fixed leader tiers
-- with thresholds; the matched row replaces "score <threshold>" with the
-- player's actual score and tacks on the leader's quote.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RANKING_ROW"] = "{1_Rank} {2_Leader}, score {3_Score}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RANKING_MATCHED_ROW"] = "{1_Rank} {2_Leader}, your score {3_Score}, {4_Quote}"
-- Drillable label for a per-turn group of replay messages. Source is
-- Game.GetReplayMessages() at end-game; children are the non-empty Text
-- entries on that turn, with the turn prefix dropped since the group
-- label provides it.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REPLAY_TURN_GROUP"] = "Turn {1_Turn}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DECLARE_WAR"] = "Declare War"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CITY_STATE_GREETING"] = "City-State Greeting"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CITY_STATE_DIPLO"] = "City-State"
-- Fallback for LeaderHeadRoot / DiscussionDialog before TitleText is
-- populated. In practice the onShow hook overwrites handler.displayName
-- with the live leader title (e.g. "Suleiman the Magnificent") that
-- LeaderMessageHandler just set.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DIPLOMACY"] = "Diplomacy"
-- DiscussionDialog sub-menu display names. Denounce confirm is a yes/no
-- overlay; coop-war leader picker is a scroll list of civs the AI could
-- ally with against us.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DISCUSS_DENOUNCE"] = "Denounce"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DISCUSS_COOP_WAR"] = "Coop war target"
-- Vox Populi share-approach picker (Discussion button 11): which third party
-- to share your diplomatic approach toward.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DISCUSS_SHARE_APPROACH"] = "Share approach toward"
-- Great-work splash (archaeology / wonder / cultural-victory completion).
-- Title is either the great work's artist or the "written artifact" label;
-- description and quote come from GameInfo.GreatWorks.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_GREAT_WORK_POPUP"] = "Great Work"
-- Choose-family popup screen names. Each popup's body text (what you're
-- picking among) is spoken as preamble from live engine controls; the
-- display name here is just the screen header.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_GOODY_HUT_REWARD"] = "Choose Goody Hut Reward"
-- Goody hut chooser row labels (per GameInfo.GoodyHuts.Type, with the
-- GOODY_ prefix stripped). Vanilla's ChooseDescription fields are sighted
-- flavor narrative; these are the gameplay-relevant short forms.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_WARRIOR"] = "Warrior"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_POPULATION"] = "Population"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_CULTURE"] = "Culture"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_PANTHEON_FAITH"] = "Faith"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_PROPHET_FAITH"] = "Great Prophet"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_REVEAL_NEARBY_BARBS"] = "Reveal nearby barbarians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_GOLD"] = "Gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_LOW_GOLD"] = "Gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_HIGH_GOLD"] = "Gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_MAP"] = "Reveal nearby map"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_TECH"] = "Free technology"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_REVEAL_RESOURCE"] = "Reveal nearby resource"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_UPGRADE_UNIT"] = "Upgrade unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_SETTLER"] = "Settler"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_SCOUT"] = "Scout"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_WORKER"] = "Worker"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_EXPERIENCE"] = "Experience"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_HEALING"] = "Heal unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_FREE_ITEM"] = "Choose Free Great Person"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_FAITH_GREAT_PERSON"] = "Choose Faith Great Person"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_MAYA_BONUS"] = "Choose Maya Bonus"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_PANTHEON"] = "Choose Pantheon"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_IDEOLOGY"] = "Choose Ideology"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_ARCHAEOLOGY"] = "Choose Archaeology Result"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_ADMIRAL_NEW_PORT"] = "Choose Admiral New Port"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_TRADE_UNIT_NEW_HOME"] = "Choose Trade Unit New Home"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_INTERNATIONAL_TRADE_ROUTE"] = "Establish Trade Route"
-- Vox Populi event popups (player / city / espionage choice pickers and
-- the informational event popups). Install-time placeholder only; the
-- live event title replaces it before each announcement.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_EVENT"] = "Event"
-- Confirm-overlay sub-handler pushed on top of a Choose* picker when the
-- player activates an item. Display name only; the actual prompt text
-- (e.g. "Are you sure you wish to found X?") comes from Controls.ConfirmText
-- as a function preamble.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_CONFIRM"] = "Confirm"
-- ChooseReligionPopup (BUTTONPOPUP_FOUND_RELIGION). Same Context wraps both
-- founding (Option1=true) and enhancing (Option1=false); the display name
-- resolves per phase. Change Religion Name is a sub-handler covering the
-- engine's ChangeNamePopup overlay (Textfield + OK / Default / Cancel).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_RELIGION"] = "Choose Religion"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_ENHANCE_RELIGION"] = "Enhance Religion"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHANGE_RELIGION_NAME"] = "Change Religion Name"
-- Belief-slot label formats. {1_Slot} is the slot's short name (Pantheon
-- belief, Founder belief, Follower belief, Follower belief 2, Enhancer
-- belief, Bonus belief); {2_Belief} is the short description of whichever
-- belief currently fills the slot. States: UNCHOSEN (editable with nothing
-- picked), CHOSEN (either editable with a selection or already committed;
-- both spoken identically - commit state is reflected by whether drill-in
-- opens a belief list), LATER (locked; slot unlocks next phase), and
-- BYZANTINES_ONLY (locked; only reachable with the Byzantine civ trait).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_SLOT_UNCHOSEN"] = "{1_Slot}, not chosen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_SLOT_CHOSEN"] = "{1_Slot}, {2_Belief}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_SLOT_LATER"] = "{1_Slot}, available later"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_SLOT_BYZANTINES_ONLY"] = "{1_Slot}, Byzantines only"
-- Religion-picker row. Unselected in founding mode before the user picks
-- from the religion list; selected after SelectReligion fires. Enhance mode
-- replaces the row with a read-only Text showing the player's own religion.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_PICKER_UNSELECTED"] = "religion, not chosen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_PICKER_SELECTED"] = "religion, {1_Name}"
-- Name row. Founding lets the user open ChangeNamePopup to rename; enhance
-- shows read-only. The row is gated on ReligionPanel visibility so only
-- runs once a religion is selected.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_NAME_ROW"] = "name, {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_NAME_FIELD"] = "religion name"
-- Advisor ranking in the belief pickers (Community Patch / Vox Populi
-- engines only). The engine scores every offered belief and decorates the
-- three highest scores with gold / silver / bronze trophy icons; spoken
-- as a suffix after the belief name. Tier first: it's the part that
-- differs between the marked beliefs.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_TROPHY_GOLD"] = "gold trophy, advisor recommendation"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_TROPHY_SILVER"] = "silver trophy, advisor recommendation"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_TROPHY_BRONZE"] = "bronze trophy, advisor recommendation"
-- NotificationLogPopup (BUTTONPOPUP_NOTIFICATION_LOG). Split into Active /
-- Dismissed tabs by the engine's per-notification dismissed flag. Item
-- label inlines the turn so the user can place each entry in history
-- without a separate key.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_NOTIFICATION_LOG"] = "Notification Log"
-- LeagueProjectPopup (BUTTONPOPUP_LEAGUE_PROJECT_COMPLETED). Each contributor
-- entry is one navigable Text item: rank, civ name, contribution score, tier
-- earned. Tier maps from base's iTier int (0..3) to the bronze/silver/gold
-- vocabulary the project rewards-table uses; "no reward" covers iTier == 0
-- (contributed too little to qualify for any tier).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_LEAGUE_PROJECT"] = "League Project Completed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROJECT_ENTRY"] = "{1_Rank}, {2_Name}, {3_Score} production, {4_Tier}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROJECT_TIER_GOLD"] = "gold tier reward"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROJECT_TIER_SILVER"] = "silver tier reward"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROJECT_TIER_BRONZE"] = "bronze tier reward"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROJECT_TIER_NONE"] = "no reward"
-- VoteResultsPopup (BUTTONPOPUP_VOTE_RESULTS). Each entry is rank, voter,
-- who they voted for, and the votes they themselves received.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_VOTE_RESULTS"] = "Vote Results"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VOTE_RESULTS_ENTRY"] = {
    one = "{1_Rank}, {2_Name} voted for {3_Cast}, received {4_Votes} vote",
    other = "{1_Rank}, {2_Name} voted for {3_Cast}, received {4_Votes} votes",
}
-- LekMod MP voting system (CCVotePopup target picker + ProposalChartPopup).
-- Present only on LekMod; the Contexts never load on vanilla / VP.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CC_VOTE"] = "Choose a player"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_PROPOSAL"] = "Proposal"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_TALLY"] = "{1_Received} of {2_Max} votes in, {3_Missing} missing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_EXPIRES"] = "expires turn {1_Turn}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_VOTER"] = "{1_Name}, {2_Status}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_VOTED"] = "voted"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_NOT_VOTED"] = "not yet voted"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_NOT_ELIGIBLE"] = "not eligible"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_VOTE_YES"] = "Vote yes"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_VOTE_NO"] = "Vote no"
-- WhosWinningPopup (BUTTONPOPUP_WHOS_WINNING). Engine-fired ranking pop with
-- a randomly-chosen metric. Player rows mirror the engine's "rank, name,
-- score" order so the user hears the rank first; the active player's tag
-- and the unmet placeholder come from the engine's own keys. Tourism-mode
-- rows include the owner because the sighted column shows the leader
-- portrait + civ icon next to the city name (info absent from the city's
-- own label). Unmet city rows degrade to "Unmet Player" with no city or
-- owner, matching what base displays.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_WHOS_WINNING"] = "Who's Winning"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_WHOS_WINNING_ENTRY"] = "{1_Rank}. {2_Name}, {3_Score}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_WHOS_WINNING_ENTRY_CITY"] = "{1_Rank}. {2_City}, {3_Owner}, {4_Score}"
-- Advisors tutorial banner (Events.AdvisorDisplayShow). Static screen
-- name; the per-tutorial title, body, and advisor type are spoken through
-- the preamble from live Controls. "Tutorial Advisor" distinguishes this
-- surface from the combat-interrupt AdvisorModal and the concept-browser
-- AdvisorInfoPopup that question buttons drill into.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_ADVISOR_TUTORIAL"] = "Tutorial Advisor"
-- NotificationLogPopup tab labels and item format. The popup itself has
-- its title at SCREEN_NOTIFICATION_LOG; these are its tabs (Active holds
-- undismissed alerts the user can act on, Turn Log is the read-only
-- per-turn event stream, Dismissed is the archive, Options manages the
-- per-type instant-yield notification opt-outs on Community Patch
-- engines and is absent on vanilla), the placeholder spoken when a tab
-- has no rows, and the item-row format combining the engine-supplied
-- notification text with the turn it fired on.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_TAB_ACTIVE"] = "Active"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_TAB_TURN_LOG"] = "Turn Log"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_TAB_DISMISSED"] = "Dismissed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_TAB_OPTIONS"] = "Options"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_EMPTY"] = "No notifications."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_ITEM"] = "{1_Text}, turn {2_Turn}"
-- Options tab: the category-filter dropdown narrowing the per-type rows.
-- Category names themselves come from the engine's own keys.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_FILTER"] = "filter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_FILTER_ALL"] = "All"
-- Combat Log group inside the Turn Log tab. Contains one entry per combat
-- announced to the player while the AI was taking its turn (between End
-- Turn and the next turn start). Drilled into from the level-0 group label.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_LOG_GROUP"] = "Combat Log"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_LOG_EMPTY"] = "No combat this turn."
-- Per-move readout for foreign / other-human units (UnitMoveLog) and its F7
-- Unit Moves group. {2_Steps} is the run-length-encoded direction list.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVE"] = "{1_Name} moves {2_Steps}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVE_OWN"] = "Your {1_Name} moves {2_Steps}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVES_GROUP"] = "Unit Moves"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVES_EMPTY"] = "No unit moves this turn."
-- MilitaryOverview (BUTTONPOPUP_MILITARY_OVERVIEW, F3). Key prefix MO_*
-- throughout. Glossary for the abbreviations used here and below: GP =
-- Great People (the umbrella term), GG = Great General (military land
-- specialist), GA = Great Admiral (military naval specialist).
--
-- Two-tab TabbedShell. The supply line lives on the shell preamble so
-- it's spoken between the screen title and the active tab name on every
-- open and on F1; values track per-turn state via a function preamble.
-- Tab 1 (Units) is a BaseTable; the column-header strings are the
-- SORT_MODE_* values plus a mod-authored DISTANCE column. Tab 2 (Great
-- People) is a BaseMenu mirroring GPList's per-city / per-specialist
-- breakdown, with flat GG and GA rows underneath. Supply is a bare
-- use/cap fraction: the same fraction conveys both healthy and over-cap
-- states (25/20 reads as obviously over). The sighted screen's
-- production-penalty percent and per-source breakdown (base / cities /
-- population) are dropped here in favour of brevity.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_GP_PROGRESS"] = "{1_Label}: {2_Cur} of {3_Max} xp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SUPPLY_BRIEF"] = "Supply: {1_Use} of {2_Cap}"
-- Units-tab status cell for a unit with no mission or activity. The
-- engine hides the status column here; in speech an empty cell reads as
-- a cut-off, so the case is named. "idle" is a unit still awaiting
-- orders; "moving" is one walking a queued multi-turn route. The
-- out-of-moves case reuses TXT_KEY_CIVVACCESS_UNIT_OUT_OF_MOVES.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_STATUS_IDLE"] = "idle"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_STATUS_MOVING"] = "moving"
-- Tab labels. Two tabs: Units (BaseTable) and Great People (BaseMenu).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_TAB_UNITS"] = "Units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_TAB_GREAT_PEOPLE"] = "Great People"
-- Units tab column headers. Name / Status reuse engine plain-noun keys.
-- Movement / Max moves / Strength / Ranged are mod-authored because the
-- engine's TXT_KEY_MO_SORT_* strings ("Sort By Strength") read awkwardly
-- as a column name and the engine's visible columns are icon-only.
-- Distance is mod-authored: leftmost column, sortKey is cube-distance
-- (nearest first on ascending), cell uses HexGeom.directionString --
-- the same compact "<count><dir>" format the scanner speaks ("3e",
-- "2nw, 1ne"). On the cursor's own hex the cell speaks SCANNER_HERE.
-- Adjacent enemies is the count of visible enemy units on the unit's six
-- neighbor tiles.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_COL_DISTANCE"] = "Distance"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SORT_MODE_MOVEMENT"] = "Moves left"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SORT_MODE_MAX_MOVES"] = "Max moves"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SORT_MODE_STRENGTH"] = "Strength"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SORT_MODE_RANGED"] = "Ranged"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_COL_ENEMIES_ADJACENT"] = "Adjacent enemies"
-- Community Patch only: experience / level column and the fortify strength
-- modifier appended to alert / fortified status.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_COL_XP"] = "Experience"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_XP_CELL"] = "{1_XP}, level {2_Level}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_FORTIFY_MOD"] = "{1_Pct} percent strength"
-- Squads feature only (CP-DLL / VP with the SQUADS option): squad-membership
-- column, far right after Experience. The cell speaks the squad name, or "none"
-- for an unassigned unit -- the column header already marks it as the squad column.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_COL_SQUAD"] = "Squad"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SQUAD_NONE"] = "none"
-- Great People tab. Mirrors GPList: one subgroup per specialist type
-- populated with per-city progress rows sorted by turns ascending, plus
-- flat GG / GA rows reusing TXT_KEY_CIVVACCESS_MO_GP_PROGRESS. City row
-- leads with the city name (the distinguishing word as the user
-- navigates a turns-sorted list), then turns, then progress / threshold,
-- then the per-turn rate. NO_PROGRESS variant handles the rate-zero
-- case (city has stranded GPP but no specialists or buildings producing
-- more); skip the turns and rate fields since both are zero. TURNS_NEXT
-- covers the imminent case where threshold-progress <= rate.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_GP_CITY_ROW"] =
    "{1_City}: {2_Turns}, {3_Progress} of {4_Threshold}, plus {5_Rate} per turn"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_GP_CITY_NO_PROGRESS"] = "{1_City}: {2_Progress} of {3_Threshold}, no progress"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_GP_TURNS_NEXT"] = "next turn"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_GP_TURNS_N"] = {
    one = "{1_N} turn",
    other = "{1_N} turns",
}
-- AdvisorCounselPopup (BUTTONPOPUP_ADVISOR_COUNSEL). Four tabs, one per
-- advisor. Page item label is composed at Lua level from the engine's
-- TXT_KEY_ADVISOR_COUNSEL_PAGE_DISPLAY fraction + the counsel body so the
-- user hears "i/N, <paragraph>" only when the advisor has more than one
-- page. Empty-advisor fallback when Game.GetAdvisorCounsel() returns
-- nothing for that slot (early-game Science is the usual case). F10 help
-- entry covers the BaselineHandler binding that opens the popup.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_COUNSEL_EMPTY"] = "No counsel."
-- Function-row help entries. F1-F9 describe engine passthroughs (no mod
-- binding; BaselineHandler's passthroughKeys lets the keycode reach the
-- engine's own action). F10 is our advisor-counsel rebind; the strategic
-- view toggle the engine binds here is suppressed. Authored as help text
-- only so the map-mode help list documents the full function-row vocab
-- the user can reach from the map.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F1"] = "F1"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F1"] = "Open the Civilopedia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F2"] = "F2"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F2"] = "Open the Economic Advisor"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F3"] = "F3"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F3"] = "Open the Military Advisor"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F4"] = "F4"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F4"] = "Open the Diplomacy Advisor"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F5"] = "F5"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F5"] = "Open the Social Policies screen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F6"] = "F6"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F6"] = "Open Tech Tree"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F7"] = "F7"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F7"] = "Open the turn and event log"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F8"] = "F8"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F8"] = "Open the Victory Progress screen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F9"] = "F9"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F9"] = "Open the Demographics screen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_COUNSEL_HELP_KEY"] = "F10"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_COUNSEL_HELP_DESC"] = "Open the advisor counsel"
-- Launch bar (Shift+Tab on the map): one list of every screen with a
-- hotkey. Each row is the screen's name then its key.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LAUNCH_BAR"] = "Launch bar"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LAUNCH_BAR_ITEM"] = "{1_Screen}, {2_Key}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LAUNCH_BAR_HELP_DESC"] =
    "Open the launch bar, a list of every screen and its key. Screens that need your attention come first"
-- CityView hub. Preamble is spoken on open (and via F1). Yield names lead
-- each token so distinguishing information is at the front -- "food 3"
-- not "3 food" -- per the concise-announcement rule.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CITY_VIEW"] = "City"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CONNECTED"] = "connected"
-- Community Patch only: a railroad (industrial) connection to the capital
-- is distinguished from the ordinary road / harbor connection; the
-- production bonus is larger. First syllable differs from "connected".
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RAIL_CONNECTED"] = "rail connected"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_UNEMPLOYED"] = "{1_Num} unemployed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_FOOD"] = "food {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_PRODUCTION"] = "production {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_GOLD"] = "gold {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_SCIENCE"] = "science {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_FAITH"] = "faith {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_TOURISM"] = "tourism {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_CULTURE"] = "culture {1_Num}"
-- LekMod surfaces golden-age points as a per-city yield; this line appears
-- only on LekMod (the seam returns nil elsewhere).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_GOLDEN_AGE"] = "golden age points {1_Num}"
-- City-local happiness pair shown in the production chooser's header
-- under the Vox Populi balance option (no vanilla equivalent).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HAPPINESS"] = "happiness {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_UNHAPPINESS"] = "unhappiness {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_KEY_NEXT"] = "Period"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_KEY_NEXT_AZERTY"] = "Colon"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_DESC_NEXT"] = "Next city"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_KEY_PREV"] = "Comma"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_KEY_PREV_AZERTY"] = "Semicolon"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_DESC_PREV"] = "Previous city"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_NO_NEXT_CITY"] = "no next city"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_NO_PREV_CITY"] = "no previous city"
-- Hub items that push a sub-handler on Enter. The unemployed action is
-- an item on the hub itself, not a sub; its label carries the live count
-- so the user hears it when arrowing past and doesn't have to drill in
-- just to check.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_STATS"] = "Stats"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_WONDERS"] = "Wonders"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_GREAT_PEOPLE"] = "Great People progress"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_WORKER_FOCUS"] = "Worker focus"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_UNEMPLOYED_ACTION"] = "Unemployed: {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_WONDERS_EMPTY"] = "No wonders built."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GP_EMPTY"] = "No great person generation."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GP_ENTRY"] = "{1_Name}, {2_Cur} of {3_Max}"
-- Community Patch only: appended to GP_ENTRY when the city is generating
-- points for the class (CP shows the rate next to the meter).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GP_RATE"] = "+{1_Num} per turn"
-- Focus item label when the current focus matches. Read by labelFn on
-- every navigate so flipping focus is reflected immediately.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOCUS_SELECTED"] = "{1_Label}, selected"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOCUS_AVOID_GROWTH"] = "Avoid growth, {1_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOCUS_RESET"] = "Reset tile assignments"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOCUS_CHANGED"] = "{1_Label} selected"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOCUS_RESET_DONE"] = "tile assignments reset"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_NO_UNEMPLOYED"] = "no unemployed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SLACKER_ASSIGNED"] = "assigned"
-- Buildings sub-handler (§3.7). Drill-in opens on Enter over any building
-- entry; Sell is conditional on pCity:IsBuildingSellable and not-puppet, so
-- a non-sellable entry lands the user on a drill-in with just Back. The
-- sell-confirm modal speaks the engine's own TXT_KEY_SELL_BUILDING_INFO
-- so blind and sighted players see / hear the same confirmation text.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_BUILDINGS"] = "Buildings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_BUILDINGS_EMPTY"] = "No buildings."
-- Specialists sub-handler (§3.6). One item per slot across specialist-
-- capable buildings. Labels use labelFn so Enter-driven add/remove flips
-- the "empty" / "filled" suffix on the next navigate without rebuilding.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_SPECIALISTS"] = "Specialists"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALISTS_EMPTY"] = "No specialist slots."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_SLOT"] = "{1_Building} {2_Specialist} slot {3_N}, {4_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_EMPTY"] = "empty"
-- _FILLED_STATE substitutes into SPECIALIST_SLOT's {4_State} as the
-- in-list state token. _FILLED is the standalone confirmation spoken on
-- Enter when an unfilled slot just became filled. Two keys with identical
-- value so each can move independently if a future tense / particle
-- requires divergent forms in the target language.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_FILLED_STATE"] = "filled"
-- Community Patch only: a filled slot the player placed (forced) rather
-- than the governor. Same "pinned" vocabulary as worked tiles.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_PINNED_STATE"] = "filled, pinned"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_FILLED"] = "filled"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_UNFILLED"] = "unfilled"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_FILLED_FROM_TILE"] = "filled, worker unassigned from tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_UNFILLED_TO_TILE"] = "unfilled, worker assigned to tile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_CANNOT_ADD"] = "cannot add specialist"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_MANUAL_SPECIALIST"] = "Manual specialist control, {1_State}"
-- Vox Populi balance only: urbanization-free specialist slots. First item
-- in the Specialists group; once exhausted, the per-specialist unhappiness
-- cost speaks instead (GameDefines.UNHAPPINESS_PER_SPECIALIST / 100).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FREE_SPECIALISTS"] = {
    one = "{1_Num} free specialist remaining",
    other = "{1_Num} free specialists remaining",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_NO_FREE_SPECIALISTS"] =
    "no free specialists, {1_Num} unhappiness per new specialist"
-- Community Patch only: confirmation after the Reset Specialists action
-- (the item label reuses the engine's TXT_KEY_CITYVIEW_RESET_SPEC).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALISTS_RESET_DONE"] = "specialists reset"
-- Great works sub-handler (§3.12). One item per great-work slot, grouped by
-- building in label. Slot-type label is the work category ("art", "writing",
-- "music"), not the great-person class, because that's what occupies the
-- slot and what the player reasons about. Synthetic theming-bonus entry
-- per building when the bonus is non-zero -- label carries the bonus magnitude
-- and engine's theming tooltip text so the rule is audible inline.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_GREAT_WORKS"] = "Great works"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_SLOT_ART"] = "art"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_SLOT_WRITING"] = "writing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_SLOT_MUSIC"] = "music"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_SLOT_FILLED"] = "{1_Building} {2_Slot} slot {3_N}, {4_Work}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_SLOT_EMPTY"] = "{1_Building} {2_Slot} slot {3_N}, empty"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_THEMING_BONUS"] =
    "{1_Building} theming bonus plus {2_Amount}. {3_Tip}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_EMPTY_LIST"] = "No great work slots."
-- Production queue sub-handler (§3.1). Slot 1 is the currently-producing
-- item, so its announcement carries the production meter percent; slots 2+
-- only have name + turns. Processes (ORDER_MAINTAIN) have no turns line.
-- Drill-in moves and removes via GAMEMESSAGE_SWAP_ORDER / _POP_ORDER.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_PRODUCTION"] = "Production queue"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_EMPTY"] = "Queue empty."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT1_TRAIN"] = {
    one = "Slot 1, {1_Name}, {2_Turns} turn, {3_Percent} percent. {4_Help}",
    other = "Slot 1, {1_Name}, {2_Turns} turns, {3_Percent} percent. {4_Help}",
}
-- _TRAIN_INFINITE fires for buildable items (units / buildings / wonders)
-- whose remaining turns cannot be estimated from the current production
-- rate (typical for queued slots 2+ where the city has not yet started
-- accumulating progress towards the item). _PROCESS fires for
-- ORDER_MAINTAIN entries (Wealth, Research, Faith, Defense) that have no
-- completion turn or progress meter at any slot because they are
-- perpetual conversions, not buildable items.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT1_TRAIN_INFINITE"] =
    "Slot 1, {1_Name}, {2_Percent} percent. {3_Help}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT1_PROCESS"] = "Slot 1, {1_Name}. {2_Help}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT_TRAIN"] = {
    one = "Slot {1_N}, {2_Name}, {3_Turns} turn. {4_Help}",
    other = "Slot {1_N}, {2_Name}, {3_Turns} turns. {4_Help}",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT_TRAIN_INFINITE"] = "Slot {1_N}, {2_Name}. {3_Help}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT_PROCESS"] = "Slot {1_N}, {2_Name}"
-- Slot-specific remaining figure: substitutes for the helper's
-- "[ICON_PRODUCTION] Cost: X" line. Slot 2+ shows full needed; the head
-- slot subtracts whatever the engine has accumulated. The
-- [ICON_PRODUCTION] adjacent to "Production" collapses through the
-- TextFilter dedup so the screen reader hears "Production remaining: N".
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_REMAINING"] = "[ICON_PRODUCTION] Production remaining: {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_ACTIONS"] = "{1_Name} actions"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_UP"] = "Move up"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_DOWN"] = "Move down"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_TOP"] = "Move to top"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_BOTTOM"] = "Move to bottom"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_REMOVE"] = "Remove from queue"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_BACK"] = "Back"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_UP"] = "moved up"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_DOWN"] = "moved down"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_TOP"] = "moved to top"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_BOTTOM"] = "moved to bottom"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_REMOVED"] = "removed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_QUEUE_MODE"] = "Queue mode, {1_State}"
-- Community Patch only: the AI-pick-production checkbox CP adds to the
-- production box (hidden for puppets).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_AUTOMATE"] = "Automate production, {1_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_CHOOSE"] = "Choose production"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_PURCHASE"] = "Purchase with gold or faith"
-- Hex map sub-handler (§3.2). Arrow keys walk the cursor across the city's
-- own tile, its workable ring, and purchasable tiles. Tile announcement
-- composes yield line, worked-state word, buy cost, and PlotComposers.glance.
-- Enter over a workable ring plot issues TASK_CHANGE_WORKING_PLOT; over a
-- ring plot another of the owner's cities holds, the same task hands the plot
-- to this city; over an affordable purchasable plot issues SendCityBuyPlot;
-- over an unaffordable purchasable plot speaks "cannot afford" without sending.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_HEX"] = "Manage territory"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_MODE"] = "manage territory"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_WORKED"] = "worked"
-- "Pinned" = IsForcedWorkingPlot: a worker is here AND the citizen manager
-- won't pull them off. Vanilla's visual is a star/pin icon, so the metaphor
-- matches. Pressing Enter on a "not worked" tile lands here in one step --
-- the engine's TASK_CHANGE_WORKING_PLOT both assigns and forces in a single
-- task, same as a mouse left-click.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_PINNED"] = "pinned"
-- BLOCKED: tile cannot be worked at all (enemy unit on it, foreign
-- territory, or otherwise outside the city's reachable working set).
-- NOT_WORKED: workable in principle but no citizen is currently assigned
-- (an Enter press here triggers TASK_CHANGE_WORKING_PLOT to assign one).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_BLOCKED"] = "blocked"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_NOT_WORKED"] = "not worked"
-- A tile another of the player's cities controls. SWAPPABLE: Enter hands it
-- to the city being viewed. NOT_SWAPPABLE: the engine would refuse (a city in
-- resistance, a blockade, a puppet's assignment, a view-only city screen).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_SWAPPABLE"] = "swappable"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_NOT_SWAPPABLE"] = "not swappable"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_BUY_COST"] = "purchasable, {1_Gold} gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_BUY_UNAFFORDABLE"] = "purchasable, {1_Gold} gold, cannot afford"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_CANNOT_AFFORD"] = "cannot afford"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_KEY_MOVE"] = "Q A Z E D C"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_DESC_MOVE"] = "Move cursor across city tiles"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_KEY_ENTER"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_DESC_ENTER"] =
    "Work tile, swap it from another of your cities, or buy it"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_KEY_BACK"] = "Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_DESC_BACK"] = "Back to city hub"
-- Ranged strike sub-handler (§3.5). Hub item closes the city screen, enters
-- INTERFACEMODE_CITY_RANGE_ATTACK, and pushes a target picker. Cursor moves
-- freely via Baseline's QAZEDC; Space speaks a strike-specific preview
-- (target identity if in range, "cannot strike" otherwise); Enter commits
-- with a "fired" confirmation. Exit (commit, cancel, or external pop)
-- returns to the world map -- the city screen does not re-open.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_RANGED_STRIKE"] = "Ranged strike"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RANGED_MODE"] = "ranged strike"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RANGED_CANNOT_STRIKE"] = "cannot strike"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RANGED_FIRED"] = "fired"
-- City-attacker damage preview. Mirrors the unit ranged preview shape
-- ("{name}, {my} vs {theirs}, ..."): the cursor already spoke the target
-- tile's full info, so this only names what is being shot at and the
-- engine-computed strengths and damage. No verdict (cities don't get
-- GetCombatPrediction) and no retaliation (city ranged is one-way).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RANGED_PREVIEW"] =
    "{1_Name}, {2_MyStr} vs {3_TheirStr}, {4_Dmg} damage to them"
-- Gift-unit / gift-improvement target picker (audit §7.7). Pushed from
-- the city-state diplo popup when the user chooses Gift > Unit or Gift >
-- Improvement; the engine's INTERFACEMODE_GIFT_UNIT and INTERFACEMODE_
-- GIFT_TILE_IMPROVEMENT are hex-click-only modes with no engine keyboard
-- path. Cursor moves freely via Baseline; Space speaks legality + plot
-- glance; Enter commits (gift-unit chains into BUTTONPOPUP_GIFT_CONFIRM,
-- gift-improvement calls Game.DoMinorGiftTileImprovement directly).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GIFT_UNIT_MODE"] = "gift unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GIFT_IMPROVEMENT_MODE"] = "gift improvement"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GIFT_IMPROVEMENT_GIVEN"] = "improvement given"
-- Rename / Raze hub items (§3.13, §3.14). Rename fires BUTTONPOPUP_RENAME_CITY,
-- whose accessibility is handled by SetCityNameAccess. Raze fires the Yes/No
-- confirmation popup (BUTTONPOPUP_CONFIRM_CITY_TASK with TASK_RAZE), handled
-- by GenericPopupAccess. Unraze is a direct Network.SendDoTask -- no popup.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_RENAME"] = "Rename city"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_RAZE"] = "Raze city"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_UNRAZE"] = "Stop razing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_UNRAZE_DONE"] = "razing stopped"
-- Rename popup validation announcements. Engine Validate disables the
-- Accept button on invalid names; when the user hits Enter anyway, our
-- wrapper cancels for them and speaks the reason so they don't land on
-- the popup with a silently-disabled Accept and no explanation. Two
-- failure modes: fewer than 3 non-whitespace characters, or any of the
-- engine's reserved characters (% " < > | / \ * ? [ ] tab/newline/null).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RENAME_TOO_SHORT"] = "Name must be at least 3 characters. Canceled."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RENAME_INVALID_CHARS"] = "Name contains invalid characters. Canceled."
-- Foreign / spy-screen refusals. Spying on a foreign city opens CityView
-- in viewing mode (UI.IsCityScreenViewingMode true and / or owner not the
-- active player). Vanilla disables every write surface; we surface the same
-- items but speak a refusal on press so a blind player hears why nothing
-- happened. The HEX_PURCHASABLE_FOREIGN variant strips the gold cost from
-- the buy-cost line because that number is mod-authored intel vanilla
-- doesn't show on the espionage view.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPYING_PREFIX"] = "spying"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_NO_CYCLE_SPYING"] = "city cycling not available while spying"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_RANGED"] =
    "you cannot fire ranged strikes for a city you do not own"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION"] =
    "you cannot change production for a city you do not own"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_WORK_TILE"] =
    "you cannot work tiles for a city you do not own"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_BUY_PLOT"] = "you cannot buy tiles for a city you do not own"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_SELL"] = "you cannot sell buildings in a city you do not own"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_FOCUS"] = "you cannot change focus for a city you do not own"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_SPECIALIST"] =
    "you cannot manage specialists in a city you do not own"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_GREAT_WORK_OPEN"] =
    "you cannot view great works in a city you do not own"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_SLACKER"] =
    "you cannot assign citizens in a city you do not own"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_PURCHASABLE_FOREIGN"] = "purchasable"
-- Reveal-announce. After a unit moves (or any reveal source -- map share,
-- embassy, scouting agreement), build one line listing what just appeared
-- in the active player's view. Count is plots whose revealed/visibility
-- state just changed; the bucket headers are short labels because a
-- screen-reader user parses positional buckets faster than they parse a
-- single comma-joined run-on. "1 tiles revealed" is a minor grammar
-- oddity but the lower bound is rare in practice (sight radius reveals
-- multiple plots). HIDDEN_HEADER prefixes the inverse direction (foreign
-- units that just left view); cities and resources don't reappear in
-- fog, so the hide line has no count and only the unit sub-payloads.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_COUNT"] = {
    one = "{1_Num} tile revealed",
    other = "{1_Num} tiles revealed",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_HEADER"] = "Revealed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_ENEMY"] = "Enemy: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_UNITS"] = "Units: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_CITIES"] = "Cities: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_RESOURCES"] = "Resources: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HIDDEN_HEADER"] = "Hidden"
-- Foreign-unit watch. Four lines spoken at the start of each player turn
-- summarising what foreign units entered / left view during the AI turn
-- just past, split by hostile (at-war + barb) and neutral (everyone else
-- not on the active team). The list arg is comma-joined "{count} {civ-
-- adjective} {unit-name}" pieces; count is omitted when 1. Bare unit name
-- without a plural suffix is intentional (Civ V text data has no plural
-- TXT keys; hand-rolling per-locale plural rules is a maintenance trap).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_HOSTILE_ENTERED"] = "New hostile units in view: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_HOSTILE_LEFT"] = "Hostile units no longer in view: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_NEUTRAL_ENTERED"] = "New neutral units in view: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_NEUTRAL_LEFT"] = "Neutral units no longer in view: {1_List}"
-- F7 Turn Log jump entries. The entered units are listed individually under
-- one of these group headers so each can jump to the unit's tile. Identical
-- units in a bucket get a trailing ordinal (NUMBERED) so they're tellable
-- apart. A unit killed or fogged since it entered speaks UNIT_GONE on Enter
-- instead of jumping.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_ENTERED_HOSTILE_GROUP"] = "New hostile units in view"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_ENTERED_NEUTRAL_GROUP"] = "New neutral units in view"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_ENTERED_NUMBERED"] = "{1_Name} {2_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_UNIT_GONE"] = "No longer in view"
-- Foreign-clear watch. One line spoken at the start of each player turn
-- summarising goody huts and barbarian camps that some other civ cleared
-- on a plot the active team could see during the AI turn just past. Camps
-- and ruins are tallied separately and joined with the AND key when both
-- are non-zero. Pluralized via Text.formatPlural; PREFIX / AND / SUFFIX
-- are bare strings so translators get full control of word order.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_CLEAR_PREFIX"] = "Someone else has claimed "
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_CLEAR_AND"] = " and "
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_CLEAR_SUFFIX"] = "."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_CAMP_PART"] = {
    one = "{1_Num} visible barbarian camp",
    other = "{1_Num} visible barbarian camps",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_RUIN_PART"] = {
    one = "{1_Num} visible ancient ruin",
    other = "{1_Num} visible ancient ruins",
}
-- Gone-on-revisit. RevealAnnounce speaks this as the third line of its
-- flush (after Revealed: and Hidden:) when a barbarian camp / ancient
-- ruins disappeared from a plot the active team had previously seen
-- it on. Singular form drops the count for naturalness ("Gone:
-- barbarian camp" beats "Gone: 1 barbarian camp"); plural prefixes
-- the count. AND-join reuses TXT_KEY_CIVVACCESS_FOREIGN_CLEAR_AND
-- since the connective is the same.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GONE_HEADER"] = "Gone"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GONE_CAMP_PART"] = {
    one = "barbarian camp",
    other = "{1_Num} barbarian camps",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GONE_RUIN_PART"] = {
    one = "ancient ruins",
    other = "{1_Num} ancient ruins",
}
-- Turn lifecycle speech. Turn-start is the game-side "Turn: N" label plus
-- the game's AD/BC year, joined by a comma so the moving parts (number
-- first, year second) read as a single line.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_START"] = "{1_Turn}, {2_Date}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_ENDED"] = "Turn ended"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_END_TURN_CANCELED"] = "End turn canceled"
-- An end-turn key whose request the engine did not act on, with no end-turn
-- blocker to name instead.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_END_TURN_REFUSED"] = "Turn not ended"
-- Repeating simultaneous-MP alert when the engine pulled your submitted turn
-- back and the whole game is now waiting on you alone.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MP_TURN_REMINDER"] = "Everyone is waiting on you. End your turn."
-- LekMod MP soft prompts at end turn: a proposal awaiting your vote / an
-- incoming deal awaiting your response. End turn again to proceed past either.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_END_TURN_VOTE_PENDING"] = "Proposal awaiting your vote"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_END_TURN_DEAL_PENDING"] = "Deal awaiting your response"
-- Force end turn past the policy prompt with Allow Policy Saving on: the
-- culture stays banked and the prompt stops asking until a policy is adopted.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_END_TURN_POLICY_SAVED"] = "Policy skipped, culture kept"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_HELP_KEY_END"] = "Control plus space, or Control plus Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_HELP_DESC_END"] = "End turn, or announce and open the first blocker"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_HELP_KEY_FORCE"] =
    "Control plus Shift plus space, or Control plus Shift plus Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_HELP_DESC_FORCE"] =
    "End turn past the units-need-orders prompt, or past the policy prompt when Allow Policy Saving is on; other blockers still announce and open"
-- Empire status readouts (T/R/G/H/F/P/I bare-letter keys in baseline). Each
-- key speaks one composed line; conditional clauses join with comma. Help
-- entries describe the underlying readout, not the panel item, since the
-- speech composes data from multiple panel surfaces.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_SUPPLY_OVER"] = "{1_Num} over unit cap"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_RESEARCH_ACTIVE"] = {
    one = "{1_Turns} turn to {2_Tech}, science +{3_Rate}",
    other = "{1_Turns} turns to {2_Tech}, science +{3_Rate}",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_RESEARCH_DONE"] = "{1_Tech} done, science +{2_Rate}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_RESEARCH_NONE"] = "No research, science +{1_Rate}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_RESEARCH_OFF"] = "Science off"
-- Plural is driven by {4_Avail}: "1 of 1 trade route" vs "1 of 5 trade
-- routes". The Used count can be 1 even when Avail is many.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GOLD_POSITIVE"] = {
    one = "+{1_Rate} gold, {2_Total} total, {3_Used} of {4_Avail} trade route",
    other = "+{1_Rate} gold, {2_Total} total, {3_Used} of {4_Avail} trade routes",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GOLD_NEGATIVE"] = {
    one = "minus {1_Rate} gold, {2_Total} total, {3_Used} of {4_Avail} trade route",
    other = "minus {1_Rate} gold, {2_Total} total, {3_Used} of {4_Avail} trade routes",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_SHORTAGE_ITEM"] = "no {1_Resource}"
-- Trailing clause on the bare T turn line in networked multiplayer. Names
-- the remote humans we are still waiting on this cycle (active turn, not
-- yet ended). Quiet in single-player, hot seat, and once everyone is done.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_STILL_PLAYING"] = "still playing: {1_Names}"
-- Multiplayer end-turn timer remaining time, a trailing clause on the bare
-- T turn line. Present only when the end-turn-timer game option is on.
-- Composed from independently-pluralized unit fragments (hour / minute /
-- second) plus a combiner so each unit agrees in number and the order can be
-- reordered per locale; the timer is read as the largest two non-zero units,
-- mirroring the base panel's h/m/s ladder, so a whole-minute remainder never
-- speaks a "0 seconds" slot.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_TIMER_HOURS"] = {
    one = "{1_Hours} hour",
    other = "{1_Hours} hours",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_TIMER_MINUTES"] = {
    one = "{1_Minutes} minute",
    other = "{1_Minutes} minutes",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_TIMER_SECONDS"] = {
    one = "{1_Seconds} second",
    other = "{1_Seconds} seconds",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_TIMER_LEFT"] = "{1_Time} left"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_TIMER_LEFT_TWO"] = "{1_Large} {2_Small} left"
-- Turn line clause in a World Builder scenario with a turn limit: the count the
-- scenario's own on-screen counter shows.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCENARIO_TURNS_REMAINING"] = {
    one = "{1_Turns} turn remaining",
    other = "{1_Turns} turns remaining",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_LUXURY_INVENTORY_ITEM"] = "{1_Name} {2_Count}"
-- Section labels for Shift+letter detail readouts. Inserted as
-- "{Label}: " between sections by newDetail.compose() at transitions
-- the engine's first item doesn't already anchor (Help and Income
-- reuse engine TXT_KEY_HELP / TXT_KEY_EO_INCOME).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SECTION_GOLDEN_AGE"] = "Golden age"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SECTION_RELIGIONS"] = "Religions"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SECTION_GREAT_PEOPLE"] = "Great people"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SECTION_INFLUENCE"] = "Influence"
-- Empire status readout payloads. Each STATUS_* below is one composed line
-- spoken by a bare-letter empire-status key (T/R/G/H/F/P/I) or its Shift+
-- detail variant; the active variant is selected by the live engine state
-- (e.g. STATUS_HAPPY when net happiness is non-negative, STATUS_UNHAPPY
-- between -1 and -9, STATUS_VERY_UNHAPPY below). _OFF tokens fire when the
-- corresponding system is disabled in the game options. The HELP_KEY /
-- HELP_DESC pairs further down cover all of these for the help overlay.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HAPPY"] = "+{1_Excess} happiness"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_UNHAPPY"] = "Unhappy minus {1_Deficit}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_VERY_UNHAPPY"] = "Very unhappy minus {1_Deficit}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GA_ACTIVE"] = {
    one = "golden age for {1_Turns} turn",
    other = "golden age for {1_Turns} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GA_PROGRESS"] = "{1_Cur} of {2_Threshold} to golden age"
-- Per-turn golden-age-point rate, trailing the GA_PROGRESS clause under
-- the VP balance model (mirrors the rate VP's top panel shows inline).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GA_RATE"] = "plus {1_Rate} per turn"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GA_RATE_NEGATIVE"] = "minus {1_Rate} per turn"
-- VP balance-model bare H headline: the approval percent leads, then a
-- TIER word (the spoken form of the percent's on-screen color), then the
-- empire happy / unhappy citizen counts. The bottom three tiers map to
-- the engine's empire-state getters; the top three mirror VP's top-panel
-- color cuts (75 and 60).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_APPROVAL"] = "{1_Percent} percent approval"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_CITIZEN_COUNTS"] = {
    one = "{1_Happy} happy, {2_Unhappy} unhappy citizen",
    other = "{1_Happy} happy, {2_Unhappy} unhappy citizens",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_ECSTATIC"] = "ecstatic"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_HAPPY"] = "happy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_CONTENT"] = "content"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_UNHAPPY"] = "unhappy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_VERY_UNHAPPY"] = "very unhappy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_SUPER_UNHAPPY"] = "super unhappy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HAPPINESS_OFF"] = "Happiness off"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_FAITH"] = "+{1_Rate} faith, {2_Total} total"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_FAITH_OFF"] = "Religion off"
-- Replaces TXT_KEY_TP_FAITH_NEXT_PANTHEON, which inlines a long rules
-- explainer after the data value.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_FAITH_NEXT_PANTHEON"] = "{1_Num} faith for next pantheon"
-- Replaces TXT_KEY_TP_FAITH_PANTHEONS_LOCKED, a four-sentence rules
-- paragraph with no live data.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_FAITH_PANTHEONS_LOCKED"] = "no pantheons available"
-- Replaces TXT_KEY_TP_FAITH_NEXT_PROPHET, a one-sentence verbose phrasing
-- that wraps a single data value.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_FAITH_NEXT_PROPHET"] = "{1_Num} faith for next great prophet"
-- Replaces TXT_KEY_TP_TECH_CITY_COST and TXT_KEY_TP_CULTURE_CITY_COST,
-- both one-sentence explainers wrapping a single percent. The engine's
-- policy version also tacks on a "don't expand too much!" rules nudge.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TECH_CITY_COST"] = "+{1_Pct}% tech cost per city"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_POLICY_CITY_COST"] = "+{1_Pct}% policy cost per city"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_POLICY"] = {
    one = "+{1_Rate} culture, {2_Turns} turn to policy",
    other = "+{1_Rate} culture, {2_Turns} turns to policy",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_POLICY_NONE_LEFT"] = "+{1_Rate} culture, no policies left"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_POLICY_STALLED"] = "no culture, {1_Cur} of {2_Cost} to next policy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_POLICY_OFF"] = "Policies off"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TOURISM"] = "+{1_Rate} tourism"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TOURISM_INFLUENTIAL"] = {
    one = "+{1_Rate} tourism, influential on {2_Count} civ",
    other = "+{1_Rate} tourism, influential on {2_Count} civs",
}
-- Plural is driven by {3_Total}: "1 of 1 civ" vs "1 of 5 civs". {2_Count}
-- can be 1 even when Total is many.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TOURISM_WITHIN_REACH"] = {
    one = "+{1_Rate} tourism, influential on {2_Count} of {3_Total} civ",
    other = "+{1_Rate} tourism, influential on {2_Count} of {3_Total} civs",
}
-- Help-overlay entries for the empire status readout keys above. Each
-- pair is one row in the help screen: KEY_* names the keystroke, DESC_*
-- summarises what the key reads. The bare-letter variants (T R G H F P I)
-- speak the headline summary; the Shift+letter _DETAIL variants speak the
-- per-source breakdown.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_TURN"] = "T"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_TURN"] =
    "Turn and date, with unit supply when over cap and any strategic resource shortages"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_RESEARCH"] = "R"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_RESEARCH"] = "Current research and science per turn"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_GOLD"] = "G"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_GOLD"] = "Gold per turn, total, and trade routes"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_HAPPINESS"] = "H"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_HAPPINESS"] =
    "Empire happiness, count of luxuries providing happiness, and golden age"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_FAITH"] = "F"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_FAITH"] = "Faith per turn and total"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_POLICY"] = "P"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_POLICY"] = "Culture per turn and time to next policy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_TOURISM"] = "I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_TOURISM"] = "Tourism per turn and influential civ count"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_RESEARCH_DETAIL"] = "Shift plus R"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_RESEARCH_DETAIL"] = "Per-source science breakdown"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_GOLD_DETAIL"] = "Shift plus G"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_GOLD_DETAIL"] = "Per-source gold income and expenses"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_HAPPINESS_DETAIL"] = "Shift plus H"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_HAPPINESS_DETAIL"] =
    "Happiness sources, unhappiness sources, and golden age effect"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_FAITH_DETAIL"] = "Shift plus F"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_FAITH_DETAIL"] =
    "Per-source faith breakdown and prophet or pantheon timing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_POLICY_DETAIL"] = "Shift plus P"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_POLICY_DETAIL"] = "Per-source culture breakdown"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_TOURISM_DETAIL"] = "Shift plus I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_TOURISM_DETAIL"] =
    "Great works, empty slots, and influential civ count"
-- Task list readout. Scenario-driven objective tracker; silent when no
-- active tasks exist (the common case outside scenarios and tutorials).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TASKLIST_HELP_KEY"] = "Shift plus T"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TASKLIST_HELP_DESC"] = "Read active scenario tasks"
-- Scenario briefing reader; the help entry, chord and launch bar row exist
-- only in a game running a supported scenario.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BRIEFING_HELP_KEY"] = "Shift plus B"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BRIEFING_HELP_DESC"] = "Read the scenario briefing"
-- GameMenu (Esc pause menu) tab labels and mod-list payloads. Tab labels
-- sit alongside the engine-keyed Details tab (TXT_KEY_POPUP_GAME_DETAILS).
-- The Mods tab lists every mod active in the current save: NO_MODS for the
-- empty-list state, MOD_ENTRY for each row.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GAMEMENU_ACTIONS_TAB"] = "Actions"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GAMEMENU_MODS_TAB"] = "Mods"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GAMEMENU_NO_MODS"] = "No mods activated."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GAMEMENU_MOD_ENTRY"] = "{1_Title}, version {2_Version}"
-- Civilopedia (picker/reader two-tab) strings. PICKER_READER_EMPTY and
-- _NO_SELECTION are the two empty-state words used by the shared
-- PickerReader widget; they are mirrored in the FrontEnd strings file
-- because PickerReader serves both Contexts (saves picker, mods picker,
-- replay picker on the front-end side; civilopedia on the in-game side).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_CATEGORIES_TAB"] = "Categories"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_CONTENT_TAB"] = "Content"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_NO_ARTICLE"] = "No article text available."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PICKER_READER_EMPTY"] = "No content for this entry."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PICKER_READER_NO_SELECTION"] =
    "No entry selected. Switch to the {1_TabName} tab to pick one."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_INTRO"] = "Intro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_NO_PREV_HISTORY"] = "Start of history."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_NO_NEXT_HISTORY"] = "End of history."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_PEDIA_HISTORY"] = "Previous or next article in history"
-- Ctrl+F body search: modal query capture over the picker, Enter swaps
-- the picker to the matching articles (same category grouping), Esc on
-- the picker restores the full tree (spoken via the shared
-- TXT_KEY_CIVVACCESS_SEARCH_CLEARED).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_SEARCH_PROMPT"] = "search"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_SEARCH_RESULTS"] = {
    one = "{1_N} result",
    other = "{1_N} results",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_SEARCH_NO_MATCH"] = "no match for {1_Query}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_F"] = "Control plus F"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_PEDIA_SEARCH"] = "Search article text"
-- AdvisorInfoPopup (BUTTONPOPUP_ADVISOR_INFO). Concept drill-down reachable
-- from the tutorial advisor question buttons and from any related concept
-- link within the popup itself. The boundary announcements reuse
-- TXT_KEY_CIVVACCESS_PEDIA_NO_PREV_HISTORY / _NO_NEXT_HISTORY -- same
-- "Start of history." / "End of history." text, no reason to duplicate.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ADVISOR_INFO_HISTORY"] = "Previous or next concept in history"
-- SaveMenu. Two-tab picker/reader over the in-game Save screen. Picker lists
-- existing saves (or cloud slots); reader shows header fields and exposes
-- the Overwrite / Save-to-slot / Delete actions behind pushed Yes/No subs.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_SAVES_TAB"] = "Saves"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_DETAILS_TAB"] = "Save details"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_NO_SAVES"] = "No saves in this list."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_NAME_LABEL"] = "Save name"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_INVALID_NAME"] = "Save name is empty or contains invalid characters."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_OVERWRITE_ACTION"] = "Overwrite this save"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_TO_SLOT_ACTION"] = "Save to this slot"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_OVERWRITE_CONFIRM"] = "Overwrite {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_OVERWRITE_CLOUD_CONFIRM"] = "Overwrite Steam Cloud slot {1_Num}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_DELETE_CONFIRM"] = "Delete {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_DELETED"] = "Save deleted."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_CLOUD_SLOT_EMPTY"] = "Steam Cloud slot {1_Num}: empty"
-- Spoken replacements for [ICON_*] markup. Registered into TextFilter by
-- CivVAccess_Icons.lua; the filter substitutes the bracket token inline
-- with the spoken text. Singular / plural wording is deliberately relaxed
-- ("turns", "whales") because screen-reader users tolerate minor grammar
-- over awkward branching, and Civ's text uses these icons in both counts.
-- Mirrored in the FrontEnd strings file (each Context has its own
-- sandboxed CivVAccess_Strings table). Keep the two in sync when adding
-- or renaming icon keys.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GOLD"] = "gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_FOOD"] = "food"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_PRODUCTION"] = "production"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_CULTURE"] = "culture"
-- Dedup-only alias. Engine source: TXT_KEY_TECH_RADIO_HELP ("greatly
-- increases the [ICON_CULTURE] Cultural output of a city"). Pedia prose
-- pairs [ICON_CULTURE] with the adjective "Cultural", which the "culture"
-- primary does not collapse against. Match the adjective form.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_CULTURE_ALT"] = "cultural"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_SCIENCE"] = "science"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RESEARCH"] = "science"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_FAITH"] = "faith"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_TOURISM"] = "tourism"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_INFLUENCE"] = "influence"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE"] = "great people"
-- Dedup-only alias. Engine source: the singular pairings in base text such
-- as TXT_KEY_RELIGION_GREAT_PERSON_FOCUS ("Great Person Focus") and "a
-- Great Person of your choice" boilerplate. Match the singular form the
-- engine uses next to the icon. See the "_ALT keys" note in the orientation
-- block above for translator guidance.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT"] = "great person"
-- Per-specialist title aliases. Engine source: TXT_KEY_SPECIALIST_<X>_TITLE
-- in CIV5GameTextInfos_Objects.xml -- ARTIST, ENGINEER, MERCHANT, SCIENTIST.
-- en_US prints "Great <X> Points:"; locales whose phrasings share no common
-- prefix (e.g. fr_FR "Points d'artistes illustres :", "Points de savants
-- illustres :") need one entry per specialist. Match the literal engine
-- phrase in the target locale; do NOT translate the en_US value.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_ARTIST"] = "great artist points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_ENGINEER"] = "great engineer points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_MERCHANT"] = "great merchant points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_SCIENTIST"] = "great scientist points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_GPP"] = "gpp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_WORK"] = "great work"
-- Vox Populi countable yields the engine help builder renders bare
-- ("+N[icon]"); the primary speaks the full label when standalone, the
-- _ALT collapses against the shorter written pairing in prose.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_BORDER_GROWTH"] = "border growth points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_BORDER_GROWTH_ALT"] = "border growth"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GOLDEN_AGE"] = "golden age points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GOLDEN_AGE_ALT"] = "golden age"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_GENERAL"] = "great general points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_GENERAL_ALT"] = "great general"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_ADMIRAL"] = "great admiral points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_ADMIRAL_ALT"] = "great admiral"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_POPULATION"] = "population"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_POPULATION_ALT"] = "citizen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_STRENGTH"] = "combat strength"
-- Dedup-only alias. Engine source: TXT_KEY_PRODUCTION_STRENGTH (en_US
-- "[ICON_STRENGTH] Strength: N", fr_FR "[ICON_STRENGTH] Puissance : N").
-- Match the bare strength word the engine prints in the target locale.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_STRENGTH_ALT"] = "strength"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH"] = "ranged combat strength"
-- Dedup-only alias. Engine source: TXT_KEY_PRODUCTION_RANGED_STRENGTH
-- (en_US "[ICON_RANGE_STRENGTH] Ranged Strength: N"). In some locales the
-- engine's emission already matches the icon's primary spoken form
-- ("ranged combat strength") word-for-word -- e.g. fr_FR "Puissance de
-- combat à distance : N". The alias is dormant in those locales and ""
-- is fine; the matcher skips empty aliases.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT"] = "ranged strength"
-- [ICON_RANGE_STRENGTH] also illustrates related labels in ability prose
-- that "ranged combat strength" / "ranged strength" do not collapse:
-- "Ranged Strike", "Ranged Attack", "Range", "City Strike Strength".
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_STRIKE"] = "ranged strike"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_ATTACK"] = "ranged attack"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_RANGE"] = "range"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_CITY_STRIKE"] = "city strike strength"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_MOVEMENT"] = "moves"
-- Dedup-only alias. Engine source: TXT_KEY_TRAIT_VIKING_FURY (Denmark's
-- Viking Fury, "+1 Movement [ICON_MOVES]"). Base text pairs [ICON_MOVES]
-- with the noun "Movement", which the "moves" primary does not collapse
-- against. Match the noun form.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_MOVEMENT_ALT"] = "movement"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_HAPPY"] = "happiness"
-- Dedup-only alias. Engine source: base text pairs the positive-happy glyph
-- with "Happy" as well as "Happiness" (TXT_KEY_LOCAL_CITY_HAPPY_TEXT and
-- the per-yield TXT_KEY_PRODUCTION_BUILDING_HAPPINESS line which uses
-- "Happiness"). Match the shorter form ("happy" / locale equivalent).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_HAPPY_ALT"] = "happy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_UNHAPPY"] = "unhappiness"
-- Dedup-only alias. Same pattern: base text pairs the unhappy glyph with
-- "unhappy" alongside "unhappiness". Match the shorter form.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_UNHAPPY_ALT"] = "unhappy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_ARROW_LEFT"] = "left"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_ARROW_RIGHT"] = "right"
-- Checkmark marking a met condition in a requirement list (the
-- pledge-to-protect tooltip). Reads as a noun in the instruction ("must
-- have a checkmark next to it") and as a met-marker on a condition line
-- ("checkmark Allied with City-State").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_CHECKMARK"] = "checkmark"
-- ChooseProduction popup. Wrapped BaseMenu with two tabs (Produce, Purchase)
-- and five groups per tab (Units, Buildings, Wonders, Other, Current queue).
-- Append-mode commit speaks post-commit queue length so the player hears the
-- fill state as they chain picks; queue-full closes the popup.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_PRODUCTION"] = "Choose Production"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_TAB_PRODUCE"] = "Produce"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_TAB_PURCHASE"] = "Purchase"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_GROUP_QUEUE"] = "Current queue"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_PUPPET"] = "puppet"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_ADDED_SLOT"] = "added, slot {1_Slot} in queue"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_QUEUE_FULL"] = "queue full"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_QUEUE_EMPTY"] = "queue is empty"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_PREAMBLE_QUEUE_COUNT"] = "queue has {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_TURNS"] = {
    one = "{1_Num} turn",
    other = "{1_Num} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_GOLD"] = "{1_Num} gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_FAITH"] = "{1_Num} faith"
-- Vox Populi: spending gold on a building invests in it (cuts its production
-- cost) rather than completing it, so the cost clause says so up front.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_INVEST_GOLD"] = "invest, {1_Num} gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_BUILDING"] = "building {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_PURCHASED"] = "purchased {1_Name}"
-- Vox Populi investment confirmation, then a follow-up with the realized
-- production-cost reduction (read after the engine applies the investment).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_INVESTED"] = "invested in {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_INVEST_REDUCED"] = "production cost reduced by {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_INVEST_NO_REDUCTION"] = "no production cost reduction"
-- Spoken when the player activates a blocked produce / purchase / invest
-- entry, so the action gives a reason instead of silently doing nothing.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_DISABLED_REASON"] = "disabled, {1_Reason}"
-- Marker on a building you have already invested gold in, spoken next to its
-- name in the production chooser and queues.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROD_INVESTED"] = "invested"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_QUEUE_SLOT"] = {
    one = "{1_Name}, {2_Turns} turn",
    other = "{1_Name}, {2_Turns} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_QUEUE_SLOT_PROCESS"] = "{1_Name}"
-- ChooseTech popup. Flat BaseMenu list of researchable techs with the current
-- research pinned on top in free / stealing modes. Activate commits via
-- Network.SendResearch; F6 and the bottom-of-list item both escalate to the
-- full tree through OpenTechTree (defined in TechPopup.lua, same Context).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_TECH"] = "Choose Research"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_PREAMBLE_FREE"] = "free tech, {1_N} remaining"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_PREAMBLE_STEALING"] = "stealing from {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_PREAMBLE_SCIENCE"] = "{1_N} science per turn"
-- Plural is driven by {2_Turns}.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_CURRENT_PIN"] = {
    one = "currently researching {1_Name}, {2_Turns} turn",
    other = "currently researching {1_Name}, {2_Turns} turns",
}
-- Per-tech state words on the picker. FREE fires only in free-tech mode
-- (Liberty finisher, Great Scientist bulb, etc.) for techs that count as
-- gainable for free. CURRENT marks the active research line. QUEUED marks
-- a slot in the planned queue; {1_Slot} is the 1-based queue position
-- counted after the current research (slot 1 = first queued, not the
-- active one).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_STATUS_FREE"] = "free"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_STATUS_CURRENT"] = "currently researching"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_STATUS_QUEUED"] = "queued slot {1_Slot}"
-- Plural driven by {1_Num} (turn count).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_TURNS"] = {
    one = "{1_Num} turn",
    other = "{1_Num} turns",
}
-- LekMod charges science to steal a tech via espionage; shown on each tech
-- while in the tree's steal mode (absent on vanilla / VP, theft is instant).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STEAL_COST"] = "steal cost {1_Num} science"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_OPEN_TREE"] = "Open Tech Tree"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_COMMIT"] = "researching {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_COMMIT_FREE"] = "gained {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_COMMIT_STOLEN"] = "stole {1_Name}"
-- Tech Tree screen. TabbedShell with a hand-rolled DAG cursor tab and a
-- BaseMenu read-only queue tab. Landing speech on every arrow move
-- composes name, status, queue slot (if queued), turns, and unlocks
-- prose. Mode preamble reuses CHOOSETECH_PREAMBLE_* keys.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_TECH_TREE"] = "Tech Tree"
-- Espionage diplomat read-only view: a spy reveals a rival's tech tree or
-- social-policy screen. The title carries the rival's civ name; FOREIGN_VIEW_READONLY
-- is spoken when the user presses Enter on an item the view cannot change.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_FOREIGN_TITLE"] = "{1_Civ} Tech Tree"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_VIEW_READONLY"] = "viewing only, no changes"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_TAB_TREE"] = "All techs"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_TAB_QUEUE"] = "Queue"
-- Title of the results overlay typing opens over the tree tab.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_SEARCH_RESULTS"] = "Search results"
-- Per-tech state words. AVAILABLE: pickable now. UNAVAILABLE: prereqs not
-- met by the player's current research state. LOCKED: in the queue but
-- waiting on an earlier-queued tech to finish (a sequential block, not a
-- prerequisite block). RESEARCHED: already complete.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STATUS_RESEARCHED"] = "researched"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STATUS_AVAILABLE"] = "available"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STATUS_UNAVAILABLE"] = "prerequisites not met"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STATUS_UNAVAILABLE_REQUIRES"] = "needs {1_Prereqs}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STATUS_LOCKED"] = "locked"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_QUEUE_EMPTY"] = "no current research, queue empty"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_QUEUE_CURRENT_TOKEN"] = "current"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_QUEUED_COMMIT"] = "queued {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_REJECT_RESEARCHED"] = "already researched"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_REJECT_FREE_INELIGIBLE"] = "not available for free tech"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_REJECT_STEAL_INELIGIBLE"] = "cannot steal this"
-- Tree-tab arrow help is mode-aware. The screen swaps which of the two
-- DESC strings is shown based on the active mode (grid vs tree). KEY is
-- the same chord set in both modes; the description is what changes.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_NAV"] = "Up/Down/Left/Right"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_NAV_GRID"] =
    "Up/Down through the era column, Left/Right across the row"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_NAV_TREE"] =
    "Right for dependent tech, Left for prerequisite, Up/Down for siblings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_TOGGLE_MODE"] = "Space"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_TOGGLE_MODE"] = "Toggle grid or tree navigation"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_MODE_GRID"] = "grid"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_MODE_TREE"] = "tree"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_ENTER"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_ENTER"] = "Research focused tech"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_SHIFT_ENTER"] = "Shift plus Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_SHIFT_ENTER"] = "Queue focused tech"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_PEDIA"] = "Control plus I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_PEDIA"] = "Open Civilopedia entry"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_SEARCH"] = "Letter / digit / space"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_SEARCH"] = "Type to search by name or unlocks"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_F6"] = "F6"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_F6"] = "Close Tech Tree"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_CLOSE"] = "Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_CLOSE"] = "Close Tech Tree"

-- Social Policies popup
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_SOCIAL_POLICY"] = "Social Policies"
-- Espionage diplomat read-only view title (rival's civ name + screen).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_FOREIGN_TITLE"] = "{1_Civ} Social Policies"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_TAB_POLICIES"] = "Policies"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_TAB_IDEOLOGY"] = "Ideology"
-- Branch-level status words (top tier of the policy tree). OPENED: at
-- least one policy in the branch is adopted. FINISHED: every policy in
-- the branch is adopted. ADOPTABLE: branch is closed but the player has
-- the culture to open it. LOCKED_ERA / LOCKED_RELIGION / LOCKED: cannot
-- open yet because of era requirement, missing religion, or unmet
-- prerequisite. BLOCKED: a mutually-exclusive branch was opened first
-- (the policy UI shows this as a red-X, separate from the "needs prereq"
-- lock the tech tree spells "locked").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_OPENED"] = "opened"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_FINISHED"] = "finished"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_ADOPTABLE"] = "adoptable"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_LOCKED_ERA"] = "locked, requires {1_Era}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_LOCKED_RELIGION"] = "locked, requires a founded religion"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_LOCKED"] = "locked"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_BLOCKED"] = "blocked"
-- Read-only espionage view collapses every closed-branch reason to a single
-- "not opened" (the rival's own unlock eligibility is hidden from a spy, as
-- on the sighted espionage screen).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_NOT_OPENED"] = "not opened"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_BRANCH_COUNT"] = "{1_Num} of {2_Total} adopted"
-- Individual-policy status words (one tier down, applies to each policy
-- inside an opened branch). OPENER / FINISHER mark the two automatic
-- bookend policies. ADOPTED: chosen and active. ADOPTABLE: selectable now
-- with the player's current culture. BLOCKED: prerequisite policy in the
-- same branch hasn't been adopted yet (a within-branch sequencing block,
-- distinct from STATUS_BLOCKED above which is a cross-branch ideology
-- conflict). LOCKED: the parent branch isn't opened.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_OPENER"] = "opener, granted free when branch opens"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_FINISHER"] = "finisher, awarded when branch is complete"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_ADOPTED"] = "adopted"
-- Read-only espionage view collapses every not-held policy to "not adopted".
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_NOT_ADOPTED"] = "not adopted"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_ADOPTABLE"] = "adoptable"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_BLOCKED"] = "blocked"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_LOCKED"] = "locked"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_LOCKED_REQUIRES"] = "locked, requires {1_Prereqs}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_OPEN_BRANCH_ITEM"] = "open {1_Branch}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_PREAMBLE_CULTURE"] = "{1_Cur} of {2_Cost} culture, {3_Per} per turn"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_PREAMBLE_TURNS"] = {
    one = "{1_Turns} turn to next policy",
    other = "{1_Turns} turns to next policy",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_PREAMBLE_FREE_POLICIES"] = {
    one = "{1_Num} free policy available",
    other = "{1_Num} free policies available",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_PREAMBLE_FREE_TENETS"] = {
    one = "{1_Num} free tenet available",
    other = "{1_Num} free tenets available",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_NOT_STARTED"] = "ideology not yet embraced"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_DISABLED"] = "ideology disabled in this game"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_LEVEL_1"] = "Level 1 tenets"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_LEVEL_2"] = "Level 2 tenets"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_LEVEL_3"] = "Level 3 tenets"
-- Ideology tenet-slot rows. {1_Num} is the slot index within its level.
-- _FILLED carries the picked tenet's name and short effect; _NAME_ONLY
-- omits the effect (used in compact contexts). The four EMPTY_* variants
-- describe why the slot can't be picked yet: AVAILABLE means it can be
-- picked now; REQ_SLOT means another slot in the same level must be
-- filled first ({2_Req} is that slot's index); REQ_CROSS means the
-- prerequisite is in a different level ({2_Level} is the ideology tier
-- 1 / 2 / 3, {3_Req} is the slot index within that tier); CULTURE means
-- the player does not have enough culture for any tenet right now.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_FILLED"] = "slot {1_Num}, {2_Name}, {3_Effect}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_FILLED_NAME_ONLY"] = "slot {1_Num}, {2_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_EMPTY_AVAILABLE"] = "slot {1_Num}, empty, available"
-- Neutral empty slot for the read-only espionage view (no "available" claim,
-- since the spy cannot fill the rival's slot).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_EMPTY"] = "slot {1_Num}, empty"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_EMPTY_REQ_SLOT"] = "slot {1_Num}, empty, requires slot {2_Req}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_EMPTY_REQ_CROSS"] =
    "slot {1_Num}, empty, requires level {2_Level} slot {3_Req}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_EMPTY_CULTURE"] = "slot {1_Num}, empty, insufficient culture"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SWITCH_IDEOLOGY"] = "switch ideology"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SWITCH_IDEOLOGY_DISABLED"] = "switch ideology, unavailable"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_OPINION_UNHAPPINESS"] = "unhappiness {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_TENET_PICKER"] = "Pick Tenet"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_NO_TENETS"] = "no tenets available"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_ADOPT_POLICY"] = "Adopt {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_OPEN_BRANCH"] = "Open branch {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_ADOPT_TENET"] = "Adopt {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_SWITCH_IDEOLOGY"] = "Switch ideology?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_ADOPTED"] = "adopted {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_OPENED"] = "opened {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_ADOPTED_TENET"] = "adopted tenet {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SWITCHED"] = "ideology switch requested"
-- Number-entry primitive (BaseMenuNumberEntry). Digits / Backspace / Enter /
-- Esc bindings with their own help strings because the digit surface isn't
-- covered by the menu's standard A-Z search entry.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_DIGITS"] = "Digits"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_BACKSPACE"] = "Backspace"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NUMENTRY_DIGIT"] = "Append digit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NUMENTRY_BACKSPACE"] = "Remove last digit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NUMENTRY_COMMIT"] = "Commit amount"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUMENTRY_PROMPT"] = "enter {1_Label}, max {2_Max}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUMENTRY_EMPTY"] = "empty"
-- Diplomacy trade screen. Labels for the flat top-level menu (Your / Their
-- Offer), drawer tab names, quantity-bearing Offering lines, and the Other
-- Players group for third-party peace / war actions.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_TRADE"] = "Trade"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_TRADE_WITH"] = "Trade with {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_YOUR_OFFER"] = "Your offer"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_THEIR_OFFER"] = "Their offer"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_TAB_OFFERING"] = "Offering"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_TAB_AVAILABLE"] = "Available"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_STRATEGIC_OFFERING"] = "{1_Resource}, {2_Qty}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_CITY_OFFERING"] = "{1_Name}, population {2_Pop}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_VOTE_UNKNOWN"] = "vote commitment"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_MAKE_PEACE_WITH"] = "make peace with {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_DECLARE_WAR_ON"] = "declare war on {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_MAKE_PEACE"] = "Make peace"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_DECLARE_WAR"] = "Declare war"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_OTHER_PLAYERS"] = "Other players"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_NONE_AVAILABLE"] = "none available"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_OFFERING_EMPTY"] = "nothing on the table"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_YOU_HAVE"] = "you have {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_THEY_HAVE"] = "they have {1_Num}"
-- DiploCurrentDeals review labels. Each deal renders as one Text leaf
-- whose label inlines the full contents; these are the side prefixes the
-- builder concatenates around the per-item descriptions. Colon-then-list
-- form, distinct from LABEL_VALUE's space form and DIPLO_GOLD_AMOUNT's
-- comma form; the colon reads as a brief pause before the list of items.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEAL_WE_GIVE"] = "we give: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEAL_THEY_GIVE"] = "they give: {1_List}"
-- Past-tense variants for the Historical Deals group, where the deal has
-- already concluded.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEAL_WE_GAVE"] = "we gave: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEAL_THEY_GAVE"] = "they gave: {1_List}"
-- DiploCurrentDeals tab title and the Historical Deals group label.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_DEALS_TAB"] = "Deals"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_HISTORICAL_DEALS"] = "Historical Deals"
-- Diplomatic Overview (Relations / Global tabs). Per-civ composed lines,
-- trade / third-party fragment prefixes, section group headers.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_LEADER_OF_CIV"] = "{1_Leader} of {2_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_SCORE_VAL"] = "score {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_GOLD_VAL"] = "gold {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_GPT_VAL"] = "gold per turn {1_N}"
-- Per-resource entry inside strategic / luxury / nearby lists.
-- {1_Name} is the resource's localized name, {2_N} is the count owned.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_RES_COUNT"] = "{1_Name} {2_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_STRATEGIC_LIST"] = "strategic: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_LUXURY_LIST"] = "luxury: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_NEARBY_LIST"] = "nearby: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_LIST"] = "bonus: {1_List}"
-- Appended to the end of the Your-relationship cell on the Majors tab: the
-- AI's opinion modifiers toward us, the same breakdown the game's stance
-- tooltip shows (GetOpinionTable), grouped into valence sections.
-- {1_List} is the comma-joined sections.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_RELATIONSHIP_BREAKDOWN"] = "they are {1_List}"
-- Valence sections of the relationship breakdown, strongest bonus to
-- strongest penalty. {1_List} is the comma-joined modifiers in that band.
-- Vox Populi only (its opinion table adds the intense and moderate tiers).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_EXTREMELY_PLEASED"] = "extremely pleased by: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_VERY_PLEASED"] = "very pleased by: {1_List}"
-- Vox Populi only.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_MODERATELY_PLEASED"] = "moderately pleased by: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_PLEASED"] = "slightly pleased by: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_NEUTRAL"] = "neutral about: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_DISPLEASED"] = "slightly displeased about: {1_List}"
-- Vox Populi only.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_MODERATELY_DISPLEASED"] = "moderately displeased about: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_VERY_DISPLEASED"] = "very displeased about: {1_List}"
-- Vox Populi only.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_EXTREMELY_DISPLEASED"] = "extremely displeased about: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_POLICY_COUNT"] = "{1_Branch} {2_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_POLICIES_LIST"] = "policies: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_WONDERS_LIST"] = "wonders: {1_List}"
-- Vassalage fragments (Vox Populi only). The us-vs-them pair carries tenure
-- and rides the Your-relationship cell; _VASSAL_OF and _HAS_VASSALS carry
-- their third-party vassalage in the Foreign-relations cell.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_YOU_ARE_VASSAL"] = {
    one = "you are their vassal, {1_N} turn",
    other = "you are their vassal, {1_N} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_THEY_ARE_VASSAL"] = {
    one = "they are your vassal, {1_N} turn",
    other = "they are your vassal, {1_N} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_VASSAL_OF"] = "vassal of {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_HAS_VASSALS"] = "vassals: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_MAJORS_GROUP"] = "Major civilizations"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_MINORS_GROUP"] = "City-states"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_NO_CIVS_MET"] = "No civilizations met."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_NO_DEALS"] = "No deals."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_PROPOSAL_INCOMING"] = "incoming proposal"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_PROPOSAL_OUTGOING"] = "awaiting response"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_TEAM"] = "team {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_RESEARCHING"] = "researching {1_Tech}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE"] = "{1_N} influence"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_PER_TURN"] = "{1_N} per turn"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_ANCHOR"] = "anchored to {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_CULTURE"] = "+{1_N} culture"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_HAPPINESS"] = "+{1_N} happiness"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_FAITH"] = "+{1_N} faith"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_FOOD_CAPITAL"] = "+{1_N} food in capital"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_FOOD_OTHER"] = "+{1_N} food in other cities"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_SCIENCE"] = "+{1_N} science"
-- Plural driven by {1_N} (average turns between gift units, not a countdown).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_MILITARY"] = {
    one = "gift unit every {1_N} turn",
    other = "gift unit every {1_N} turns",
}
-- Plural driven by {1_N} (live countdown to the next gift unit; only
-- engines that expose the counter speak it).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_MILITARY_NEXT"] = {
    one = "next gift unit in {1_N} turn",
    other = "next gift unit in {1_N} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_EXPORTS_LIST"] = "exporting {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPEN_BORDERS"] = "open borders"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BULLYABLE"] = "bullyable"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_ALLY_OF"] = "ally of {1_Civ}"
-- F4 Diplomatic Overview tabs (Majors / Minors). Tab names reuse the
-- _MAJORS_GROUP / _MINORS_GROUP labels above. Column-header strings are
-- spoken when the user navigates onto a column; cell-content templates are
-- separate keys below. Headers stay terse since the column name already
-- carries the type and the cell value supplies the data.
-- Major civ columns. _YOUR_RELATIONSHIP carries the AI's stance toward us
-- (war / hostile / guarded / etc.) followed by active treaties (embassies,
-- open borders, defensive pact, research agreement, trade-agreement
-- legality). _FOREIGN_RELATIONS carries the same civ's third-party state
-- (their wars with other majors, DoFs, denouncements, CS alliances).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_YOUR_RELATIONSHIP"] = "your relationship"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_FOREIGN_RELATIONS"] = "foreign relations"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_GOLD"] = "gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_RESOURCES"] = "resources"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_ERA"] = "era"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_POLICIES"] = "policies"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_WONDERS"] = "wonders"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_SCORE"] = "score"
-- Declare-war column. MP-only: surfaces a uniform path to declare war on
-- any major in a multiplayer game, since the engine's per-human war button
-- lives on a screen we don't wrap. Same text doubles as the activatable
-- cell value -- header reads "declare war column", cell reads "declare war"
-- when eligible (none otherwise).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_DECLARE_WAR"] = "declare war"
-- Minor civ columns. _RELATIONSHIP carries the bonuses currently flowing
-- from a Friends / Allies CS (culture, food, science, faith, happiness,
-- spawn estimate). _TRAIT_PERSONALITY carries trait then personality as a
-- thematic pair. Influence column carries value + per-turn + anchor +
-- threshold-gap to the next state. Allied-with carries the current ally
-- (or "nobody") plus displacement value. Quests and Nearby resources
-- carry their respective lists.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_RELATIONSHIP"] = "relationship"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_TRAIT_PERSONALITY"] = "trait and personality"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_INFLUENCE"] = "influence"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_ALLIED_WITH"] = "allied with"
-- Contender column (Vox Populi only): the runner-up suitor to the ally.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_CONTENDER"] = "contender"
-- Protected-by column: every major with an active pledge to protect the CS.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_PROTECTED_BY"] = "protected by"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_QUESTS"] = "quests"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_NEARBY"] = "nearby resources"
-- Empty-cell labels. "none" for absent items in a list-shaped cell;
-- "nobody" for the Allied-with column where the absence is an actor, not
-- an item.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_NONE"] = "none"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_NOBODY"] = "nobody"
-- Gold cell: gold on hand plus per-turn rate. {2_GPT} carries its sign so
-- the same template covers gain and loss.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_GOLD_CELL"] = "{1_Gold}, {2_GPT} per turn"
-- Influence threshold gap fragments, appended after the value / per-turn /
-- anchor block in the Influence cell. _TO_FRIENDS shows when below friends
-- threshold; _TO_ALLIES shows when between thresholds.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_TO_FRIENDS"] = "{1_N} needed to become friends"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_TO_ALLIES"] = "{1_N} needed to become allies"
-- Allied-with cell variants. _ALLY_IS_YOU when we're the ally (no
-- displacement number to compute). _ALLY_AND_DISPLACE when someone else is
-- allied: civ short name plus the influence we'd need to gain over the
-- current ally.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_ALLY_IS_YOU"] = "you"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_ALLY_AND_DISPLACE"] = "{1_Civ}, {2_N} needed to displace"
-- Unmet-ally variant: a civ we haven't met holds the alliance. The
-- displacement number is still meaningful (we know our own influence
-- and can read the engine's record of theirs) but we can't name them,
-- so the cell distinguishes from "nobody" (the genuine no-ally case)
-- with a generic civ word.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_ALLY_UNMET_DISPLACE"] = "unmet civilization, {1_N} needed to displace"
-- Contender cell variants. Named civ (or "you") plus the contender's
-- influence; the unmet variant drops the name but keeps the influence,
-- distinct from the "nobody" empty case.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_CONTENDER"] = "{1_Civ}, {2_Inf} influence"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_CONTENDER_UNMET"] = "unmet civilization, {1_Inf} influence"
-- Protected-by cell tail: pledged majors we haven't met, counted rather
-- than named. Plural driven by {1_N}.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_PROTECTORS_UNMET"] = {
    one = "{1_N} unmet civilization",
    other = "{1_N} unmet civilizations",
}
-- Trait-and-personality cell. Trait first, personality second, paired
-- since trait determines what kind of bonus would flow and personality
-- modifies how easily influence shifts.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_TRAIT_PERSONALITY_CELL"] = "{1_Trait}, {2_Personality}"
-- City Stats drillable. The Stats hub item pushes a sub-handler whose
-- top-level items are these category groups. Per-yield drill-ins reuse
-- the existing CITYVIEW_YIELD_* one-line headers (food / production /
-- gold / etc.) so the per-turn label is identical whether the user reads
-- it from the Yields-group root or the individual yield's drill-in
-- header.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_YIELDS"] = "Yields"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_RELIGION"] = "Religion"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_TRADE"] = "Trade routes"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_RESOURCES"] = "Resources"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_NO_BREAKDOWN"] = "no breakdown available"
-- Storage / threshold tail appended to the food and culture yield rows.
-- Bare numerator-of-denominator since the row's headline already names
-- the resource ("food 5, 12 of 22, grows in 4 turns").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_STORAGE_FRACTION"] = "{1_Cur} of {2_Threshold}"
-- Culture's next-tile countdown. Borrowed by both the culture yield's
-- extras tail (CityStats) and the hex-cursor culture readout
-- (CitySpeech.borderGrowthToken); shared so the wording stays
-- consistent.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_CULTURE_TILE_IN"] = {
    one = "next tile in {1_Num} turn",
    other = "next tile in {1_Num} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_CULTURE_TILE_STALLED"] = "tile expansion stalled"
-- Happiness one-liner: local-only contribution from buildings here, plus
-- the per-city slice of the empire's unhappiness pool (population /
-- occupied / specialists already folded in by the engine).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_HAPPINESS_LINE"] =
    "local happiness {1_Local}, unhappiness {2_Unhappiness}"
-- Vox Populi balance only: the one-liner above splits into two drillable
-- groups whose children are the engine's per-source breakdown lines
-- (GetCityHappinessBreakdown / GetCityUnhappinessBreakdown).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_HAPPINESS_HEADLINE"] = "happiness {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_UNHAPPINESS_HEADLINE"] = "unhappiness {1_Num}"
-- Community Patch only: the city demands a resource whose tech is not yet
-- researched. The engine shows "??? (Research Required)"; question marks
-- read poorly, so the spoken form names the state directly.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_DEMAND_UNKNOWN"] = "demanded resource unknown, research required"
-- Religion group: one row per religion present, holy-city flag inlined
-- when applicable so the user hears it together with that religion's
-- numbers rather than as a separate line.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_RELIGION_LINE"] = {
    one = "{1_Religion}, {2_Followers} follower, {3_Pressure} pressure",
    other = "{1_Religion}, {2_Followers} followers, {3_Pressure} pressure",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_RELIGION_HOLY_LINE"] = {
    one = "{1_Religion}, holy city, {2_Followers} follower, {3_Pressure} pressure",
    other = "{1_Religion}, holy city, {2_Followers} followers, {3_Pressure} pressure",
}
-- Resource group: name leads (matches the rest of the section's
-- distinguishing-info-first ordering), count second.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_RESOURCE_LINE"] = "{1_Name} {2_Num}"
-- ChooseInternationalTradeRoutePopup row format: destination identifier
-- (city, plus civ for major-civ rows), hex distance, then yields split
-- into "you get" / "they get" sides matching the engine's myBonuses /
-- theirBonuses bucketing. Religion-pressure direction verified against
-- Community-Patch-DLL CvLuaPlayer.cpp lGetPotentialInternationalTrade
-- RouteDestinations.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_DEST_INTL"] = "{1_Civ}, {2_City}"
-- Plural driven by {1_Num} (hex distance to destination).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_DISTANCE"] = {
    one = "{1_Num} hex",
    other = "{1_Num} hexes",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_YOU_GET"] = "You get {1_Yields}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_THEY_GET"] = "They get {1_Yields}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_CITY_GETS"] = "{1_City} gets {2_Yields}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_PRESSURE"] = "{1_Num} {2_Religion} pressure"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_NO_DESTINATIONS"] = "No valid destinations."
-- Vox Populi corporation franchise status on a destination row; spoken
-- where VP shows its checkbox / invest / denounce icon. F1 tooltip
-- carries the engine's explanation and benefit text.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_FRANCHISED"] = "franchised"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_CAN_FRANCHISE"] = "would create a franchise"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_NO_FRANCHISE"] = "cannot create a franchise"
-- VP marks a reachable city-state with an active trade-route quest by an
-- icon in ChooseTradeUnitNewHome's destination tooltip; this is its
-- spoken stand-in.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_DEST_QUEST"] = "trade route quest"
-- Religion Overview's Map tab (Community Patch): spoken as religion
-- groups of known follower cities. The suffix marks the religion's holy
-- city; redundant religion name dropped because the group already names
-- it.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RO_MAP_HOLY_CITY"] = "holy city"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RO_MAP_EMPTY"] = "No known cities follow a religion."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_UNIT_NEW_HOME_NO_CITIES"] = "No valid home cities."
-- Trade Route Overview (TRO) screen. Distinct from the per-pick
-- ChooseInternationalTradeRoutePopup above: TRO is the standalone Ctrl+T
-- screen that surveys every trade route currently active in the game.
-- Three tabs: Yours (your active routes), Available (routes you could
-- start but haven't), and With You (routes other civs run to your
-- cities). Domain words distinguish caravan (land) from cargo ship (sea).
-- ROUTE_HEADER carries five placeholders: domain word, source city, source
-- civ, destination city, destination civ.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_HOTKEY_HELP_KEY"] = "Control plus T"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_HOTKEY_HELP_DESC"] = "Open Trade Route Overview"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_TAB_YOURS"] = "Your trade routes"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_TAB_AVAILABLE"] = "Available trade routes"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_TAB_WITH_YOU"] = "Trade routes with you"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_DOMAIN_LAND"] = "caravan"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_DOMAIN_SEA"] = "cargo ship"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_ROUTE_HEADER"] = "{1_Domain}, {2_From} to {3_To}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_CITY_STATE_OF"] = "the city-state of {1_City}"
-- Plural driven by {1_Num} (turns until the route arrives at its
-- destination and resolves).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_TURNS_LEFT"] = {
    one = "{1_Num} turn left",
    other = "{1_Num} turns left",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_NO_ROUTES"] = "No routes."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_NO_DETAILS"] = "No source breakdown available."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_LABEL"] = "Sort by: {1_Sort}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_PROMPT"] = "Sort by"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_GOLD"] = "gold received"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_SCIENCE"] = "science received"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_FOOD"] = "food received"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_PRODUCTION"] = "production received"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_PRESSURE"] = "religious pressure to destination"
-- Vox Populi-only Trade Route Overview surfaces. Culture is a VP trade
-- yield; trip turns and route length come from VP-only path bindings; the
-- locate / establish / relocate actions and the already-trading flag exist
-- only on VP's reworked screen. All gate on the Community Patch DLL probe.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_CULTURE"] = "culture received"
-- "shortest" signals the ascending sort (quickest / nearest routes lead).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_TRIP"] = "shortest trip"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_LENGTH"] = "shortest route"
-- One-way travel time for the trade unit; "trip" leads to keep it distinct
-- from the route's "turns left" expiry clause. Plural driven by {1_Num}.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_TRIP_TURNS"] = {
    one = "trip takes {1_Num} turn",
    other = "trip takes {1_Num} turns",
}
-- Available tab: this destination already carries one of your active
-- international routes (VP shows a red "!"). Not a hard block, just a flag.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_ALREADY_TRADING"] = "already trading here"
-- Row actions inside a route's drill.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_LOCATE_UNIT"] = "Locate trade unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_ESTABLISH"] = "Establish trade route"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_RELOCATE"] = "Relocate trade unit here"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_UNIT_NOT_FOUND"] = "Trade unit not found."
-- Leader descriptions. Spoken on F2 over LeaderHeadRoot /
-- DiscussionDialog / DiploTrade, keyed by Leaders.Type (Players[i]:GetLeaderType()
-- -> GameInfo.Leaders[lt].Type). Sourced from docs/leader-descriptions.md.
--
-- Each entry is a long-form prose description of what sighted players see in
-- the leader's diplomacy splash art: clothing, regalia, posture, setting,
-- background details. The intent is to give blind players the same first-
-- impression context a sighted player would get from looking at the leader's
-- portrait when meeting them in the diplomacy screen.
--
-- Translation guidance: produce equivalent natural prose in the target
-- language; do not translate literally. Historical and cultural terms
-- (regnal titles, dynasty names, garment names, weapon names) should use
-- the target language's conventional rendering when one exists. The leader's
-- name and titles at the start of each description follow whatever form is
-- standard for that historical figure in the target language.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_MISSING"] = "No description available for this leader."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_WASHINGTON"] =
    "George Washington, first President of the United States, stands in a paneled interior between heavy red curtains drawn back to either side, his hands loose at his hips. He wears the black civilian dress of a late eighteenth-century American gentleman: a dark double-breasted coat cut long over the thighs, with two rows of brass buttons down the front, a matching waistcoat beneath, a ruffled white jabot at the neck, and white cuffs at the wrists. His hair is dressed white with powder, brushed back from a high forehead, curled at the sides above the ears, and gathered behind in a queue tied with a black silk ribbon. To his left a large terrestrial globe sits on a turned wooden stand; on a small table beside the stand, a bound volume lies open with a blue ribbon marker trailing from its pages. To his right a pale stone mantel carries a tall brass candelabrum of unlit tapers, and above it hangs a framed landscape in a gilt frame. Between the parted curtains behind him, a fluted column rises against a daylit sky and a glimpse of rolling green country. The composition restages Gilbert Stuart's Lansdowne portrait of 1796, the ceremonial sword and state papers replaced here by the globe and the book."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_HARUN_AL_RASHID"] =
    "Harun al-Rashid, Commander of the Faithful and fifth caliph of the Abbasids, sits in a palace garden in the late morning, a paved courtyard opening behind him onto a pale stone colonnade of pointed arches, a distant dome rising through the haze beyond. He is bearded and dark-haired, seated on a low carved wooden chair whose armrests end in rounded finials, his head wrapped in a tall saffron turban with a soft cap rising at its top. A wide sash of the same saffron cloth, its ends brocaded and fringed in gold, is wound across his chest from the right shoulder and gathered at the left hip over a loose white robe that falls to his ankles, the robe's hem banded in the same gold brocade. His right hand is raised near his shoulder and holds a qalam, the Arabic reed pen, between thumb and forefinger; his left hand rests flat on his lap. His feet are set on a round carpet woven in blue, cream, and rust medallions, and on the flagstones beside it lie two bound codices, the topmost a deep red board tooled in gold. Potted cycads and ferns in glazed blue bowls stand to either side of the chair, a tall terracotta urn rises to the right, and dark hedges close the middle distance beneath the arcade."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ASHURBANIPAL"] =
    "Ashurbanipal, King of the World, King of Assyria, stands in a columned hall of his palace, a tablet of pale stone held upright against his chest in his right hand, his fingers curled over its top edge. He is broad-shouldered and bare-armed, his skin warm in the light. His beard is long and square-cut, dressed in tight parallel curls to the chest, his black hair falling in matching ringlets to the shoulder. A low gold diadem circles his brow, its band worked with rosettes. He wears the ankle-length royal shawl of the Assyrian court: a deep blue under-robe strewn with gold rosettes, wrapped over by a heavy magenta mantle whose fringed edge runs diagonally across his torso, over his left shoulder, and down his back, its hems banded in gold and red embroidery. Wide gold cuffs clasp both wrists, and a matching band circles his right upper arm. Behind him rises an arched niche framed by slender columns with pale voluted capitals; to either side, set on plinths, stand the dark bearded figures of lamassu, the human-headed winged bulls that guarded the gates of Assyrian palaces. On the back wall, shallow stone reliefs show horses in profile in a horizontal register, after the hunt-and-chariot panels of his palace at Nineveh. The floor is laid in pale tile, the hall falling away to shadow at either side."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_MARIA"] =
    "Maria Theresa, by the Grace of God Dowager Empress of the Romans, Queen of Hungary, of Bohemia, of Dalmatia, of Croatia, of Slavonia, of Galicia, of Lodomeria, Archduchess of Austria (and so on and so forth), stands on an arcaded stone loggia, a covered gallery whose tall round arches open on one side to an alpine landscape of snowcapped peaks, and on the other to a polished floor with a red carpet runner laid along the colonnade. Red damask panels hang between the arches on the interior wall, and sunlight from the left throws long shadows across the stone. She stands in three-quarter view, arms folded lightly at her waist, head turned slightly away. Her hair is pale blonde, drawn back and pinned high in the court style. Her gown is pale blue-grey silk; the bodice is tight-laced to a point at the waist and fronted by a stomacher, the stiff decorated panel worked in silver embroidery and small jewels. A wide hooped skirt spreads over panniers, the same silver embroidery running in a trailing band down the open front of the overskirt. The sleeves end at the elbow in short puffs trimmed with white lace. A sheer lace kerchief is folded across the shoulders and tucked into the neckline. She wears no crown and no visible jewels. Behind her the arches recede in pale stone, the balustrade of turned pillars running off into the distance. The Alps are bright and the sky is clear."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_MONTEZUMA"] =
    "Montezuma Xocoyotzin, Huey Tlatoani of the Mexica, stands before a great brazier whose flames rise between him and the viewer, the hall around him lit only by that fire. He is bare-chested and heavily built, his skin dark in the firelight, his face half in shadow. His crown is the quetzalapanecayotl, a crest of long iridescent quetzal tail feathers in green and blue bound with a gold frontlet. Gold spools pierce his ears, a jade-and-gold collar circles his neck, wide jade-and-gold cuffs clasp his wrists, and gold bands circle each bicep. Behind him, set into a wall of red masonry, a great carved disk shows concentric bands of glyphs around a central face, after the Aztec Sun Stone. The walls to either side are carved in rows of stylized skulls, the tzompantli, the rack of skulls displayed at Aztec temples; above each rack rises a large carved Aztec deity mask, and a stone urn at the top of each wall burns with a tall flame. The whole hall glows in the red and gold of the firelight."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_NEBUCHADNEZZAR"] =
    "Nebuchadnezzar II, King of Babylon, sits on a massive stone throne in a hall of green-lit masonry, the walls behind him receding into shadow. He wears the agu, the tall rounded cap of the Neo-Babylonian kings, banded at the brow. His beard is long, dark, and dressed in tiered rows of tight tubular curls. His robe is deep red, short-sleeved, and patterned all over with evenly spaced gold rosettes, belted at the waist with a wide embroidered sash; the skirt falls straight to his bare feet, hemmed in a band of pale fringe. Heavy gold cuffs clasp each wrist. His hands rest palm-down on the throne's broad arms, which terminate at the front in carved lion-head corbels, the snarling mouths facing outward at the level of his knees; a smaller pair of matching lion-heads project from the base of the throne at his feet. Flanking the throne stand two tall stone plinths carved with coiled serpentine bodies, each topped by a wide shallow bowl from which rises a pale green flame. These flames are the only light in the chamber, and they cast their sickly green across the stone walls, his face, and his robe."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_PEDRO"] =
    "Dom Pedro II, Emperor of Brazil, sits at a broad wooden writing desk in a dark paneled study, the scene framed as though the viewer stands across the desk from him. He is an older man, broad-shouldered and heavy-set, with a full white beard that falls well below his collar and thinning white hair swept back from a high forehead. He wears a dark frock coat over a dark waistcoat and a high-collared white shirt with a dark cravat at the throat. At his left breast is pinned the jeweled star of the Imperial Order of the Southern Cross, of which he was Grand Master. Both hands rest flat on the desk; loose papers and a small inkwell lie before him, and a quill pen stands upright in a round penholder near his right hand. On the desk to his left stands a lit oil lamp with a tall clear glass chimney and a polished brass base, its flame the brightest point in the picture and the source of most of the light that falls on his face and hands. Behind him and to the sides, the walls are lined floor to ceiling with bookshelves in deep shadow. A tall window at his left shoulder shows a slice of night sky in deep blue through angled wooden blinds, palm fronds silhouetted beyond. At the far left of the frame, a smaller leaded-glass window of diamond panes catches the warmer colors of a dusk sky, and a small mantel clock sits on a shelf beneath it. The floor is covered by a patterned rug in muted reds and golds."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_THEODORA"] =
    "Theodora, Augusta of the Romans, reclines on a low couch of gold brocade on an open colonnaded terrace, one arm draped along a bolster, the other resting in her lap. Her crown is a jeweled stemma, the domed cap of the Byzantine imperial headdress, its band set with a row of cabochon stones. A green jewel sits prominently at the brow, the crest above rising to a second green stone clasped in goldwork. Her hair is drawn back beneath the crown and falls long over her right shoulder. Pendilia, the pearled pendants of the stemma, hang beside her face; a maniakis circles her throat, the jeweled imperial collar of the East. Her gown is layered: a close-cut deep red bodice clasped at the center with a gold medallion, a skirt of gold-green silk patterned in scrollwork lying across her lap, and beneath it a long underskirt of dark teal banded at the hem with narrow gold. Gold cuffs circle her wrists. A heavy red curtain falls behind her on the right, pulled aside to reveal the scene beyond. The terrace is floored in warm stone and edged by a carved balustrade set with urns of red flowers, two pale marble columns framing the view. Across a broad valley stands the Hagia Sophia, the broad central dome flanked by a lower half-dome, its walls tawny in the sunlight, low hills fading blue behind it under a clear sky."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_DIDO"] =
    "Dido, founder-queen of Carthage, stands on a palace terrace at night. Behind her, the sky is deep blue and pricked with stars, a distant headland faintly visible on the horizon above a low parapet. A curved stone bench stands at her back, its end-piece carved with a scrolling frieze, and pale columns rise behind it. Flanking the terrace, two large shrubs in pale stone planters bear dark leaves and small red blossoms: pomegranates, whose Latin name punicum marks them as Carthage's tree. She is fair-skinned, her dark hair parted at the center and falling past her shoulders, a slim gold diadem at her brow. Her gown is a pale, near-white chiton, the Greek tunic pinned at the shoulders and belted at the waist, its floor-length skirt scattered with a faint woven pattern. Short slit sleeves are pinned at intervals down the upper arm with small brooches, and a broad sash of deep blue wraps her waist and hangs in a long panel down the front of the skirt. At her throat lies a wide pectoral of dark stones set in gold, and a thin gold bracelet circles one wrist. Her hands rest at her sides, the stone around her cool in the starlight."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_BOUDICCA"] =
    "Boudicca, Queen of the Iceni, stands on the grassy shoulder of a hilltop stronghold. To the left is a stone wall topped by a timber palisade of sharpened stakes, the conical thatched roof of a roundhouse showing above it; to the right, a range of green hills falls away beneath a heavy grey sky. Her hair is cropped short and vivid copper-red, a pale length of cloth tied at the back of her head and trailing down behind her shoulder. A small dark blue mark sits on her cheekbone below one eye, woad of the kind ancient Britons used as body paint. A Celtic torc, twisted gold and rigid, circles her neck. Her dress is a sleeveless knee-length tunic in a blue and green checked weave, cinched at the waist by a leather belt with a round buckle. Leather vambraces are laced over her wrists, a matching guard strapped around her upper arm, her calves bare above low leather boots. In her right hand she holds a straight double-edged La Tène short sword, gripped below its gold guard, the flat of the blade resting across her open left palm. A long spear leans against her right arm, planted butt-down in the turf. To her left stands a light two-wheeled chariot side-on, its near wheel spoked and iron-rimmed. A bundle of long spears angles up out of its bed."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_WU_ZETIAN"] =
    "Wu Zetian, Huangdi of the Tang, stands at the center of a dim hall between heavy red curtains pulled back to each side. Behind her a row of warm golden lanterns hangs in the darkness, the dark wall behind them set with panels of carved latticework. Her black hair is gathered and piled high on her head, fixed at the front with a buyao, a gold and pearl ornament. She wears a ruqun, the layered robe and high-waisted skirt of Tang court dress. An inner robe of pale gold silk crosses at the breast above a stiff gold panel embroidered with a medallion; a vivid red sash, tied high under the bust, falls as a long skirt to the floor. Over this she wears an outer robe of deep red silk figured with gold roundels, its wide sleeves hanging past her hands and its trailing hem spread on the floor around her feet. She holds a small gold vessel in both hands at her waist, lifted slightly as if presented. Her complexion is pale, her expression composed, her gaze calm. Red curtains, red robe, and gold lanterns warm the frame against the dark of the hall."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_HARALD"] =
    "Harald 'Bluetooth' Gormsson, King of the Danes and of Norway, stands amidships on the open deck of a longship. He is broad and heavily built, his beard a reddish blond forked into two plaited tails that fall past his collar, his mustache long and drooping. His head is bare, the hair drawn up into a topknot. A mantle of long russet fur rests across his shoulders. Beneath it he wears a green-grey tunic with a darker yoke, its hem and cuffs picked out in tooled bands of Norse interlace. A wide belt of worked leather crosses his waist, fastened with a heavy square buckle, and a second strap runs diagonally across his chest; both his hands rest on the belt at his front. His helmet lies on the deck beside his feet, a dome of dark iron with a reinforcing brow and nose band and sides flared into rounded flaps of thick russet fur. To his left the ship's stem post curves up and inward in a tall wooden spiral, carved to resemble a dragonhead. Behind his right shoulder rigging lines run down from a mast, and above them a sail hangs in broad vertical stripes of red and white. Along the gunwale a round wooden shield is mounted face-out, its iron boss at the center. The sky above is open and blue, banded with high cloud."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_RAMESSES"] =
    "Ramesses II, Pharaoh of the Two Lands, sits on a throne at the top of a short flight of steps, a hall of tall blue-painted columns opening to either side of him. He is young-faced and clean-shaven, his skin deep bronze, his eyes rimmed in dark kohl. His headdress is a nemes, a striped gold-and-blue headcloth gathered close at the temples and falling in pleated lappets to his chest. At his brow rises the uraeus, a rearing cobra that marks kingship. Across his shoulders and chest lies a wesekh, a broad collar of stacked beaded rows in gold and lapis blue. He wears a shendyt, a pharaonic pleated kilt of long white linen, belted at the waist by a wide sash of gold and blue that falls down the front in a stiff patterned panel. His feet are sandalled and rest on the top step. In his left hand he holds a tall staff against his shoulder; his right rests on the arm of the throne. The columns flanking him are painted in registers of blue, gold, and red, their capitals shaped as papyrus bundles and carved in rows of hieroglyphs and standing figures. Set before the throne to either side stand two large golden statues of Isis and Nephthys, the protective goddesses, their wings outstretched and sweeping forward, feathers rendered in long gilt blades. Palm fronds lean in from either side, and the yellow stone steps at his feet are incised with rows of small triangular motifs. The whole hall is lit in warm gold, the blues of the columns and collar the only cool notes against it."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ELIZABETH"] =
    "Elizabeth I, by the Grace of God Queen of England, France, and Ireland, Defender of the Faith, sits on a tall carved throne flanked by two candelabras on stone plinths, their tapers unlit. A canopy of state rises behind her, heavy red velvet pulled back in folds by tasseled cords of gold, the darkness of the chamber beyond barely visible. Her hair is piled high in tight curls of reddish blond, bound with a small jeweled coronet; her collar is the stiff open ruff of the late Tudor court. Her gown is gold brocade embroidered in black, the bodice close-cut and jeweled, the sleeves puffed at the shoulder and tapering to lace cuffs, the skirt spread wide over a farthingale. Long ropes of pearls cross her breast and hang from her waist, worn in her time as a device of virginity. Her pale hands rest on the arms of the throne."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_SELASSIE"] =
    "Haile Selassie I, Emperor of Ethiopia, Elect of God, Conquering Lion of the Tribe of Judah, stands in a long reception hall of his palace, under a pale coffered ceiling. Tall windows line the wall to his right, and a crystal chandelier hangs overhead. He is slight and upright, dark-bearded, his hair cropped close. He wears a dark military tunic buttoned to the throat, plain dark trousers, and a wide black leather waist belt. Across his right shoulder and down to his left hip runs a broad emerald green moire sash, the riband of the Order of Solomon's Seal. Four rows of miniature ribbons cluster high on his left breast, campaign and honour decorations accumulated across his reign. Below them hang two large breast stars of senior imperial orders, eight-pointed and worked in gold and enamel. His left hand rests at his side, his right holds a pair of gloves. To his left stands the imperial throne: a high-backed chair upholstered in pale cream and blue, its crest carved into an arched crown and draped with an embroidered cloth, set on a red patterned carpet that runs the length of the hall. Pale upholstered chairs line the walls behind him, receding into the room."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_NAPOLEON"] =
    "Napoleon Bonaparte, Emperor of the French, sits astride a pale grey horse in a twilit field of dry grass, a reddish-brown sky and bare trees behind him. He wears a dark blue coat with heavy gold epaulettes, a white waistcoat, white breeches, and tall black riding boots. His bicorne is worn athwart, the two points turned to his shoulders in the orientation he favored to set himself apart from his officers. The horse's bridle is red leather studded with gilt; the saddlecloth beneath is trimmed red and gold. The composition recalls Jacques-Louis David's Napoleon Crossing the Alps, though stilled: no rearing charger, no pointing hand, only a figure alone in the landscape at dusk."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_BISMARCK"] =
    "Otto von Bismarck, Minister President of Prussia and First Chancellor of the German Empire, stands in a tall state room lit by daylight pouring through leaded windows behind him, each pane divided into small squares by slender muntins. Heavy crimson drapery is swagged and tied back at each window in deep folds, its inner lining a darker red. The floor is polished to a mirror and catches the window light in long pale bands. To his left, a small side table holds a white globe lamp. He is tall and broad-shouldered, bald on top with a close fringe of silver-grey hair at the sides and back, and wears a heavy white moustache, long and swept outward at the tips. His coat is a dark double-breasted military frock in deep slate, fastened down the chest by two parallel rows of gold buttons, the standing collar trimmed in gold, the shoulders weighted with heavy gold bullion epaulettes whose fringe hangs to the upper arm. Just below the collar hangs a small pale cross on a dark ribbon, the Pour le Mérite, Prussia's highest military order of merit. He stands three-quarters to the viewer, upright and still, his gaze fixed past the viewer's shoulder."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ALEXANDER"] =
    "Alexander the Great, King of Macedon and Hegemon of the Hellenes, sits astride his solid black stallion, Bucephalus, reining him in on a green upland meadow with ranges of grey mountains to either side and a single snow-capped peak rising at the right. He is young and clean-shaven, his brown hair parted at the center and swept up from the brow in an anastole, a lifted forelock that became a signature of his portraits. He wears a linothorax, Hellenistic body armor of layered linen and leather, faced with gilt plate, its shoulder yokes tied down at the chest by short cords. At the center of the breast, a square gilt plaque carries a gorgoneion, the head of Medusa in relief. From the shoulders and from the belted waist hang pteruges, rows of stiffened leather strips that protect the upper arms and thighs, each strip edged in red and tipped with a gold stud. His arms are bare, a broad gold band on the right wrist; he wears no helmet and carries no visible weapon. The horse's tack is dark leather worked with red, the browband and cheekpieces studded, a single rein drawn across the neck in his left hand. Beneath the saddle, a dappled leopard-skin drapes the horse's flank, paws still attached."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ATTILA"] =
    "Attila, King of the Huns, sits on a high-backed wooden throne atop a raised dais, the hall around him lit in deep reds and gold. He leans back at his ease, one leg crossed over the other, a bared sword laid across his lap; one hand rests on the blade, the other holds a goblet. His tunic is red and long-sleeved, bordered in gold, worn over dark blue trousers tucked into tall soft-leather boots trimmed with fur at the cuff. A conical cap of dark fur set with a gold band sits on his head. He is bearded and long-moustached, his face half-lit from the right. The throne's armrests end in carved lion heads, and a heavy fur is thrown over the back. Behind him, a wall of red drapery is flanked by panels hung with round bronze discs of graduated size, the firelight catching in them. To the right of the dais, a tall iron candle stand burns with a single taper. Beyond it on the floor, a large brass bowl bristles with the hilts of sheathed swords stood upright. Past that, an open wooden chest spills coins across a patterned carpet."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_PACHACUTI"] =
    "Pachacuti Inca Yupanqui, Sapa Inca of Tahuantinsuyu, sits on a high stone throne on a terrace above Machu Picchu, the throne carved with rows of interlocking geometric motifs picked out in gold and red. Above him to his right, fixed to a stone pillar, a great gold sun disk shows a stylized human face at its center within a ring of rays radiating outwards. Bare peaks rise steeply to his left, and low thatched buildings are laid out on stepped agricultural platforms below. He wears a mascapaycha, a red woolen fringe that falls across the forehead as the emblem of Inca sovereignty, bound by a llauto, a multicolored headband, and crowned with a spray of upright red and dark feathers. His hair is black and shoulder length. Around his neck hangs a heavy gold disk pectoral. His tunic is a sleeveless knee-length garment patterned in a bold black and white checkerboard with a red and gold yoke at the chest. Below the knee his legs are bound with red fringed cords. In his right hand he holds a tall staff topped by a gold bird figure, its shaft hung with tiered red tassels."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_GANDHI"] =
    "Mohandas Karamchand Gandhi, Mahatma, leader of India's independence, stands on an Indian coast of dry yellow grass, rocky headland, and pale sea. He is thin, bald, bespectacled, with a close-cropped grey mustache. He wears the dress of his later life: a plain white dhoti wrapped at the waist, a shawl draped across one shoulder and under the opposite arm, his chest bare. The cloth is undyed and hand-spun, a deliberate rejection of British cloth that became the emblem of his movement. The setting recalls the long walks he made toward the sea during the struggle for independence, a solitary figure at the edge of the subcontinent."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_GAJAH_MADA"] =
    "Gajah Mada, Mahapatih of the Majapahit Empire of Java, stands at the edge of a flooded rice paddy, the water mirror-bright between low ridges of green. Behind him, dense tropical forest climbs a hillside wrapped in pale mist, and from that mist rises the slender stepped silhouette of a candi, a red-bricked temple tower, its tiered roof dissolving into cloud. He is broad-shouldered and bare-chested, his dark hair drawn up into a topknot, a small tuft of beard at the chin. Gold bands clasp each bicep and each wrist. A wide belt sits high on his waist, fastened with a large scalloped gold plaque worked in the floral Majapahit style. Below the belt a red sarong is wrapped and knotted at the front, the folds falling in heavy panels over a yellow under-cloth that shows at the hem. At his right hip, slung from a cord through the belt, hangs a sheathed kris whose dark wooden scabbard tapers to a narrow point, hilt jutting forward at a canted angle."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_HIAWATHA"] =
    "Hiawatha, founder of the Haudenosaunee Confederacy, stands in a sunlit clearing, a large grey boulder rising at his shoulder and slender trunks of beech and birch receding into green undergrowth behind him. He is bare-chested and lean, his skin warm brown in the dappled light. His hair is styled in a scalplock, the sides of the head shaved close and a narrow ridge of dark hair running front to back along the top, with two upright feathers fixed at the rear. Bands of dark paint ring each upper arm. A close-fitting choker of white shell beads, a wampum, sits at his throat, and a single strap crosses his chest from the right shoulder to the left hip, supporting a quiver of arrows whose fletched ends rise past his shoulder. At his waist a breechcloth of pale tan deerskin hangs in a long front flap to mid-thigh. Fringed deerskin leggings sheathe his calves from ankle to knee, tied below the knee and left open at the thigh where the breechcloth covers him. He stands barefoot on the packed earth of the clearing, arms at his sides, the forest light falling across his right side."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ODA_NOBUNAGA"] =
    "Oda Nobunaga, daimyo of the Oda clan and first of the great unifiers, stands in a rolling green country of tall grass and scattered white stones, a range of blue mountains receding to the horizon under a bright sky of piled cloud. His head is shaven across the pate in the sakayaki manner, brow and top shaved so a helmet would sit cool and steady, the remaining hair gathered behind. He wears a close mustache and a short chin beard. His armor is tosei gusoku, a modern Sengoku-era harness: lacquered iron plates laced in horizontal rows by silk cords, the cuirass and skirt plates bound in alternating bands of dark blue and vermilion. The shoulder guards hang in the same laced plates over each arm. Over it he wears a sleeveless tan battle coat, its front panels open to show the laced cuirass beneath. A broad red sash is knotted at his waist, a sword thrust edge-up through it; at his right side hangs a second sword, his right hand on its hilt. Together they are the daisho, the paired long and short swords carried by every samurai. Rising from behind his right shoulder, carried across his back, is the long dark stock and slender barrel of a tanegashima, the matchlock firearm whose mass adoption Nobunaga is remembered for. He stands alone in open country, only the grass, the stones, and the far mountains around him."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_SEJONG"] =
    "Sejong the Great, fourth king of the Joseon dynasty, sits centered on a raised wooden dais in the throne hall, an open book held in both hands at his lap. He wears a gonryongpo, a red silk dragon robe worn by Joseon kings, the chest and shoulders worked in gold roundels of four-clawed dragons and bordered in gold scrollwork. A broad jade-set belt crosses his waist. On his head is an ikseongwan, a stiff black gauze cap with two small upturned wings rising from the back like folded leaves. He is clean-shaven but for a trim dark mustache and a short beard at the chin. Behind him rises the Irworobongdo, the sun-moon-and-five-peaks folding screen set behind every Joseon throne, where the king was the sun to the queen's moon: a white moon disk at upper left, a red sun disk at upper right, jagged peaks in deep green, and dark red pines spreading along the lower register. The throne itself is lacquered red, its side panels carved with medallions of tigers. Red lacquered balustrades and posts frame the dais to either side; paper lanterns hang at the edges of the hall, glowing yellow; a short flight of stone steps descends toward the viewer."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_PACAL"] =
    "K'inich Janaab' Pacal, K'uhul Ajaw of Bʼaakal, the Holy Lord of Palenque, stands on the terrace of a limestone palace above his capital at midday, stepped pyramid temples rising from the jungle beyond, their roofcombs carved and weathered to a pale rose. Behind his shoulders spreads a great backrack, a wooden frame fanned with long quetzal tail feathers in bands of green, blue, and deep red, mounted over a rectangular plaque of carved and painted glyphs. His headdress is tall and tiered, crowned with more quetzal plumes. His hair falls long and dark to the shoulder. A wide collar of carved jade plaques lies across his chest, a square jade pectoral hangs at its center, and jade ear flares pierce his lobes. A beaded belt gathers a kilt of knotted cloth and feathers at the waist, knee-length fringes of long feathers hang to either side, and his sandals are strapped high up the calf. In his left hand he grips the manikin scepter of K'awiil, a tall staff topped with a small carved head of the lightning deity whose effigy Maya rulers held as the emblem of kingship. To his left, at the edge of the terrace, stands a wide stone brazier, its rim ringed with stubs of burned offerings. The city beyond recedes into haze, pyramid after pyramid stepping down toward a river plain."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_GENGHIS_KHAN"] =
    "Genghis Khan, Great Khan of the Mongols, sits mounted on a black horse on the open steppe, shown from the waist up and turned three-quarters to the viewer. His helmet is tall and conical, rising to a sharp finial, its dark browband and cheek flaps framing a thin mustache and a small tuft of beard at the chin. His armor is riveted Mongol cavalry harness, the chest dominated by a large round bronze boss stamped with a coiling design; broad pauldrons sit over the shoulders, and studded bands wrap the upper arms. A dark cloak falls from his shoulders, its lining a muted purple where it drapes behind the saddle. The horse's tack is plain leather, a simple bridle with nothing but a browband and forward-gathered reins. Behind him, low green hills roll under a pale overcast sky; on the middle slope stands an encampment of gers, the round white felt tents of the Mongols, pale specks of livestock scattered on the grass around them."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_AHMAD_ALMANSUR"] =
    "Ahmad al-Mansur, Saadian Sultan of Morocco, stands at the edge of a Saharan encampment under a deep blue sky. A thin crescent moon and scattered stars hang above low dark ranges on the horizon. He is bearded, his skin warm in the lamplight, his gaze level and turned toward the viewer. He wears the layered dress of the Maghreb: a long white djellaba, an ankle-length hooded robe of North Africa. Over it drapes a selham, a fine wool cloak of princes and rulers, its hood lying back between his shoulder blades. A white turban is wound around his head. At his chest hangs a rectangular embroidered panel in cream and gold, patterned in the interlaced geometry of Islamic ornament. A broad sash of vertical red and cream stripes is wrapped twice around his waist and knotted at the front, the ends tucked under. Behind him and to the left, a great rounded caravan tent of dark striped cloth glows from within, its open flap spilling warm orange light onto the sand; two camels rest on the sand beside it. A smaller light burns further off, and a cluster of date palms rises against the hills."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_WILLIAM"] =
    "William I, Prince of Orange, father of Dutch independence, stands in a tiled chamber lit by a tall leaded-glass window on the left, its small diamond panes framed by heavy red drapery drawn back at the side. The floor is laid in black and white marble squares. Behind him on the far wall hangs a gilt-framed landscape painting of the low country under a heavy sky, a river winding through flat green fields toward a distant town. To his right, a wooden stool carries a terrestrial globe, its meridian ring of brass catching the window light. To his left, a writing table dressed in a red cloth bears an open leather-bound book and loose sheets of paper, and behind it stands a high-backed chair upholstered in blue. The whole interior recalls the scholars' rooms of Vermeer's Geographer and Astronomer. He is a bearded man in middle age, dark hair cropped short under a small flat cap, mustache and forked beard trimmed close, a broad white pleated ruff standing out at his throat. Over his shoulders hangs a long black cloak, pushed back on the right to free his arms. His doublet is a dull gold figured silk, close-cut to the torso, the front buttoned in a single line. His breeches are paned trunk hose, built from long vertical strips of red and white cloth arranged in alternating stripes over a fuller lining and ending mid-thigh. Plain dark hose cover the lower legs and meet low leather shoes on the checkered floor. In his right hand he holds a baton of office, raised at chest height; his left hand rests near his hip, where a sword hilt is just visible under the fall of the cloak."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_SULEIMAN"] =
    "Suleiman the Magnificent, Kanuni the Lawgiver, Sultan of the Ottomans, stands in Topkapi Palace beneath a ribbed dome, a hall of pointed arches faced in blue-and-white Iznik tile. Shafts of daylight fall from unseen windows across the pale stone columns behind him. He is bearded, dark-eyed, his mustache and beard close-trimmed around a thin mouth. His turban is the tall, round kavuk for which he was known, a great wrapping of white cloth bound around a conical frame and rising well above his brow. At its top rises a sorguç, a green plume that marks the sultan's rank. Over an inner robe he wears a long kaftan of yellow silk woven with a pale tracery of vines and rosettes, the front opened to the waist. A wide band of soft grey fur trims its full length, marking it as a kapanice, the highest robe of honor. A dark sash crosses the kaftan at the waist. In his right hand, held upright against his chest, is a bound volume in dark leather. His other hand rests at his side. The hall behind him recedes into shadow between the tiled arches."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_DARIUS"] =
    "Darius I, the Great, King of Kings of the Achaemenid Empire, stands atop a low flight of steps at the head of a great hall, a shaft of light falling on him from above. He is broad-shouldered and full-bearded, the beard long, square-cut, and tightly curled. On his head is the kidaris, the tall crenellated crown of the Persian kings, a gold cylinder ringed with square merlons. His robe is a long saffron-yellow gown that falls to his feet, banded at the chest, cuffs, and hem with red and gold embroidery. A red sash gathers it at the waist. Heavy gold armlets clasp each bicep. Flanking him on pedestals to either side rise two colossal lamassu, winged bulls, their bodies and folded wings covered in gold, the guardian figures of the Gate of All Nations at Persepolis, here the human-headed version pared back to the bull alone. The back wall is carved in low relief with a procession of figures in long robes and soft caps, after the tribute-bearer reliefs of the Apadana staircase. The stone of the platform and steps is a pale blue-green, picked out with gold bosses at the corners."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_CASIMIR"] =
    "Casimir III the Great, King of Poland and last of the Piast kings, stands in the mouth of a stone gatehouse lit by iron wall sconces whose flames throw a warm red-gold light across the masonry. He is broad-shouldered and full-bearded, the beard dark and trimmed close, his gaze level. His crown is a gold arched circlet set with red stones, its arches closing above in a jeweled finial. Around his shoulders lies a broad tippet of white ermine, the fur worked with small black tail-tufts. Beneath it his mantle is a long crimson robe buttoned down the chest in a line of small gold studs and belted at the waist with a wide gilt belt. In one hand he holds a golden scepter upright at his chest; at his hip hangs Szczerbiec, the Piast sword of state. To either side of him, heavy iron chains descend from the upper darkness along the inner faces of the gatehouse. Behind him, set in the archway at the back of the chamber, a red panel bears the crowned White Eagle of Poland, its wings spread. The eagle is rendered in dark silhouette on the red field rather than the usual silver. The stone is massive and close-fitted, the light pooled on the king and falling off sharply into the shadowed vaults on either side."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_KAMEHAMEHA"] =
    "Kamehameha the Great, unifier of the Hawaiian Islands and first Mo'i of the kingdom, stands barefoot on a white-sand beach, the turquoise shallows of a sheltered bay behind him and a dark forested ridge rising beyond. He is tall and heavily built, bare-chested, his skin deep brown in the tropical sun. Over one shoulder hangs an ahu'ula, a feather cloak of Hawaiian ali'i, deep red and falling nearly to his ankles. A broad sash of the same red crosses his chest from the left shoulder, its yellow borders set with small geometric blocks of red. A matching panel of red and yellow hangs at the front of his malo, a loincloth wrapped at the hips. On his head sits a mahiole, a low crested helmet with a narrow fore-and-aft ridge rising from brow to nape, worked in red with yellow striping and a yellow band at its base. In his right hand he holds a tall wooden spear, its head barbed; his left arm hangs at his side. To his right, drawn up on the sand, lie two wa'a kaulua, Polynesian double-hulled voyaging canoes, their twin hulls joined by lashed crossbeams. The sails are triangular, the point at the mast foot and the upper edge curving outward in a long U; the canvas is pale and patched. A third canoe rides at anchor further out in the bay. On the shore behind his left shoulder stands a thatched hale, a Hawaiian house of pole frame and dried-grass roof, half shaded by the fronds of coconut palms. The sky above the ridge is blue with high white cloud."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_MARIA_I"] =
    "Maria I, Queen of Portugal, the Algarves, and of Portuguese dominions beyond the sea, stands on the terrace of the Palácio da Pena at Sintra, a pale stone gallery under a row of heavy Romanesque arches. The Atlantic opens beyond their columns. Her gown is deep blue silk. The bodice is close-fitted with a pointed waist, the elbow-length sleeves finished in white cuffs, the skirt full over panniers and falling in broad folds to the stone. A short red cape is fastened at her shoulders and trails behind her. Across her chest runs a wide white sash edged in red, the sash of the Portuguese Order of Christ, worn by Portuguese sovereigns as Grand Master. A band of jeweled ornament is set down its front. Her dark hair is dressed high, piled above the brow and fixed with an aigrette, a small black ornament pinned with an upright feather. Her right hand rests at her side on the hilt of a slender scepter whose dark shaft falls against the blue of her skirt. To her right, past the balustrade, a narrow sea inlet runs between red cliffs. Two Naus, square-rigged Portuguese sailing ships, are anchored in the channel with furled canvas. To her left rises a yellow-walled keep crowned by a bulbous dome of gilded and tiled bands. Crenellated yellow ramparts step down toward the terrace where she stands. The sky is clear, the afternoon light is bright off the Atlantic, and the arches frame her against water on one side and royal architecture on the other."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_AUGUSTUS"] =
    "Augustus Caesar, first emperor of Rome, sits on a curule-style seat between two bronze sphinx heads, their smooth faces turned outward. He is clean-shaven with short dark hair combed forward over the brow, the fringe of the Prima Porta tradition. A toga picta, a ceremonial purple toga worn at a Roman triumph, is wrapped over his white tunic and drawn across the lap and up over the left shoulder. The neckline of the tunic is bordered in gold. His right hand rests open on one of the sphinx heads; the left lies loose across his knee. Behind him, a dim hall of dark red walls is set with fluted columns and hung with vertical banners of red and gold. On the rear wall, a round bronze medallion bears a lion's head in relief. Shafts of pale daylight fall from the left across his face and chest, leaving the far side of the hall in shadow; two small braziers on iron stands at either side of the throne burn low."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_CATHERINE"] =
    "Catherine II, Empress and Autocrat of All the Russias, stands in the Hall of Light, the Great Hall of the Catherine Palace at Tsarskoye Selo. Her body is turned three-quarters to the viewer, her gaze level. Her dark hair is drawn up and dressed high in the late-eighteenth-century European court fashion. A small jeweled diadem binds it at the top, its points suggesting the tall fleur-shaped arches of the Great Imperial Crown of Russia in miniature. Her gown is court dress of ivory silk: a close-cut bodice with a gold-embroidered central panel down the front, puffed half-sleeves of deep blue trimmed at the shoulder with bands of white ermine. A full skirt spreads below, embroidered in gold with the double-headed eagle of the Russian imperial arms scattered as a repeating motif. Across her body from right shoulder to left hip runs a wide pale blue moire sash, the riband of the Order of Saint Andrew the First-Called. Tall arched windows down the right wall are hung with pale blue curtains drawn back in swags, shafts of daylight falling in visible bars across a black-and-white marble floor polished to a mirror. On the left wall a run of gilded rococo carving, scrolled and foliate, frames mirrored panels."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_POCATELLO"] =
    "Pocatello, chief of the Northwestern Shoshone, sits on a cairn of weathered red boulders at the edge of an intermountain basin, a flat sagebrush plain stretching behind him to low mesas silhouetted on the horizon beneath a dusk sky of rose and pale violet. He is broad-shouldered, his long black hair parted at the center and falling to the chest, with one upright eagle feather fixed at the back of the head. A second dark feather rises behind his shoulder from the quiver strapped to his back. A short wooden bow is slung across alongside the quiver, its upper limb jutting above his right shoulder. In his right hand he holds a long spear planted butt-down against the rock, the shaft wrapped with hide and trailing a dark tuft near the head. Over his torso he wears a fur vest, crossed by a wide strap of tanned hide worked in rows of beadwork running from the right shoulder to the left hip, a short knife sheath hanging at its lower end. His upper arms are wrapped with stacked silver bands. From the waist down he wears dark fringed hide leggings falling to the ankle, and a breechcloth between them. His left hand rests open on his thigh; his posture is still, weight settled on the stone. The light is low and warm, catching the red of the rocks and the edge of the spear. The plain runs out behind him into the Great Basin, the Shoshone homeland between the Rockies and the Sierra."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_RAMKHAMHAENG"] =
    "Ramkhamhaeng the Great, King of Sukhothai, stands in a sunlit palace garden. The green haze of a tropical forest and the pale silhouettes of distant chedis, bell-shaped Buddhist stupas of Thailand, rise through a low mist behind him. He is slender and bare-chested, his skin warm brown, his face turned slightly to his left with a faint smile. His crown is tall, tiered, and pointed, rising to a slender spire: a chada, the conical crown of Thai kings. A wide gold pectoral collar lies across his shoulders and chest, worked in scrolling repousse and set at the center with a single red stone; narrower gold bands clasp each upper arm. A white silken sash is wound and knotted at his waist, the twisted ends falling to his thighs. Beneath it he wears a wrap-cloth of deep red patterned in gold, with a darker under-layer visible at the hem. To his right, at the edge of a still pond scattered with pink lotus blossoms and their broad flat pads, stands a small stone sculpture: a serene Buddha head, eyes lowered, set upon a lotus-bud pedestal. A pale sand path curves away to his left between banks of red-flowering shrubs, leading back toward the misted towers of the capital."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ASKIA"] =
    "Mohammad I, Askia the Great of Songhai, stands on a rocky bluff at sunset with a long blade shouldered and a burning city at his back. He is dark-skinned, close-bearded, his eyes fixed on the viewer. His head is wrapped in a tagelmust, a pale cream Sahelian turban wound high and gathered at one side. Over his shoulders falls a long crimson boubou, a wide-sleeved robe of the West African nobility, its front panel and chest embroidered in dense patterned bands of gold and dark thread. Beneath it a pale sash is wrapped around his waist and knotted so the ends hang loose at the hip, over trousers in the same crimson as the robe. He holds the sword by its hilt in his right hand and lets the blade rest back along his shoulder; it is long and straight-backed with a faint curve toward the tip. To his right the land falls away to a plain under a red-orange sky, a dark mountain silhouetted against a low sun. To his left a city burns: mudbrick walls and a tall square minaret studded with rows of protruding wooden toron, palm beams left jutting from the plaster. Flames climb the tower and roll through the streets below it; smaller fires scatter across the plain between the city and the cliff where he stands."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ISABELLA"] =
    "Isabella I, Queen of Castile and León, Queen consort of Aragon, stands in one of the pillared galleries of the Alhambra at Granada, its arcade opening onto a garden of clipped hedges and potted topiaries, hills fading into haze beyond. Slender paired columns with carved capitals rise behind her into lobed and scalloped arches filled with fretwork, the spandrels above them carved in dense geometric and vegetal stucco in pale gold and sand tones. She is slight, pale, her hands folded one over the other at her waist. Her head is covered in the Castilian fashion of her court: a white wimple draped close under the chin and across the throat, a white veil fitted over the top of the head, and above that a small closed crown of gold set with red and green stones. Over her shoulders hangs a long red mantle lined and edged in gold, falling open at the front. Her gown beneath is cream brocade worked in a dark repeating pattern, close-bodiced, with a gold-bordered panel down the center of the skirt. At her breast a red jewel is pinned where the mantle parts. Low warm afternoon light catches the stucco of the arcade and the pale stone of the gallery floor."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_GUSTAVUS_ADOLPHUS"] =
    "Gustavus Adolphus, King of the Swedes, Goths, and Wends, the Lion of the North, stands in a gilded palace chamber. Beside him a deep hearth burns with split logs, low and bright. He is tall and heavily built, with a full reddish beard worn to the chest and a thick upturned mustache, his hair swept back from a high forehead. He wears a blackened steel cuirass, chased with gilt bands at the edges and along the central ridge, fitted over a buff coat of thick, pale, oiled ox hide. The armor continues downward into articulated steel tassets that flare to mid thigh over a yellow underskirt. A broad sash of turquoise silk crosses from his right shoulder to his left hip, knotted and falling in a loose fold against the breastplate. Small lace cuffs show at his wrists, and a frill of pale lace edges the breeches above his boots. He stands with his weight set back, each gloved hand resting on a field baton planted point-down on the floor in front of him. Behind him the fireplace surround is carved and gilt, the mantel banded with Baroque acanthus scrollwork. To the left, two gilt-framed paintings hang against a wall of green and gold damask. The nearer shows a bearded man in dark armor, Eric XIV, an earlier king of Sweden. The farther shows a pale woman in a light court gown, Maria Eleonora of Brandenburg, Gustavus's wife. Beneath the paintings a polished dark wood table carries a shallow pewter bowl heaped with fruit, and a tall brass candelabrum rises at the table's near end, its tapers unlit. The room is lit almost entirely by the fire. The warm orange cast falls across the cuirass, the gilt plasterwork, and the right side of his face, leaving the far wall in shadow."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ENRICO_DANDOLO"] =
    "Enrico Dandolo, Doge of the Most Serene Republic of Venice, stands on a stone bridge over a canal at night, one gloved hand drawn up to his chest. He is old: a long grey beard falls to his chest, grey hair shows at his temples, and his face is deeply lined. On his head sits the corno ducale, a stiff horn-shaped ducal bonnet of rust-red brocade rising to a blunt point at the back, worn here over a close-fitting white linen camauro whose edge shows beneath it at the brow. Across his shoulders lies a heavy grey mantle trimmed in pale fur, falling open at the front and lined in the same rust-red as the cap. Beneath it he wears a long robe of deep red brocade girded at the waist with a knotted gold cord. The bridge's balustrade is wrought iron, its panels filled with slender pointed arches in the Venetian Gothic manner. Behind him the canal recedes into darkness, flanked by palazzi whose windows glow warm orange against the blue night. A narrow gondola is moored at the quay on the left, the starlit sky breaking through cloud above the rooftops."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_SHAKA"] =
    "Shaka kaSenzangakhona, King of the Zulu, stands in the open ground of a royal homestead, feet planted, shield held out at his left side and short spear at his right. He is bare-chested, dark-skinned, and heavily muscled, his torso crossed by slender cords strung with small beads. Around his head is an umqhele, a thick circular headband of spotted leopard fur marking royal and senior rank. Fixed to it at the brow stands an upright plume of white feathers tipped in red. At his waist hangs an apron of leopard skin falling over the hips, and beneath it a skirting of long pale fur tassels sways against his thighs. Bands of the same spotted fur wrap his ankles. In his left hand he carries an isihlangu, a tall pointed oval war shield of oxhide; its surface is mottled brown and white, a straight wooden stave running down its center and secured by leather loops. In his right hand, held low and ready, is an iklwa, a short-shafted stabbing spear with a long broad leaf-shaped blade. Behind him curves a row of iqukwane, domed grass-and-thatch beehive huts of a Zulu umuzi, their woven surfaces catching the sun. Flanking the clearing on either side rise wooden posts crowned with the skulls of long-horned cattle, the great sweeping horns still attached, wealth and sacrifice displayed at the gate. The ground is dry pale earth, a flat-topped mesa shows in the far distance, and the sky above is a clear pale blue streaked with thin cloud."
-- Economic Overview (F2 / Domestic Advisor): tab names, column labels,
-- group / row text consumed by CivVAccess_EconomicOverviewAccess.lua.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_TAB_CITIES"] = "Cities"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_TAB_GOLD"] = "Gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_TAB_HAPPINESS"] = "Happiness"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_TAB_RESOURCES"] = "Resources"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_POPULATION"] = "Population"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_STRENGTH"] = "Strength"
-- Vox Populi only: the Strength column is repurposed to per-city unhappiness.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_UNHAPPINESS"] = "Unhappiness"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_FOOD"] = "Food"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_SCIENCE"] = "Science"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_GOLD"] = "Gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_CULTURE"] = "Culture"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_FAITH"] = "Faith"
-- LekMod golden-age-points column (appears only on LekMod).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_GOLDEN_AGE"] = "Golden Age Points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_PRODUCTION"] = "Production"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_DEMAND"] = "Demand"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_ANNOT_CAPITAL"] = "capital"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_ANNOT_PUPPET"] = "puppet"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_ANNOT_OCCUPIED"] = "occupied"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_OCCUPIED_FLAG"] = "occupied"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_CITY_LABEL"] = "{1_Name} ({2_Annot})"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_CITY_LINE"] = "{1_Name}, {2_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_CITY_LINE_ANNOT"] = "{1_Name}, {2_Value} ({3_Annot})"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_GROUP_EMPTY"] = "no entries"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_PROD_NONE"] = "no production"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_PROD_CELL"] = {
    one = "{1_Turns} turn: {2_Name}",
    other = "{1_Turns} turns: {2_Name}",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_PROD_FULL"] = "{1_PerTurn} per turn, {2_Cell}"
-- Population and defense cells append a status clause: growth state on the
-- population cell (reuses CITY_GROWS_IN / CITY_STARVING / CITY_STOPPED_GROWING
-- via CitySpeech.growthToken), HP fraction on the defense cell.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_POP_CELL"] = "{1_Pop}, {2_Growth}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_DEF_CELL"] = "{1_Def}, {2_Hp}"
-- Food cell appends stored / threshold via CITY_FOOD_PROGRESS; culture cell
-- appends the next-tile countdown via CitySpeech.borderGrowthToken.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_FOOD_CELL"] = "{1_Food}, {2_Progress}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_CULTURE_CELL"] = "{1_Culture}, {2_Border}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_GOLD_TOTAL"] = "Total gold, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_INCOME_TOTAL"] = "Income, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_EXPENSES_TOTAL"] = "Expenses, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_GOLD_NET"] = "Net per turn, {1_Value}"
-- Mirrors the engine's "Penalty From Gold Deficit" tooltip: only present
-- when net gold per turn is negative (the engine debits science 1:1 against
-- the deficit), so the row is omitted entirely the rest of the time rather
-- than reading a misleading 0.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_SCIENCE_PENALTY"] = "Science lost from gold deficit, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_INCOME_CITIES"] = "Cities, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_INCOME_DIPLO"] = "Diplomacy, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_INCOME_RELIGION"] = "Religion, {1_Value}"
-- Engine renamed this from "Trade routes" to "City connections" in BNW
-- (TXT_KEY_EO_INCOME_TRADE = "Income From City Connections") to disambiguate
-- the legacy road-network gold (GetCityConnectionGoldTimes100, what this
-- row reads) from BNW's caravan trade-route system shown on the F4 Trade
-- Route Overview. Internal key keeps the legacy name to avoid churn.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_INCOME_TRADE"] = "City connections, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_EXPENSE_UNITS"] = "Units, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_EXPENSE_BUILDINGS"] = "Buildings, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_EXPENSE_IMPROVEMENTS"] = "Improvements, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_EXPENSE_DIPLO"] = "Diplomacy, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_TOTAL"] = "Total happiness, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_GROUP_HAPPY_SOURCES"] = "Happiness sources"
-- Luxuries header value is the full GetHappinessFromResources() total.
-- The drilldown contains the per-resource rows plus three bottom rows
-- (variety, multiplied bonus, misc) so the children sum to the header.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURIES"] = "Luxuries, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURY_VARIETY"] = "Luxury variety, {1_Value}"
-- Multiplied total of (per-luxury bonus rate * number of luxuries).
-- Lives as a bottom row in the Luxuries drilldown alongside the
-- per-resource entries, so the value's role as an additive contribution
-- (not a per-luxury rate) is clear from context.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURY_BONUS"] = "Bonus from luxuries, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURY_MISC"] = "Other luxury bonuses, {1_Value}"
-- City happiness wrapper drillable. Header value is the empire-wide sum
-- of three engine accessors (GetHappinessFromCities + GetHappinessFromBuildings
-- + GetExtraHappinessPerCity * GetNumCities) so the user gets the
-- aggregate up front and drills in for the breakdown.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_GROUP_CITIES"] = "City happiness, {1_Value}"
-- Engine "Local City Happiness". Per-city local happiness from buildings,
-- garrison, religion, and policy synergies; capped at city population.
-- Renamed because most happiness buildings (Colosseum, Theatre, Stadium,
-- etc.) feed THIS row, not the engine "Buildings" row -- the engine label
-- gets it backwards. Tooltip explains the engine source for cross-reference.
-- Per-city local happiness from buildings, garrisons, religion, and
-- policy synergies; capped at city population. Most regular happiness
-- buildings (Colosseum, Theatre, Stadium, Circus Maximus, Hotel) feed
-- this row.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_BUILDINGS_PERCITY"] = "Buildings, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_BUILDINGS_PERCITY_TT"] = "Happiness from buildings, garrisons, religion, and policy synergies in each city. "
    .. "Capped at city population."
-- Engine "City Buildings" -- niche bucket for empire-wide BuildingClass
-- synergies, the rare UnmoddedHappiness attribute, and the
-- happiness-per-X-policies wonder bonus. Most of these are wonder effects;
-- normal happiness buildings DON'T feed this row.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_WONDER_BONUSES"] = "Wonder bonuses, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_WONDER_BONUSES_TT"] = "Happiness from wonders with specialty effects: building-class synergies, "
    .. "unmodded happiness, or per-policy bonuses. Most happiness buildings "
    .. "feed Buildings (per city) above, not this row."
-- Residual row inside the Wonder bonuses drilldown. Empire-wide
-- BuildingClass synergies and the happiness-per-X-policies wonder bonus
-- don't decompose per city, so the per-city children sum to less than
-- the parent header for any player who owns those wonders. This row
-- carries the difference.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_WONDER_BONUSES_EMPIRE"] = "Empire-wide bonuses, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_TRADE_ROUTES"] = "Trade routes, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_CITY_STATES"] = "City-states, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_POLICIES"] = "Policies, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_RELIGION"] = "Religion, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_NATURAL_WONDERS"] = "Natural wonders, {1_Value}"
-- Engine "Free Happiness Per City" -- buildings/policies with the
-- HappinessPerCity attribute. Already multiplied by city count (engine
-- shows the multiplied total too).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_PERCITY_BONUSES"] = "Per-city bonuses, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_PERCITY_BONUSES_TT"] = "Happiness from buildings or policies that grant a flat amount per city you own. "
    .. "Multiplied by your city count."
-- Engine TXT_KEY_HAPPINESS_FROM_LEAGUES is "World Congress"; ignore the
-- internal "Leagues" naming and surface the BNW concept name to players.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_WORLD_CONGRESS"] = "World Congress, {1_Value}"
-- Difficulty handicap residual: total happiness minus all other listed
-- sources. Engine has no accessor; both engine and we back-compute it.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_DIFFICULTY"] = "Difficulty level, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_TOTAL"] = "Total unhappiness, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_GROUP_UNHAPPY_SOURCES"] = "Unhappiness sources"
-- Count leads with its noun ("8 cities") so the listener can't mistake
-- the count for the unhappiness amount; the second number is explicitly
-- nouned ("unhappiness 8.5"). Plural-aware so "1 city" / "N cities" both
-- read naturally. Engine row labels "# of Cities (N)" / "# of Occupied
-- Cities (N)" / "Citizens (N)" / "Occupied Citizens (N)" with the value
-- column carrying the unhappiness amount; we collapse both into one row
-- since speech has no left/right column distinction.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_NUM_CITIES"] = {
    one = "{1_Count} city, {2_Value} unhappiness",
    other = "{1_Count} cities, {2_Value} unhappiness",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_OCCUPIED_CITIES"] = {
    one = "{1_Count} occupied city, {2_Value} unhappiness",
    other = "{1_Count} occupied cities, {2_Value} unhappiness",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_POPULATION"] = {
    one = "{1_Count} citizen, {2_Value} unhappiness",
    other = "{1_Count} citizens, {2_Value} unhappiness",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_OCCUPIED_POP"] = {
    one = "{1_Count} occupied citizen, {2_Value} unhappiness",
    other = "{1_Count} occupied citizens, {2_Value} unhappiness",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_PUBLIC_OPINION"] = "Public opinion, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_PER_CITY"] = "Per city breakdown"
-- VP balance-model rows of the happiness tab (the row set mirrors the
-- top panel's happiness tooltip; rows shared with vanilla reuse the
-- keys above).
-- Headline totals under the citizen-needs model: happy citizens over
-- unhappy citizens is what the panel and the H key report; the vanilla
-- "Total happiness / unhappiness" keys above serve the surplus model.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_CITIZENS"] = "Happy citizens, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_CITIZENS"] = "Unhappy citizens, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_EVENTS"] = "Events, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_VASSALS"] = "Vassals, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_WARS_MAJORS"] = "Wars with major civilizations, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_IMPROVEMENTS"] = "Improvements, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_MILITARY_UNITS"] = "Military units, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_ANNEXED_CITY_STATES"] = "Annexed city-states, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_WAR_WEARINESS"] = "War weariness, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_OCCUPIED_POPULATION"] = "Occupied city population, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_PUPPET_POPULATION"] = "Puppet city population, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_FAMINE"] = "Famine, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_PILLAGED"] = "Pillaged tiles, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_ISOLATION"] = "Isolation, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_UNITS"] = "Units, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_DISTRESS"] = "Distress, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_POVERTY"] = "Poverty, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_ILLITERACY"] = "Illiteracy, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_BOREDOM"] = "Boredom, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_RELIGIOUS_UNREST"] = "Religious unrest, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_SPECIALISTS"] = "Specialists, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_PUPPET_SPECIALISTS"] = "Puppet city specialists, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_BUILDINGS"] = "Buildings, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_AVAILABLE"] = "Available"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_USED"] = "Used"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_LOCAL"] = "Local"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_IMPORTED"] = "Imported"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_FROM_CITY_STATES"] = "From city-states"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_EXPORTED"] = "Exported"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_NA"] = "n/a"
-- Victory Progress (F8 / Who is winning): two-tab layout. Tab 1 is the
-- score table (one row per civ, columns from DiploList's score-breakdown
-- tooltip); Tab 2 is the victory-conditions menu (Time, Domination,
-- Science, Diplomatic, Cultural). Score column headers reuse engine
-- TXT_KEY_VP_CITIES / _POPULATION / _LAND / _WONDERS / _TECH /
-- _FUTURE_TECH / _POLICIES / _GREAT_WORKS / _RELIGION / _SCENARIO1-4
-- so only the Total header and row-state suffix are mod-authored.
-- Disabled-victory and tooltip sentence strings reuse engine TXT_KEY_VP_*
-- keys directly.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_TAB_SCORE"] = "Score"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_TAB_VICTORIES"] = "Victories"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_COL_TOTAL"] = "Total"
-- Far-right host-action column on the Score tab, network-MP host only. Cell
-- and header share the action label; activation is a two-press confirm.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_COL_KICK"] = "kick"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_KICK_CONFIRM"] = "kick {1_Name}? Enter again to confirm"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_KICK_DONE"] = "kicked {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_ROW_LOST"] = "{1_Name}, capital lost"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_BUTTON_DOMINATION"] = "Domination"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_BUTTON_SCIENCE"] = "Science"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_BUTTON_DIPLOMATIC"] = "Diplomatic"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_BUTTON_CULTURAL"] = "Cultural"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_LABEL_VALUE"] = "{1_Label}, {2_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_TEAM_SUFFIX"] = "team {1_Num}"
-- Domination grid vassalage sentences (Vox Populi only). A vassal keeps its
-- own capital, so the conquest sentences would mislead; these name the
-- relationship instead.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_DOM_YOU_ARE_VASSAL"] = "you are a vassal of {1_Master}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_DOM_YOUR_VASSAL"] = "{1_Civ} is your vassal"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_DOM_VASSAL_OF"] = "{1_Civ} is a vassal of {2_Master}"
-- Plural driven by {1_Num} (count of boosters built for the spaceship,
-- vanilla allows up to 3).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_BOOSTERS"] = {
    one = "{1_Num} booster",
    other = "{1_Num} boosters",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_COCKPIT"] = "cockpit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_CHAMBER"] = "stasis chamber"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_ENGINE"] = "engine"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_NO_APOLLO"] = "{1_Name}, Apollo not built"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_APOLLO_BARE"] = "{1_Name}, Apollo built"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_APOLLO_BARE_SELF"] = "Apollo built, no parts"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_APOLLO_PARTS"] = "{1_Name}, Apollo built, {2_Parts}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_SELF_PARTS"] = "Apollo built, {1_Parts}"
-- Plural is driven by {2_Total}: "1 of 1 prerequisite researched" vs
-- "1 of 5 prerequisites researched".
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_PREREQ_PROGRESS"] = {
    one = "{1_Have} of {2_Total} prerequisite researched",
    other = "{1_Have} of {2_Total} prerequisites researched",
}
-- Demographics (F9): one row per metric, speaking name, rank, the active
-- player's value, then rival best (with civ name), average, and worst
-- (with civ name) -- vanilla column order. Metric name and unmet-civ /
-- "you of <Civ>" fillers reuse engine TXT_KEYs so the format key stays
-- pure positional substitution.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_ROW"] =
    "{1_Metric}, rank {2_Rank}, {3_Value}, best {4_BestCiv} {5_BestVal}, average {6_AvgVal}, worst {7_WorstCiv} {8_WorstVal}"
-- Alt+Up/Down review sections for a Demographics row: the same pieces the
-- flattened DEMO_ROW joins, kept discrete so the listener can step the self
-- standing, then each rival comparison, one at a time.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_SECTION_SELF"] = "{1_Metric}, rank {2_Rank}, {3_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_SECTION_BEST"] = "best {1_BestCiv} {2_BestVal}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_SECTION_AVERAGE"] = "average {1_AvgVal}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_SECTION_WORST"] = "worst {1_WorstCiv} {2_WorstVal}"
-- Vanilla's TXT_KEY_DEMOGRAPHICS_GOLD label is "GNP", which spells out
-- letter-by-letter in TTS and tells a non-economist nothing. Mod-authored
-- override only -- the engine label stays "GNP" for sighted players.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_LABEL_GOLD"] = "Gross National Product"
-- Culture Overview (Ctrl+C). Four-tab popup: Your Culture (per-city GW
-- management with click-to-move/view toggle), Swap Great Works (designate
-- swappable + foreign-offerings list + send), Culture Victory (per-civ
-- influence/tourism/ideology/public-opinion), Player Influence
-- (perspective picker + per-target modifier breakdown / level / trend).
-- Most enum-derived strings (influence levels, trend, public opinion)
-- reuse engine TXT_KEY_CO_* keys directly so phrasing matches what
-- sighted players see; mod-authored keys here only cover row formats,
-- action labels, and our drill-in framing.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_TAB_YOUR_CULTURE"] = "Your Culture"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_TAB_SWAP_WORKS"] = "Swap Great Works"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_TAB_VICTORY"] = "Culture Victory"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_TAB_INFLUENCE"] = "Player Influence"
-- Tab 1 (Your Culture).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_ANTIQUITY_SITES"] = "Antiquity sites: {1_Visible} visible, {2_Hidden} hidden"
-- Per-city label. {1_Name} already includes the capital/puppet/occupied
-- prefix when applicable (mirrors engine's CityDisplayName composition).
-- Plural is driven by {5_Total}: when the city has 1 great-work slot
-- ("1 of 1 great work") vs many ("3 of 5 great works").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_LABEL"] = {
    one = "{1_Name}, culture {2_Cul}, tourism {3_Tou}, great work {4_Filled} of {5_Total}",
    other = "{1_Name}, culture {2_Cul}, tourism {3_Tou}, great works {4_Filled} of {5_Total}",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_LABEL_DAMAGED"] = {
    one = "{1_Name}, culture {2_Cul}, tourism {3_Tou}, great work {4_Filled} of {5_Total}, damaged {6_Pct} percent",
    other = "{1_Name}, culture {2_Cul}, tourism {3_Tou}, great works {4_Filled} of {5_Total}, damaged {6_Pct} percent",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_PREFIX_CAPITAL"] = "capital"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_PREFIX_PUPPET"] = "puppet"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_PREFIX_OCCUPIED"] = "occupied"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_NO_BUILDINGS"] = "No great work buildings yet"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_NO_CITIES"] = "No cities"
-- Slot type words. Used as a fixed phrase ("art or artifact slot") on the
-- building label so the user knows what kind of work fits before drilling.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SLOT_TYPE_WRITING"] = "writing slot"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SLOT_TYPE_ART_ARTIFACT"] = "art or artifact slot"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SLOT_TYPE_MUSIC"] = "music slot"
-- Multi-slot building entry inside a city. Theming bonus shown when active.
-- Single-slot buildings collapse to one row (see CO_BUILDING_SINGLE_*).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_BUILDING_LABEL"] = "{1_Name}, {2_SlotType}, {3_Filled} of {4_Total}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_BUILDING_LABEL_THEMED"] =
    "{1_Name}, {2_SlotType}, {3_Filled} of {4_Total}, theming bonus plus {5_Bonus}"
-- Single-slot building rows. The building row is the slot; activation
-- runs the move state machine directly. No drill-in.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_BUILDING_SINGLE_FILLED"] = "{1_Name}, {2_SlotType}, {3_WorkName}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_BUILDING_SINGLE_EMPTY"] = "{1_Name}, {2_SlotType}, empty"
-- Per-slot leaf inside a multi-slot building. Slot index is 1-based.
-- The slot-type word lives on the parent label, not repeated per leaf.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SLOT_FILLED"] = "{1_Idx}, {2_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SLOT_EMPTY"] = "{1_Idx}, empty"
-- Work-class words used inside the slot tooltip ("art by ...").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_WORK_CLASS_WRITING"] = "writing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_WORK_CLASS_ART"] = "art"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_WORK_CLASS_ARTIFACT"] = "artifact"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_WORK_CLASS_MUSIC"] = "music"
-- Slot tooltip built from primitives. Replaces engine's GetGreatWorkTooltip
-- which packed fields together with no labels and stripped icons.
--
-- Three forms by work class:
--   AUTHORED — art works (Museum/Cathedral/Palace etc. slot type is
--     ART_ARTIFACT and accepts either kind, so the class word disambiguates).
--   NOCLASS  — writing and music. Their slot types (LITERATURE, MUSIC) only
--     accept that one class, so the parent row's slot-type word already
--     conveys it; repeating the class would just double up.
--   ARTIFACT — archaeology works. No human author; class word kept because
--     ART_ARTIFACT slots are ambiguous and need to distinguish from art.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_TOOLTIP_AUTHORED"] =
    "{1_Class} by {2_Artist}, {3_OriginCiv}, {4_Era}, plus {5_Cul} culture, plus {6_Tou} tourism"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_TOOLTIP_NOCLASS"] =
    "by {1_Artist}, {2_OriginCiv}, {3_Era}, plus {4_Cul} culture, plus {5_Tou} tourism"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_TOOLTIP_ARTIFACT"] =
    "{1_Class}, {2_OriginCiv}, {3_Era}, plus {4_Cul} culture, plus {5_Tou} tourism"
-- GW move flow feedback.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_MOVE_MARKED"] = "marked as move source"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_MOVE_PLACED"] = "moved"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_MOVE_CANCELED"] = "move source cleared"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_MOVE_TYPE_MISMATCH"] = "wrong slot type for current source"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_MOVE_EMPTY_SOURCE"] = "cannot move from an empty slot"
-- Tab 2 (Swap Great Works). Three top-level rows: your offerings (drills
-- into per-type pulldowns), available from other civs (drills into civ
-- groups, then into each civ's non-empty slots), trade item with state-
-- aware label.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_YOUR_OFFERINGS_LABEL"] = "Your offerings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_DESIGNATE_TYPE"] = "{1_Type}: {2_Current}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TYPE_WRITING"] = "Writing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TYPE_ART"] = "Art"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TYPE_ARTIFACT"] = "Artifact"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_NONE"] = "none designated"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_CLEAR_ENTRY"] = "Clear designation"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_FOREIGN_LABEL"] = "Available from other civilizations"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_FOREIGN_SLOT_FILLED"] = "{1_Type}: {2_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_NO_OFFERINGS"] = "No civilizations offering swappable works"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_FOREIGN_NO_SLOTS"] = "No swappable works"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TRADE_NOT_PICKED"] = "Pick a work from another civilization to swap for"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TRADE_NEED_DESIGNATE"] =
    "No {1_Type} designated to offer for {2_TheirName} from {3_TheirCiv}; designate one in your offerings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TRADE_READY"] =
    "Trade your {1_YourName} for {2_TheirName} from {3_TheirCiv}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_SENT"] = "swap sent"
-- Tab 3 (Culture Victory). BaseTable: row label is the civ short name,
-- columns expose the engine's seven-column victory data. Public Opinion and
-- Public Opinion Unhappiness cells append the engine's breakdown tooltip.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_INFLUENCED_OF"] = "{1_N} of {2_Total}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_NO_IDEOLOGY"] = "no ideology"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_OPINION_NA"] = "no public opinion"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_INFLUENCING"] = "Influencing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_TOURISM"] = "Tourism"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_IDEOLOGY"] = "Ideology"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_OPINION"] = "Public opinion"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_UNHAPPY"] = "Public opinion unhappiness"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_HAPPY"] = "Excess happiness"
-- VP balance model: the same column carries the approval percent instead
-- of a signed surplus, so the header and cell rename to match.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_APPROVAL"] = "Approval"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_APPROVAL_PERCENT"] = "{1_Value} percent"
-- Tab 4 (Player Influence). BaseTable: row label is the row civ's display
-- name, columns are the engine's six. Column 1 ("Change perspective") folds
-- the engine's perspective picker plus the perspective's overall-tourism
-- header into per-row cells: each cell carries that civ's overall tourism
-- generation, and Enter switches g_iSelectedPlayerID. Other column tooltips
-- surface the engine's breakdowns (modifier, influence percent decomposition,
-- bonuses-at-level callout, estimated turns to Influential).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TURNS_TO"] = {
    one = "estimated {1_N} turn to influential",
    other = "estimated {1_N} turns to influential",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_PERSPECTIVE"] = "Change perspective"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_LEVEL"] = "Influence level"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_PERCENT"] = "Influence percent"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_MODIFIER"] = "Tourism modifier"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_RATE"] = "Tourism rate on them"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_TREND"] = "Trend"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_PERSPECTIVE_CELL"] =
    "generating {1_N} tourism per turn, press enter to switch to this perspective"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_NOW_VIEWING"] = "now viewing from {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_PERCENT_CELL"] = "{1_N} percent"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_PERCENT_TOOLTIP"] =
    "your {1_Yours} tourism over their {2_Theirs} lifetime culture"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_MODIFIER_CELL"] = "{1_N} percent"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TREND_FALLING"] = "falling"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TREND_STATIC"] = "static"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TREND_RISING"] = "rising"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TREND_RISING_SLOWLY"] = "rising slowly"
-- D28 (VP): the by/from direction toggle on the Player Influence tab. The
-- perspective can be any met civ, so it is named rather than spoken as "you".
-- The folded output metric is tourism in the outgoing view, culture in the
-- incoming view (incoming influence is measured against your own culture).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_MODE_BY"] =
    "{1_Civ} influence on others, tourism output {2_N}, enter to flip to incoming"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_MODE_FROM"] =
    "influence on {1_Civ}, culture output {2_N}, enter to flip to outgoing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_PERCENT_TOOLTIP_FROM"] =
    "their {1_Theirs} tourism over your {2_Yours} lifetime culture"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TOGGLE_HELP_KEY"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TOGGLE_HELP_DESC"] =
    "Toggle between outgoing and incoming influence"
-- D27 (VP): the Historic Events tab. Event-category names reuse VP's own
-- TXT_KEY_CO_<type> keys; only the tab title, column, summary, and the two
-- trade-route row formats are mod-authored.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_TAB_HISTORIC"] = "Historic Events"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HISTORIC_COL_TOURISM"] = "Tourism generated"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HISTORIC_SUMMARY"] = {
    one = "{1_N} historic event, {2_Culture} culture per turn, {3_Tourism} tourism per turn",
    other = "{1_N} historic events, {2_Culture} culture per turn, {3_Tourism} tourism per turn",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HISTORIC_TRADE_LAND"] = "{1_From} to {2_To}, land trade"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HISTORIC_TRADE_SEA"] = "{1_From} to {2_To}, sea trade"
-- Hotkey help (BaselineHandler / map-mode help list).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HOTKEY_HELP_KEY"] = "Control plus C"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HOTKEY_HELP_DESC"] = "Open Culture Overview"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_DISABLED"] = "Culture Overview is disabled in this game"
-- Map settings overlay (Ctrl+M). Mirrors the minimap Map Options flyout:
-- the toggle labels themselves reuse the engine's TXT_KEY_MAP_OPTIONS_* /
-- TXT_KEY_STRAT_* keys, so only the screen title and hotkey help are
-- mod-authored here.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MAP_SETTINGS"] = "Map settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAP_SETTINGS_HOTKEY_HELP_KEY"] = "Control plus M"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAP_SETTINGS_HOTKEY_HELP_DESC"] = "Open map display settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAP_SETTINGS_HELP_DESC_CLOSE"] = "Close map settings"
-- League Overview (World Congress / United Nations). TabbedShell over the
-- engine's BUTTONPOPUP_LEAGUE_OVERVIEW: tab 1 status / members, tab 2 current
-- proposals (View / Propose / Vote modes), tab 3 ongoing effects.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_LEAGUE_OVERVIEW"] = "World Congress"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_HOTKEY_HELP_KEY"] = "Control plus L"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_HOTKEY_HELP_DESC"] = "Open World Congress overview"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_TAB_STATUS"] = "Status"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_TAB_PROPOSALS"] = "Proposals"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_TAB_EFFECTS"] = "Effects"
-- Tab 1 rows.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_RENAME"] = "Rename"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_MEMBER_YOU"] = "(you)"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_MEMBER_HOST"] = "host"
-- Plural driven by {1_N} (delegate count this member holds in the league).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_MEMBER_DELEGATES"] = {
    one = "{1_N} delegate",
    other = "{1_N} delegates",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_MEMBER_CAN_PROPOSE"] = "can propose"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_MEMBER_DIPLOMAT_VISITING"] = "Diplomat in their capital"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_NO_LEAGUE"] = "No World Congress"
-- Status pill clauses are pulled from engine keys verbatim
-- (TXT_KEY_LEAGUE_OVERVIEW_TURNS_UNTIL_SESSION / IN_SESSION / IN_SPECIAL_SESSION,
-- and the WORLD_LEADER_INFO_SESSION / _VOTES UN-only suffix), composed by
-- LeagueOverviewRow.formatStatusPill.
-- Tab 2 actions line.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_NO_ACTIONS"] = "No actions available this session."
-- Plural driven by {1_N} (proposals the player can submit this session).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSALS_AVAILABLE"] = {
    one = "{1_N} proposal available.",
    other = "{1_N} proposals available.",
}
-- Plural driven by {1_N} (delegates the player has not yet allocated
-- to a vote in the current session).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_DELEGATES_REMAINING"] = {
    one = "{1_N} delegate remaining.",
    other = "{1_N} delegates remaining.",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_NO_PROPOSALS_THIS_SESSION"] = "No proposals this session."
-- Proposal row composition.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_ENACT_PREFIX"] = "Enact: {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_REPEAL_PREFIX"] = "Repeal: {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSED_BY_CIV"] = "Proposed by {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSED_BY_YOU"] = "Proposed by you"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_ON_HOLD"] = "On hold"
-- Vote-state suffix appended to proposal row in Vote mode.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_STATE_LABEL"] = "your vote: {1_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_ABSTAIN"] = "abstain"
-- Yea / Nay are invariant in English ("1 Yea" / "5 Yea"); bundle stays
-- degenerate but lets a future translator pluralize for languages that
-- inflect the vote-label noun.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_YEA"] = {
    one = "{1_N} Yea",
    other = "{1_N} Yea",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_NAY"] = {
    one = "{1_N} Nay",
    other = "{1_N} Nay",
}
-- Cast-vote row used in Diplomatic Victory voting where each delegate slot
-- can name a specific civ. {1_N} is the count of votes cast (1 per
-- delegate); {2_Civ} is the civ they were cast for.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_FOR_CIV"] = "{1_N} for {2_Civ}"
-- Footer button labels reuse engine keys verbatim
-- (TXT_KEY_LEAGUE_OVERVIEW_RESET_PROPOSALS / _COMMIT_PROPOSALS /
-- _RESET_VOTES / _COMMIT_VOTES / _VIEW_ALL_RESOLUTIONS).
-- Slot picker (Propose mode).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_SLOT_EMPTY"] = "Empty proposal slot {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_SLOT_FILLED"] = "Slot {1_N}: {2_Body}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_SLOT_PICKER"] = "Proposal slot {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSE_SECTION_ACTIVE"] = "Active resolutions to repeal"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSE_SECTION_INACTIVE"] = "Resolutions to propose"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSE_SECTION_OTHER"] = "Other resolutions"
-- Mod prefaces for the GetResolutionDetails opinion sections. The engine
-- emits a verbose preface ("Based on our knowledge of other Civilizations'
-- desires, our count for this proposal stands at:") followed by bulleted
-- counts; we replace the preface with these terser strings and reorder so
-- the opinion lands before the resolution description (otherwise the user
-- has to wade through several sentences of help text to reach the live
-- counts that drive their vote decision). The propose-flow lists are flat
-- civ names, joined with commas mod-side rather than the engine's per-civ
-- bullets.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_COUNTS_PREFACE"] = "Our estimated count for this proposal stands at:"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSE_GRATEFUL_LIST"] = "Civs that would approve: {1_Civs}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSE_ANGRY_LIST"] = "Civs that would oppose: {1_Civs}"
-- View All sections reuse the engine's TXT_KEY_LEAGUE_OVERVIEW_*_RESOLUTIONS
-- keys directly (Enacted Resolutions / Possible Resolutions / Other Resolutions).
-- Religion Overview. TabbedShell over the engine's BUTTONPOPUP_RELIGION_OVERVIEW:
-- tab 1 Your Religion (status / beliefs / faith / great people / auto-purchase),
-- tab 2 World Religions (one row per founded religion plus OVERALL STATUS footer),
-- tab 3 Beliefs (one Group per religion / pantheon, drilling into beliefs).
-- Screen title and tab names reuse engine TXT_KEY_RELIGION_OVERVIEW and
-- TXT_KEY_RO_TAB_*; only the hotkey-help pair and the world-row composition
-- have no engine equivalent.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_HOTKEY_HELP_KEY"] = "Control plus R"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_HOTKEY_HELP_DESC"] = "Open Religion Overview"
-- "You are the founder of X" replaces the engine's bare "Founder of X" so
-- the status row reads as a sentence about the active player rather than a
-- column heading. {1_Religion} is the religion's localized name (custom
-- if the founder renamed it).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_STATUS_FOUNDER"] = "You are the founder of {1_Religion}"
-- Vox Populi only: religion control transfers with the holy city, so the
-- player may control a religion they did not found. Speak control, not
-- founding.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_STATUS_CONTROLLER"] = "You control the {1_Religion} religion"
-- Belief type word with " belief" suffix. The engine's TXT_KEY_RO_BELIEF_TYPE_*
-- ("Founder", "Follower", ...) reads as a noun about the player on its own;
-- the suffix disambiguates that this row is a belief slot of that type.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_BELIEF_TYPE"] = "{1_Type} belief"
-- World Religions row composition. Religion name leads; holy city and
-- founder follow as framing prepositions; trailing follower-city count is
-- the religion-level statistic ("Christianity, ..., 12 cities") sighted
-- players read in the engine row. The row is also a drillable group whose
-- children are cities following the religion -- the count is religion-level
-- (Game.GetNumCitiesFollowing across all civs), not a "how many entries
-- in this drilldown" count, so it stays.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_WORLD_ROW"] = {
    one = "{1_Religion}, holy city {2_HolyCity}, founded by {3_Founder}, {4_NumCities} city",
    other = "{1_Religion}, holy city {2_HolyCity}, founded by {3_Founder}, {4_NumCities} cities",
}
-- Vox Populi only: the world row attributes the religion to its current
-- controller (holy-city owner), not its founder; VP shows the controller.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_WORLD_ROW_CONTROLLED"] = {
    one = "{1_Religion}, holy city {2_HolyCity}, controlled by {3_Controller}, {4_NumCities} city",
    other = "{1_Religion}, holy city {2_HolyCity}, controlled by {3_Controller}, {4_NumCities} cities",
}
-- Community Patch World Religions extras: founding year, total followers, and
-- the active player's ownership share (counts against the totals already in
-- the row).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_FOUNDED"] = "founded {1_Date}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_FOLLOWERS"] = {
    one = "{1_N} follower",
    other = "{1_N} followers",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_YOU_HOLD"] = "you hold {1_Cities} cities, {2_Followers} followers"
-- Espionage Overview (BNW only). TabbedShell over the engine's
-- BUTTONPOPUP_ESPIONAGE_OVERVIEW: tab 1 agents (flat list, drill in for
-- actions), tab 2 cities (Your / Their groups, drill in for per-column
-- detail with engine tooltips), tab 3 intrigue messages. Screen title and
-- the Your / Their / Agents / View / Coup / Relocate row labels reuse
-- engine TXT_KEY_EO_* keys directly.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_HOTKEY_HELP_KEY"] = "Control plus E"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_HOTKEY_HELP_DESC"] = "Open Espionage Overview"
-- Events Overview (Vox Populi only). The chord and help entry register
-- only when the CP DLL is present; screen title, tab names, row text,
-- and sort options all reuse the Community Patch's own TXT keys.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EVENTS_HOTKEY_HELP_KEY"] = "Control plus Shift plus E"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EVENTS_HOTKEY_HELP_DESC"] = "Open Events Overview"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EVENTS_DISABLED"] = "Events are disabled in this game"
-- Vassal Overview (Vox Populi only). Chord and help entry register only
-- when the CP DLL is present; screen title, stat labels, schedule lines,
-- tooltips, and action buttons all reuse the Community Patch's TXT_KEY_VO
-- keys. The two tab names are ours (the vendor's list-pane header flips
-- between YOUR VASSALS and YOUR MASTERS; a tab name must hold still), as
-- is the as-vassal preamble line (the vendor has no role sentence).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VASSALAGE_HOTKEY_HELP_KEY"] = "Control plus V"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VASSALAGE_HOTKEY_HELP_DESC"] = "Open Vassal Overview"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VASSALAGE_DISABLED"] = "Vassalage is disabled in this game"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VO_TAB_CIVS"] = "Civilizations"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VO_TAB_DETAILS"] = "Details"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VO_VASSAL_OF"] = "You are a vassal of {1_Name}"
-- Corporations Overview (Vox Populi only). Chord and help entry register
-- only when the CP DLL is present; screen title, tab names, column
-- headers, status lines, and benefit labels all reuse the Community
-- Patch's TXT_KEY_CPO keys. Mod-authored keys cover what the vendor
-- renders without text: the monopoly state the vendor encodes as label
-- color, the owned-of-total count it shows as a bare fraction, the
-- flattened World Franchises tab name (the vendor nests it behind a
-- pulldown), and the corporation browser's status clauses (the vendor
-- dims unavailable rows instead of saying why).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORPORATIONS_HOTKEY_HELP_KEY"] = "Control plus Shift plus C"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORPORATIONS_HOTKEY_HELP_DESC"] = "Open Corporations Overview"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_TAB_WORLD_FRANCHISES"] = "World Franchises"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_STATE_GLOBAL"] = "global monopoly"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_STATE_STRATEGIC"] = "strategic monopoly"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_SHARE_STATE"] = "{1_Num}%, {2_State}, {3_Owned} of {4_Total} on map"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_SHARE"] = "{1_Num}%, {2_Owned} of {3_Total} on map"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_FOUNDED_BY"] = "founded by {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_CIV_LOCKED"] = "headquarters unique to another civilization"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_RESOURCE_SHARE"] = "{1_Resource}, you control {2_Num}%"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_NONE"] = "You have not founded a corporation"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_OFFICE_ROW"] = {
    one = "{1_City}, {2_Num} foreign trade route",
    other = "{1_City}, {2_Num} foreign trade routes",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_FRANCHISE_ROW"] = "{1_City}, {2_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_PERSPECTIVE_HELP_KEY"] = "Up from the column header row"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_PERSPECTIVE_HELP_DESC"] =
    "Select which civilization's resource shares the Monopolies table shows"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_TAB_AGENTS"] = "Agents"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_TAB_CITIES"] = "Cities"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_TAB_INTRIGUE"] = "Intrigue"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_DISABLED"] = "Espionage is disabled in this game"
-- Agent row. {1_Rank} is the engine's tier name (Recruit, Agent, Special
-- Agent, ...); {2_Name} is the spy's proper name; {3_Where} is either a
-- city name (when stationed) or the engine's "in your hideout" / "in
-- transit" phrase; {4_Activity} is the current mission verb from the
-- engine (e.g. "establishing surveillance", "stealing technology",
-- "rigging election"). The _TURNS variant adds the time remaining.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_LINE"] = "{1_Rank} {2_Name}, {3_Where}, {4_Activity}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_LINE_TURNS"] = {
    one = "{1_Rank} {2_Name}, {3_Where}, {4_Activity}, {5_Turns} turn",
    other = "{1_Rank} {2_Name}, {3_Where}, {4_Activity}, {5_Turns} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_KIA"] = "{1_Rank} {2_Name} killed in action"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_DIPLOMAT_TAIL"] = ", diplomat"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_ACTIONS_DISPLAY"] = "{1_Rank} {2_Name} actions"
-- City row pieces. Civ + city + potential + population + spy clause.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_CIV_LABEL"] = "civilization {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_CITY_LABEL"] = "city {1_City}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_POPULATION"] = "population {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_VALUE"] = "potential {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_BASE"] = "base potential {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_BREAKDOWN"] = "breakdown: {1_Items}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_UNKNOWN"] = "potential unknown"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_RIG_ELECTION_AVAILABLE"] = "city-state, election riggable"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_RIG_ELECTION_ACTIVE"] = "city-state, rigging election"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_CITY_AGENT_CLAUSE"] = "agent {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_CITY_DIPLOMAT_CLAUSE"] = "diplomat {1_Name}"
-- Intrigue row.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_TURN"] = "Turn {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_FROM_OWN"] = "from your spy {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_FROM_OTHER"] = "shared by {1_Leader}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_FROM_UNKNOWN"] = "unknown"
-- Move-agent sub.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_MOVE_DISPLAY"] = "Move {1_Rank} {2_Name}"

-- Vox Populi espionage (network points). The agent-row progress clause speaks
-- whichever value VP shows: a turn countdown here, or the active mission focus
-- / stored network points (those reuse VP's own keys). Security replaces the
-- vanilla potential meter on the city rows. The bonus tags mark each passive
-- bonus locked or unlocked in the network-point drillable; the sub display
-- names title the mission / counterspy / diplomat panels.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_PROGRESS_TURNS"] = {
    one = "{1_Turns} turn",
    other = "{1_Turns} turns",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_SECURITY"] = "security {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_BONUS_LOCKED"] = "locked"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_BONUS_UNLOCKED"] = "unlocked"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_MISSION_SUB"] = "{1_Rank} {2_Name} missions in {3_City}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_COUNTERSPY_SUB"] = "{1_Rank} {2_Name} counterspy focus"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_DIPLOMAT_SUB"] = "{1_Rank} {2_Name} diplomat in {3_City}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_UL_STRENGTH"] = "strength"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_UL_RANGED"] = "ranged strength"

-- Bookmarks: per-session digit-keyed cursor positions. Ctrl + 1-0 saves
-- the cursor cell, Shift + 1-0 jumps there (with scanner backspace return),
-- Alt + 1-0 speaks distance and direction (and capital-relative coord when
-- the scanner coord setting is on -- so empty / saved direction / coord
-- fragments stay byte-identical with the scanner's End readout).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_ADDED"] = "bookmark added"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_EMPTY"] = "no bookmark"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_KEY_SAVE"] = "Control plus a number key"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_DESC_SAVE"] = "Save a bookmark at the cursor in the matching slot"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_KEY_JUMP"] = "Shift plus a number key"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_DESC_JUMP"] =
    "Jump cursor to the bookmark in that slot, backspace returns"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_KEY_DIRECTION"] = "Alt plus a number key"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_DESC_DIRECTION"] =
    "Distance and direction from cursor to the bookmark in that slot"

-- Unit bookmarks: Ctrl+B switches the digit chords between map cells and
-- the player's own units. In unit mode Ctrl + 1-0 bookmarks the selected
-- unit, Shift + 1-0 selects it and brings it into view, Alt + 1-0 speaks
-- direction to its live plot. Mode resets to map on every game load.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_MODE_MAP"] = "map bookmarks"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_MODE_UNIT"] = "unit bookmarks"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_NO_UNIT"] = "no unit selected"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_BOOKMARK_ADDED"] = "unit bookmarked"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_BOOKMARK_ADDED_NAMED"] = "bookmarked {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_BOOKMARK_EMPTY"] = "no unit bookmark"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_BOOKMARK_GONE"] = "unit no longer exists"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_KEY_MODE"] = "Control plus B"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_DESC_MODE"] = "Switch between map and unit bookmarks"

-- Beacons: spatial-audio markers anchored at bookmarked cells. Ctrl+Shift
-- + 1-0 toggles the beacon for that slot. While a beacon is active, a
-- looping point source plays from the bookmark's position with the
-- cursor as listener: pan and pitch encode bearing, volume encodes
-- distance (silent past 30 hexes). The slot number is the same digit
-- the player pressed; phrasing leads with activated / deactivated so
-- the action verb is the distinguishing word per keystroke.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BEACON_ACTIVATED"] = "activated beacon {1_Slot}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BEACON_DEACTIVATED"] = "deactivated beacon {1_Slot}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BEACON_NO_BOOKMARK"] = "set a bookmark in this slot first"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BEACON_HELP_KEY"] = "Control plus Shift plus a number key"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BEACON_HELP_DESC"] = "Toggle a spatial audio beacon at the bookmark in that slot"

-- Message buffer: scrollable history of speech-worthy events
-- (notifications, reveals, foreign-unit-watch lines, combat resolutions).
-- [ / ] step within the active filter; Ctrl+ jumps to ends; Shift+ cycles
-- the filter category and re-anchors at the newest matching entry.
-- Filter labels lead the announcement on Shift+, comma-joined to the
-- newest matching entry. Walking off either end of the buffer re-speaks
-- the current entry rather than announcing a separate edge marker, so
-- only the "no messages" key remains for the empty-buffer case.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_ALL"] = "All messages"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_NOTIFICATION"] = "Notifications"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_REVEAL"] = "Reveals"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_COMBAT"] = "Combat"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_MOVEMENT"] = "Movement"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_CHAT"] = "Chat"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_EMPTY"] = "no messages"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_NAV"] = "Left bracket and right bracket"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_NAV_AZERTY"] = "Right parenthesis and equals"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_NAV_QWERTZ"] = "U umlaut and plus sign"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_NAV_ITALIAN"] = "E grave and plus sign"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_DESC_NAV"] = "Previous and next message in the buffer"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_EDGE"] = "Control plus left bracket and right bracket"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_EDGE_AZERTY"] = "Control plus right parenthesis and equals"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_EDGE_QWERTZ"] = "Control plus u umlaut and plus sign"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_EDGE_ITALIAN"] = "Control plus e grave and plus sign"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_DESC_EDGE"] = "Oldest and newest message in the buffer"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_FILTER"] = "Shift plus left bracket and right bracket"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_FILTER_AZERTY"] = "Shift plus right parenthesis and equals"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_FILTER_QWERTZ"] = "Shift plus u umlaut and plus sign"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_FILTER_ITALIAN"] = "Shift plus e grave and plus sign"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_DESC_FILTER"] =
    "Cycle buffer filter category, skipping empty categories"

-- Multiplayer chat. Backslash toggles a two-tab BaseMenu over DiploCorner's
-- existing chat panel: Messages reads civvaccess_shared._inGameChatLog
-- (newest-first), Compose wraps Controls.ChatEntry as a Textfield committed
-- via base's SendChat. Single-player no-ops with a spoken marker. Chat
-- target types (all / team / whisper) format the inline announce and the
-- MessageBuffer "chat" entries so the user can tell whom a message went to.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_KEY"] = "Backslash"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_KEY_AZERTY"] = "Asterisk"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_KEY_QWERTZ"] = "Hash"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_KEY_ITALIAN"] = "U grave"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_DESC"] = "Open multiplayer chat panel, single-player no-op"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_SP_NOOP"] = "Chat is multiplayer only"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_PANEL"] = "Chat"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_MESSAGES_TAB"] = "Messages"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_COMPOSE_TAB"] = "Compose"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_COMPOSE"] = "Message"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_EMPTY"] = "No chat messages yet"
-- {1_Name} sender, {2_Text} message body. Same shape used for the inline
-- speech announce, the MessageBuffer "chat" category entry, and the
-- Messages-tab list item, so the user hears one consistent line.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_MSG"] = "{1_Name}: {2_Text}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_MSG_TEAM"] = "{1_Name} to team: {2_Text}"
-- {2_To} recipient name (or "you" when the local player is the target).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_MSG_WHISPER"] = "{1_Name} to {2_To}: {3_Text}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_HELP_KEY_CLOSE"] = "Backslash or Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_HELP_KEY_CLOSE_AZERTY"] = "Asterisk or Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_HELP_KEY_CLOSE_QWERTZ"] = "Hash or Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_HELP_KEY_CLOSE_ITALIAN"] = "U grave or Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_HELP_DESC_CLOSE"] = "Close chat panel"

-- Apply the active locale's overlay so every Context that includes this
-- baseline gets the localized overrides. Without this, popup Contexts (each
-- runs in its own env with its own CivVAccess_Strings) would only see the
-- en_US table and speak mod-authored strings in English regardless of locale.
include("CivVAccess_StringsLoader")
StringsLoader.loadOverlay("CivVAccess_InGameStrings")
