-- Mod-authored strings, it_IT overlay. Baseline in CivVAccess_InGameStrings_en_US.lua.
CivVAccess_Strings = CivVAccess_Strings or {}

CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOT_INGAME"] = "Accessibilità Civilization V caricata in partita."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MUTE_PAUSED"] = "mod in pausa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MUTE_RESUMED"] = "mod ripresa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RECOMMENDATION_PREFIX"] = "suggerimento: {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCANNER_RECOMMENDATION_CITY_SITE"] = "Sito per la città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_EMBARKED_NAMED"] = "imbarcato {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_FRACTION"] = "{1_Cur}/{2_Max} punti vita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVES_FRACTION"] = "{1_Cur}/{2_Max} mosse"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_AIRCRAFT_COUNT"] = "{1_Cur}/{2_Max} aerei"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PROMOTION_AVAILABLE"] = "promozione disponibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_BUILDING"] = {
    one = "{1_What} {2_Turns} turno",
    other = "{1_What} {2_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED"] = "mossa in coda"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED_MOVE_CHUNK"] = {
    one = "mossa in coda, {2_Turns} turno: {1_Segments}",
    other = "mossa in coda, {2_Turns} turni: {1_Segments}",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED_ROUTE_CHUNK"] = {
    one = "{3_RouteName} in coda, {2_Turns} turno: {1_Segments}",
    other = "{3_RouteName} in coda, {2_Turns} turni: {1_Segments}",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED_TO_JOINER"] = ", poi "
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED_ARRIVE"] = ", arrivo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STATUS_QUEUED_HERE"] = {
    one = "{1_Turns} turno qui",
    other = "{1_Turns} turni qui",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_COMBAT_STRENGTH"] = "{1_Num} mischia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_RANGED_STRENGTH"] = "{1_Num} a distanza, portata {2_Range}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_RANGED_STRENGTH_ONLY"] = "{1_Num} a distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_AIR_RANGE"] = "portata {1_Strike}, portata rientro {2_Rebase}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_OUT_OF_ATTACKS"] = "attacchi esauriti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_OUT_OF_MOVES"] = "mosse esaurite"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_COLOR"] = "punti vita {1_Color}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_GREEN"] = "verde"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_YELLOW"] = "giallo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_RED"] = "rosso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HP_FULL"] = "pieno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_LEVEL_XP"] = "livello {1_Lvl}, {2_Cur}/{3_Next} xp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_UPGRADE"] = "potenziamento: {1_Name}, {2_Gold} oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PROMOTIONS_LABEL"] = "promozioni: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVED_TO"] = {
    one = "mosso, {1_Num} mossa rimasta",
    other = "mosso, {1_Num} mosse rimaste",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STOPPED_SHORT"] = "fermato prima"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_STOPPED_SHORT_TURNS"] = {
    one = "fermato prima, {1_Num} turno all'arrivo",
    other = "fermato prima, {1_Num} turni all'arrivo",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_ACTION_FAILED"] = "azione fallita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_QUEUED_NEXT_TURN"] = "in coda per il prossimo turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_RANGED"] = "unità a distanza, usa attacco a distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_AIR"] = "unità aerea, usa attacco a distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_CANT_ATTACK"] = "non puoi attaccare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_OUT_OF_ATTACKS"] = "attacchi esauriti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_OUT_OF_MOVES"] = "mosse esaurite"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_AIR_NO_DIRECT_MOVE"] =
    "gli aerei non si spostano così, usa rientro alla base"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_NOT_ADJACENT"] = "non adiacente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_CITY_ATTACK_ONLY"] = "attacca solo le città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_NAVAL_VS_LAND"] =
    "unità navale non può attaccare sulla terraferma"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PRECHECK_CANT_ATTACK_TARGET"] = "non puoi attaccare questo bersaglio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_NO_UNITS"] = "nessuna unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_NO_ACTIONS"] = "nessuna azione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_WILL_DECLARE_WAR"] = "dichiarerà guerra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MENU_NAME"] = "Azioni dell'unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_ACTIVATE_MENU_NAME"] = "Attiva casella"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MENU_PROMOTIONS"] = "Promozioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MENU_BUILDS"] = "Costruisci miglioramenti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BUILD_UNAVAILABLE_WITH_REASON"] = "non disponibile, {1_BuildName}, {2_Reason}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BUILD_UNAVAILABLE"] = "non disponibile, {1_BuildName}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_TARGET_MODE"] = "modalità bersaglio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_TARGET_QUEUED"] = "in coda"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_TARGET_NOT_QUEUEABLE"] = "impossibile accodare attacco"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_PREVIEW"] = "Spazio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_PREVIEW"] = "Anteprima dell'azione sulla casella bersaglio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_WAYPOINT_PREVIEW"] = "Shift più spazio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_WAYPOINT_PREVIEW"] =
    "Anteprima dello spostamento dall'ultimo punto di riferimento in coda alla casella bersaglio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_COMMIT"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_COMMIT"] = "Esegui l'azione sulla casella bersaglio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_QUEUE"] = "Shift più enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_QUEUE"] = "Aggiungi l'azione alla lista missioni dell'unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_MOVE_ACT"] = "Control più enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_MOVE_ACT"] =
    "Spostati lì e agisci all'arrivo: allerta, scavo, riparazione o miglioramento, diffusione della religione, rimozione dell'eresia, missione diplomatica o il miglioramento di un grande personaggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVE_ACT_QUEUED"] = "in movimento, poi {1_Action}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVE_ACT_NONE"] = "niente da fare all'arrivo qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVE_ACT_CANNOT_BUILD"] = "non puoi costruire {1_Build} qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_KEY_CANCEL"] = "Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_HELP_DESC_CANCEL"] = "Annulla modalità bersaglio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CANCELED"] = "annullato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_OUT_OF_RANGE"] = "fuori portata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ATTACK"] =
    "{1_Name}, {2_MyStr} contro {3_TheirStr}, {4_Result}, {5_DmgToMe} danni a me, {6_DmgToThem} a loro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_SUPPORT_FIRE"] = "fuoco di supporto {1_Dmg}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_VOLLEY"] = "incluse {1_Dmg} scarica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_CAPTURE_CHANCE"] = "probabilità di cattura {1_Pct} percento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MODS_MY"] = "miei bonus {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MODS_THEIR"] = "loro bonus {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOD_POS"] = "più {1_N} percento {2_Label}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOD_NEG"] = "meno {1_N} percento {2_Label}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_RANGED"] =
    "{1_Name}, {2_MyStr} contro {3_TheirStr}, {4_Result}, {5_DmgToThem} danni a loro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ATTACK_CITY"] =
    "città {1_Name}, {2_MyStr} contro {3_TheirStr}, {4_DmgToMe} danni a me, {5_DmgToThem} a loro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_RANGED_CITY"] =
    "città {1_Name}, {2_MyStr} contro {3_TheirStr}, {4_DmgToThem} danni a loro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_RETALIATE"] = "{1_Dmg} a me"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_INTERCEPTORS"] = {
    one = "{1_N} intercettore",
    other = "{1_N} intercettori",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_TO"] = "muovi verso {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_THIS_TURN"] = "{1_MP} MP, {2_Left} non utilizzati"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_MULTI_TURN"] = {
    one = "{1_MP} MP, {2_Turns} turno, {3_Left} non utilizzati",
    other = "{1_MP} MP, {2_Turns} turni, {3_Left} non utilizzati",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_FOG_THIS_TURN"] = "questo turno, area inesplorata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_FOG_MULTI_TURN"] = {
    one = "{1_Turns} turno, area inesplorata",
    other = "{1_Turns} turni, area inesplorata",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_FOG_PREFIX_THIS_TURN"] =
    "questo turno, {1_Steps} poi area inesplorata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_FOG_PREFIX_MULTI_TURN"] = {
    one = "{1_Turns} turno, {2_Steps} poi area inesplorata",
    other = "{1_Turns} turni, {2_Steps} poi area inesplorata",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ATTACK_AFTER_MOVE_THIS_TURN"] =
    "questo turno, {1_Steps} poi attacca"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ATTACK_AFTER_MOVE_MULTI_TURN"] = {
    one = "{1_Turns} turno, {2_Steps} poi attacca",
    other = "{1_Turns} turni, {2_Steps} poi attacca",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_UNREACHABLE"] = "nessun percorso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_MOVE_PATH_TOO_FAR"] = "troppo lontano per calcolare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_BORDERS_CIV"] =
    "bloccato dai confini di {1_Civ}, il più vicino raggiungibile {2_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_BORDERS_CIV_NO_DIR"] = "bloccato dai confini di {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_BORDERS"] =
    "bloccato dai confini chiusi, il più vicino raggiungibile {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_BORDERS_NO_DIR"] = "bloccato dai confini chiusi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_UNIT_DESCRIPTOR"] = "{1_Adj} {2_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_UNIT"] =
    "bloccato da {1_Unit}, il più vicino raggiungibile {2_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_UNIT_NO_DIR"] = "bloccato da {1_Unit}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_UNIT_FALLBACK"] =
    "bloccato da un'unità, il più vicino raggiungibile {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_UNIT_FALLBACK_NO_DIR"] = "bloccato da un'unità"
-- Fog-of-war variants. When the blocker unit's plot isn't visible to the
-- active team, naming the unit would leak intelligence the sighted UI
-- doesn't expose either. The message says only that the path is blocked.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_FOGGED"] = "bloccato, il più vicino raggiungibile {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_FOGGED_NO_DIR"] = "bloccato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_UNREACHABLE_CLOSEST"] =
    "nessun percorso, il più vicino raggiungibile {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NO_EMBARK_TECH"] =
    "tecnologia di imbarco mancante, il più vicino raggiungibile {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NO_EMBARK_TECH_NO_DIR"] = "tecnologia di imbarco mancante"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NEEDS_ASTRONOMY"] =
    "serve l'astronomia, il più vicino raggiungibile {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NEEDS_ASTRONOMY_NO_DIR"] = "serve l'astronomia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_MOUNTAIN"] =
    "bloccato dalle montagne, il più vicino raggiungibile {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_MOUNTAIN_NO_DIR"] = "bloccato dalle montagne"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_WONDER"] =
    "bloccato da {1_Wonder}, il più vicino raggiungibile {2_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_BLOCKED_WONDER_NO_DIR"] = "bloccato da {1_Wonder}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NO_WATER_CONNECTION"] =
    "nessun collegamento acquatico, il più vicino raggiungibile {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_NO_WATER_CONNECTION_NO_DIR"] = "nessun collegamento acquatico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_ATTACK_FROM_LAND"] =
    "non puoi attaccare dalla terraferma, il più vicino raggiungibile {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_ATTACK_FROM_LAND_NO_DIR"] = "non puoi attaccare dalla terraferma"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_ATTACK_FROM_WATER"] =
    "non puoi attaccare dall'acqua, il più vicino raggiungibile {1_Dir}"

CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_ATTACK_FROM_WATER_NO_DIR"] = "non puoi attaccare dall'acqua"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_TRAVEL_TO_LAND"] =
    "non puoi spostarti sulla terraferma, il punto raggiungibile più vicino è {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_CANT_TRAVEL_TO_LAND_NO_DIR"] = "non puoi spostarti sulla terraferma"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_REQUIRES_EMBARK"] = "richiede imbarco"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_REQUIRES_DISEMBARK"] = "richiede sbarco"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_EMPTY"] = "nessun bersaglio qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ROUTE_TILES_CLAUSE"] = {
    one = "{1_N} casella",
    other = "{1_N} caselle",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ROUTE_TURNS_CLAUSE"] = {
    one = "{1_N} turno",
    other = "{1_N} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ROUTE"] = "{1_TilesClause}, {2_TurnsClause}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_ROUTE_ALREADY_DONE"] = {
    one = "{1_Tiles} casella, nessun lavoro necessario",
    other = "{1_Tiles} caselle, nessun lavoro necessario",
}
-- Route-to water blocker. The only route-failure cause without a move-to
-- analog -- move-to handles water via embark/astronomy unlocks, whereas
-- BuildRouteValid rejects every water step outright. Mountain and
-- borders reuse PATH_BLOCKED_MOUNTAIN / PATH_BLOCKED_BORDERS_CIV; same
-- cause, same wording, no need for route-flavored duplicates.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_ROUTE_BLOCKED_WATER"] =
    "bloccato dall'acqua, il più vicino raggiungibile {1_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PATH_ROUTE_BLOCKED_WATER_NO_DIR"] = "bloccato dall'acqua"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_PARADROP_ILLEGAL"] = "non puoi effettuare un lancio qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_AIRLIFT_ILLEGAL"] = "non puoi effettuare un trasporto aereo qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_REBASE_ILLEGAL"] = "non puoi spostare la base qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_DEST"] = {
    one = "{1_Name}, {2_N} casella",
    other = "{1_Name}, {2_N} caselle",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_NO_DESTINATIONS"] = "nessuna destinazione di ribasamento nel raggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASED_TO"] = "ribasato a {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_AIRCRAFT_COUNT"] = {
    one = "{1_N} aereo",
    other = "{1_N} aerei",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE"] = "Attacco di massa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_HELP"] =
    "Tutti gli aerei di questo tipo presenti nella base attaccano a turno il bersaglio, a partire dal più sano, finché ciascuno ha esaurito gli attacchi. Contro una città si ferma quando alla città resta 1 punto ferita."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_NO_ENEMY"] = "nessun nemico in guerra con te qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_LAUNCHED"] = "attacco di massa lanciato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_DONE"] = "attacco di massa concluso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_ALL"] = "Ribasa tutti gli aerei di questo tipo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_ALL_HELP"] =
    "Tutti gli aerei di questo tipo presenti nella base che possono raggiungere la destinazione vengono ribasati lì."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_DAMAGED"] = "Ribasa gli aerei danneggiati di questo tipo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_REBASE_DAMAGED_HELP"] =
    "Vengono ribasati solo gli aerei danneggiati di questo tipo presenti nella base, a partire dal più danneggiato, così possono curarsi mentre quelli sani restano."
-- Airlift sub-menu. Two-stage picker: pick a destination city from this
-- list (own-team cities with airports that have at least one valid hex
-- around them), then the cursor jumps there and target mode opens so the
-- user can pick the exact landing tile (the city plot or any of its six
-- neighbors). Preamble explains the two stages on menu open; DEST is the
-- per-city entry; NO_DESTINATIONS surfaces when the unit can't reach any
-- friendly airport from its current plot.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_AIRLIFT_PREAMBLE"] =
    "Scegli una città dove trasportare questa unità via aerea. Una volta selezionata, scegli l'esagono esatto dove atterrerà l'unità, non può essere a più di 1 casella dalla città."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_AIRLIFT_DEST"] = {
    one = "{1_Name}, {2_N} casella",
    other = "{1_Name}, {2_N} caselle",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_AIRLIFT_NO_DESTINATIONS"] =
    "nessuna destinazione di trasporto aereo disponibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_EMBARK_ILLEGAL"] = "non puoi imbarcarti qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_DISEMBARK_ILLEGAL"] = "non puoi sbarcare qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_NUKE_ILLEGAL"] = "non puoi lanciare un'arma nucleare qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_GIFT_UNIT_ILLEGAL"] = "non puoi regalare l'unità qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_GIFT_IMPROVEMENT_ILLEGAL"] = "non puoi migliorare qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_NO_INTERCEPTORS"] = "nessun caccia nemico visibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_AIRLIFT_LEGAL"] = "trasporto aereo qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_PARADROP_LEGAL"] = "lancio con paracadute qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_NUKE_LEGAL"] = "attacco nucleare qui, raggio {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_GIFT_UNIT_LEGAL"] = "regala {1_Unit} a {2_Recipient}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_PREVIEW_GIFT_IMPROVEMENT_LEGAL"] = "migliora {1_Resource} per {2_Recipient}"
-- Unit control help overlay entries. Chord labels merge each binding
-- cluster into one line so the ? screen doesn't list six Alt+letter rows.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_CYCLE"] = "Punto, virgola"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_CYCLE_AZERTY"] = "Due punti, punto e virgola"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_CYCLE"] = "Passa all'unità successiva o precedente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_CYCLE_ALL"] = "Control più punto o virgola"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_CYCLE_ALL_AZERTY"] = "Control più due punti o punto e virgola"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_CYCLE_ALL"] =
    "Passa all'unità successiva o precedente, incluse quelle che hanno già agito"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_INFO"] = "Barra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_INFO_AZERTY"] = "Punto esclamativo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_INFO_QWERTZ"] = "Trattino"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_INFO_ITALIAN"] = "Trattino"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_INFO"] =
    "Leggi le informazioni di combattimento e promozioni dell'unità selezionata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_RECENTER"] = "Control più slash"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_RECENTER_AZERTY"] = "Control più punto esclamativo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_RECENTER_QWERTZ"] = "Control più trattino"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_RECENTER_ITALIAN"] = "Control più trattino"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_RECENTER"] =
    "Centra il cursore sull'esagono dell'unità selezionata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_TAB"] = "Tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_TAB"] = "Apri il menu azioni unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_MOVE"] = "Alt più Q, E, A, D, Z, C"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_MOVE"] =
    "Sposta l'unità selezionata di un esagono (premi due volte per confermare l'attacco)"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_MOVE_TO"] = "Alt più M"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_MOVE_TO"] =
    "Apri il selettore di destinazione; punta con i tasti cursore, Spazio per anteprima, Invio per confermare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_SLEEP"] = "Alt più S"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_SLEEP"] =
    "Fortifica un'unità militare, o metti a dormire un civile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_SENTRY"] = "Alt più F"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_SENTRY"] =
    "Sentinella, dorme finché un nemico non entra nel campo visivo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_WAKE"] = "Alt più W"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_WAKE"] =
    "Sveglia un'unità addormentata o fortificata, o annulla una mossa in coda o un'automazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_SKIP"] = "Alt più X"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_SKIP"] = "Salta il turno dell'unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_HEAL"] = "Alt più H"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_HEAL"] = "Cura finché non è piena"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_RANGED"] = "Alt più R"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_RANGED"] =
    "Apri il selettore di attacco a distanza; punta con i tasti cursore, Spazio per anteprima, Invio per confermare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_PILLAGE"] = "Alt più P"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_PILLAGE"] = "Saccheggia la casella dell'unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_UPGRADE"] = "Alt più U"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_UPGRADE"] = "Potenzia l'unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_KEY_ALT_RENAME"] = "Alt più N"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_HELP_DESC_ALT_RENAME"] = "Rinomina l'unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_ACTION_NOT_AVAILABLE"] = "{1_Action} non disponibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_ACTION_UNAVAILABLE"] = "non disponibile, {1_Action}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_ACTION_WITH_KEY"] = "{1_Action}, {2_Key}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UPGRADE_RESOURCE_NEED"] = "{1_Num} {2_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_ATTACKER_DAMAGE"] = "attaccante {1_Name} -{2_Dmg} punti vita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_DEFENDER_DAMAGE"] = "difensore {1_Name} -{2_Dmg} punti vita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_ATTACKER_UNHURT"] = "attaccante {1_Name} illeso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_DEFENDER_UNHURT"] = "difensore {1_Name} illeso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_KILLED"] = "{1_Name} eliminato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_CAPTURED"] = "{1_Name} catturato"
-- Substituted for the attacker / defender name in AI-vs-AI combat on a
-- visible plot when one side is invisible to the active team (e.g., AI
-- submarine ambushing AI ship). Matches what sighted players perceive:
-- an unseen hit on a visible target. Active-player-involved combats
-- always use full names regardless of invisibility because attacks
-- reveal identity in base game's defender-side messages.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_UNKNOWN_COMBATANT"] = "sconosciuto"
-- Air-strike intercept clause. Omitted unless the engine fork's hook
-- reports a landed intercept (interceptorDamage > 0); failed / evaded
-- intercepts surface no clause to match base game's UI.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_INTERCEPTED_BY"] = "intercettato da {1_Name}"
-- Air-sweep prefix. The engine reports combatKind = 1 for sweep into
-- ground AA (one-sided), combatKind = 2 for sweep into another fighter
-- (two-sided dogfight). The prefix lets the user know the combat result
-- they're about to hear came from a sweep they triggered.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_PREFIX_INTERCEPTION"] = "intercettazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_PREFIX_DOGFIGHT"] = "combattimento aereo"
-- Air-sweep no-target. Engine fork's CivVAccessAirSweepNoTarget hook
-- fires when the user issues a sweep but no interceptor is in range to
-- engage. Mirrors base game's TXT_KEY_AIR_PATROL_FOUND_NOTHING which
-- lands in the sighted notification log we don't subscribe to.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_AIR_SWEEP_NO_TARGET"] = "nessun caccia nemico"
-- Nuclear strike speech. Composed from the engine fork's NukeStart /
-- NukeUnitAffected / NukeCityAffected / NukeEnd hook stream. Sections
-- are elided when empty -- a nuke that finds nothing emits the header
-- + NO_TARGETS line; one with city damage but no unit damage drops
-- the units clause. Each entity entry is built from CIV_NAME +
-- HP_DELTA + optional pop / kill / destroy suffixes joined Lua-side.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_HEADER"] = "attacco nucleare di {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_TARGET"] = "bersaglio {1_Target}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_CASUALTIES"] = "vittime {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_UNITS"] = "unità {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_NO_TARGETS"] = "nessun bersaglio colpito"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_HP_ENTRY"] = "{1_Name} -{2_Hp} punti vita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_POP_DELTA"] = "-{1_Pop} popolazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_KILLED"] = "eliminato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUKE_DESTROYED"] = "distrutto"
-- City-capture announcements. SerialEventCityCaptured fires for empty
-- city captures (no combat resolution) and for capture-after-defender-
-- killed transitions; the active player's perspective decides which line
-- wins.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CAPTURED_BY_US"] = "conquistata {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_LOST"] = "persa {1_Name}"
-- Self-plot action confirms. Keyed by action hash token so the menu can
-- dispatch without a per-action if-ladder. FORTIFY / SLEEP / ALERT / WAKE /
-- AUTOMATE / DISBAND / BUILD / PROMOTION map 1:1 to the commit path.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_FORTIFY"] = "fortificato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_SLEEP"] = "addormentato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_ALERT"] = "in allerta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_WAKE"] = "sveglio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_AUTOMATE"] = "automatizzato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_DISBAND"] = "sciolto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_HEAL"] = "in cura"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_PILLAGE"] = "saccheggiato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_SKIP"] = "saltato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_UPGRADE"] = "potenziato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_CANCEL"] = "annullato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_BUILD_START"] = "avviato {1_Build}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_CONFIRM_PROMOTION"] = "promosso a {1_Name}"
-- Generic "this control is currently un-clickable" suffix appended to
-- button labels whose engine control reports IsDisabled. Mirrored from
-- the FrontEnd copy (the front-end Context has its own sandboxed table).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BUTTON_DISABLED"] = "disattivato"

CivVAccess_Strings["TXT_KEY_CIVVACCESS_LABEL_DISABLED"] = "{1_Label}, disattivato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_E"] = "e"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_NE"] = "ne"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_SE"] = "se"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_SW"] = "so"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_W"] = "o"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_NW"] = "no"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_N"] = "n"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_S"] = "s"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIRECTION_STEP"] = "{1_Count}{2_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_E_LONG"] = "est"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_NE_LONG"] = "nord-est"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_SE_LONG"] = "sud-est"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_SW_LONG"] = "sud-ovest"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_W_LONG"] = "ovest"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_NW_LONG"] = "nord-ovest"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_N_LONG"] = "nord"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIR_S_LONG"] = "sud"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIRECTION_STEP_LONG"] = "{1_Count} {2_Dir}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EDGE_OF_MAP"] = "bordo della mappa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EDGE_OF_SCOPE"] = "bordo del raggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNCLAIMED"] = "non reclamato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNEXPLORED"] = "inesplorato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOG"] = "nebbia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_UNSEEN"] = "fuori visuale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_SEA_ONLY"] = "solo bersagli in mare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TARGET_OTHER_WATERS"] = "acque diverse"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_AT_CAPITAL"] = "capitale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NO_CAPITAL"] = "nessuna capitale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COORDINATE"] = "{1_X}, {2_Y}"
-- Mass naming (Ctrl+N). The prompt names what is being named so the user
-- knows which mass the typed text will land on; the rename prompt leads
-- with the current name for the same reason. MASS_NONE covers the one
-- tile state with no nameable mass (a lake -- lakes read as terrain, not
-- as bodies of water). MASS_MERGED is the one-time line when revealing a
-- connector shows two named masses were one all along; the older name
-- wins, so the retired name leads and the kept name follows.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_NAME_PROMPT_LAND"] = "Nomina la massa terrestre, digita e premi Invio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_NAME_PROMPT_OCEAN"] = "Nomina l'oceano, digita e premi Invio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_RENAME_PROMPT"] = "Rinomina {1_Name}, digita e premi Invio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_NAMED"] = "Nome salvato: {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_NONE"] = "nessuna massa terrestre o oceano qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MASS_MERGED"] = "{1_Retired} fa parte di {2_Kept}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MOVES_COST"] = {
    one = "{1_Moves} mossa",
    other = "{1_Moves} mosse",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RIVER_DIRECTIONS"] = "fiume {1_Directions}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RIVER_ALL_SIDES"] = "fiume tutti i lati"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FRESH_WATER"] = "acqua dolce"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PLOT_WAYPOINT"] = "punto di riferimento {1_Index} di {2_Total}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PLOT_WAYPOINT_NAMED"] = "punto di riferimento {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PILLAGED_NAMED"] = "{1_Name} saccheggiato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HILLS"] = "colline"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MOUNTAIN"] = "montagna"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LAKE"] = "lago"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HP_FORMAT"] = "{1_Num} punti vita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BUILD_PROGRESS"] = {
    one = "{1_Build} {2_Turns} turno",
    other = "{1_Build} {2_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_YIELD_COUNT"] = "{1_Count} {2_Yield}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CONTROLLED_BY"] = "controllato da {1_City}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CONTROLLED"] = "controllato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_IN_CIV_TERRITORY"] = "in territorio {1_CivAdjective}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_IN_YOUR_TERRITORY"] = "nel tuo territorio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEFENSE_MOD"] = "{1_Pct} percento difesa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ZONE_OF_CONTROL"] = "in zona di controllo nemica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_WATER_CROSSABLE"] = "le unità terrestri possono attraversare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NEARBY_ENEMIES"] = {
    one = "{1_N} nemico nelle vicinanze",
    other = "{1_N} nemici nelle vicinanze",
}
-- ===== Cursor help overlay =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_MOVE"] = "Gruppo Q, W, E, A, S, D, Z, X, C"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_MOVE"] =
    "Sposta il cursore di un hex (Q no, E ne, A o, D e, Z so, C se)"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_NUMPAD"] = "Tastierino numerico 7, 8, 9, 4, 5, 6, 1, 2, 3"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_NUMPAD"] =
    "Replica Q, W, E, A, S, D, Z, X, C con gli stessi modificatori (sul tastierino numerico, 5 corrisponde a S, con Bloc Num attivo)"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_UNIT_INFO"] = "S"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_UNIT_INFO"] = "Legge l'unità nella casella corrente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_COORDINATES"] = "Shift più S"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_COORDINATES"] =
    "Distanza e direzione dal cursore alla tua capitale originale, nella stessa forma delle altre letture direzionali, oppure la coordinata relativa alla capitale quando l'impostazione delle coordinate del cursore è attiva"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_JUMP_CAPITAL"] = "Control più S"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_JUMP_CAPITAL"] = "Salta il cursore alla tua capitale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_ECONOMY"] = "W"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_ECONOMY"] = "Dettagli economici della casella corrente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_COMBAT"] = "X"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_COMBAT"] = "Dettagli di combattimento della casella corrente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_PATH_PREVIEW"] = "Spazio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_PATH_PREVIEW"] =
    "Anteprima del percorso dell'unità selezionata e del costo di movimento verso la casella corrente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_ID"] = "1"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_ID"] = "Identità e combattimento della città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_DEV"] = "2"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_DEV"] = "Produzione e crescita della città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_REL"] = "3"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_REL"] = "Religione della città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_DIPLO"] = "4"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_DIPLO"] = "Note diplomatiche della città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_ACTIVATE"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_ACTIVATE"] =
    "Seleziona un'unità, o apre la schermata della città (popup di annessione per i fantocci, diplomazia con una grande civiltà incontrata), nella casella"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_PEDIA"] = "Control più I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_PEDIA"] =
    "Apre la Civilopedia per tutto nella casella del cursore (unità, meraviglie del mondo, miglioria, risorsa, caratteristica, fiume, lago, terreno, colline, montagna, percorso)"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_PEDIA_MENU_NAME"] = "Articoli nella casella"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_MASS_NAME"] = "Control più N"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_MASS_NAME"] =
    "Nomina la massa terrestre o l'oceano sulla casella del cursore; il nome viene annunciato quando il cursore entra nella massa e nella categoria Geografia dello scanner"
-- ===== City info tokens =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_UNMET"] = "non incontrata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CAN_ATTACK"] = "attaccabile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NO_CITY"] = "nessuna città qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_CULTURED"] = "colta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_MILITARISTIC"] = "militarista"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_MARITIME"] = "marittima"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_MERCANTILE"] = "mercantile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_RELIGIOUS"] = "religiosa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_NEUTRAL"] = "neutrale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_FRIEND"] = "amica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_ALLY"] = "alleata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_WAR"] = "guerra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CS_PERMANENT_WAR"] = "guerra permanente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RAZING"] = {
    one = "in fase di distruzione {1_Turns} turno",
    other = "in fase di distruzione {1_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RESISTANCE"] = {
    one = "resistenza {1_Turns} turno",
    other = "resistenza {1_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_OCCUPIED"] = "occupata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_PUPPET"] = "fantoccio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_BLOCKADED"] = "bloccata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_SAPPED"] = {
    one = "assediata {1_Turns} turno",
    other = "assediata {1_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_POPULATION"] = "{1_Num} popolazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_DEFENSE"] = "{1_Num} difesa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RANGED_STRENGTH"] = "{1_Num} forza a distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_HP_FRACTION"] = "{1_Cur} di {2_Max} punti vita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_GARRISON"] = "presidiata da {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CONTROLLED_TILES"] = {
    one = "{1_Num} casella",
    other = "{1_Num} caselle",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_PRODUCING"] = {
    one = "produce {1_Name} {2_Turns} turno",
    other = "produce {1_Name} {2_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_PRODUCING_PROCESS"] = "produce {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_NOT_PRODUCING"] = "non produce nulla"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_PRODUCTION_PROGRESS"] = "{1_Cur} di {2_Needed} produzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_PRODUCTION_PER_TURN"] = "{1_Num} per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_GROWS_IN"] = {
    one = "cresce in {1_Turns} turno",
    other = "cresce in {1_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_STARVING"] = "carestia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_STOPPED_GROWING"] = "crescita ferma"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_FOOD_PROGRESS"] = "{1_Cur} di {2_Threshold} cibo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_FOOD_PER_TURN"] = "{1_Num} per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_FOOD_LOSING"] = "perde {1_Num} per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_UNHAPPINESS"] = "infelicità {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_DEVELOPMENT_HIDDEN_FOREIGN"] =
    "produzione nascosta, vedi Panoramica spionaggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_RELIGION_TRADE_PRESSURE"] = {
    one = "tramite {1_N} rotta commerciale",
    other = "tramite {1_N} rotte commerciali",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_NO_RELIGION_PRESENT"] = "nessuna religione presente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_ORIGINALLY_CS"] = "originariamente {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_WARMONGER_PREVIEW"] = "anteprima guerrafondaio: {1_Text}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_LIBERATION_PREVIEW"] = "anteprima liberazione: {1_Text}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_SPY"] = "spia {1_Name}, {2_Rank}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_DIPLOMAT"] = "diplomatico {1_Name}, {2_Rank}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_NO_DIPLO_NOTES"] = "nessuna nota diplomatica"

-- Spoken when Scanner becomes the top handler: on boot, after a popup
-- closes, after a sub-handler (ScannerInput, UnitActionMenu) pops. Gives
-- the user a consistent audible landmark that the hex-viewer cursor is
-- live again -- functioning as the "closed" confirmation that popup
-- dismissal would otherwise need case-by-case.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MAP_MODE"] = "modalità mappa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SEARCH_NO_MATCH"] = "nessuna corrispondenza per {1_Buffer}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SEARCH_CLEARED"] = "ricerca cancellata"
-- Help overlay strings (see FrontEnd strings for the authoring rationale).
-- Duplicated here because Contexts are sandboxed: in-game Contexts that
-- eventually wire SetInputHandler through InputRouter need their own copy.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_HELP"] = "Aiuto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_ENTRY"] = "{1_Key}, {2_Description}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_AZ09"] = "Lettere"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_UP_DOWN"] = "Su o giù"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_HOME_END"] = "Home o end"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ENTER_SPACE"] = "Enter o spazio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_LEFT_RIGHT"] = "Sinistra o destra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_SHIFT_LEFT_RIGHT"] = "Shift più sinistra o destra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_UP_DOWN"] = "Control più su o giù"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ALT_UP_DOWN"] = "Alt più su o giù"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ALT_HOME_END"] = "Alt più Home o end"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ALT_LEFT_RIGHT"] = "Alt più sinistra o destra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_TAB"] = "Tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_SHIFT_TAB"] = "Shift più tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_F1"] = "F1"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_F2"] = "F2"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_I"] = "Control più I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ESC"] = "Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ENTER"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_QUESTION"] = "Punto interrogativo"
-- Description tokens of the help overlay (paired with the KEY_* labels
-- above; the two halves combine via HELP_ENTRY = "{1_Key}, {2_Description}").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_SEARCH"] = "Digita per cercare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NAV_ITEMS"] = "Naviga gli elementi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_JUMP_FIRST_LAST"] = "Vai al primo o all'ultimo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ACTIVATE"] = "Attiva"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ADJUST"] = "Regola il valore o entra nel dettaglio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ADJUST_BIG"] = "Regola il valore con passi più grandi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_JUMP_GROUP"] = "Vai al gruppo precedente o successivo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_REVIEW_SECTIONS"] = "Leggi l'elemento corrente in sezioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_REVIEW_FIRST_LAST"] = "Prima o ultima sezione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NEXT_TAB"] = "Scheda successiva"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_PREV_TAB"] = "Scheda precedente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_READ_HEADER"] = "Leggi l'intestazione dello schermo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CIVILOPEDIA"] =
    "Apri la voce della Civilopedia per l'elemento corrente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CANCEL"] = "Annulla"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CLOSE"] = "Chiudi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CANCEL_EDIT"] = "Annulla modifica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_COMMIT_EDIT"] = "Conferma modifica"
-- Shared by every F2 image-description binding (leader portraits, great
-- works of art, natural wonder portraits).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_IMAGE_DESC"] = "Descrivi immagine"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_F12"] = "F12"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_SHIFT_F12"] = "Control più Shift più F12"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_OPEN_SETTINGS"] = "Apri impostazioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CLOSE_SETTINGS"] = "Chiudi impostazioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_TOGGLE_MUTE"] = "Metti in pausa o riprendi il mod"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_GROUP_MORE"] = "Altro aiuto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_OPEN_README"] = "Apri il Leggimi della mod"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_OPEN_DISCORD"] = "Entra nel server Discord della mod"
-- BaseTable: 2D table viewer (used by F2 cities, future demographics, etc.).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_SORT_DESC"] = "{1_Col}, decrescente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_SORT_ASC"] = "{1_Col}, crescente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_SORT_CLEARED"] = "{1_Col}, ordinamento rimosso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_SORT_BUTTON"] = "pulsante di ordinamento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_HELP_DESC_NAV_ROWS"] = "Sposta tra le righe"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_HELP_DESC_NAV_COLS"] = "Sposta tra le colonne"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_HELP_DESC_HOME_END"] = "Prima o ultima riga"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BASETABLE_HELP_DESC_ENTER"] = "Attiva la cella o ordina per colonna"
-- Settings overlay strings. Reachable from every Context that routes
-- through InputRouter, so duplicated in the FrontEnd copy as well.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_SETTINGS"] = "Impostazioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_GENERAL"] = "Impostazioni generali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_CURSOR"] = "Impostazioni cursore"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_AUDIO"] = "Impostazioni audio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_SCANNER"] = "Impostazioni scanner"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_NOTIFICATIONS"] = "Notifiche"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_CUE_MODE"] = "Segnali audio del terreno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_SPEECH_ONLY"] = "Solo sintesi vocale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_SPEECH_PLUS_CUES"] = "Sintesi vocale e segnali audio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_VERBOSE_UI"] = "Annunci dettagliati"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEEP_FOCUS"] = "Mantieni il gioco in esecuzione in background"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_MAP_HIGHLIGHT"] = "Evidenzia cursore e scanner sullo schermo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_DIRECTION_LONG_FORM"] = "Direzioni bussola per esteso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_LAYOUT"] = "Layout tastiera"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_AUTO"] = "Automatico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_QWERTY"] = "QWERTY"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_AZERTY"] = "AZERTY"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_QWERTZ"] = "QWERTZ"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_ITALIAN"] = "Italiano"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_CUES_ONLY"] = "Solo segnali audio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_MASTER_VOLUME"] = "Volume segnali audio del terreno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_VOLUME_VALUE"] = "Volume segnali audio del terreno, {1_Num} percento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_VOLUME"] = "Volume segnalatore"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_VOLUME_VALUE"] = "Volume segnalatore, {1_Num} percento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_RANGE"] = "Distanza udibile del segnalatore"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_RANGE_VALUE"] =
    "Distanza udibile del segnalatore, {1_Num} esagoni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_AUTO_MOVE"] = "Spostamento automatico cursore scanner"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_FOLLOWS_SELECTION"] = "Il cursore segue l'unità selezionata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_MODE"] = "Coordinate del cursore durante lo spostamento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_OFF"] = "Disattivato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_PREPEND"] = "Pronuncia prima dell'annuncio di spostamento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_APPEND"] = "Pronuncia dopo l'annuncio di spostamento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BORDER_ALWAYS_ANNOUNCE"] =
    "Annuncia sempre il territorio nella lettura della casella"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_ENEMY_ADJACENT_WARN"] = "Avvisa quando adiacente a un nemico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_COORDS"] = "Lo scanner mostra le coordinate"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_COMPASS_DIRECTION"] = "Lo scanner usa la direzione bussola"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_GROUP_CITIES"] = "Lo scanner raggruppa le città per civiltà"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_GROUP_NAMED_UNITS"] =
    "Lo scanner raggruppa le unità con nome per tipo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_DIRECTION_BEEP"] = "Lo scanner riproduce il segnale direzionale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_WAYPOINTS_SELECTED_ONLY"] =
    "Mostra solo i punti di riferimento dell'unità selezionata nello scanner"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_DIRECTION_SCOPE"] =
    "Lo scanner può limitare le voci a una sola direzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_WAYPOINTS_SELECTED_ONLY"] =
    "Mostra solo i punti di riferimento dell'unità selezionata nella lettura della casella"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_READ_SUBTITLES"] = "Leggi i sottotitoli"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_REVEAL_ANNOUNCE"] =
    "Annuncia i cambiamenti di visibilità durante lo spostamento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AI_COMBAT_ANNOUNCE"] = "Annuncia la risoluzione dei combattimenti IA"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_FOREIGN_UNIT_WATCH_ANNOUNCE"] =
    "Annuncia i cambiamenti di visibilità all'inizio del turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_FOREIGN_CLEAR_ANNOUNCE"] =
    "Annuncia accampamenti e rovine reclamati da altri nella vista"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_TURN_START_SOUND"] =
    "Riproduci suono all'inizio del turno in giocatore singolo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_TURN_TIMER_TICK"] =
    "Riproduci un segnale ogni secondo negli ultimi 15 secondi del timer del turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_MP_TURN_REMINDER"] =
    "Avvisami se la fine del mio turno è annullata in multiplayer"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES"] = "Annuncia i movimenti delle unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_OWN_MILITARY"] = "Le tue mosse militari in coda"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_OWN_CIVILIAN"] = "Le tue mosse civili in coda"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_HOSTILE_MILITARY"] = "Unità militari ostili"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_HOSTILE_CIVILIAN"] = "Unità civili ostili"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_NEUTRAL_MILITARY"] = "Unità militari neutrali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_NEUTRAL_CIVILIAN"] = "Unità civili neutrali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_CITY_STATE_MILITARY"] = "Unità militari delle città-stato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_CITY_STATE_CIVILIAN"] = "Unità civili delle città-stato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_BARBARIAN_MILITARY"] = "Unità militari barbare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_BARBARIAN_CIVILIAN"] = "Unità civili catturate dai barbari"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_TEAMMATE_MILITARY"] =
    "Unità militari dei compagni di squadra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_TEAMMATE_CIVILIAN"] = "Unità civili dei compagni di squadra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_RESET"] = "Ripristina tutte le impostazioni ai valori predefiniti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_RESET_CONFIRM"] =
    "Ripristinare tutte le impostazioni ai valori predefiniti?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_RESET_DONE"] = "Impostazioni ripristinate."
-- Widget-generic strings spoken by BaseMenuItems Choice / Checkbox /
-- Textfield and BaseMenuEditMode. Mirrored from the FrontEnd copy because
-- Contexts are sandboxed: an in-game screen that uses these item kinds
-- needs them present in the InGame Context's string table.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOICE_SELECTED"] = "selezionato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOICE_SELECTED_NAMED"] = "selezionato, {1_Label}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHECK_ON"] = "attivo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHECK_OFF"] = "disattivato"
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
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_TURNS_LEFT"] = {
    one = "{1_Num} turno rimanente",
    other = "{1_Num} turni rimanenti",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_PEACE_TREATY"] = "Trattato di pace"
-- Compact "<value> <unit>" template used by Demographics rows that
-- append a measurement noun (Bushels, Soldiers, Tons) to the active
-- player's value.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_VALUE_UNIT"] = "{1_Value} {2_Unit}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_EDIT"] = "modifica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_BLANK"] = "vuoto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_EDITING"] = "modifica {1_Label}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_RESTORED"] = "{1_Label} ripristinato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_BUTTON"] = "pulsante"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_CHECKBOX"] = "interruttore"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_SLIDER"] = "cursore"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_PULLDOWN"] = "casella combinata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_GROUP"] = "sottomenu"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_TABLE"] = "tabella"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_LINK"] = "collegamento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VERBOSE_POSITION"] = "{1_Num} di {2_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VERBOSE_ROW_OF"] = "riga {1_Num} di {2_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VERBOSE_COLUMN_OF"] = "colonna {1_Num} di {2_Num}"
-- GameMenu (Esc pause menu) strings. Details tab reuses the base game's
-- TXT_KEY_POPUP_GAME_DETAILS, so no mod-authored tab label here.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_GAME_MENU"] = "Menu di pausa"
-- GenericPopup (the shared Context behind AnnexCity / PuppetCity /
-- ConfirmCommand / DeclareWar / BarbarianRansom / etc.). One display name
-- for all of them; the per-popup text comes from the base via preamble.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_GENERIC_POPUP"] = "Popup"
-- Informational popups that have no engine-side title to reuse: TextPopup
-- is a generic notification, WonderPopup only carries the wonder name
-- (dynamic), LeagueSplash's title is dynamic per-session.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_TEXT_POPUP"] = "Notifica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_WONDER_POPUP"] = "Meraviglia completata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_LEAGUE_SPLASH"] = "Congresso Mondiale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_END_GAME"] = "Fine della partita"
-- Ranking tab row labels. The HistoricRankings table is fixed leader tiers
-- with thresholds; the matched row replaces "score <threshold>" with the
-- player's actual score and tacks on the leader's quote.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RANKING_ROW"] = "{1_Rank} {2_Leader}, punteggio {3_Score}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RANKING_MATCHED_ROW"] =
    "{1_Rank} {2_Leader}, il tuo punteggio {3_Score}, {4_Quote}"
-- Drillable label for a per-turn group of replay messages. Source is
-- Game.GetReplayMessages() at end-game; children are the non-empty Text
-- entries on that turn, with the turn prefix dropped since the group
-- label provides it.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REPLAY_TURN_GROUP"] = "Turno {1_Turn}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DECLARE_WAR"] = "Dichiara guerra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CITY_STATE_GREETING"] = "Saluto della città-stato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CITY_STATE_DIPLO"] = "Città-stato"
-- Fallback for LeaderHeadRoot / DiscussionDialog before TitleText is
-- populated. In practice the onShow hook overwrites handler.displayName
-- with the live leader title (e.g. "Suleiman the Magnificent") that
-- LeaderMessageHandler just set.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DIPLOMACY"] = "Diplomazia"
-- DiscussionDialog sub-menu display names. Denounce confirm is a yes/no
-- overlay; coop-war leader picker is a scroll list of civs the AI could
-- ally with against us.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DISCUSS_DENOUNCE"] = "Denuncia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DISCUSS_COOP_WAR"] = "Obiettivo guerra cooperativa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DISCUSS_SHARE_APPROACH"] = "Condividi approccio verso"
-- Great-work splash (archaeology / wonder / cultural-victory completion).
-- Title is either the great work's artist or the "written artifact" label;
-- description and quote come from GameInfo.GreatWorks.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_GREAT_WORK_POPUP"] = "Grande opera"

-- Choose-family popup screen names. Each popup's body text (what you're
-- picking among) is spoken as preamble from live engine controls; the
-- display name here is just the screen header.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_GOODY_HUT_REWARD"] = "Scegli la ricompensa dalla capanna"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_WARRIOR"] = "Guerriero"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_POPULATION"] = "Popolazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_CULTURE"] = "Cultura"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_PANTHEON_FAITH"] = "Fede"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_PROPHET_FAITH"] = "Grande Profeta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_REVEAL_NEARBY_BARBS"] = "Rivela i barbari vicini"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_GOLD"] = "Oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_LOW_GOLD"] = "Oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_HIGH_GOLD"] = "Oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_MAP"] = "Rivela la mappa vicina"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_TECH"] = "Tecnologia gratuita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_REVEAL_RESOURCE"] = "Rivela la risorsa vicina"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_UPGRADE_UNIT"] = "Aggiorna l'unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_SETTLER"] = "Colono"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_SCOUT"] = "Scout"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_WORKER"] = "Lavoratore"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_EXPERIENCE"] = "Esperienza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GOODY_LABEL_HEALING"] = "Guarisci l'unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_FREE_ITEM"] = "Scegli il grande personaggio gratuito"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_FAITH_GREAT_PERSON"] = "Scegli il grande personaggio della fede"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_MAYA_BONUS"] = "Scegli il bonus Maya"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_PANTHEON"] = "Scegli il pantheon"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_IDEOLOGY"] = "Scegli l'ideologia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_ARCHAEOLOGY"] = "Scegli il risultato archeologico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_ADMIRAL_NEW_PORT"] = "Scegli il nuovo porto dell'ammiraglio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_TRADE_UNIT_NEW_HOME"] =
    "Scegli la nuova base dell'unità commerciale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_INTERNATIONAL_TRADE_ROUTE"] = "Stabilisci una rotta commerciale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_EVENT"] = "Evento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_CONFIRM"] = "Conferma"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_RELIGION"] = "Scegli la religione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_ENHANCE_RELIGION"] = "Potenzia la religione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHANGE_RELIGION_NAME"] = "Cambia il nome della religione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_SLOT_UNCHOSEN"] = "{1_Slot}, non scelto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_SLOT_CHOSEN"] = "{1_Slot}, {2_Belief}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_SLOT_LATER"] = "{1_Slot}, disponibile in seguito"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_SLOT_BYZANTINES_ONLY"] = "{1_Slot}, solo per i Bizantini"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_PICKER_UNSELECTED"] = "religione, non scelta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_PICKER_SELECTED"] = "religione, {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_NAME_ROW"] = "nome, {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_NAME_FIELD"] = "nome della religione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_TROPHY_GOLD"] = "trofeo d'oro, raccomandazione del consigliere"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_TROPHY_SILVER"] = "trofeo d'argento, raccomandazione del consigliere"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_TROPHY_BRONZE"] = "trofeo di bronzo, raccomandazione del consigliere"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_NOTIFICATION_LOG"] = "Registro notifiche"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_LEAGUE_PROJECT"] = "Progetto della lega completato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROJECT_ENTRY"] = "{1_Rank}, {2_Name}, {3_Score} produzione, {4_Tier}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROJECT_TIER_GOLD"] = "ricompensa livello oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROJECT_TIER_SILVER"] = "ricompensa livello argento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROJECT_TIER_BRONZE"] = "ricompensa livello bronzo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROJECT_TIER_NONE"] = "nessuna ricompensa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_VOTE_RESULTS"] = "Risultati della votazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VOTE_RESULTS_ENTRY"] = {
    one = "{1_Rank}, {2_Name} ha votato per {3_Cast}, ha ricevuto {4_Votes} voto",
    other = "{1_Rank}, {2_Name} ha votato per {3_Cast}, ha ricevuto {4_Votes} voti",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CC_VOTE"] = "Scegli un giocatore"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_PROPOSAL"] = "Proposta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_TALLY"] =
    "{1_Received} di {2_Max} delegati espressi, {3_Missing} mancanti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_EXPIRES"] = "scade al turno {1_Turn}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_VOTER"] = "{1_Name}, {2_Status}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_VOTED"] = "ha votato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_NOT_VOTED"] = "non ha ancora votato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_NOT_ELIGIBLE"] = "non ammesso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_VOTE_YES"] = "Vota si"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROPOSAL_VOTE_NO"] = "Vota no"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_WHOS_WINNING"] = "Chi sta vincendo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_WHOS_WINNING_ENTRY"] = "{1_Rank}. {2_Name}, {3_Score}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_WHOS_WINNING_ENTRY_CITY"] = "{1_Rank}. {2_City}, {3_Owner}, {4_Score}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_ADVISOR_TUTORIAL"] = "Consigliere tutoriale"
-- NotificationLogPopup tab labels and item format. The popup itself has
-- its title at SCREEN_NOTIFICATION_LOG; these are its three tabs (Active
-- holds undismissed alerts the user can act on, Turn Log is the read-only
-- per-turn event stream, Dismissed is the archive), the placeholder
-- spoken when a tab has no rows, and the item-row format combining the
-- engine-supplied notification text with the turn it fired on.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_TAB_ACTIVE"] = "Attive"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_TAB_TURN_LOG"] = "Registro del turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_TAB_DISMISSED"] = "Archiviate"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_TAB_OPTIONS"] = "Opzioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_EMPTY"] = "Nessuna notifica."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_ITEM"] = "{1_Text}, turno {2_Turn}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_FILTER"] = "filtro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NOTIFICATION_FILTER_ALL"] = "Tutti"
-- Combat Log group inside the Turn Log tab. Contains one entry per combat
-- announced to the player while the AI was taking its turn (between End
-- Turn and the next turn start). Drilled into from the level-0 group label.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_LOG_GROUP"] = "Registro combattimenti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_COMBAT_LOG_EMPTY"] = "Nessun combattimento in questo turno."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVE"] = "{1_Name} si sposta {2_Steps}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVE_OWN"] = "La tua {1_Name} si sposta {2_Steps}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVES_GROUP"] = "Movimenti unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_MOVES_EMPTY"] = "Nessun movimento di unità in questo turno."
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
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_GP_PROGRESS"] = "{1_Label}: {2_Cur} di {3_Max} xp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SUPPLY_BRIEF"] = "Rifornimenti: {1_Use} di {2_Cap}"
-- Idle status fallback. The engine hides the status column when a unit
-- has no fortify / sleep / sentry / heal / build / automation state.
-- In speech an empty cell would leave the user wondering whether the
-- screen reader cut off, so we name the idle case explicitly.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_STATUS_IDLE"] = "inattivo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_STATUS_MOVING"] = "in movimento"
-- Tab labels. Two tabs: Units (BaseTable) and Great People (BaseMenu).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_TAB_UNITS"] = "Unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_TAB_GREAT_PEOPLE"] = "Grandi personaggi"
-- Units tab column headers. Name / Status reuse engine plain-noun keys.
-- Movement / Max moves / Strength / Ranged are mod-authored because the
-- engine's TXT_KEY_MO_SORT_* strings ("Sort By Strength") read awkwardly
-- as a column name and the engine's visible columns are icon-only.
-- Distance is mod-authored: leftmost column, sortKey is cube-distance
-- (nearest first on ascending), cell uses HexGeom.directionString --
-- the same compact "<count><dir>" format the scanner speaks ("3e",
-- "2nw, 1ne"). On the cursor's own hex the cell speaks SCANNER_HERE.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_COL_DISTANCE"] = "Distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SORT_MODE_MOVEMENT"] = "Mosse rimaste"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SORT_MODE_MAX_MOVES"] = "Mosse massime"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SORT_MODE_STRENGTH"] = "Forza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SORT_MODE_RANGED"] = "Distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_COL_ENEMIES_ADJACENT"] = "Nemici adiacenti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_COL_XP"] = "Esperienza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_COL_SQUAD"] = "Squadra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_SQUAD_NONE"] = "nessuna"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_XP_CELL"] = "{1_XP}, livello {2_Level}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_FORTIFY_MOD"] = "{1_Pct} percento forza"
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
    "{1_City}: {2_Turns}, {3_Progress} di {4_Threshold}, più {5_Rate} per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_GP_CITY_NO_PROGRESS"] =
    "{1_City}: {2_Progress} di {3_Threshold}, nessun progresso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_GP_TURNS_NEXT"] = "turno successivo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MO_GP_TURNS_N"] = {
    one = "{1_N} turno",
    other = "{1_N} turni",
}
-- AdvisorCounselPopup (BUTTONPOPUP_ADVISOR_COUNSEL). Four tabs, one per
-- advisor. Page item label is composed at Lua level from the engine's
-- TXT_KEY_ADVISOR_COUNSEL_PAGE_DISPLAY fraction + the counsel body so the
-- user hears "i/N, <paragraph>" only when the advisor has more than one
-- page. Empty-advisor fallback when Game.GetAdvisorCounsel() returns
-- nothing for that slot (early-game Science is the usual case). F10 help
-- entry covers the BaselineHandler binding that opens the popup.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_COUNSEL_EMPTY"] = "Nessun consiglio."
-- Function-row help entries. F1-F9 describe engine passthroughs (no mod
-- binding; BaselineHandler's passthroughKeys lets the keycode reach the
-- engine's own action). F10 is our advisor-counsel rebind; the strategic
-- view toggle the engine binds here is suppressed. Authored as help text
-- only so the map-mode help list documents the full function-row vocab
-- the user can reach from the map.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F1"] = "F1"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F1"] = "Apri la Civilopedia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F2"] = "F2"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F2"] = "Apri il consigliere economico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F3"] = "F3"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F3"] = "Apri il consigliere militare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F4"] = "F4"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F4"] = "Apri il consigliere diplomatico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F5"] = "F5"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F5"] = "Apri la schermata delle politiche sociali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F6"] = "F6"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F6"] = "Apri l'albero tecnologico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F7"] = "F7"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F7"] = "Apri il registro turni ed eventi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F8"] = "F8"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F8"] = "Apri la schermata dei progressi verso la vittoria"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F9"] = "F9"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F9"] = "Apri la schermata demografica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_COUNSEL_HELP_KEY"] = "F10"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ADVISOR_COUNSEL_HELP_DESC"] = "Apri i consigli del consigliere"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LAUNCH_BAR"] = "Barra di avvio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LAUNCH_BAR_ITEM"] = "{1_Screen}, {2_Key}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LAUNCH_BAR_HELP_DESC"] =
    "Apri la barra di avvio, un elenco di tutte le schermate con il loro tasto. Le schermate che richiedono la tua attenzione vengono per prime"
-- CityView hub. Preamble is spoken on open (and via F1). Yield names lead
-- each token so distinguishing information is at the front -- "food 3"
-- not "3 food" -- per the concise-announcement rule.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CITY_VIEW"] = "Città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_CONNECTED"] = "collegata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RAIL_CONNECTED"] = "collegata per ferrovia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_UNEMPLOYED"] = "{1_Num} disoccupati"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_FOOD"] = "cibo {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_PRODUCTION"] = "produzione {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_GOLD"] = "oro {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_SCIENCE"] = "scienza {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_FAITH"] = "fede {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_TOURISM"] = "turismo {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_CULTURE"] = "cultura {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_GOLDEN_AGE"] = "punti Età dell'Oro {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HAPPINESS"] = "felicità {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_UNHAPPINESS"] = "infelicità {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_KEY_NEXT"] = "Punto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_KEY_NEXT_AZERTY"] = "Due punti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_DESC_NEXT"] = "Città successiva"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_KEY_PREV"] = "Virgola"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_KEY_PREV_AZERTY"] = "Punto e virgola"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HELP_DESC_PREV"] = "Città precedente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_NO_NEXT_CITY"] = "nessuna città successiva"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_NO_PREV_CITY"] = "nessuna città precedente"
-- Hub items that push a sub-handler on Enter. The unemployed action is
-- an item on the hub itself, not a sub; its label carries the live count
-- so the user hears it when arrowing past and doesn't have to drill in
-- just to check.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_STATS"] = "Statistiche"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_WONDERS"] = "Meraviglie"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_GREAT_PEOPLE"] = "Progresso grandi personaggi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_WORKER_FOCUS"] = "Orientamento lavoratori"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_UNEMPLOYED_ACTION"] = "Disoccupati: {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_WONDERS_EMPTY"] = "Nessuna meraviglia costruita."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GP_EMPTY"] = "Nessuna generazione di grandi personaggi."

CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GP_ENTRY"] = "{1_Name}, {2_Cur} di {3_Max}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GP_RATE"] = "+{1_Num} per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOCUS_SELECTED"] = "{1_Label}, selezionato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOCUS_AVOID_GROWTH"] = "Evita crescita, {1_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOCUS_RESET"] = "Reimposta assegnazioni caselle"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOCUS_CHANGED"] = "{1_Label} selezionato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOCUS_RESET_DONE"] = "assegnazioni caselle reimpostate"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_NO_UNEMPLOYED"] = "nessun disoccupato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SLACKER_ASSIGNED"] = "assegnato"
-- Buildings sub-handler (§3.7). Drill-in opens on Enter over any building
-- entry; Sell is conditional on pCity:IsBuildingSellable and not-puppet, so
-- a non-sellable entry lands the user on a drill-in with just Back. The
-- sell-confirm modal speaks the engine's own TXT_KEY_SELL_BUILDING_INFO
-- so blind and sighted players see / hear the same confirmation text.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_BUILDINGS"] = "Edifici"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_BUILDINGS_EMPTY"] = "Nessun edificio."
-- Specialists sub-handler (§3.6). One item per slot across specialist-
-- capable buildings. Labels use labelFn so Enter-driven add/remove flips
-- the "empty" / "filled" suffix on the next navigate without rebuilding.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_SPECIALISTS"] = "Specialisti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALISTS_EMPTY"] = "Nessuno slot specialista."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_SLOT"] = "{1_Building} {2_Specialist} slot {3_N}, {4_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_EMPTY"] = "vuoto"
-- _FILLED_STATE substitutes into SPECIALIST_SLOT's {4_State} as the
-- in-list state token. _FILLED is the standalone confirmation spoken on
-- Enter when an unfilled slot just became filled. Two keys with identical
-- value so each can move independently if a future tense / particle
-- requires divergent forms in the target language.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_FILLED_STATE"] = "pieno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_PINNED_STATE"] = "pieno, fissato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_FILLED"] = "pieno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_UNFILLED"] = "vuoto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_FILLED_FROM_TILE"] =
    "pieno, lavoratore rimosso dalla casella"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_UNFILLED_TO_TILE"] =
    "vuoto, lavoratore assegnato alla casella"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALIST_CANNOT_ADD"] = "impossibile aggiungere specialista"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_MANUAL_SPECIALIST"] = "Controllo manuale specialisti, {1_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FREE_SPECIALISTS"] = {
    one = "{1_Num} specialista libero rimanente",
    other = "{1_Num} specialisti liberi rimanenti",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_NO_FREE_SPECIALISTS"] =
    "nessun specialista libero, {1_Num} infelicità per nuovo specialista"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPECIALISTS_RESET_DONE"] = "specialisti reimpostati"
-- Great works sub-handler (§3.12). One item per great-work slot, grouped by
-- building in label. Slot-type label is the work category ("art", "writing",
-- "music"), not the great-person class, because that's what occupies the
-- slot and what the player reasons about. Synthetic theming-bonus entry
-- per building when the bonus is non-zero -- label carries the bonus magnitude
-- and engine's theming tooltip text so the rule is audible inline.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_GREAT_WORKS"] = "Grandi opere"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_SLOT_ART"] = "arte"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_SLOT_WRITING"] = "scrittura"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_SLOT_MUSIC"] = "musica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_SLOT_FILLED"] = "{1_Building} slot {2_Slot} {3_N}, {4_Work}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_SLOT_EMPTY"] = "{1_Building} slot {2_Slot} {3_N}, vuoto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_THEMING_BONUS"] =
    "Bonus tematico {1_Building} più {2_Amount}. {3_Tip}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_GW_EMPTY_LIST"] = "Nessuno slot grande opera."
-- Production queue sub-handler (§3.1). Slot 1 is the currently-producing
-- item, so its announcement carries the production meter percent; slots 2+
-- only have name + turns. Processes (ORDER_MAINTAIN) have no turns line.
-- Drill-in moves and removes via GAMEMESSAGE_SWAP_ORDER / _POP_ORDER.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_PRODUCTION"] = "Coda di produzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_EMPTY"] = "Coda vuota."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT1_TRAIN"] = {
    one = "Slot 1, {1_Name}, {2_Turns} turno, {3_Percent} percento. {4_Help}",
    other = "Slot 1, {1_Name}, {2_Turns} turni, {3_Percent} percento. {4_Help}",
}
-- _TRAIN_INFINITE fires for buildable items (units / buildings / wonders)
-- whose remaining turns cannot be estimated from the current production
-- rate (typical for queued slots 2+ where the city has not yet started
-- accumulating progress towards the item). _PROCESS fires for
-- ORDER_MAINTAIN entries (Wealth, Research, Faith, Defense) that have no
-- completion turn or progress meter at any slot because they are
-- perpetual conversions, not buildable items.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT1_TRAIN_INFINITE"] =
    "Slot 1, {1_Name}, {2_Percent} percento. {3_Help}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT1_PROCESS"] = "Slot 1, {1_Name}. {2_Help}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT_TRAIN"] = {
    one = "Slot {1_N}, {2_Name}, {3_Turns} turno. {4_Help}",
    other = "Slot {1_N}, {2_Name}, {3_Turns} turni. {4_Help}",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT_TRAIN_INFINITE"] = "Slot {1_N}, {2_Name}. {3_Help}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT_PROCESS"] = "Slot {1_N}, {2_Name}"
-- Slot-specific remaining figure: substitutes for the helper's
-- "[ICON_PRODUCTION] Cost: X" line. Slot 2+ shows full needed; the head
-- slot subtracts whatever the engine has accumulated. The
-- [ICON_PRODUCTION] adjacent to "Production" collapses through the
-- TextFilter dedup so the screen reader hears "Production remaining: N".
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_REMAINING"] = "[ICON_PRODUCTION] Produzione rimanente: {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_ACTIONS"] = "Azioni {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_UP"] = "Sposta su"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_DOWN"] = "Sposta giù"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_TOP"] = "Sposta in cima"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_BOTTOM"] = "Sposta in fondo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_REMOVE"] = "Rimuovi dalla coda"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_BACK"] = "Indietro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_UP"] = "spostato su"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_DOWN"] = "spostato giù"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_TOP"] = "spostato in cima"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_BOTTOM"] = "spostato in fondo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_REMOVED"] = "rimosso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_QUEUE_MODE"] = "Modalità coda, {1_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_AUTOMATE"] = "Automatizza produzione, {1_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_CHOOSE"] = "Scegli produzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_PROD_PURCHASE"] = "Acquista con oro o fede"
-- Hex map sub-handler (§3.2). Arrow keys walk the cursor across the city's
-- own tile, its workable ring, and purchasable tiles. Tile announcement
-- composes yield line, worked-state word, buy cost, and PlotComposers.glance.
-- Enter over a workable ring plot issues TASK_CHANGE_WORKING_PLOT; over an
-- affordable purchasable plot issues SendCityBuyPlot; over an unaffordable
-- purchasable plot speaks "cannot afford" without sending.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_HEX"] = "Gestisci territorio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_MODE"] = "gestisci territorio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_WORKED"] = "lavorata"
-- "Pinned" = IsForcedWorkingPlot: a worker is here AND the citizen manager
-- won't pull them off. Vanilla's visual is a star/pin icon, so the metaphor
-- matches. Pressing Enter on a "not worked" tile lands here in one step --
-- the engine's TASK_CHANGE_WORKING_PLOT both assigns and forces in a single
-- task, same as a mouse left-click.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_PINNED"] = "fissata"
-- BLOCKED: tile cannot be worked at all (enemy unit on it, foreign
-- territory, or otherwise outside the city's reachable working set).
-- NOT_WORKED: workable in principle but no citizen is currently assigned
-- (an Enter press here triggers TASK_CHANGE_WORKING_PLOT to assign one).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_BLOCKED"] = "bloccata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_NOT_WORKED"] = "non lavorata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_SWAPPABLE"] = "scambiabile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_NOT_SWAPPABLE"] = "non scambiabile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_BUY_COST"] = "acquistabile, {1_Gold} oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_BUY_UNAFFORDABLE"] =
    "acquistabile, {1_Gold} oro, non hai abbastanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_CANNOT_AFFORD"] = "non hai abbastanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_KEY_MOVE"] = "Q A Z E D C"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_DESC_MOVE"] = "Sposta il cursore tra le caselle della città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_KEY_ENTER"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_DESC_ENTER"] =
    "Lavora la casella, scambiala con un'altra delle tue città o acquistala"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_KEY_BACK"] = "Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_DESC_BACK"] = "Torna al centro città"
-- Ranged strike sub-handler (§3.5). Hub item closes the city screen, enters
-- INTERFACEMODE_CITY_RANGE_ATTACK, and pushes a target picker. Cursor moves
-- freely via Baseline's QAZEDC; Space speaks a strike-specific preview
-- (target identity if in range, "cannot strike" otherwise); Enter commits
-- with a "fired" confirmation. Exit (commit, cancel, or external pop)
-- returns to the world map -- the city screen does not re-open.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_RANGED_STRIKE"] = "Attacco a distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RANGED_MODE"] = "attacco a distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RANGED_CANNOT_STRIKE"] = "impossibile attaccare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RANGED_FIRED"] = "attacco eseguito"
-- City-attacker damage preview. Mirrors the unit ranged preview shape
-- ("{name}, {my} vs {theirs}, ..."): the cursor already spoke the target
-- tile's full info, so this only names what is being shot at and the
-- engine-computed strengths and damage. No verdict (cities don't get
-- GetCombatPrediction) and no retaliation (city ranged is one-way).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITY_RANGED_PREVIEW"] =
    "{1_Name}, {2_MyStr} vs {3_TheirStr}, {4_Dmg} danni a loro"
-- Gift-unit / gift-improvement target picker (audit §7.7). Pushed from
-- the city-state diplo popup when the user chooses Gift > Unit or Gift >
-- Improvement; the engine's INTERFACEMODE_GIFT_UNIT and INTERFACEMODE_
-- GIFT_TILE_IMPROVEMENT are hex-click-only modes with no engine keyboard
-- path. Cursor moves freely via Baseline; Space speaks legality + plot
-- glance; Enter commits (gift-unit chains into BUTTONPOPUP_GIFT_CONFIRM,
-- gift-improvement calls Game.DoMinorGiftTileImprovement directly).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GIFT_UNIT_MODE"] = "dona unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GIFT_IMPROVEMENT_MODE"] = "dona miglioramento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GIFT_IMPROVEMENT_GIVEN"] = "miglioramento donato"
-- Rename / Raze hub items (§3.13, §3.14). Rename fires BUTTONPOPUP_RENAME_CITY,
-- whose accessibility is handled by SetCityNameAccess. Raze fires the Yes/No
-- confirmation popup (BUTTONPOPUP_CONFIRM_CITY_TASK with TASK_RAZE), handled
-- by GenericPopupAccess. Unraze is a direct Network.SendDoTask -- no popup.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_RENAME"] = "Rinomina città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_RAZE"] = "Rade al suolo la città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HUB_UNRAZE"] = "Interrompi distruzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_UNRAZE_DONE"] = "distruzione interrotta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RENAME_TOO_SHORT"] = "Il nome deve avere almeno 3 caratteri. Annullato."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RENAME_INVALID_CHARS"] = "Il nome contiene caratteri non validi. Annullato."
-- Foreign / spy-screen refusals. Spying on a foreign city opens CityView
-- in viewing mode (UI.IsCityScreenViewingMode true and / or owner not the
-- active player). Vanilla disables every write surface; we surface the same
-- items but speak a refusal on press so a blind player hears why nothing
-- happened. The HEX_PURCHASABLE_FOREIGN variant strips the gold cost from
-- the buy-cost line because that number is mod-authored intel vanilla
-- doesn't show on the espionage view.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_SPYING_PREFIX"] = "spia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_NO_CYCLE_SPYING"] = "cambio città non disponibile durante la spia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_RANGED"] =
    "non puoi eseguire attacchi a distanza per una città che non possiedi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION"] =
    "non puoi cambiare la produzione per una città che non possiedi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_WORK_TILE"] =
    "non puoi lavorare le caselle per una città che non possiedi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_BUY_PLOT"] =
    "non puoi acquistare caselle per una città che non possiedi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_SELL"] =
    "non puoi vendere edifici in una città che non possiedi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_FOCUS"] =
    "non puoi cambiare il focus per una città che non possiedi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_SPECIALIST"] =
    "non puoi gestire gli specialisti in una città che non possiedi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_GREAT_WORK_OPEN"] =
    "non puoi vedere le grandi opere in una città che non possiedi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_SLACKER"] =
    "non puoi assegnare i cittadini in una città che non possiedi"

CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYVIEW_HEX_PURCHASABLE_FOREIGN"] = "acquistabile"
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
    one = "{1_Num} casella scoperta",
    other = "{1_Num} caselle scoperte",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_HEADER"] = "Scoperto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_ENEMY"] = "Nemici: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_UNITS"] = "Unità: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_CITIES"] = "Città: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REVEAL_RESOURCES"] = "Risorse: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HIDDEN_HEADER"] = "Nascosto"
-- Foreign-unit watch. Four lines spoken at the start of each player turn
-- summarising what foreign units entered / left view during the AI turn
-- just past, split by hostile (at-war + barb) and neutral (everyone else
-- not on the active team). The list arg is comma-joined "{count} {civ-
-- adjective} {unit-name}" pieces; count is omitted when 1. Bare unit name
-- without a plural suffix is intentional (Civ V text data has no plural
-- TXT keys; hand-rolling per-locale plural rules is a maintenance trap).
-- Foreign-unit watch. Four lines spoken at the start of each player turn
-- summarising what foreign units entered / left view during the AI turn
-- just past, split by hostile (at-war + barb) and neutral (everyone else
-- not on the active team). The list arg is comma-joined "{count} {civ-
-- adjective} {unit-name}" pieces; count is omitted when 1. Bare unit name
-- without a plural suffix is intentional (Civ V text data has no plural
-- TXT keys; hand-rolling per-locale plural rules is a maintenance trap).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_HOSTILE_ENTERED"] = "Nuove unità ostili in vista: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_HOSTILE_LEFT"] = "Unità ostili non più in vista: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_NEUTRAL_ENTERED"] = "Nuove unità neutrali in vista: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_NEUTRAL_LEFT"] = "Unità neutrali non più in vista: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_ENTERED_HOSTILE_GROUP"] = "Nuove unità ostili in vista"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_ENTERED_NEUTRAL_GROUP"] = "Nuove unità neutrali in vista"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_ENTERED_NUMBERED"] = "{1_Name} {2_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_UNIT_GONE"] = "Non più in vista"
-- Foreign-clear watch. One line spoken at the start of each player turn
-- summarising goody huts and barbarian camps that some other civ cleared
-- on a plot the active team could see during the AI turn just past. Camps
-- and ruins are tallied separately and joined with the AND key when both
-- are non-zero. Pluralized via Text.formatPlural; PREFIX / AND / SUFFIX
-- are bare strings so translators get full control of word order.
-- Foreign-clear watch. One line spoken at the start of each player turn
-- summarising goody huts and barbarian camps that some other civ cleared
-- on a plot the active team could see during the AI turn just past. Camps
-- and ruins are tallied separately and joined with the AND key when both
-- are non-zero. Pluralized via Text.formatPlural; PREFIX / AND / SUFFIX
-- are bare strings so translators get full control of word order.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_CLEAR_PREFIX"] = "Un'altra civiltà ha conquistato "
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_CLEAR_AND"] = " e "
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_CLEAR_SUFFIX"] = "."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_CAMP_PART"] = {
    one = "{1_Num} accampamento barbarico visibile",
    other = "{1_Num} accampamenti barbarici visibili",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_RUIN_PART"] = {
    one = "{1_Num} rovine antiche visibili",
    other = "{1_Num} rovine antiche visibili",
}
-- Gone-on-revisit. RevealAnnounce speaks this as the third line of its
-- flush (after Revealed: and Hidden:) when a barbarian camp / ancient
-- ruins disappeared from a plot the active team had previously seen
-- it on. Singular form drops the count for naturalness ("Gone:
-- barbarian camp" beats "Gone: 1 barbarian camp"); plural prefixes
-- the count. AND-join reuses TXT_KEY_CIVVACCESS_FOREIGN_CLEAR_AND
-- since the connective is the same.
-- Gone-on-revisit. RevealAnnounce speaks this as the third line of its
-- flush (after Revealed: and Hidden:) when a barbarian camp / ancient
-- ruins disappeared from a plot the active team had previously seen
-- it on. Singular form drops the count for naturalness ("Gone:
-- barbarian camp" beats "Gone: 1 barbarian camp"); plural prefixes
-- the count. AND-join reuses TXT_KEY_CIVVACCESS_FOREIGN_CLEAR_AND
-- since the connective is the same.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GONE_HEADER"] = "Scomparso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GONE_CAMP_PART"] = {
    one = "accampamento barbarico",
    other = "{1_Num} accampamenti barbarici",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GONE_RUIN_PART"] = {
    one = "rovine antiche",
    other = "{1_Num} rovine antiche",
}
-- Turn lifecycle speech. Turn-start is the game-side "Turn: N" label plus
-- the game's AD/BC year, joined by a comma so the moving parts (number
-- first, year second) read as a single line.
-- Turn lifecycle speech. Turn-start is the game-side "Turn: N" label plus
-- the game's AD/BC year, joined by a comma so the moving parts (number
-- first, year second) read as a single line.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_START"] = "{1_Turn}, {2_Date}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_ENDED"] = "Turno terminato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_END_TURN_CANCELED"] = "Fine turno annullata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_END_TURN_REFUSED"] = "Turno non terminato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MP_TURN_REMINDER"] = "Tutti ti stanno aspettando. Termina il tuo turno."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_END_TURN_VOTE_PENDING"] = "Proposta in attesa del tuo voto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_END_TURN_DEAL_PENDING"] = "Accordo in attesa della tua risposta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_END_TURN_POLICY_SAVED"] = "Politica saltata, cultura mantenuta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_HELP_KEY_END"] = "Control più spazio o Control più Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_HELP_DESC_END"] = "Termina il turno, o annuncia e apre il primo blocco"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_HELP_KEY_FORCE"] =
    "Control più Shift più spazio o Control più Shift più Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_HELP_DESC_FORCE"] =
    "Termina il turno ignorando il messaggio sulle unità senza ordini, o quello sulla politica quando è attiva l'opzione che permette di mantenere la cultura non spesa; gli altri blocchi vengono comunque annunciati e aperti"
-- Empire status readouts (T/R/G/H/F/P/I bare-letter keys in baseline). Each
-- key speaks one composed line; conditional clauses join with comma. Help
-- entries describe the underlying readout, not the panel item, since the
-- speech composes data from multiple panel surfaces.
-- Empire status readouts (T/R/G/H/F/P/I bare-letter keys in baseline). Each
-- key speaks one composed line; conditional clauses join with comma. Help
-- entries describe the underlying readout, not the panel item, since the
-- speech composes data from multiple panel surfaces.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_SUPPLY_OVER"] = "{1_Num} oltre il limite di unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_RESEARCH_ACTIVE"] = {
    one = "{1_Turns} turno a {2_Tech}, scienza +{3_Rate}",
    other = "{1_Turns} turni a {2_Tech}, scienza +{3_Rate}",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_RESEARCH_DONE"] = "{1_Tech} completata, scienza +{2_Rate}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_RESEARCH_NONE"] = "Nessuna ricerca, scienza +{1_Rate}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_RESEARCH_OFF"] = "Scienza disattivata"
-- Plural is driven by {4_Avail}: "1 of 1 trade route" vs "1 of 5 trade
-- routes". The Used count can be 1 even when Avail is many.
-- Plural is driven by {4_Avail}: "1 of 1 trade route" vs "1 of 5 trade
-- routes". The Used count can be 1 even when Avail is many.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GOLD_POSITIVE"] = {
    one = "+{1_Rate} oro, {2_Total} totale, {3_Used} di {4_Avail} rotta commerciale",
    other = "+{1_Rate} oro, {2_Total} totale, {3_Used} di {4_Avail} rotte commerciali",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GOLD_NEGATIVE"] = {
    one = "meno {1_Rate} oro, {2_Total} totale, {3_Used} di {4_Avail} rotta commerciale",
    other = "meno {1_Rate} oro, {2_Total} totale, {3_Used} di {4_Avail} rotte commerciali",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_SHORTAGE_ITEM"] = "nessuna {1_Resource}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_STILL_PLAYING"] = "ancora in gioco: {1_Names}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_TIMER_HOURS"] = {
    one = "{1_Hours} ora",
    other = "{1_Hours} ore",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_TIMER_MINUTES"] = {
    one = "{1_Minutes} minuto",
    other = "{1_Minutes} minuti",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_TIMER_SECONDS"] = {
    one = "{1_Seconds} secondo",
    other = "{1_Seconds} secondi",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_TIMER_LEFT"] = "{1_Time} rimanenti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TURN_TIMER_LEFT_TWO"] = "{1_Large} e {2_Small} rimanenti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCENARIO_TURNS_REMAINING"] = {
    one = "{1_Turns} turno rimanente",
    other = "{1_Turns} turni rimanenti",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_LUXURY_INVENTORY_ITEM"] = "{1_Name} {2_Count}"
-- Section labels for Shift+letter detail readouts. Inserted as
-- "{Label}: " between sections by newDetail.compose() at transitions
-- the engine's first item doesn't already anchor (Help and Income
-- reuse engine TXT_KEY_HELP / TXT_KEY_EO_INCOME).
-- Section labels for Shift+letter detail readouts. Inserted as
-- "{Label}: " between sections by newDetail.compose() at transitions
-- the engine's first item doesn't already anchor (Help and Income
-- reuse engine TXT_KEY_HELP / TXT_KEY_EO_INCOME).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SECTION_GOLDEN_AGE"] = "Età dell'Oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SECTION_RELIGIONS"] = "Religioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SECTION_GREAT_PEOPLE"] = "Grandi personaggi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SECTION_INFLUENCE"] = "Influenza"
-- Empire status readout payloads. Each STATUS_* below is one composed line
-- spoken by a bare-letter empire-status key (T/R/G/H/F/P/I) or its Shift+
-- detail variant; the active variant is selected by the live engine state
-- (e.g. STATUS_HAPPY when net happiness is non-negative, STATUS_UNHAPPY
-- between -1 and -9, STATUS_VERY_UNHAPPY below). _OFF tokens fire when the
-- corresponding system is disabled in the game options. The HELP_KEY /
-- HELP_DESC pairs further down cover all of these for the help overlay.
-- Empire status readout payloads. Each STATUS_* below is one composed line
-- spoken by a bare-letter empire-status key (T/R/G/H/F/P/I) or its Shift+
-- detail variant; the active variant is selected by the live engine state
-- (e.g. STATUS_HAPPY when net happiness is non-negative, STATUS_UNHAPPY
-- between -1 and -9, STATUS_VERY_UNHAPPY below). _OFF tokens fire when the
-- corresponding system is disabled in the game options. The HELP_KEY /
-- HELP_DESC pairs further down cover all of these for the help overlay.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HAPPY"] = "+{1_Excess} felicità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_UNHAPPY"] = "Infelice meno {1_Deficit}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_VERY_UNHAPPY"] = "Molto infelice meno {1_Deficit}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GA_ACTIVE"] = {
    one = "Età dell'Oro per {1_Turns} turno",
    other = "Età dell'Oro per {1_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GA_PROGRESS"] = "{1_Cur} di {2_Threshold} per l'Età dell'Oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GA_RATE"] = "più {1_Rate} per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_GA_RATE_NEGATIVE"] = "meno {1_Rate} per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_APPROVAL"] = "{1_Percent} percento approvazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_CITIZEN_COUNTS"] = {
    one = "{1_Happy} felice, {2_Unhappy} infelice cittadino",
    other = "{1_Happy} felici, {2_Unhappy} infelici cittadini",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_ECSTATIC"] = "estatico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_HAPPY"] = "felice"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_CONTENT"] = "soddisfatto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_UNHAPPY"] = "infelice"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_VERY_UNHAPPY"] = "molto infelice"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TIER_SUPER_UNHAPPY"] = "estremamente infelice"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HAPPINESS_OFF"] = "Felicità disattivata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_FAITH"] = "+{1_Rate} fede, {2_Total} totale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_FAITH_OFF"] = "Religione disattivata"
-- Replaces TXT_KEY_TP_FAITH_NEXT_PANTHEON, which inlines a long rules
-- explainer after the data value.
-- Replaces TXT_KEY_TP_FAITH_NEXT_PANTHEON, which inlines a long rules
-- explainer after the data value.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_FAITH_NEXT_PANTHEON"] = "{1_Num} fede per il prossimo pantheon"
-- Replaces TXT_KEY_TP_FAITH_PANTHEONS_LOCKED, a four-sentence rules
-- paragraph with no live data.
-- Replaces TXT_KEY_TP_FAITH_PANTHEONS_LOCKED, a four-sentence rules
-- paragraph with no live data.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_FAITH_PANTHEONS_LOCKED"] = "nessun pantheon disponibile"
-- Replaces TXT_KEY_TP_FAITH_NEXT_PROPHET, a one-sentence verbose phrasing
-- that wraps a single data value.
-- Replaces TXT_KEY_TP_FAITH_NEXT_PROPHET, a one-sentence verbose phrasing
-- that wraps a single data value.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_FAITH_NEXT_PROPHET"] = "{1_Num} fede per il prossimo grande profeta"
-- Replaces TXT_KEY_TP_TECH_CITY_COST and TXT_KEY_TP_CULTURE_CITY_COST,
-- both one-sentence explainers wrapping a single percent. The engine's
-- policy version also tacks on a "don't expand too much!" rules nudge.
-- Replaces TXT_KEY_TP_TECH_CITY_COST and TXT_KEY_TP_CULTURE_CITY_COST,
-- both one-sentence explainers wrapping a single percent. The engine's
-- policy version also tacks on a "don't expand too much!" rules nudge.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TECH_CITY_COST"] = "+{1_Pct}% costo tecnologie per città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_POLICY_CITY_COST"] = "+{1_Pct}% costo politiche per città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_POLICY"] = {
    one = "+{1_Rate} cultura, {2_Turns} turno alla politica",
    other = "+{1_Rate} cultura, {2_Turns} turni alla politica",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_POLICY_NONE_LEFT"] = "+{1_Rate} cultura, nessuna politica rimanente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_POLICY_STALLED"] =
    "nessuna cultura, {1_Cur} di {2_Cost} alla prossima politica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_POLICY_OFF"] = "Politiche disattivate"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TOURISM"] = "+{1_Rate} turismo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TOURISM_INFLUENTIAL"] = {
    one = "+{1_Rate} turismo, influente su {2_Count} civiltà",
    other = "+{1_Rate} turismo, influente su {2_Count} civiltà",
}
-- Plural is driven by {3_Total}: "1 of 1 civ" vs "1 of 5 civs". {2_Count}
-- can be 1 even when Total is many.
-- Plural is driven by {3_Total}: "1 of 1 civ" vs "1 of 5 civs". {2_Count}
-- can be 1 even when Total is many.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_TOURISM_WITHIN_REACH"] = {
    one = "+{1_Rate} turismo, influente su {2_Count} di {3_Total} civiltà",
    other = "+{1_Rate} turismo, influente su {2_Count} di {3_Total} civiltà",
}
-- Help-overlay entries for the empire status readout keys above. Each
-- pair is one row in the help screen: KEY_* names the keystroke, DESC_*
-- summarises what the key reads. The bare-letter variants (T R G H F P I)
-- speak the headline summary; the Shift+letter _DETAIL variants speak the
-- per-source breakdown.
-- Help-overlay entries for the empire status readout keys above. Each
-- pair is one row in the help screen: KEY_* names the keystroke, DESC_*
-- summarises what the key reads. The bare-letter variants (T R G H F P I)
-- speak the headline summary; the Shift+letter _DETAIL variants speak the
-- per-source breakdown.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_TURN"] = "T"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_TURN"] =
    "Turno e data, con rifornimento di unità se oltre il limite e carenze di risorse strategiche"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_RESEARCH"] = "R"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_RESEARCH"] = "Ricerca corrente e scienza per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_GOLD"] = "G"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_GOLD"] = "Oro per turno, totale e rotte commerciali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_HAPPINESS"] = "H"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_HAPPINESS"] =
    "Felicità dell'impero, numero di lussi che forniscono felicità e Età dell'Oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_FAITH"] = "F"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_FAITH"] = "Fede per turno e totale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_POLICY"] = "P"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_POLICY"] = "Cultura per turno e tempo alla prossima politica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_TOURISM"] = "I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_TOURISM"] = "Turismo per turno e numero di civiltà influenzate"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_RESEARCH_DETAIL"] = "Shift più R"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_RESEARCH_DETAIL"] = "Dettaglio scienza per fonte"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_GOLD_DETAIL"] = "Shift più G"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_GOLD_DETAIL"] = "Entrate e spese in oro per fonte"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_HAPPINESS_DETAIL"] = "Shift più H"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_HAPPINESS_DETAIL"] =
    "Fonti di felicità, fonti di infelicità ed effetto dell'Età dell'Oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_FAITH_DETAIL"] = "Shift più F"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_FAITH_DETAIL"] =
    "Dettaglio fede per fonte e tempi del profeta o pantheon"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_POLICY_DETAIL"] = "Shift più P"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_POLICY_DETAIL"] = "Dettaglio cultura per fonte"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_TOURISM_DETAIL"] = "Shift più I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_TOURISM_DETAIL"] =
    "Grandi opere, slot vuoti e numero di civiltà influenzate"
-- Task list readout. Scenario-driven objective tracker; silent when no
-- active tasks exist (the common case outside scenarios and tutorials).
-- Task list readout. Scenario-driven objective tracker; silent when no
-- active tasks exist (the common case outside scenarios and tutorials).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TASKLIST_HELP_KEY"] = "Shift più T"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TASKLIST_HELP_DESC"] = "Leggi gli obiettivi dello scenario attivi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BRIEFING_HELP_KEY"] = "Shift più B"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BRIEFING_HELP_DESC"] = "Leggi l'introduzione dello scenario"
-- GameMenu (Esc pause menu) tab labels and mod-list payloads. Tab labels
-- sit alongside the engine-keyed Details tab (TXT_KEY_POPUP_GAME_DETAILS).
-- The Mods tab lists every mod active in the current save: NO_MODS for the
-- empty-list state, MOD_ENTRY for each row.
-- GameMenu (Esc pause menu) tab labels and mod-list payloads. Tab labels
-- sit alongside the engine-keyed Details tab (TXT_KEY_POPUP_GAME_DETAILS).
-- The Mods tab lists every mod active in the current save: NO_MODS for the
-- empty-list state, MOD_ENTRY for each row.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GAMEMENU_ACTIONS_TAB"] = "Azioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GAMEMENU_MODS_TAB"] = "Mod"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GAMEMENU_NO_MODS"] = "Nessuna mod attivata."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GAMEMENU_MOD_ENTRY"] = "{1_Title}, versione {2_Version}"
-- Civilopedia (picker/reader two-tab) strings. PICKER_READER_EMPTY and
-- _NO_SELECTION are the two empty-state words used by the shared
-- PickerReader widget; they are mirrored in the FrontEnd strings file
-- because PickerReader serves both Contexts (saves picker, mods picker,
-- replay picker on the front-end side; civilopedia on the in-game side).
-- Civilopedia (picker/reader two-tab) strings. PICKER_READER_EMPTY and
-- _NO_SELECTION are the two empty-state words used by the shared
-- PickerReader widget; they are mirrored in the FrontEnd strings file
-- because PickerReader serves both Contexts (saves picker, mods picker,
-- replay picker on the front-end side; civilopedia on the in-game side).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_CATEGORIES_TAB"] = "Categorie"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_CONTENT_TAB"] = "Contenuto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_NO_ARTICLE"] = "Nessun testo disponibile per questa voce."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PICKER_READER_EMPTY"] = "Nessun contenuto per questa voce."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PICKER_READER_NO_SELECTION"] =
    "Nessuna voce selezionata. Passa alla scheda {1_TabName} per sceglierne una."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_INTRO"] = "Introduzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_NO_PREV_HISTORY"] = "Inizio della storia."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_NO_NEXT_HISTORY"] = "Fine della storia."

CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_PEDIA_HISTORY"] = "Articolo precedente o successivo nella cronologia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_SEARCH_PROMPT"] = "ricerca"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_SEARCH_RESULTS"] = {
    one = "{1_N} risultato",
    other = "{1_N} risultati",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PEDIA_SEARCH_NO_MATCH"] = "nessuna corrispondenza per {1_Query}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_F"] = "Control più F"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_PEDIA_SEARCH"] = "Cerca nel testo degli articoli"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ADVISOR_INFO_HISTORY"] =
    "Concetto precedente o successivo nella cronologia"
-- ===== SaveMenu =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_SAVES_TAB"] = "Salvataggi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_DETAILS_TAB"] = "Dettagli salvataggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_NO_SAVES"] = "Nessun salvataggio in questa lista."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_NAME_LABEL"] = "Nome salvataggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_INVALID_NAME"] =
    "Il nome del salvataggio è vuoto o contiene caratteri non validi."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_OVERWRITE_ACTION"] = "Sovrascrivi questo salvataggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_TO_SLOT_ACTION"] = "Salva in questo slot"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_OVERWRITE_CONFIRM"] = "Sovrascrivere {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_OVERWRITE_CLOUD_CONFIRM"] = "Sovrascrivere lo slot Steam Cloud {1_Num}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_DELETE_CONFIRM"] = "Eliminare {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_DELETED"] = "Salvataggio eliminato."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SAVE_CLOUD_SLOT_EMPTY"] = "Slot Steam Cloud {1_Num}: vuoto"
-- ===== Icon spoken replacements =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GOLD"] = "oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_FOOD"] = "cibo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_PRODUCTION"] = "produzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_CULTURE"] = "cultura"
-- Dedup alias copied from the game's localized text, not translated (see en_US). "" means the primary spoken form already collapses.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_CULTURE_ALT"] = ""
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_SCIENCE"] = "scienza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RESEARCH"] = "scienza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_FAITH"] = "fede"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_TOURISM"] = "turismo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_INFLUENCE"] = "influenza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE"] = "grandi personaggi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT"] = "grande personaggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_ARTIST"] = "punti Grande Artista"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_ENGINEER"] = "punti Grande Ingegnere"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_MERCHANT"] = "punti Grande Mercante"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_SCIENTIST"] = "punti Grande Scienziato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_GPP"] = "gpp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_WORK"] = "capolavoro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_BORDER_GROWTH"] = "punti crescita confine"
-- Dedup alias copied from the game's localized text, not translated (see en_US). "" means the primary spoken form already collapses.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_BORDER_GROWTH_ALT"] = "border growth"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GOLDEN_AGE"] = "punti Età dell'Oro"
-- Dedup alias copied from the game's localized text, not translated (see en_US). "" means the primary spoken form already collapses.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GOLDEN_AGE_ALT"] = "golden age"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_GENERAL"] = "punti grande generale"
-- Dedup alias copied from the game's localized text, not translated (see en_US). "" means the primary spoken form already collapses.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_GENERAL_ALT"] = "great general"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_ADMIRAL"] = "punti grande ammiraglio"
-- Dedup alias copied from the game's localized text, not translated (see en_US). "" means the primary spoken form already collapses.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_ADMIRAL_ALT"] = "great admiral"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_POPULATION"] = "popolazione"
-- Dedup alias copied from the game's localized text, not translated (see en_US). "" means the primary spoken form already collapses.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_POPULATION_ALT"] = "citizen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_STRENGTH"] = "forza di combattimento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_STRENGTH_ALT"] = "forza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH"] = "forza di combattimento a distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT"] = "forza a distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_STRIKE"] = "colpo a distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_ATTACK"] = "attacco a distanza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_RANGE"] = "portata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_CITY_STRIKE"] = "forza d'attacco sulla città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_MOVEMENT"] = "mosse"
-- Dedup alias copied from the game's localized text, not translated (see en_US). "" means the primary spoken form already collapses.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_MOVEMENT_ALT"] = "movimento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_HAPPY"] = "felicità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_HAPPY_ALT"] = "felice"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_UNHAPPY"] = "infelicità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_UNHAPPY_ALT"] = "infelice"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_ARROW_LEFT"] = "sinistra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_ARROW_RIGHT"] = "destra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_CHECKMARK"] = "segno di spunta"
-- ===== ChooseProduction =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_PRODUCTION"] = "Scegli produzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_TAB_PRODUCE"] = "Produci"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_TAB_PURCHASE"] = "Acquista"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_GROUP_QUEUE"] = "Coda corrente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_PUPPET"] = "fantoccio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_ADDED_SLOT"] = "aggiunto, slot {1_Slot} in coda"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_QUEUE_FULL"] = "coda piena"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_QUEUE_EMPTY"] = "coda vuota"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_PREAMBLE_QUEUE_COUNT"] = "coda con {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_TURNS"] = {
    one = "{1_Num} turno",
    other = "{1_Num} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_GOLD"] = "{1_Num} oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_FAITH"] = "{1_Num} fede"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_INVEST_GOLD"] = "investi, {1_Num} oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_BUILDING"] = "costruzione di {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_PURCHASED"] = "acquistato {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_INVESTED"] = "investito in {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_INVEST_REDUCED"] = "costo di produzione ridotto di {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_INVEST_NO_REDUCTION"] =
    "nessuna riduzione del costo di produzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_DISABLED_REASON"] = "disattivato, {1_Reason}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PROD_INVESTED"] = "investito"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_QUEUE_SLOT"] = {
    one = "{1_Name}, {2_Turns} turno",
    other = "{1_Name}, {2_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSEPRODUCTION_QUEUE_SLOT_PROCESS"] = "{1_Name}"
-- ===== ChooseTech =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_TECH"] = "Scegli ricerca"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_PREAMBLE_FREE"] = "tecnologia gratuita, {1_N} rimanenti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_PREAMBLE_STEALING"] = "furto da {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_PREAMBLE_SCIENCE"] = "{1_N} scienza per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_CURRENT_PIN"] = {
    one = "ricerca corrente {1_Name}, {2_Turns} turno",
    other = "ricerca corrente {1_Name}, {2_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_STATUS_FREE"] = "gratuita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_STATUS_CURRENT"] = "in corso di ricerca"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_STATUS_QUEUED"] = "slot in coda {1_Slot}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_TURNS"] = {
    one = "{1_Num} turno",
    other = "{1_Num} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STEAL_COST"] = "costo furto {1_Num} scienza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_OPEN_TREE"] = "Apri albero tecnologico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_COMMIT"] = "ricerca di {1_Name} avviata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_COMMIT_FREE"] = "{1_Name} ottenuta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOOSETECH_COMMIT_STOLEN"] = "{1_Name} rubata"
-- ===== Tech Tree =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_TECH_TREE"] = "Albero tecnologico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_FOREIGN_TITLE"] = "{1_Civ} Albero delle tecnologie"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FOREIGN_VIEW_READONLY"] = "sola lettura, nessuna modifica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_TAB_TREE"] = "Tutte le tecnologie"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_TAB_QUEUE"] = "Coda"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_SEARCH_RESULTS"] = "Risultati della ricerca"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STATUS_RESEARCHED"] = "ricercata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STATUS_AVAILABLE"] = "disponibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STATUS_UNAVAILABLE"] = "prerequisiti non soddisfatti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STATUS_UNAVAILABLE_REQUIRES"] = "richiede {1_Prereqs}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_STATUS_LOCKED"] = "bloccata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_QUEUE_EMPTY"] = "nessuna ricerca corrente, coda vuota"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_QUEUE_CURRENT_TOKEN"] = "corrente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_QUEUED_COMMIT"] = "{1_Name} in coda"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_REJECT_RESEARCHED"] = "già ricercata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_REJECT_FREE_INELIGIBLE"] = "non disponibile come tecnologia gratuita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_REJECT_STEAL_INELIGIBLE"] = "impossibile rubare questa tecnologia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_NAV"] = "Su/Giù/Sinistra/Destra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_NAV_GRID"] =
    "Su/Giù nella colonna dell'epoca, Sinistra/Destra tra le righe"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_NAV_TREE"] =
    "Destra per la tecnologia dipendente, Sinistra per il prerequisito, Su/Giù tra le alternative"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_TOGGLE_MODE"] = "Space"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_TOGGLE_MODE"] = "Alterna navigazione a griglia o ad albero"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_MODE_GRID"] = "griglia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_MODE_TREE"] = "albero"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_ENTER"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_ENTER"] = "Ricerca la tecnologia selezionata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_SHIFT_ENTER"] = "Shift più Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_SHIFT_ENTER"] = "Aggiungi la tecnologia selezionata alla coda"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_PEDIA"] = "Control più I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_PEDIA"] = "Apri la voce della Civilopedia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_SEARCH"] = "Lettera / cifra / spazio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_SEARCH"] = "Digita per cercare per nome o sblocchi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_F6"] = "F6"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_F6"] = "Chiudi albero tecnologico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_KEY_CLOSE"] = "Escape"

CivVAccess_Strings["TXT_KEY_CIVVACCESS_TECHTREE_HELP_DESC_CLOSE"] = "Chiudi albero delle tecnologie"

-- Social Policies popup
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_SOCIAL_POLICY"] = "Politiche Sociali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_FOREIGN_TITLE"] = "{1_Civ} Politiche sociali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_TAB_POLICIES"] = "Politiche"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_TAB_IDEOLOGY"] = "Ideologia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_OPENED"] = "aperto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_FINISHED"] = "completato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_ADOPTABLE"] = "adottabile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_LOCKED_ERA"] = "bloccato, richiede {1_Era}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_LOCKED_RELIGION"] =
    "bloccato, richiede una religione fondata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_LOCKED"] = "bloccato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_BLOCKED"] = "bloccato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_STATUS_NOT_OPENED"] = "non aperta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_BRANCH_COUNT"] = "{1_Num} di {2_Total} adottate"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_OPENER"] =
    "apertura, concessa gratuitamente all'apertura del percorso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_FINISHER"] =
    "completamento, assegnato al termine del percorso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_ADOPTED"] = "adottata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_NOT_ADOPTED"] = "non adottata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_ADOPTABLE"] = "adottabile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_BLOCKED"] = "bloccata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_LOCKED"] = "bloccata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_POLICY_LOCKED_REQUIRES"] = "bloccata, richiede {1_Prereqs}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_OPEN_BRANCH_ITEM"] = "apri {1_Branch}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_PREAMBLE_CULTURE"] =
    "{1_Cur} di {2_Cost} cultura, {3_Per} per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_PREAMBLE_TURNS"] = {
    one = "{1_Turns} turno alla prossima politica",
    other = "{1_Turns} turni alla prossima politica",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_PREAMBLE_FREE_POLICIES"] = {
    one = "{1_Num} politica gratuita disponibile",
    other = "{1_Num} politiche gratuite disponibili",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_PREAMBLE_FREE_TENETS"] = {
    one = "{1_Num} principio gratuito disponibile",
    other = "{1_Num} principi gratuiti disponibili",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_NOT_STARTED"] = "ideologia non ancora abbracciata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_DISABLED"] = "ideologia disattivata in questa partita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_LEVEL_1"] = "Principi di livello 1"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_LEVEL_2"] = "Principi di livello 2"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_LEVEL_3"] = "Principi di livello 3"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_FILLED"] = "slot {1_Num}, {2_Name}, {3_Effect}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_FILLED_NAME_ONLY"] = "slot {1_Num}, {2_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_EMPTY_AVAILABLE"] = "slot {1_Num}, vuoto, disponibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_EMPTY"] = "slot {1_Num}, vuoto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_EMPTY_REQ_SLOT"] = "slot {1_Num}, vuoto, richiede slot {2_Req}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_EMPTY_REQ_CROSS"] =
    "slot {1_Num}, vuoto, richiede livello {2_Level} slot {3_Req}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SLOT_EMPTY_CULTURE"] = "slot {1_Num}, vuoto, cultura insufficiente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SWITCH_IDEOLOGY"] = "cambia ideologia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SWITCH_IDEOLOGY_DISABLED"] = "cambia ideologia, non disponibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_OPINION_UNHAPPINESS"] = "infelicità {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_TENET_PICKER"] = "Scegli principio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_NO_TENETS"] = "nessun principio disponibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_ADOPT_POLICY"] = "Adotta {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_OPEN_BRANCH"] = "Apri il percorso {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_ADOPT_TENET"] = "Adotta {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_SWITCH_IDEOLOGY"] = "Cambia ideologia?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_ADOPTED"] = "adottata {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_OPENED"] = "aperto {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_ADOPTED_TENET"] = "principio adottato {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SOCIALPOLICY_SWITCHED"] = "cambio di ideologia richiesto"
-- Number-entry primitive (BaseMenuNumberEntry). Digits / Backspace / Enter /
-- Esc bindings with their own help strings because the digit surface isn't
-- covered by the menu's standard A-Z search entry.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_DIGITS"] = "Cifre"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_BACKSPACE"] = "Backspace"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NUMENTRY_DIGIT"] = "Aggiungi cifra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NUMENTRY_BACKSPACE"] = "Rimuovi ultima cifra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NUMENTRY_COMMIT"] = "Conferma importo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUMENTRY_PROMPT"] = "inserisci {1_Label}, max {2_Max}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_NUMENTRY_EMPTY"] = "vuoto"
-- Diplomacy trade screen. Labels for the flat top-level menu (Your / Their
-- Offer), drawer tab names, quantity-bearing Offering lines, and the Other
-- Players group for third-party peace / war actions.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_TRADE"] = "Scambi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_TRADE_WITH"] = "Scambi con {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_YOUR_OFFER"] = "La tua offerta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_THEIR_OFFER"] = "La loro offerta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_TAB_OFFERING"] = "In offerta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_TAB_AVAILABLE"] = "Disponibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_STRATEGIC_OFFERING"] = "{1_Resource}, {2_Qty}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_CITY_OFFERING"] = "{1_Name}, popolazione {2_Pop}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_VOTE_UNKNOWN"] = "impegno di voto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_MAKE_PEACE_WITH"] = "fai pace con {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_DECLARE_WAR_ON"] = "dichiara guerra a {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_MAKE_PEACE"] = "Fai pace"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_DECLARE_WAR"] = "Dichiara guerra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_OTHER_PLAYERS"] = "Altri giocatori"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_NONE_AVAILABLE"] = "nessuno disponibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_OFFERING_EMPTY"] = "niente sul tavolo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_YOU_HAVE"] = "tu hai {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_THEY_HAVE"] = "loro hanno {1_Num}"
-- DiploCurrentDeals review labels. Each deal renders as one Text leaf
-- whose label inlines the full contents; these are the side prefixes the
-- builder concatenates around the per-item descriptions. Colon-then-list
-- form, distinct from LABEL_VALUE's space form and DIPLO_GOLD_AMOUNT's
-- comma form; the colon reads as a brief pause before the list of items.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEAL_WE_GIVE"] = "offriamo: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEAL_THEY_GIVE"] = "offrono: {1_List}"
-- Past-tense variants for the Historical Deals group, where the deal has
-- already concluded.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEAL_WE_GAVE"] = "abbiamo offerto: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEAL_THEY_GAVE"] = "hanno offerto: {1_List}"
-- DiploCurrentDeals tab title and the Historical Deals group label.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_DEALS_TAB"] = "Accordi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_HISTORICAL_DEALS"] = "Accordi storici"
-- Diplomatic Overview (Relations / Global tabs). Per-civ composed lines,
-- trade / third-party fragment prefixes, section group headers.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_LEADER_OF_CIV"] = "{1_Leader} di {2_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_SCORE_VAL"] = "punteggio {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_GOLD_VAL"] = "oro {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_GPT_VAL"] = "oro per turno {1_N}"
-- Per-resource entry inside strategic / luxury / nearby lists.
-- {1_Name} is the resource's localized name, {2_N} is the count owned.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_RES_COUNT"] = "{1_Name} {2_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_STRATEGIC_LIST"] = "strategiche: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_LUXURY_LIST"] = "di lusso: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_NEARBY_LIST"] = "vicine: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_LIST"] = "bonus: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_RELATIONSHIP_BREAKDOWN"] = "sono {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_EXTREMELY_PLEASED"] = "estremamente soddisfatto da: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_VERY_PLEASED"] = "molto favorevole riguardo a: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_MODERATELY_PLEASED"] = "moderatamente soddisfatto da: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_PLEASED"] = "abbastanza favorevole riguardo a: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_NEUTRAL"] = "neutrale riguardo a: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_DISPLEASED"] = "poco favorevole riguardo a: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_MODERATELY_DISPLEASED"] = "moderatamente scontento di: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_VERY_DISPLEASED"] = "molto sfavorevole riguardo a: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPINION_EXTREMELY_DISPLEASED"] = "estremamente scontento di: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_POLICY_COUNT"] = "{1_Branch} {2_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_POLICIES_LIST"] = "politiche: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_WONDERS_LIST"] = "meraviglie: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_YOU_ARE_VASSAL"] = {
    one = "sei il loro vassallo, {1_N} turno",
    other = "sei il loro vassallo, {1_N} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_THEY_ARE_VASSAL"] = {
    one = "sono il tuo vassallo, {1_N} turno",
    other = "sono il tuo vassallo, {1_N} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_VASSAL_OF"] = "vassallo di {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_HAS_VASSALS"] = "vassalli: {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_MAJORS_GROUP"] = "Civiltà maggiori"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_MINORS_GROUP"] = "Città-stato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_NO_CIVS_MET"] = "Nessuna civiltà incontrata."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_NO_DEALS"] = "Nessun accordo."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_PROPOSAL_INCOMING"] = "proposta in arrivo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_PROPOSAL_OUTGOING"] = "in attesa di risposta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_TEAM"] = "squadra {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_RESEARCHING"] = "ricerca in corso: {1_Tech}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE"] = "{1_N} influenza"

CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_PER_TURN"] = "{1_N} per turno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_ANCHOR"] = "ancorato a {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_CULTURE"] = "+{1_N} cultura"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_HAPPINESS"] = "+{1_N} felicità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_FAITH"] = "+{1_N} fede"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_FOOD_CAPITAL"] = "+{1_N} cibo nella capitale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_FOOD_OTHER"] = "+{1_N} cibo nelle altre città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_SCIENCE"] = "+{1_N} scienza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_MILITARY"] = {
    one = "unità dono ogni {1_N} turno",
    other = "unità dono ogni {1_N} turni",
}
-- Plural driven by {1_N} (live countdown to the next gift unit; only
-- engines that expose the counter speak it).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BONUS_MILITARY_NEXT"] = {
    one = "prossima unità dono in {1_N} turno",
    other = "prossima unità dono in {1_N} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_EXPORTS_LIST"] = "esportando {1_List}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_OPEN_BORDERS"] = "confini aperti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_BULLYABLE"] = "intimidabile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_ALLY_OF"] = "alleato di {1_Civ}"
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
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_YOUR_RELATIONSHIP"] = "il tuo rapporto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_FOREIGN_RELATIONS"] = "relazioni estere"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_GOLD"] = "oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_RESOURCES"] = "risorse"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_ERA"] = "epoca"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_POLICIES"] = "politiche"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_WONDERS"] = "meraviglie"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_SCORE"] = "punteggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_DECLARE_WAR"] = "dichiara guerra"
-- Minor civ columns. _RELATIONSHIP carries the bonuses currently flowing
-- from a Friends / Allies CS (culture, food, science, faith, happiness,
-- spawn estimate). _TRAIT_PERSONALITY carries trait then personality as a
-- thematic pair. Influence column carries value + per-turn + anchor +
-- threshold-gap to the next state. Allied-with carries the current ally
-- (or "nobody") plus displacement value. Quests and Nearby resources
-- carry their respective lists.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_RELATIONSHIP"] = "rapporto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_TRAIT_PERSONALITY"] = "tratto e personalità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_INFLUENCE"] = "influenza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_ALLIED_WITH"] = "alleato con"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_CONTENDER"] = "sfidante"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_PROTECTED_BY"] = "protetta da"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_PROTECTORS_UNMET"] = {
    one = "{1_N} civiltà non incontrata",
    other = "{1_N} civiltà non incontrate",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_QUESTS"] = "missioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_COL_NEARBY"] = "risorse vicine"
-- Empty-cell labels. "none" for absent items in a list-shaped cell;
-- "nobody" for the Allied-with column where the absence is an actor, not
-- an item.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_NONE"] = "nessuno"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_NOBODY"] = "nessuno"
-- Gold cell: gold on hand plus per-turn rate. {2_GPT} carries its sign so
-- the same template covers gain and loss.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_GOLD_CELL"] = "{1_Gold}, {2_GPT} per turno"
-- Influence threshold gap fragments, appended after the value / per-turn /
-- anchor block in the Influence cell. _TO_FRIENDS shows when below friends
-- threshold; _TO_ALLIES shows when between thresholds.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_TO_FRIENDS"] = "{1_N} necessari per diventare amici"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_TO_ALLIES"] = "{1_N} necessari per diventare alleati"
-- Allied-with cell variants. _ALLY_IS_YOU when we're the ally (no
-- displacement number to compute). _ALLY_AND_DISPLACE when someone else is
-- allied: civ short name plus the influence we'd need to gain over the
-- current ally.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_ALLY_IS_YOU"] = "tu"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_ALLY_AND_DISPLACE"] = "{1_Civ}, {2_N} necessari per soppiantare"
-- Unmet-ally variant: a civ we haven't met holds the alliance. The
-- displacement number is still meaningful (we know our own influence
-- and can read the engine's record of theirs) but we can't name them,
-- so the cell distinguishes from "nobody" (the genuine no-ally case)
-- with a generic civ word.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_ALLY_UNMET_DISPLACE"] =
    "civiltà non incontrata, {1_N} necessari per soppiantare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_CONTENDER"] = "{1_Civ}, {2_Inf} influenza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DIPLO_CONTENDER_UNMET"] = "civiltà non incontrata, {1_Inf} influenza"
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
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_YIELDS"] = "Rendimenti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_RELIGION"] = "Religione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_TRADE"] = "Rotte commerciali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_RESOURCES"] = "Risorse"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_NO_BREAKDOWN"] = "nessun dettaglio disponibile"
-- Storage / threshold tail appended to the food and culture yield rows.
-- Bare numerator-of-denominator since the row's headline already names
-- the resource ("food 5, 12 of 22, grows in 4 turns").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_STORAGE_FRACTION"] = "{1_Cur} di {2_Threshold}"
-- Culture's next-tile countdown. Borrowed by both the culture yield's
-- extras tail (CityStats) and the hex-cursor culture readout
-- (CitySpeech.borderGrowthToken); shared so the wording stays
-- consistent.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_CULTURE_TILE_IN"] = {
    one = "prossima tessera in {1_Num} turno",
    other = "prossima tessera in {1_Num} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_CULTURE_TILE_STALLED"] = "espansione dei confini bloccata"
-- Happiness one-liner: local-only contribution from buildings here, plus
-- the per-city slice of the empire's unhappiness pool (population /
-- occupied / specialists already folded in by the engine).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_HAPPINESS_LINE"] =
    "felicità locale {1_Local}, infelicità {2_Unhappiness}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_HAPPINESS_HEADLINE"] = "felicità {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_UNHAPPINESS_HEADLINE"] = "infelicità {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_DEMAND_UNKNOWN"] = "risorsa richiesta sconosciuta, ricerca necessaria"
-- Religion group: one row per religion present, holy-city flag inlined
-- when applicable so the user hears it together with that religion's
-- numbers rather than as a separate line.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_RELIGION_LINE"] = {
    one = "{1_Religion}, {2_Followers} seguace, {3_Pressure} pressione",
    other = "{1_Religion}, {2_Followers} seguaci, {3_Pressure} pressione",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CITYSTATS_RELIGION_HOLY_LINE"] = {
    one = "{1_Religion}, città santa, {2_Followers} seguace, {3_Pressure} pressione",
    other = "{1_Religion}, città santa, {2_Followers} seguaci, {3_Pressure} pressione",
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
    one = "{1_Num} esagono",
    other = "{1_Num} esagoni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_YOU_GET"] = "Tu ricevi {1_Yields}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_THEY_GET"] = "Loro ricevono {1_Yields}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_CITY_GETS"] = "{1_City} riceve {2_Yields}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_PRESSURE"] = "{1_Num} pressione {2_Religion}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_NO_DESTINATIONS"] = "Nessuna destinazione valida."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_FRANCHISED"] = "con franchising"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_CAN_FRANCHISE"] = "creerebbe un franchising"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_ROUTE_NO_FRANCHISE"] = "non puo' creare un franchising"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_DEST_QUEST"] = "missione rotta commerciale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RO_MAP_HOLY_CITY"] = "città santa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RO_MAP_EMPTY"] = "Nessuna città conosciuta segue una religione."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRADE_UNIT_NEW_HOME_NO_CITIES"] = "Nessuna città base valida."
-- Trade Route Overview (TRO) screen. Distinct from the per-pick
-- ChooseInternationalTradeRoutePopup above: TRO is the standalone Ctrl+T
-- screen that surveys every trade route currently active in the game.
-- Three tabs: Yours (your active routes), Available (routes you could
-- start but haven't), and With You (routes other civs run to your
-- cities). Domain words distinguish caravan (land) from cargo ship (sea).
-- ROUTE_HEADER carries five placeholders: domain word, source city, source
-- civ, destination city, destination civ.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_HOTKEY_HELP_KEY"] = "Control più T"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_HOTKEY_HELP_DESC"] = "Apri Panoramica rotte commerciali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_TAB_YOURS"] = "Le tue rotte commerciali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_TAB_AVAILABLE"] = "Rotte commerciali disponibili"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_TAB_WITH_YOU"] = "Rotte commerciali con te"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_DOMAIN_LAND"] = "carovana"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_DOMAIN_SEA"] = "nave mercantile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_ROUTE_HEADER"] = "{1_Domain}, {2_From} verso {3_To}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_CITY_STATE_OF"] = "la città-stato di {1_City}"
-- Plural driven by {1_Num} (turns until the route arrives at its
-- destination and resolves).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_TURNS_LEFT"] = {
    one = "{1_Num} turno rimanente",
    other = "{1_Num} turni rimanenti",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_NO_ROUTES"] = "Nessuna rotta."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_NO_DETAILS"] = "Nessun dettaglio sulla fonte disponibile."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_LABEL"] = "Ordina per: {1_Sort}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_PROMPT"] = "Ordina per"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_GOLD"] = "oro ricevuto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_SCIENCE"] = "scienza ricevuta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_FOOD"] = "cibo ricevuto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_PRODUCTION"] = "produzione ricevuta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_PRESSURE"] = "pressione religiosa verso la destinazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_CULTURE"] = "cultura ricevuta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_TRIP"] = "percorso più breve"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_SORT_LENGTH"] = "rotta più breve"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_TRIP_TURNS"] = {
    one = "percorso di {1_Num} turno",
    other = "percorso di {1_Num} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_ALREADY_TRADING"] = "già attiva qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_LOCATE_UNIT"] = "Individua unità commerciale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_ESTABLISH"] = "Stabilisci rotta commerciale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_RELOCATE"] = "Sposta unità commerciale qui"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TRO_UNIT_NOT_FOUND"] = "Unità commerciale non trovata."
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
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_MISSING"] = "Nessuna descrizione disponibile per questo leader."

-- Leader-portrait prose block (placeholder, English; will be patched by merge_leaders.py).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_WASHINGTON"] =
    "George Washington, primo Presidente degli Stati Uniti, e' in piedi in un interno a pannellature tra pesanti tende rosse tirate ai lati, le mani sciolte ai fianchi. Indossa l'abito civile nero di un gentiluomo americano della fine del Settecento: un soprabito doppiopetto scuro tagliato lungo sulle cosce, con due file di bottoni d'ottone sul davanti, un panciotto abbinato sotto, un jabot bianco arricciato al collo, e polsini bianchi ai polsi. I capelli sono incipriati di bianco, spazzolati indietro da una fronte alta, arricciati ai lati sopra le orecchie, e raccolti dietro in un codino legato con un nastro di seta nera. Alla sua sinistra un grande globo terrestre poggia su un supporto di legno tornito; su un piccolo tavolo accanto al supporto, un volume rilegato e' aperto con un segnalibro blu che pende dalle pagine. Alla sua destra un camino di pietra chiara porta un alto candelabro d'ottone con candele spente, e sopra di esso e' appeso un paesaggio incorniciato in una cornice dorata. Tra le tende aperte alle sue spalle, una colonna scanalata si innalza contro un cielo diurno e uno scorcio di verde campagna ondulata. La composizione riallestisce il ritratto Lansdowne di Gilbert Stuart del 1796, con la spada cerimoniale e i documenti di stato qui sostituiti dal globo e dal libro."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_HARUN_AL_RASHID"] =
    "Harun al-Rashid, Comandante dei Fedeli e quinto califfo degli Abbasidi, siede nel giardino di un palazzo nella tarda mattinata, mentre un cortile lastricato si apre alle sue spalle su un colonnato di archi a sesto acuto in pietra chiara, con una lontana cupola che emerge dalla foschia sullo sfondo. Ha la barba e i capelli scuri; è seduto su una bassa sedia intagliata i cui braccioli terminano in pomelli arrotondati, il capo avvolto in un alto turbante color zafferano sormontato da un morbido berretto. Una larga fascia dello stesso tessuto color zafferano, con le estremità broccate e frangiate in oro, gli è avvolta sul petto dalla spalla destra e raccolta sull'anca sinistra sopra un'ampia veste bianca che gli scende fino alle caviglie, il cui orlo è bordato dello stesso broccato dorato. La mano destra, alzata vicino alla spalla, tiene un qalam, il calamo arabo di canna, tra il pollice e l'indice; la mano sinistra posa piatta sul grembo. I piedi poggiano su un tappeto rotondo tessuto con medaglioni in blu, avorio e ruggine, e sulle lastre di pietra accanto a esso giacciono due codici rilegati, il più in alto con un'asse di legno rosso intenso incisa in oro. Cicadee e felci in vasi di ceramica blu smaltata stanno ai lati della sedia, un'alta urna di terracotta si erge a destra, e siepi scure chiudono la distanza media sotto il porticato."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ASHURBANIPAL"] =
    "Assurbanipal, Re del Mondo, Re d'Assiria, si trova in piedi in una sala colonnata del suo palazzo, una tavoletta di pietra chiara tenuta eretta contro il petto con la mano destra, le dita piegate sul bordo superiore. Ha le spalle larghe e le braccia scoperte, la pelle calda nella luce. La barba è lunga e tagliata squadrata, acconciata in stretti riccioli paralleli fino al petto, i capelli neri che cadono in boccoli simmetrici fino alle spalle. Un basso diadema d'oro gli cinge la fronte, la fascia lavorata a rosette. Indossa lo scialle reale alla caviglia della corte assira: una veste interiore blu scuro cosparsa di rosette d'oro, avvolta da un pesante mantello magenta il cui bordo sfrangiato percorre diagonalmente il torso, sopra la spalla sinistra e giù per la schiena, con i bordi bordati di ricami in oro e rosso. Larghi polsini d'oro stringono entrambi i polsi, e una fascia analoga cinge il braccio superiore destro. Dietro di lui si eleva una nicchia ad arco incorniciata da colonne slanciate con capitelli a voluta chiari; ai lati, posti su plinti, si ergono le scure figure barbute dei lamassu, i tori alati dalla testa umana che custodivano i portali dei palazzi assiri. Sulla parete di fondo, bassorilievi in pietra mostrano cavalli di profilo in un registro orizzontale, sul modello dei pannelli di caccia e carro del suo palazzo a Ninive. Il pavimento è rivestito di piastrelle chiare, la sala che si dissolve nell'ombra ai lati."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_MARIA"] =
    "Maria Teresa, per grazia di Dio Imperatrice vedova dei Romani, Regina d'Ungheria, di Boemia, di Dalmazia, di Croazia, di Slavonia, di Galizia, di Lodomiria, Arciduchessa d'Austria (e via di seguito), si trova su una loggia in pietra ad arcate, una galleria coperta i cui alti archi a tutto sesto si aprono su un lato verso un paesaggio alpino di vette innevate, e dall'altro verso un pavimento levigato con una passatoia rossa stesa lungo il colonnato. Pannelli di damasco rosso pendono tra gli archi sulla parete interna, e la luce del sole proveniente da sinistra proietta lunghe ombre sulla pietra. È in piedi di tre quarti, le braccia leggermente conserte alla vita, il capo lievemente girato. I capelli sono di un biondo chiaro, tirati indietro e fissati alti nello stile di corte. L'abito è in seta grigio-azzurro chiaro; il corpetto è allacciato stretto fino a un punto alla vita e presenta davanti uno stomacher, il rigido pannello decorativo lavorato con ricami in argento e piccole gemme. Un'ampia gonna con cerchio si allarga sui panier, con lo stesso ricamo argentato che scende in una banda lungo il davanti aperto della sopragonna. Le maniche terminano al gomito in brevi puffes orlate di pizzo bianco. Un velo di pizzo è ripiegato sulle spalle e infilato nella scollatura. Non porta corona né gioielli visibili. Alle sue spalle gli archi si allontanano in pietra chiara, la balaustra di colonne tornite si perde nella distanza. Le Alpi sono luminose e il cielo è terso."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_MONTEZUMA"] =
    "Montezuma Xocoyotzin, Huey Tlatoani dei Mexica, sta in piedi davanti a un grande braciere le cui fiamme si alzano tra lui e l'osservatore, mentre la sala intorno a lui è illuminata solo da quel fuoco. Ha il petto nudo e la corporatura massiccia; la pelle è scura alla luce del fuoco, il viso per metà in ombra. Il copricapo è il quetzalapanecayotl, una cresta di lunghe piume iridescenti della coda del quetzal in verde e blu, fermata da una placca frontale d'oro. Borchie d'oro trapassano le orecchie, un collare di giada e oro gli cinge il collo, larghi polsini di giada e oro stringono i polsi, e fasce d'oro circondano ciascun bicipite. Dietro di lui, incassato in una parete di muratura rossa, un grande disco scolpito mostra fasce concentriche di glifi attorno a un volto centrale, sul modello della Pietra del Sole azteca. Le pareti ai lati sono scolpite in file di teschi stilizzati, il tzompantli, il rastrelliere di teschi esposti nei templi aztechi; sopra ogni rastrelliere si erge una grande maschera di divinità azteca intagliata, e un'urna di pietra in cima a ciascuna parete brucia con un'alta fiamma. L'intera sala risplende nel rosso e nell'oro della luce del fuoco."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_NEBUCHADNEZZAR"] =
    "Nabucodonosor II, Re di Babilonia, è seduto su un massiccio trono di pietra in una sala di muratura illuminata di verde, con le pareti dietro di lui che si perdono nell'ombra. Porta l'agu, l'alto copricapo arrotondato dei re neo-babilonesi, con una fascia sulla fronte. La sua barba è lunga, scura, pettinata in file scalari di riccioli tubulari stretti. La veste è rosso scuro, a maniche corte, decorata su tutta la superficie con rosette dorate a spaziatura uniforme, cinta alla vita con una larga fascia ricamata; la gonna cade diritta fino ai piedi nudi, orlata da una banda di pallida frangia. Pesanti polsini d'oro stringono ciascun polso. Le mani poggiano a palmo in giù sui larghi braccioli del trono, che terminano sul davanti in mensole con teste di leone scolpite, le bocche ringhianti rivolte verso l'esterno all'altezza delle sue ginocchia; una coppia più piccola di teste di leone corrispondenti sporge dalla base del trono ai suoi piedi. Ai lati del trono si ergono due alti plinti di pietra scolpiti con corpi serpentini attorcigliati, ciascuno sormontato da una larga coppa poco profonda dalla quale si leva una fiamma verde pallido. Questa fiamma è l'unica luce nella sala, e sparge il suo verde malsano sulle pareti di pietra, sul suo viso e sulla sua veste."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_PEDRO"] =
    "Dom Pedro II, Imperatore del Brasile, è seduto a un'ampia scrivania di legno in uno studio con pannellature scure, la scena inquadrata come se l'osservatore si trovasse dall'altra parte della scrivania. È un uomo anziano, con spalle larghe e corporatura robusta, con una folta barba bianca che scende ben al di sotto del colletto e capelli bianchi diradati spazzati indietro da una fronte alta. Indossa un soprabito scuro su un panciotto scuro e una camicia bianca dal colletto alto con una cravatta scura alla gola. Al petto sinistro è appuntata la stella gemmata dell'Ordine Imperiale della Croce del Sud, di cui era Gran Maestro. Entrambe le mani poggiano piatte sulla scrivania; fogli sciolti e un piccolo calamaio sono davanti a lui, e una penna d'oca è in piedi in un portapenne rotondo vicino alla sua mano destra. Sulla scrivania alla sua sinistra è posta una lampada a olio accesa con un alto camino di vetro trasparente e una base in ottone lucidato; la sua fiamma è il punto più luminoso dell'immagine e la fonte principale della luce che cade sul suo viso e sulle sue mani. Dietro di lui e ai lati, le pareti sono foderate dal pavimento al soffitto con librerie nell'ombra profonda. Una finestra alta alla sua spalla sinistra mostra un frammento di cielo notturno in blu intenso attraverso persiane di legno angolate, con fronde di palme in controluce oltre il vetro. All'estrema sinistra dell'inquadratura, una finestra più piccola di vetro piombato a rombi cattura i colori più caldi di un cielo al tramonto, e un piccolo orologio da mensola è posato su un ripiano sotto di essa. Il pavimento è coperto da un tappeto decorato in rossi e ori attenuati."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_THEODORA"] =
    "Teodora, Augusta dei Romani, è distesa su un basso divano di broccato dorato su una terrazza colonnata aperta, con un braccio drappeggiato lungo un cuscino cilindrico e l'altro posato sul grembo. La corona è una stemma gemmata, il copricapo a cupola dell'abbigliamento imperiale bizantino, con la fascia ornata da una fila di pietre cabochon. Un gioiello verde campeggia in primo piano sulla fronte, con la cresta sopra che sale fino a una seconda pietra verde fermata in un'incastonatura dorata. I capelli sono tirati indietro sotto la corona e cadono lunghi sulla spalla destra. I pendilia, i pendagli di perle della stemma, scendono ai lati del viso; un maniakis le cinge la gola, il collare imperiale gemmato dell'Oriente. La veste è a strati: un corpetto aderente rosso scuro fermato al centro con un medaglione d'oro, una gonna di seta verde-dorata decorata con volute posata sul grembo, e sotto di essa una lunga sottogonna di teal scuro bordata all'orlo con una stretta fascia dorata. Polsini d'oro cingono i polsi. Una pesante tenda rossa cade dietro di lei sul lato destro, tirata di lato per rivelare la scena oltre. La terrazza è pavimentata in pietra calda e delimitata da una balaustra scolpita ornata da urne di fiori rossi, con due colonne di marmo pallido che incorniciano la vista. Al di là di un'ampia valle si erge l'Hagia Sophia, l'ampia cupola centrale fiancheggiata da una semicupola più bassa, le pareti ambrate nella luce del sole, con basse colline che sfumano in blu sullo sfondo sotto un cielo terso."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_DIDO"] =
    "Didone, regina fondatrice di Cartagine, è in piedi su una terrazza del palazzo di notte. Dietro di lei, il cielo è blu profondo e punteggiato di stelle, un promontorio lontano appena visibile all'orizzonte sopra un basso parapetto. Un sedile di pietra curvo le sta alle spalle, il pannello terminale scolpito con un fregio a volute, e colonne chiare si ergono dietro di esso. Ai fianchi della terrazza, due grandi arbusti in vasi di pietra chiara portano foglie scure e piccoli fiori rossi: melograni, il cui nome latino punicum li indica come l'albero di Cartagine. E' di carnagione chiara, i capelli scuri divisi al centro e che scendono oltre le spalle, un sottile diadema d'oro sulla fronte. Il suo abito e' un chiton chiaro, quasi bianco, la tunica greca fermata alle spalle e cinta in vita, la gonna lunga fino al pavimento disseminata di un fievole motivo intessuto. Corte maniche a intaglio sono fermate a intervalli lungo il braccio superiore con piccole spille, e una larga fascia di blu scuro le avvolge la vita e scende in un lungo pannello lungo il davanti della gonna. Alla gola porta un ampio pettorale di pietre scure incastonate nell'oro, e un sottile braccialetto d'oro le cinge un polso. Le mani riposano ai lati, la pietra attorno a lei fresca nella luce delle stelle."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_BOUDICCA"] =
    "Boudicca, Regina degli Iceni, è in piedi sul fianco erboso di una fortezza in cima a una collina. A sinistra c'è un muro di pietra sormontato da una palizzata di legno con pali appuntiti, il tetto conico di paglia di una capanna rotonda che si intravede oltre; a destra, una serie di colline verdi digrada sotto un cielo grigio pesante. I suoi capelli sono corti e di un rosso rame vivido, un lembo di panno chiaro legato dietro la testa che scende dietro la spalla. Un piccolo segno blu scuro le siede sullo zigomo sotto un occhio, guado del tipo usato dagli antichi Britanni come pittura corporea. Un torque celtico, in oro intrecciato e rigido, le cinge il collo. Il suo abito è una tunica senza maniche che arriva al ginocchio in un intreccio a quadri blu e verde, stretta in vita da una cintura di cuoio con una fibbia rotonda. Bracciali di cuoio sono allacciati ai suoi polsi, una protezione analoga fissata attorno al braccio superiore, i polpacci nudi sopra bassi stivali di cuoio. Nella mano destra tiene una corta spada dritta a doppio taglio in stile La Tene, impugnata al di sotto della sua guardia dorata, il piatto della lama posato sul palmo aperto della mano sinistra. Una lunga lancia è appoggiata contro il suo braccio destro, piantata col calcio nel suolo. Alla sua sinistra si trova un carro da guerra leggero a due ruote, posto di profilo, la ruota più vicina a raggi e cerchiata di ferro. Un fascio di lunghe lance si protende in alto dal cassone."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_WU_ZETIAN"] =
    "Wu Zetian, Huangdi dei Tang, e' in piedi al centro di una sala semibuia tra pesanti tende rosse tirate ai lati. Dietro di lei una fila di calde lanterne dorate pende nell'oscurita', la parete scura dietro di esse ornata di pannelli di traforo scolpito. I suoi capelli neri sono raccolti e ammassati in alto sulla testa, fissati sul davanti con un buyao, un ornamento d'oro e perle. Indossa un ruqun, la veste a più strati e la gonna a vita alta dell'abbigliamento di corte dei Tang. Una veste interiore di seta oro pallido si incrocia al petto sopra un pannello rigido d'oro ricamato con un medaglione; una vivida fascia rossa, annodata in alto sotto il seno, scende come una lunga gonna fino al pavimento. Su di essa indossa una veste esterna di seta rosso intenso ornata con tondi dorati, le ampie maniche che pendono oltre le mani e l'orlo strascicante che si distende sul pavimento attorno ai suoi piedi. Tiene un piccolo vaso d'oro in entrambe le mani all'altezza della vita, sollevato leggermente come offerta. Il suo colorito e' pallido, l'espressione composta, lo sguardo calmo. Tende rosse, veste rossa e lanterne dorate riscaldano la composizione contro il buio della sala."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_HARALD"] =
    "Harald 'Bluetooth' Gormsson, re dei Danesi e di Norvegia, si trova a mezzanave sul ponte scoperto di una drakkar. È di corporatura robusta e massiccia; la barba, di un biondo rossastro, è divisa in due trecce che gli scendono oltre il colletto, i baffi lunghi e cadenti. Il capo è scoperto, con i capelli raccolti in uno chignon. Un mantello di lunga pelliccia fulva gli posa sulle spalle. Sotto indossa una tunica grigio-verde con un giogo più scuro, il cui orlo e i polsini sono ornati da fasce intagliate di intreccio norreno. Una cintura larga di cuoio lavorato gli attraversa la vita, fermata da una pesante fibbia quadrata, e una seconda cinghia gli attraversa il petto in diagonale; entrambe le mani poggiano sulla cintura davanti a lui. L'elmo giace sul ponte ai suoi piedi: una calotta di ferro scuro con una fascia rinforzata per la fronte e il naso, i fianchi che si allargano in larghe alette di spessa pelliccia fulva. Alla sua sinistra la ruota di prua della nave si curva verso l'alto in una spirale lignea che richiama la testa di un drago. Dietro la sua spalla destra le sartie scendono dall'albero, e sopra di esse una vela pende in ampie strisce verticali di rosso e bianco. Lungo il bordo dello scafo uno scudo rotondo di legno è montato rivolto all'esterno, con il suo umbone di ferro al centro. Il cielo sopra è aperto e azzurro, attraversato da alte nuvole."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_RAMESSES"] =
    "Ramsete II, Faraone delle Due Terre, siede su un trono in cima a una breve scalinata, con una sala di alte colonne dipinte di blu che si apre ai suoi lati. Ha un viso giovane e sbarbato di fresco, la pelle di un bronzo intenso, gli occhi orlati di kohl scuro. Il suo copricapo è un nemes, un copricapo a strisce oro e blu raccolto stretto alle tempie e che cade in lembi plissettati sul petto. Sulla fronte si innalza l'uraeus, un cobra eretto che segna la regalità. Sulle spalle e sul petto si distende un wesekh, un ampio collare di file impilate di perline in oro e blu lapislazzuli. Indossa uno shendyt, un gonnellino plissettato faraonico di lungo lino bianco, cinto in vita da una larga fascia oro e blu che scende sul davanti in un pannello rigido a motivi. I piedi sono sandaliati e poggiano sul gradino più alto. Nella mano sinistra tiene un alto bastone contro la spalla; la destra riposa sul bracciolo del trono. Le colonne che lo fiancheggiano sono dipinte in registri di blu, oro e rosso, i loro capitelli a forma di fasci di papiro e scolpiti in file di geroglifici e figure stanti. Collocate davanti al trono ai lati si trovano due grandi statue dorate di Iside e Nefti, le dee protettrici, le ali distese e protese in avanti, le piume rese come lunghe lame dorate. Fronde di palma si piegano da entrambi i lati, e i gradini di pietra gialla ai suoi piedi sono incisi con file di piccoli motivi triangolari. L'intera sala è illuminata in un caldo oro, i blu delle colonne e del collare le uniche note fresche su di esso."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ELIZABETH"] =
    "Elisabetta I, per Grazia di Dio Regina d'Inghilterra, Francia e Irlanda, Difensore della Fede, e' seduta su un alto trono scolpito affiancato da due candelabri su plinti di pietra, le candele spente. Un baldacchino di stato si eleva alle sue spalle, pesante velluto rosso raccolto in pieghe da cordoni dorati con nappe, con l'oscurita' della camera oltre appena visibile. I capelli sono raccolti in alto in stretti riccioli biondo rossastro, fermati da una piccola corona gemmata; il colletto e' la rigida gorgiera aperta della tarda corte Tudor. Il suo abito e' broccato d'oro ricamato in nero, il corpino aderente e gemmato, le maniche gonfie alla spalla e affusolate verso polsini di pizzo, la gonna allargata su un farthingale. Lunghi fili di perle le attraversano il petto e pendono dalla vita, indossati nella sua epoca come emblema di verginita'. Le sue mani pallide riposano sui braccioli del trono."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_SELASSIE"] =
    "Hailé Selassié I, Imperatore d'Etiopia, Eletto di Dio, Leone Conquistatore della Tribù di Giuda, è in piedi in una lunga sala di ricevimento del suo palazzo, sotto un soffitto a cassettoni pallido. Alte finestre corrono lungo la parete alla sua destra, e un lampadario di cristallo pende dall'alto. È di corporatura esile e portamento eretto, con barba scura e capelli tagliati corti. Indossa una giacca militare scura abbottonata fino alla gola, semplici pantaloni scuri e una larga cintura di cuoio nero. Attraverso la spalla destra e fino all'anca sinistra corre una larga fascia di moire verde smeraldo, il nastro dell'Ordine del Sigillo di Salomone. Quattro file di nastrini in miniatura si raggruppano in alto sul petto sinistro, decorazioni di campagna e d'onore accumulate nel corso del suo regno. Sotto di esse pendono due grandi stelle da petto di ordini imperiali superiori, a otto punte e lavorate in oro e smalto. La mano sinistra è sul fianco, la destra regge un paio di guanti. Alla sua sinistra si trova il trono imperiale: una sedia a schienale alto tappezzata in crema pallido e blu, la cui cimasa è scolpita a forma di corona arcuata e drappeggiata con un panno ricamato, posata su un tappeto rosso decorato che percorre tutta la lunghezza della sala. Sedie tappezzate di colore pallido fiancheggiano le pareti dietro di lui, perdendosi nel fondo della stanza."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_NAPOLEON"] =
    "Napoleone Bonaparte, Imperatore dei Francesi, è in sella a un cavallo grigio chiaro in un campo crepuscolare di erba secca, con un cielo rosso-bruno e alberi spogli alle sue spalle. Veste un soprabito blu scuro con pesanti spalline dorate, un panciotto bianco, calzoni bianchi e alti stivali da equitazione neri. Il bicorno è indossato di traverso, i due angoli rivolti verso le spalle nell'orientamento che preferiva per distinguersi dai suoi ufficiali. La briglia del cavallo è di cuoio rosso guarnita di dorature; il sottosella è rifinito di rosso e oro. La composizione richiama il Napoleone che attraversa le Alpi di Jacques-Louis David, ma immobile: nessun destriero che si impenna, nessuna mano che indica, solo una figura sola nel paesaggio al tramonto."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_BISMARCK"] =
    "Otto von Bismarck, Presidente del Consiglio della Prussia e primo Cancelliere dell'Impero Tedesco, è in piedi in un'alta sala di rappresentanza illuminata dalla luce del giorno che filtra dalle finestre con piombature alle sue spalle, i riquadri suddivisi in piccoli quadrati da sottili montanti. Pesanti drappi cremisi sono drappeggiati e legati a ciascuna finestra in falde profonde, la fodera interna di un rosso più scuro. Il pavimento è lucidato come uno specchio e riflette la luce delle finestre in lunghe bande pallide. Alla sua sinistra, un piccolo tavolo laterale sorregge una lampada a globo bianca. È alto e dalle spalle larghe, calvo sulla sommità con una fitta frangia di capelli grigio-argento ai lati e sul retro, e porta un pesante baffo bianco, lungo e piegato verso l'esterno alle punte. Il suo soprabito è una giacca militare doppiopetto di colore ardesia scura, abbottonata sul petto da due file parallele di bottoni dorati, il colletto ritto rifinito in oro, le spalle appesantite da grandi spalline con frange di filo d'oro che scendono fino alla parte superiore del braccio. Appena sotto il colletto pende una piccola croce pallida su un nastro scuro, il Pour le Merite, il più alto ordine militare al merito della Prussia. È rivolto per tre quarti verso il punto di vista, eretto e immobile, lo sguardo fisso oltre la spalla dell'osservatore."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ALEXANDER"] =
    "Alessandro il Grande, Re di Macedonia ed Egemone degli Elleni, è in sella al suo stallone nero compatto, Bucefalo, trattenendolo al passo in un prato verdeggiante d'altura con catene di monti grigi su entrambi i lati e una singola vetta innevata che si erge a destra. È giovane e sbarbato, i capelli castani divisi al centro e sollevati dalla fronte in un'anastole, un ciuffo alzato che divenne il segno caratteristico dei suoi ritratti. Indossa un linothorax, armatura ellenistica composta da strati di lino e cuoio, rivestita di piastre dorate, con le spalliere annodate al petto da corte corde. Al centro del petto, una placca quadrata dorata reca un gorgoneion, la testa di Medusa in rilievo. Dalle spalle e dalla vita cinta pendono le pteruges, file di strisce di cuoio irrigidite che proteggono la parte superiore delle braccia e delle cosce, ciascuna bordata di rosso e terminata con un borchio dorato. Le braccia sono nude, con una larga fascia d'oro al polso destro; non porta elmo e non reca armi visibili. La bardatura del cavallo è in cuoio scuro lavorato con il rosso, il frontale e le guanciere borchiati, e una singola redine è tirata attraverso il collo nella sua mano sinistra. Sotto la sella, una pelle di leopardo maculata drappeggia il fianco del cavallo, con le zampe ancora attaccate."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ATTILA"] =
    "Attila, Re degli Unni, è seduto su un trono di legno a schienale alto su un podio rialzato, con la sala attorno a lui illuminata in rossi profondi e oro. Si appoggia allo schienale con disinvoltura, una gamba incrociata sull'altra, una spada sguainata posata sulle ginocchia; una mano poggia sulla lama, l'altra regge un calice. La sua tunica è rossa e a maniche lunghe, bordata d'oro, indossata sopra pantaloni blu scuro infilati in alti stivali di cuoio morbido rifiniti con pelliccia al risvolto. Un copricapo conico di pelliccia scura con una fascia d'oro è posato sulla sua testa. È barbuto e con lunghi baffi, il viso illuminato per metà dal lato destro. I braccioli del trono terminano in teste di leone scolpite, e una pesante pelliccia è gettata sullo schienale. Dietro di lui, una parete di drappeggio rosso è fiancheggiata da pannelli su cui sono appesi dischi di bronzo circolari di dimensioni graduate, che riflettono la luce del fuoco. A destra del podio, un alto candeliere di ferro brucia con un singolo cero. Al di là di esso sul pavimento, una grande coppa di ottone è irta di elsi di spade rinfoderate tenute in piedi. Poco oltre, un cofano di legno aperto riversa monete su un tappeto decorato."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_PACHACUTI"] =
    "Pachacuti Inca Yupanqui, Sapa Inca di Tahuantinsuyu, e' seduto su un alto trono di pietra su una terrazza sopra Machu Picchu, il trono scolpito con file di motivi geometrici intrecciati evidenziati in oro e rosso. Sopra di lui alla sua destra, fissato a un pilastro di pietra, un grande disco solare d'oro mostra un viso umano stilizzato al centro entro un cerchio di raggi che si irradiano verso l'esterno. Vette nude si innalzano ripide alla sua sinistra, e bassi edifici con tetto di paglia sono disposti su terrazze agricole a gradoni in basso. Indossa una mascapaycha, una frangia di lana rossa che cade sulla fronte come emblema della sovranita' inca, legata da un llauto, una fascia multicolore per la testa, e coronata da un ciuffo di piume erette rosse e scure. I capelli sono neri e arrivano alle spalle. Attorno al collo pende un pesante pettorale a disco d'oro. La sua tunica e' un indumento senza maniche che arriva al ginocchio con un motivo a scacchi in nero e bianco deciso e un giogo rosso e oro al petto. Sotto il ginocchio le gambe sono fasciate da cordoni rossi sfrangiati. Nella mano destra tiene un alto bastone sormontato da una figura di uccello in oro, il fusto appeso a nappe rosse a più livelli."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_GANDHI"] =
    "Mohandas Karamchand Gandhi, Mahatma, guida dell'indipendenza dell'India, è in piedi su una costa indiana di erba gialla secca, un promontorio roccioso e un mare pallido. È magro, calvo, con gli occhiali e un baffo grigio tagliato corto. Indossa l'abito degli ultimi anni della sua vita: un semplice dhoti bianco avvolto alla vita, uno scialle drappeggiato su una spalla e sotto il braccio opposto, con il petto scoperto. Il tessuto è non tinto e filato a mano, un rifiuto deliberato del tessuto britannico che divenne l'emblema del suo movimento. Il paesaggio richiama le lunghe camminate che egli intraprese verso il mare durante la lotta per l'indipendenza, figura solitaria ai margini del subcontinente."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_GAJAH_MADA"] =
    "Gajah Mada, Mahapatih dell'Impero Majapahit di Giava, è in piedi ai margini di una risaia allagata, l'acqua splendente come uno specchio tra bassi argini verdi. Dietro di lui, una fitta foresta tropicale risale un pendio avvolto in una pallida nebbia, e da quella nebbia emerge la snella silhouette a gradini di un candi, una torre-tempio di mattoni rossi, il cui tetto a terrazze si dissolve tra le nuvole. Ha le spalle larghe e il petto scoperto, i capelli scuri raccolti in uno chignon, un piccolo ciuffo di barba al mento. Fasce d'oro stringono ogni bicipite e ogni polso. Una larga cintura è alta sulla vita, chiusa da una grande placca d'oro smerlata lavorata nello stile floreale Majapahit. Al di sotto della cintura un sarong rosso è avvolto e annodato sul davanti, con le pieghe che cadono in pesanti pannelli su un sotto-panno giallo che si intravede all'orlo. All'anca destra, appeso con una cordicella alla cintura, pende un kris nella sua guaina di legno scuro che si assottiglia fino a una punta stretta, con l'elsa che sporge in avanti con un'angolazione obliqua."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_HIAWATHA"] =
    "Hiawatha, fondatore della Confederazione Haudenosaunee, sta in piedi in una radura soleggiata, con un grande masso grigio che si erge alla sua spalla e snelli tronchi di faggio e betulla che si perdono nella vegetazione verde alle sue spalle. Il petto è nudo e la corporatura slanciata; la pelle è di un caldo marrone nella luce screziata. I capelli sono acconciati nello stile scalplock: i lati della testa rasati corti e una stretta cresta di capelli scuri che corre dalla fronte alla nuca, con due piume verticali fissate nella parte posteriore. Fasce di pigmento scuro cingono ciascun braccio nella parte superiore. Al collo porta una collana aderente di perle di conchiglia bianca, un wampum, e un'unica cinghia gli attraversa il petto dalla spalla destra all'anca sinistra, sorreggendo una faretra di frecce le cui estremità piumate si alzano oltre la spalla. Alla vita un perizoma di pelle di cervo beige chiaro pende in un lungo lembo anteriore fino a metà coscia. Gambali di pelle di cervo frangiata rivestono i polpacci dalla caviglia al ginocchio, allacciati sotto il ginocchio e lasciati aperti sulla coscia dove lo copre il perizoma. Sta a piedi nudi sulla terra battuta della radura, le braccia lungo i fianchi, con la luce del bosco che gli cade sul lato destro."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ODA_NOBUNAGA"] =
    "Oda Nobunaga, daimyo del clan Oda e primo dei grandi unificatori, è in piedi in un paese verde e ondulato di erba alta e pietre bianche sparse, una catena di montagne blu che sfuma verso l'orizzonte sotto un cielo luminoso di nubi accumulate. Il capo è rasato sulla sommità secondo il metodo sakayaki, fronte e cima rasate affinché un elmo vi si adagiasse fresco e stabile, i capelli restanti raccolti sul retro. Porta baffi corti e una corta barba al mento. La sua armatura è tosei gusoku, un'armatura dell'era Sengoku: piastre di ferro laccato allacciate in file orizzontali da cordoni di seta, la corazza e le piastre della gonna legate in bande alternate di blu scuro e vermiglio. I paraspalle pendono nelle stesse piastre allacciate su ciascun braccio. Sopra di essa indossa una giacca da battaglia senza maniche color cuoio, i pannelli anteriori aperti a mostrare la corazza allacciata sotto. Una larga fascia rossa è annodata in vita, con una spada infilata taglio in su; al suo fianco destro pende una seconda spada, la mano destra sull'elsa. Insieme formano il daisho, il paio di spade lunga e corta portato da ogni samurai. Che s'innalza da dietro la spalla destra, portato attraverso la schiena, è il lungo calcio scuro e la sottile canna di un tanegashima, l'arma da fuoco a miccia la cui adozione di massa è il tratto per cui Nobunaga è ricordato. È in piedi da solo in paese aperto, con solo l'erba, le pietre e le lontane montagne intorno a lui."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_SEJONG"] =
    "Sejong il Grande, quarto re della dinastia Joseon, siede al centro di un podio di legno rialzato nella sala del trono, con un libro aperto tenuto tra le mani sul grembo. Indossa un gonryongpo, una veste di seta rossa con draghi indossata dai re Joseon, il cui petto e le spalle sono decorati con tondi dorati di draghi a quattro artigli e bordati da volute dorate. Un'ampia cintura ornata di giada gli attraversa la vita. Sul capo porta un ikseongwan, un copricapo rigido di garza nera con due piccole alette rivolte verso l'alto che si alzano dalla parte posteriore come foglie piegate. È privo di barba tranne che per dei baffi scuri ben curati e una corta barba sul mento. Alle sue spalle si erge l'Irworobongdo, il paravento pieghevole del sole, della luna e dei cinque picchi posto dietro ogni trono Joseon, dove il re era il sole e la luna spettava alla regina: un disco lunare bianco in alto a sinistra, un disco solare rosso in alto a destra, vette frastagliate in verde intenso e pini rosso scuro che si distendono nel registro inferiore. Il trono stesso è laccato di rosso, con i pannelli laterali scolpiti con medaglioni di tigri. Balaustre e pilastri laccati di rosso incorniciano il podio ai due lati; lanterne di carta pendono ai margini della sala, emanando un bagliore giallo; una breve rampa di scalini di pietra scende verso l'osservatore."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_PACAL"] =
    "K'inich Janaab' Pacal, K'uhul Ajaw di B'aakal, il Santo Signore di Palenque, è in piedi sulla terrazza di un palazzo di calcare sopra la sua capitale a mezzogiorno, con templi a piramide a gradoni che emergono dalla giungla oltre, le loro creste del tetto scolpite e alterate dagli agenti atmosferici fino a un rosa pallido. Dietro le sue spalle si dispiega un grande dorso-pannello, una cornice di legno a ventaglio con lunghe penne di coda di quetzal in bande di verde, blu e rosso cupo, montata su una placca rettangolare di glifi scolpiti e dipinti. Il suo copricapo è alto e a più livelli, coronato da ulteriori piume di quetzal. I capelli scuri gli cadono lunghi fino alle spalle. Un largo collare di placche di giadeite scolpita gli copre il petto, un pettorale quadrato di giadeite pende al suo centro e orecchini a disco di giadeite gli perforano i lobi. Una cintura di perle raccoglie in vita un gonnellino di panno annodato e piume, frange di lunghe piume fino al ginocchio pendono ai lati, e i sandali sono allacciati in alto sul polpaccio. Nella mano sinistra stringe lo scettro-manichino di K'awiil, un alto bastone sormontato da una piccola testa scolpita della divinità del fulmine la cui effigie i sovrani Maya tenevano come emblema del potere regale. Alla sua sinistra, al bordo della terrazza, si trova un ampio braciere di pietra, il bordo circondato da monconi di offerte bruciate. La città oltre si perde nella foschia, piramide dopo piramide che scende a gradoni verso una pianura fluviale."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_GENGHIS_KHAN"] =
    "Gengis Khan, Grande Khan dei Mongoli, e' seduto a cavallo su un destriero nero nella steppa aperta, ritratto dalla vita in su e girato di tre quarti verso l'osservatore. L'elmo e' alto e conico, si eleva a un acuto pinnacolo, con il frontale scuro e i paraorecchi che incorniciano un sottile baffo e un ciuffo di barba al mento. L'armatura e' una bardatura mongola per cavalleria a rivetti, il petto dominato da un grande umbone rotondo di bronzo impresso con un motivo a spirale; ampi spallacci siedono sulle spalle, e fasce borchiate avvolgono la parte superiore delle braccia. Un mantello scuro cade dalle sue spalle, la fodera di un viola smorzato dove si drappeggia dietro la sella. La bardatura del cavallo e' di cuoio semplice, una briglia elementare con nient'altro che un frontale e redini raccolte in avanti. Dietro di lui, basse colline verdi si succedono sotto un cielo pallido e coperto; sul pendio intermedio si trova un accampamento di ger, le rotonde tende di feltro bianco dei Mongoli, pallidi puntini di bestiame sparsi nell'erba intorno ad esse."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_AHMAD_ALMANSUR"] =
    "Ahmad al-Mansur, Sultano saadiano del Marocco, è in piedi ai margini di un accampamento sahariano sotto un cielo di un blu intenso. Una sottile falce di luna e stelle sparse si ergono sopra le basse cime scure all'orizzonte. Ha la barba, la pelle calda nella luce della lampada, lo sguardo fermo rivolto verso l'osservatore. Indossa gli abiti a strati del Maghreb: una lunga djellaba bianca, una veste con cappuccio che scende fino alle caviglie, tipica dell'Africa del Nord. Sopra vi è drappeggiato un selham, un pregiato mantello di lana da principi e sovrani, il cui cappuccio ricade tra le scapole. Un turbante bianco è avvolto attorno alla sua testa. Sul petto pende un pannello ricamato di forma rettangolare in crema e oro, decorato con la geometria intrecciata dell'ornamento islamico. Una larga fascia a strisce verticali rosse e crema è avvolta due volte attorno alla sua vita e annodata sul davanti, con le estremità rimboccate. Dietro di lui e alla sua sinistra, una grande tenda da carovana arrotondata di panno a righe scure brilla dall'interno, il suo lembo aperto che sparge una calda luce arancione sulla sabbia; due cammelli riposano sulla sabbia accanto a essa. Una luce più piccola arde in lontananza, e un gruppo di palme da dattero si erge contro le colline."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_WILLIAM"] =
    "William I, Principe d'Orange, padre dell'indipendenza olandese, e' in piedi in una camera piastrellata illuminata da un'alta finestra con vetri piombati sulla sinistra, i suoi piccoli pannelli a rombi incorniciati da pesanti drappeggi rossi tirati di lato. Il pavimento e' rivestito di quadrati di marmo bianco e nero. Dietro di lui sulla parete di fondo e' appeso un dipinto paesaggistico con cornice dorata della pianura sotto un cielo pesante, un fiume che serpeggia attraverso campi verdi piatti verso una città lontana. Alla sua destra, uno sgabello di legno porta un globo terrestre, il suo anello meridiano d'ottone che cattura la luce della finestra. Alla sua sinistra, un tavolo da scrittura coperto di panno rosso porta un libro rilegato in cuoio aperto e fogli di carta sciolti, e dietro di esso si trova una sedia con schienale alto tappezzata in blu. L'intero interno richiama le stanze degli studiosi del Geografo e dell'Astronomo di Vermeer. E' un uomo barbuto di mezza eta', capelli scuri tagliati corti sotto un piccolo berretto piatto, baffi e barba biforcuta tagliati corti, un'ampia gorgiera bianca pieghettata che spicca alla gola. Sulle spalle pende un lungo mantello nero, spinto indietro a destra per liberare le braccia. Il farsetto e' di seta operata oro opaco, aderente al torso, il davanti abbottonato in una sola fila. I pantaloni sono brache a fasce, costruite da lunghe strisce verticali di panno rosso e bianco disposte ad alternanza sopra una fodera più ampia e che terminano a meta' coscia. Semplici calze scure coprono la parte inferiore delle gambe e incontrano basse scarpe di cuoio sul pavimento a scacchi. Nella mano destra tiene un bastone di comando alzato all'altezza del petto; la mano sinistra riposa vicino al fianco, dove un'elsa di spada e' appena visibile sotto la caduta del mantello."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_SULEIMAN"] =
    "Solimano il Magnifico, Kanuni il Legislatore, Sultano degli Ottomani, si trova nel palazzo di Topkapi sotto una cupola nervata, in una sala di archi a sesto acuto rivestiti di piastrelle Iznik bianche e azzurre. Raggi di luce diurna cadono da finestre invisibili sulle colonne di pietra chiara alle sue spalle. Ha la barba, gli occhi scuri, i baffi e la barba curati e corti intorno a una bocca sottile. Il turbante è il kavuk alto e rotondo per cui era noto, un grande avvolgimento di panno bianco fissato intorno a una struttura conica che si alza ben al di sopra della fronte. In cima si erge un sorguç, un pennacchio verde che indica il rango del sultano. Sopra una veste interna indossa un lungo kaftan di seta gialla tessuta con un pallido disegno di viticci e rosette, aperto sul davanti fino alla vita. Un'ampia banda di morbida pelliccia grigia ne orna tutta la lunghezza, qualificandolo come una kapanice, la veste onorifica più elevata. Una sciarpa scura gli attraversa il kaftan alla vita. Nella mano destra, tenuta verticale contro il petto, stringe un volume rilegato in cuoio scuro. L'altra mano posa lungo il fianco. La sala alle sue spalle si perde nell'ombra tra gli archi piastrellati."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_DARIUS"] =
    "Dario I il Grande, Re dei Re dell'Impero achemenide, è in piedi in cima a una breve scalinata in testa a una grande sala, con un fascio di luce che gli cade dall'alto. Ha le spalle larghe e una folta barba, lunga, tagliata squadrata e riccamente arricciata. Sul capo porta il kidaris, la corona crenellata dei re persiani, un cilindro d'oro circondato da merlature quadrate. La sua veste è una lunga tunica giallo zafferano che gli cade ai piedi, ornata al petto, ai polsi e all'orlo da ricami rossi e dorati. Una fascia rossa la raccoglie in vita. Pesanti bracciali d'oro stringono ciascun bicipite. Ai suoi lati, su piedistalli, si innalzano due colossali lamassu, tori alati, i loro corpi e le ali piegate ricoperti d'oro, le figure tutelari della Porta di tutte le Nazioni a Persepoli, qui nella versione a testa umana ridotta al solo toro. La parete di fondo è scolpita in basso rilievo con una processione di figure in lunghe vesti e copricapi morbidi, ispirata ai rilievi dei portatori di tributi della scalinata dell'Apadana. La pietra della piattaforma e dei gradini è di un pallido azzurro-verde, con borchie dorate agli angoli."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_CASIMIR"] =
    "Casimiro III il Grande, Re di Polonia e ultimo dei re Piast, è in piedi all'ingresso di una torre di guardia in pietra illuminata da applique di ferro i cui fuochi proiettano una calda luce rosso-oro sulla muratura. Ha le spalle larghe e una folta barba, la barba scura e tagliata corta, lo sguardo fermo. La sua corona è un cerchio ad archi in oro impreziosito da pietre rosse, i cui archi si chiudono in alto in un pinnacolo gemmato. Sulle spalle porta un ampio collarino di ermellino bianco, la pelliccia lavorata con piccoli ciuffi di coda neri. Sotto di esso il suo manto è una lunga veste cremisi abbottonata sul petto con una fila di piccole borchie dorate e cinta in vita da una larga cintura dorata. In una mano tiene uno scettro d'oro eretto al petto; al fianco gli pende lo Szczerbiec, la spada di stato dei Piast. Ai suoi lati, pesanti catene di ferro scendono dall'oscurità in alto lungo le pareti interne della torre di guardia. Dietro di lui, incastonata nell'arco sul fondo della camera, un pannello rosso porta l'Aquila Bianca incoronata di Polonia con le ali spiegate. L'aquila è resa in scura silhouette sul campo rosso anziché nel consueto argento. La pietra è massiccia e ben squadrata; la luce si raccoglie sul re e si perde bruscamente nelle volte in ombra ai due lati."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_KAMEHAMEHA"] =
    "Kamehameha il Grande, unificatore delle isole Hawaii e primo Mo'i del regno, si trova scalzo su una spiaggia di sabbia bianca, con le acque turchesi basse di una baia riparata alle sue spalle e un'alta cresta boscosa che si alza oltre. È alto e di corporatura massiccia, a torso nudo, la pelle di un marrone intenso nel sole tropicale. Su una spalla gli pende un ahu'ula, un mantello di piume dell'ali'i hawaiano, rosso cupo che gli scende quasi fino alle caviglie. Un'ampia fascia dello stesso rosso gli attraversa il petto dalla spalla sinistra, con bordature gialle ornate da piccoli blocchi geometrici rossi. Un pannello abbinato di rosso e giallo pende sul davanti del suo malo, un perizoma avvolto ai fianchi. Sul capo porta un mahiole, un elmo basso a cresta con una stretta cresta longitudinale che sale dalla fronte alla nuca, lavorato in rosso con righe gialle e una fascia gialla alla base. Nella mano destra regge una lunga lancia di legno con la punta uncinata; il braccio sinistro pende lungo il fianco. Alla sua destra, tratti sulla sabbia, giacciono due wa'a kaulua, canoe polinesiane a doppio scafo per i viaggi d'alto mare, i cui due scafi sono uniti da traverse legate. Le vele sono triangolari, con il vertice al piede dell'albero e il bordo superiore che si curva verso l'esterno a formare una grande U; la tela è chiara e rattoppata. Una terza canoa è all'ancora più al largo nella baia. Sulla riva, dietro la sua spalla sinistra, si trova un hale con il tetto di paglia, una casa hawaiana con struttura di pali e tetto di erba secca, a metà ombreggiata dalle fronde delle palme da cocco. Il cielo sopra la cresta è azzurro con alte nuvole bianche."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_MARIA_I"] =
    "Maria I, Regina del Portogallo, degli Algarve e dei domini portoghesi d'oltremare, è in piedi sulla terrazza del Palacio da Pena a Sintra, una galleria di pietra chiara sotto una fila di pesanti archi romanici. L'Atlantico si apre oltre le loro colonne. La sua veste è di seta blu cupo. Il corpetto è aderente con una vita appuntita, le maniche fino al gomito rifinite da polsini bianchi, la gonna ampia su guardinfante e che cade in larghe falde sulla pietra. Un corto mantello rosso è fermato alle spalle e le scende dietro. Sul petto corre una larga fascia bianca orlata di rosso, la fascia dell'Ordine portoghese di Cristo, indossata dai sovrani portoghesi come Gran Maestro. Una banda di ornamenti gemmati è applicata sulla sua parte anteriore. I capelli scuri sono acconciati in alto, ammucchiati sopra la fronte e fissati con un aigrette, un piccolo ornamento nero tenuto da una piuma dritta. La mano destra riposa al fianco sull'elsa di uno snello scettro il cui fusto scuro cade contro il blu della gonna. Alla sua destra, oltre il parapetto, una stretta insenatura marina corre tra scogliere rosse. Due Naus, navi a vela quadra portoghesi, sono ancorate nel canale con la tela serrata. Alla sua sinistra si innalza una torre di cinta dalle mura gialle coronata da una cupola rigonfia di fasce dorate e piastrellate. Mura merlate gialle scendono a gradoni verso la terrazza dove si trova. Il cielo è sereno, la luce pomeridiana è intensa sull'Atlantico, e gli archi la inquadrano con l'acqua da un lato e l'architettura regale dall'altro."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_AUGUSTUS"] =
    "Cesare Augusto, primo imperatore di Roma, siede su un seggio di tipo curule tra due teste di sfinge in bronzo, i loro volti lisci rivolti verso l'esterno. È sbarbato di fresco, con capelli scuri e corti pettinati in avanti sulla fronte, la frangia della tradizione della Prima Porta. Una toga picta, la toga cerimoniale purpurea indossata durante un trionfo romano, è avvolta sopra la sua tunica bianca e portata attraverso il grembo e su per la spalla sinistra. Lo scollo della tunica è bordato in oro. La mano destra riposa aperta su una delle teste di sfinge; la sinistra è posata sciolta sul ginocchio. Alle sue spalle, una sala fioca con pareti rosso scuro è ornata di colonne scanalate e adornata da stendardi verticali di rosso e oro. Sulla parete di fondo, un medaglione rotondo in bronzo porta in rilievo una testa di leone. Fasci di pallida luce diurna cadono da sinistra sul suo viso e sul petto, lasciando in ombra il lato opposto della sala; due piccoli bracieri su supporti di ferro ai lati del trono bruciano fiochi."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_CATHERINE"] =
    "Caterina II, Imperatrice e Autocrate di tutte le Russie, è in piedi nella Sala della Luce, la Grande Sala del Palazzo di Caterina a Tsarskoye Selo. Il corpo è girato di tre quarti verso l'osservatore, lo sguardo fermo. I capelli scuri sono raccolti e acconciati in alto secondo la moda della corte europea di fine Settecento. Un piccolo diadema gemmato li stringe in cima, con le punte che richiamano in miniatura gli alti archi a giglio della Grande Corona Imperiale di Russia. Il suo abito è un costume da corte in seta avorio: un corpetto aderente con un pannello centrale ricamato in oro sul davanti, maniche a sbuffo a metà lunghezza di blu intenso rifinite alla spalla con bande di ermellino bianco. Una gonna piena si allarga in basso, ricamata in oro con l'aquila bicipite delle armi imperiali russe disposte come motivo ripetuto. Attraverso il corpo, dalla spalla destra all'anca sinistra, corre una larga fascia di moire azzurro pallido, il nastro dell'Ordine di Sant'Andrea Primo Chiamato. Alte finestre ad arco lungo la parete destra sono adornate da tende azzurro pallido tirate indietro in drappeggi, con fasci di luce diurna che cadono come barre visibili su un pavimento di marmo bianco e nero lucidato a specchio. Sulla parete sinistra, una serie di intagli dorati in stile rococò, con volute e fogliame, incornicia pannelli a specchio."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_POCATELLO"] =
    "Pocatello, capo degli Shoshone nordoccidentali, e' seduto su un mucchio di massi rossi corrosi dall'intemperie al margine di un bacino intermontano, una pianura piatta di artemisia che si estende dietro di lui verso basse mesas stagliate all'orizzonte sotto un cielo crepuscolare di rosa e violetto pallido. Ha le spalle larghe, i lunghi capelli neri divisi al centro e che cadono fino al petto, con una piuma d'aquila eretta fissata dietro la testa. Una seconda piuma scura si innalza dietro la sua spalla dalla faretra fissata alla schiena. Un corto arco di legno e' portato a tracolla accanto alla faretra, il ramo superiore che sporge sopra la spalla destra. Nella mano destra tiene una lunga lancia piantata col calcio contro la roccia, il fusto avvolto in cuoio con un ciuffo scuro vicino alla punta. Sul torso indossa un gilet di pelliccia, attraversato da una larga striscia di cuoio conciato lavorata a file di perline che va dalla spalla destra al fianco sinistro, con un corto fodero da coltello all'estremita' inferiore. La parte superiore delle braccia e' avvolta da fasce d'argento sovrapposte. Dalla vita in giù indossa gambali scuri sfrangiati in cuoio che arrivano alla caviglia, con un perizoma tra di essi. La mano sinistra riposa aperta sulla coscia; la postura e' immobile, il peso posato sulla pietra. La luce e' bassa e calda, cattura il rosso delle rocce e il bordo della lancia. La pianura si estende dietro di lui nel Great Basin, la patria degli Shoshone tra le Montagne Rocciose e la Sierra."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_RAMKHAMHAENG"] =
    "Ramkhamhaeng il Grande, Re di Sukhothai, e' in piedi in un giardino del palazzo illuminato dal sole. La foschia verde di una foresta tropicale e le pallide sagome di lontane chedi, stupa buddhisti a forma di campana della Thailandia, emergono attraverso una bassa nebbia alle sue spalle. E' snello e a torso nudo, la pelle di un caldo marrone, il viso girato leggermente alla sua sinistra con un fievole sorriso. La corona e' alta, a più livelli e appuntita, si eleva a una snella guglia: una chada, la corona conica dei re thai. Un ampio collare pettorale d'oro gli traversa le spalle e il petto, lavorato a repousse a spirali e incastonato al centro con una singola pietra rossa; fasce d'oro più strette stringono ciascun braccio superiore. Una fascia di seta bianca e' avvolta e annodata alla vita, le estremita' attorcigliate che cadono sulle cosce. Sotto di essa indossa un panno avvolgente di rosso intenso con motivi dorati, con uno strato inferiore più scuro visibile all'orlo. Alla sua destra, al bordo di uno stagno immobile disseminato di fiori di loto rosa e le loro larghe foglie piatte, si trova una piccola scultura in pietra: una serena testa di Buddha, gli occhi abbassati, posta su un piedistallo a bocciolo di loto. Un pallido sentiero di sabbia si incurva alla sua sinistra tra sponde di arbusti a fiori rossi, che conduce verso le torri nebbiose della capitale."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ASKIA"] =
    "Mohammad I, Askia il Grande del Songhai, si erge su uno sperone roccioso al tramonto con una lunga lama appoggiata alla spalla e una città in fiamme alle sue spalle. Ha la pelle scura, la barba corta e gli occhi fissi sull'osservatore. Il capo è avvolto in un tagelmust, un turbante saheliano di color crema pallido, avvolto alto e raccolto su un lato. Sulle spalle gli ricade un lungo boubou cremisi, un ampio abito a maniche larghe della nobiltà dell'Africa occidentale, il cui pannello frontale e il petto sono ricamati in fitte fasce geometriche di filo dorato e scuro. Al di sotto, una fascia chiara gli avvolge la vita, annodata in modo che le estremità pendano libere sull'anca, sopra pantaloni dello stesso cremisi della veste. Tiene la spada per l'elsa nella mano destra e lascia che la lama si appoggi lungo la spalla; è lunga, a dorso diritto, con una lieve curvatura verso la punta. Alla sua destra il terreno digrada verso una pianura sotto un cielo rosso-arancio, con una montagna scura stagliata contro il sole basso. Alla sua sinistra arde una città: mura di mattoni di fango e un alto minareto quadrato punteggiato da file di toron lignei sporgenti, travi di palma lasciate a sporgere dall'intonaco. Le fiamme risalgono la torre e si diffondono tra le strade sottostanti; fuochi più piccoli si spargono sulla pianura tra la città e la scogliera dove lui si trova."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ISABELLA"] =
    "Isabella I, Regina di Castiglia e Leon, Regina consorte d'Aragona, è in piedi in una delle gallerie a colonne dell'Alhambra di Granada, il porticato aperto su un giardino di siepi potate e piante topiarie in vaso, con le colline che sfumano nella foschia oltre. Esili colonne appaiate con capitelli scolpiti si innalzano alle sue spalle in archi lobati e smerlati riempiti di trafori, le lunette sopra di essi scolpite in fitto stucco geometrico e vegetale in toni di oro pallido e sabbia. È esile, pallida, le mani intrecciate una sull'altra in vita. Il capo è coperto alla moda castigliana della sua corte: un soggolo bianco drappeggiato stretto sotto il mento e attraverso la gola, un velo bianco adattato alla sommità del capo e sopra di esso una piccola corona chiusa in oro impreziosita da pietre rosse e verdi. Sulle spalle pende un lungo manto rosso foderato e orlato in oro, aperto sul davanti. La sua veste sotto è broccato color crema lavorato con uno schema scuro ripetuto, con corpetto stretto e un pannello bordato d'oro al centro della gonna. Al seno è appuntata una gemma rossa dove il manto si divide. La calda e bassa luce pomeridiana illumina lo stucco del porticato e la pietra chiara del pavimento della galleria."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_GUSTAVUS_ADOLPHUS"] =
    "Gustavo Adolfo, Re degli Svedesi, dei Goti e dei Vendi, il Leone del Nord, è in piedi in una sala dorata del palazzo. Al suo fianco, un focolare profondo arde con tronchi spaccati, la fiamma bassa e vivace. È alto e di corporatura robusta, con una folta barba rossiccia portata fino al petto e un grosso baffo all'insù, con i capelli spazzati indietro da una fronte alta. Indossa una corazza d'acciaio annerito, cesellata con fasce dorate ai bordi e lungo la cresta centrale, indossata sopra un giubbotto buff di cuoio di bue spesso, pallido e oleato. L'armatura continua verso il basso in tassets d'acciaio articolati che si allargano fino a metà coscia sopra una sottogonna gialla. Una larga fascia di seta turchese attraversa dalla spalla destra all'anca sinistra, annodata e che ricade in una piega ampia contro il petto della corazza. Piccoli polsini di pizzo spuntano ai polsi, e un volant di pizzo pallido borda le brache sopra gli stivali. È in piedi con il peso arretrato, ciascuna mano guantata posata su un bastone da campo piantato con la punta verso il basso sul pavimento davanti a lui. Dietro di lui il rivestimento del caminetto è scolpito e dorato, il cornicione decorato con volute di acanto barocco. A sinistra, due dipinti in cornici dorate sono appesi a una parete di damasco verde e oro. Il più vicino mostra un uomo barbuto in armatura scura, Eric XIV, un re di Svezia anteriore. Il più lontano mostra una donna pallida in un leggero abito da corte, Maria Eleonora di Brandeburgo, moglie di Gustavo Adolfo. Sotto i dipinti un tavolo di legno scuro lucidato regge una coppa bassa di peltro colma di frutta, e un alto candelabro di ottone si innalza all'estremità vicina del tavolo, con i ceri spenti. La stanza è illuminata quasi interamente dal fuoco. Il calore arancione si diffonde sulla corazza, sugli stucchi dorati e sul lato destro del suo viso, lasciando la parete di fondo nell'ombra."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_ENRICO_DANDOLO"] =
    "Enrico Dandolo, Doge della Serenissima Repubblica di Venezia, è in piedi su un ponte di pietra sopra un canale di notte, una mano guantata portata al petto. È anziano: una lunga barba grigia gli cade sul petto, i capelli grigi si vedono alle tempie e il viso è profondamente segnato. Sul capo porta il corno ducale, il berretto ducale rigido a forma di corno in broccato rosso ruggine che si alza a una punta smussata sul retro, indossato qui sopra un camauro di lino bianco aderente il cui bordo si vede sotto di esso sulla fronte. Sulle spalle porta un pesante manto grigio orlato di pelliccia chiara, aperto sul davanti e foderato dello stesso rosso ruggine del berretto. Sotto di esso veste una lunga roba di broccato rosso cupo cinta in vita da un cordone d'oro annodato. Il parapetto del ponte è in ferro battuto, i pannelli riempiti da esili archi a sesto acuto alla maniera del gotico veneziano. Dietro di lui il canale si perde nell'oscurità, fiancheggiato da palazzi le cui finestre risplendono di un caldo arancione contro la notte blu. Una stretta gondola è ormeggiata al molo sulla sinistra; il cielo stellato si fa strada tra le nuvole sopra i tetti."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADER_DESC_LEADER_SHAKA"] =
    "Shaka kaSenzangakhona, re degli Zulu, è in piedi nel terreno aperto di una dimora reale, i piedi ben piantati, lo scudo tenuto sul fianco sinistro e la corta lancia a destra. Ha il petto nudo, la pelle scura e una muscolatura possente; il torso è attraversato da sottili cordoni intrecciati con piccole perle. Intorno al capo porta un umqhele, una spessa fascia circolare di pelliccia di leopardo maculata che indica il rango reale e di alto grado. Fissato sulla fronte si erge un pennacchio verticale di piume bianche con le punte rosse. Alla vita gli pende un grembiule di pelle di leopardo che ricade sui fianchi, e al di sotto una frangia di lunghi ciuffi di pelliccia chiara ondeggia contro le cosce. Fasce della stessa pelliccia maculata gli avvolgono le caviglie. Nella mano sinistra regge un isihlangu, un alto scudo da guerra ovale a punta in cuoio di bue; la sua superficie è screziata di marrone e bianco, con un bastone di legno diritto che corre lungo il centro e fissato da anelli di cuoio. Nella mano destra, tenuta bassa e pronta, stringe un iklwa, una corta lancia da affondo con un lungo fodero a forma di foglia. Alle sue spalle si curva una fila di iqukwane, capanne a cupola di erba e paglia a forma di alveare di un umuzi zulu, le cui superfici intrecciate catturano la luce del sole. Ai lati della radura si alzano pali di legno sormontati dai teschi di bovini dalle lunghe corna, i grandi corni ancora attaccati, ricchezza e sacrificio esposti presso l'ingresso. Il terreno è terra secca e chiara, un mesa a sommità piatta appare in lontananza, e il cielo sopra è di un azzurro chiaro e terso striato da sottili nuvole."

-- Economic Overview (F2 / Domestic Advisor): tab names, column labels,
-- group / row text consumed by CivVAccess_EconomicOverviewAccess.lua.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_TAB_CITIES"] = "Città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_TAB_GOLD"] = "Oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_TAB_HAPPINESS"] = "Felicità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_TAB_RESOURCES"] = "Risorse"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_POPULATION"] = "Popolazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_STRENGTH"] = "Forza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_UNHAPPINESS"] = "Infelicità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_FOOD"] = "Cibo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_SCIENCE"] = "Scienza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_GOLD"] = "Oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_CULTURE"] = "Cultura"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_FAITH"] = "Fede"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_GOLDEN_AGE"] = "Punti Età dell'Oro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_PRODUCTION"] = "Produzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_COL_DEMAND"] = "Richiesta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_ANNOT_CAPITAL"] = "capitale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_ANNOT_PUPPET"] = "fantoccio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_ANNOT_OCCUPIED"] = "occupata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_OCCUPIED_FLAG"] = "occupata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_CITY_LABEL"] = "{1_Name} ({2_Annot})"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_CITY_LINE"] = "{1_Name}, {2_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_CITY_LINE_ANNOT"] = "{1_Name}, {2_Value} ({3_Annot})"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_GROUP_EMPTY"] = "nessuna voce"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_PROD_NONE"] = "nessuna produzione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_PROD_CELL"] = {
    one = "{1_Turns} turno: {2_Name}",
    other = "{1_Turns} turni: {2_Name}",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_PROD_FULL"] = "{1_PerTurn} per turno, {2_Cell}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_POP_CELL"] = "{1_Pop}, {2_Growth}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_DEF_CELL"] = "{1_Def}, {2_Hp}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_FOOD_CELL"] = "{1_Food}, {2_Progress}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_CULTURE_CELL"] = "{1_Culture}, {2_Border}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_GOLD_TOTAL"] = "Oro totale, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_INCOME_TOTAL"] = "Ricavi, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_EXPENSES_TOTAL"] = "Spese, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_GOLD_NET"] = "Netto per turno, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_SCIENCE_PENALTY"] = "Scienza persa per deficit d'oro, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_INCOME_CITIES"] = "Città, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_INCOME_DIPLO"] = "Diplomazia, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_INCOME_RELIGION"] = "Religione, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_INCOME_TRADE"] = "Collegamenti città, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_EXPENSE_UNITS"] = "Unità, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_EXPENSE_BUILDINGS"] = "Edifici, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_EXPENSE_IMPROVEMENTS"] = "Miglioramenti, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_EXPENSE_DIPLO"] = "Diplomazia, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_TOTAL"] = "Felicità totale, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_GROUP_HAPPY_SOURCES"] = "Fonti di felicità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURIES"] = "Risorse di lusso, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURY_VARIETY"] = "Varietà di lusso, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURY_BONUS"] = "Bonus da risorse di lusso, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURY_MISC"] = "Altri bonus di lusso, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_GROUP_CITIES"] = "Felicità delle città, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_BUILDINGS_PERCITY"] = "Edifici, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_BUILDINGS_PERCITY_TT"] = "Felicità da edifici, guarnigioni, religione e sinergie tra politiche in ogni città. "
    .. "Limite pari alla popolazione della città."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_WONDER_BONUSES"] = "Bonus delle meraviglie, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_WONDER_BONUSES_TT"] = "Felicità da meraviglie con effetti speciali: sinergie tra classi di edifici, "
    .. "felicità non modificata o bonus per politica. La maggior parte degli edifici "
    .. "per la felicità alimenta Edifici (per città) sopra, non questa voce."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_WONDER_BONUSES_EMPIRE"] = "Bonus a livello imperiale, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_TRADE_ROUTES"] = "Rotte commerciali, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_CITY_STATES"] = "Città-stato, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_POLICIES"] = "Politiche, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_RELIGION"] = "Religione, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_NATURAL_WONDERS"] = "Meraviglie naturali, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_PERCITY_BONUSES"] = "Bonus per città, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_PERCITY_BONUSES_TT"] = "Felicità da edifici o politiche che garantiscono un importo fisso per ogni città posseduta. "
    .. "Moltiplicato per il numero di città."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_WORLD_CONGRESS"] = "Congresso Mondiale, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_DIFFICULTY"] = "Livello di difficoltà, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_TOTAL"] = "Infelicità totale, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_GROUP_UNHAPPY_SOURCES"] = "Fonti di infelicità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_NUM_CITIES"] = {
    one = "{1_Count} città, {2_Value} infelicità",
    other = "{1_Count} città, {2_Value} infelicità",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_OCCUPIED_CITIES"] = {
    one = "{1_Count} città occupata, {2_Value} infelicità",
    other = "{1_Count} città occupate, {2_Value} infelicità",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_POPULATION"] = {
    one = "{1_Count} cittadino, {2_Value} infelicità",
    other = "{1_Count} cittadini, {2_Value} infelicità",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_OCCUPIED_POP"] = {
    one = "{1_Count} cittadino in città occupata, {2_Value} infelicità",
    other = "{1_Count} cittadini in città occupate, {2_Value} infelicità",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_PUBLIC_OPINION"] = "Opinione pubblica, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_PER_CITY"] = "Analisi per città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_CITIZENS"] = "Cittadini felici, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_CITIZENS"] = "Cittadini infelici, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_EVENTS"] = "Avvenimenti, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_VASSALS"] = "Vassalli, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_WARS_MAJORS"] = "Guerre con civiltà maggiori, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_IMPROVEMENTS"] = "Miglioramenti, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_MILITARY_UNITS"] = "Unità militari, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_HAPPY_ANNEXED_CITY_STATES"] = "Città-stato annesse, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_WAR_WEARINESS"] = "Logoramento bellico, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_OCCUPIED_POPULATION"] = "Popolazione delle città occupate, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_PUPPET_POPULATION"] = "Popolazione delle città fantoccio, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_FAMINE"] = "Carestia, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_PILLAGED"] = "Caselle saccheggiate, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_ISOLATION"] = "Isolamento, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_UNITS"] = "Unità, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_DISTRESS"] = "Afflizione, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_POVERTY"] = "Povertà, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_ILLITERACY"] = "Analfabetismo, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_BOREDOM"] = "Noia, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_RELIGIOUS_UNREST"] = "Disordine religioso, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_SPECIALISTS"] = "Specialisti, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_PUPPET_SPECIALISTS"] = "Specialisti delle città fantoccio, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_UNHAPPY_BUILDINGS"] = "Edifici, {1_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_AVAILABLE"] = "Disponibile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_USED"] = "Usata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_LOCAL"] = "Locale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_IMPORTED"] = "Importata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_FROM_CITY_STATES"] = "Dalle città-stato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_EXPORTED"] = "Esportata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EO_RES_NA"] = "n/d"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_TAB_SCORE"] = "Punteggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_TAB_VICTORIES"] = "Vittorie"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_COL_TOTAL"] = "Totale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_COL_KICK"] = "espelli"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_KICK_CONFIRM"] = "espelli {1_Name}? Invio di nuovo per confermare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_KICK_DONE"] = "espulso {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_ROW_LOST"] = "{1_Name}, capitale persa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_BUTTON_DOMINATION"] = "Dominazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_BUTTON_SCIENCE"] = "Scienza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_BUTTON_DIPLOMATIC"] = "Diplomatica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_BUTTON_CULTURAL"] = "Culturale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_LABEL_VALUE"] = "{1_Label}, {2_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_TEAM_SUFFIX"] = "squadra {1_Num}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_DOM_YOU_ARE_VASSAL"] = "sei un vassallo di {1_Master}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_DOM_YOUR_VASSAL"] = "{1_Civ} è il tuo vassallo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_DOM_VASSAL_OF"] = "{1_Civ} è vassallo di {2_Master}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_BOOSTERS"] = {
    one = "{1_Num} propulsore",
    other = "{1_Num} propulsori",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_COCKPIT"] = "abitacolo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_CHAMBER"] = "camera di stasi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_ENGINE"] = "motore"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_NO_APOLLO"] = "{1_Name}, Programma Apollo non costruito"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_APOLLO_BARE"] = "{1_Name}, Programma Apollo costruito"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_APOLLO_BARE_SELF"] =
    "Programma Apollo costruito, nessun componente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_APOLLO_PARTS"] = "{1_Name}, Programma Apollo costruito, {2_Parts}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_SELF_PARTS"] = "Programma Apollo costruito, {1_Parts}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VP_SCIENCE_PREREQ_PROGRESS"] = {
    one = "{1_Have} di {2_Total} prerequisito ricercato",
    other = "{1_Have} di {2_Total} prerequisiti ricercati",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_ROW"] =
    "{1_Metric}, grado {2_Rank}, {3_Value}, migliore {4_BestCiv} {5_BestVal}, media {6_AvgVal}, peggiore {7_WorstCiv} {8_WorstVal}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_SECTION_SELF"] = "{1_Metric}, posizione {2_Rank}, {3_Value}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_SECTION_BEST"] = "migliore {1_BestCiv} {2_BestVal}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_SECTION_AVERAGE"] = "media {1_AvgVal}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_SECTION_WORST"] = "peggiore {1_WorstCiv} {2_WorstVal}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DEMO_LABEL_GOLD"] = "Prodotto nazionale lordo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_TAB_YOUR_CULTURE"] = "La tua Cultura"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_TAB_SWAP_WORKS"] = "Scambia Capolavori"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_TAB_VICTORY"] = "Vittoria culturale"

CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_TAB_INFLUENCE"] = "Influenza del giocatore"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_ANTIQUITY_SITES"] = "Siti antichi: {1_Visible} visibili, {2_Hidden} nascosti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_LABEL"] = {
    one = "{1_Name}, cultura {2_Cul}, turismo {3_Tou}, capolavoro {4_Filled} di {5_Total}",
    other = "{1_Name}, cultura {2_Cul}, turismo {3_Tou}, capolavori {4_Filled} di {5_Total}",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_LABEL_DAMAGED"] = {
    one = "{1_Name}, cultura {2_Cul}, turismo {3_Tou}, capolavoro {4_Filled} di {5_Total}, danneggiato {6_Pct} percento",
    other = "{1_Name}, cultura {2_Cul}, turismo {3_Tou}, capolavori {4_Filled} di {5_Total}, danneggiato {6_Pct} percento",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_PREFIX_CAPITAL"] = "capitale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_PREFIX_PUPPET"] = "fantoccio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_PREFIX_OCCUPIED"] = "occupata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_CITY_NO_BUILDINGS"] = "Nessun edificio per capolavori"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_NO_CITIES"] = "Nessuna città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SLOT_TYPE_WRITING"] = "slot letterario"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SLOT_TYPE_ART_ARTIFACT"] = "slot artistico o manufatto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SLOT_TYPE_MUSIC"] = "slot musicale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_BUILDING_LABEL"] = "{1_Name}, {2_SlotType}, {3_Filled} di {4_Total}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_BUILDING_LABEL_THEMED"] =
    "{1_Name}, {2_SlotType}, {3_Filled} di {4_Total}, bonus tema più {5_Bonus}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_BUILDING_SINGLE_FILLED"] = "{1_Name}, {2_SlotType}, {3_WorkName}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_BUILDING_SINGLE_EMPTY"] = "{1_Name}, {2_SlotType}, vuoto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SLOT_FILLED"] = "{1_Idx}, {2_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SLOT_EMPTY"] = "{1_Idx}, vuoto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_WORK_CLASS_WRITING"] = "letteratura"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_WORK_CLASS_ART"] = "arte"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_WORK_CLASS_ARTIFACT"] = "manufatto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_WORK_CLASS_MUSIC"] = "musica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_TOOLTIP_AUTHORED"] =
    "{1_Class} di {2_Artist}, {3_OriginCiv}, {4_Era}, più {5_Cul} cultura, più {6_Tou} turismo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_TOOLTIP_NOCLASS"] =
    "di {1_Artist}, {2_OriginCiv}, {3_Era}, più {4_Cul} cultura, più {5_Tou} turismo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_TOOLTIP_ARTIFACT"] =
    "{1_Class}, {2_OriginCiv}, {3_Era}, più {4_Cul} cultura, più {5_Tou} turismo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_MOVE_MARKED"] = "selezionato come sorgente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_MOVE_PLACED"] = "spostato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_MOVE_CANCELED"] = "sorgente annullata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_MOVE_TYPE_MISMATCH"] = "tipo di slot errato per la sorgente attuale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_GW_MOVE_EMPTY_SOURCE"] = "impossibile spostare da uno slot vuoto"
-- ===== Tab 2: Swap Great Works =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_YOUR_OFFERINGS_LABEL"] = "Le tue offerte"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_DESIGNATE_TYPE"] = "{1_Type}: {2_Current}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TYPE_WRITING"] = "Letteratura"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TYPE_ART"] = "Arte"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TYPE_ARTIFACT"] = "Manufatto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_NONE"] = "nessuna designazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_CLEAR_ENTRY"] = "Rimuovi designazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_FOREIGN_LABEL"] = "Disponibile da altre civiltà"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_FOREIGN_SLOT_FILLED"] = "{1_Type}: {2_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_NO_OFFERINGS"] = "Nessuna civiltà offre capolavori scambiabili"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_FOREIGN_NO_SLOTS"] = "Nessun capolavoro scambiabile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TRADE_NOT_PICKED"] =
    "Scegli un capolavoro di un'altra civiltà da ricevere in scambio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TRADE_NEED_DESIGNATE"] =
    "Nessun {1_Type} designato da offrire per {2_TheirName} di {3_TheirCiv}; designane uno tra le tue offerte"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_TRADE_READY"] =
    "Scambia il tuo {1_YourName} con {2_TheirName} di {3_TheirCiv}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_SWAP_SENT"] = "scambio inviato"
-- ===== Tab 3: Culture Victory =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_INFLUENCED_OF"] = "{1_N} di {2_Total}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_NO_IDEOLOGY"] = "nessuna ideologia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_OPINION_NA"] = "nessuna opinione pubblica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_INFLUENCING"] = "Influenza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_TOURISM"] = "Turismo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_IDEOLOGY"] = "Ideologia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_OPINION"] = "Opinione pubblica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_UNHAPPY"] = "Infelicità opinione pubblica"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_HAPPY"] = "Felicità in eccesso"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_VICTORY_COL_APPROVAL"] = "Approvazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_APPROVAL_PERCENT"] = "{1_Value} percento"
-- ===== Tab 4: Player Influence =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TURNS_TO"] = {
    one = "stimato {1_N} turno all'influenza dominante",
    other = "stimati {1_N} turni all'influenza dominante",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_PERSPECTIVE"] = "Cambia prospettiva"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_LEVEL"] = "Livello influenza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_PERCENT"] = "Percentuale influenza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_MODIFIER"] = "Modificatore turismo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_RATE"] = "Turismo generato su di loro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_COL_TREND"] = "Tendenza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_PERSPECTIVE_CELL"] =
    "genera {1_N} turismo per turno, premi invio per passare a questa prospettiva"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_NOW_VIEWING"] = "visuale da {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_PERCENT_CELL"] = "{1_N} percento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_PERCENT_TOOLTIP"] =
    "il tuo turismo {1_Yours} rispetto alla cultura totale loro {2_Theirs}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_MODIFIER_CELL"] = "{1_N} percento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TREND_FALLING"] = "in calo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TREND_STATIC"] = "stabile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TREND_RISING"] = "in aumento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TREND_RISING_SLOWLY"] = "in lento aumento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_MODE_BY"] =
    "{1_Civ} influenza sugli altri, turismo {2_N}, Invio per passare a ricezione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_MODE_FROM"] =
    "influenza su {1_Civ}, cultura {2_N}, Invio per passare a emissione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_PERCENT_TOOLTIP_FROM"] =
    "il loro {1_Theirs} turismo sulla tua {2_Yours} cultura complessiva"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TOGGLE_HELP_KEY"] = "Invio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_INFLUENCE_TOGGLE_HELP_DESC"] = "Alterna tra influenza emessa e ricevuta"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_TAB_HISTORIC"] = "Avvenimenti storici"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HISTORIC_COL_TOURISM"] = "Turismo generato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HISTORIC_SUMMARY"] = {
    one = "{1_N} avvenimento storico, {2_Culture} cultura per turno, {3_Tourism} turismo per turno",
    other = "{1_N} avvenimenti storici, {2_Culture} cultura per turno, {3_Tourism} turismo per turno",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HISTORIC_TRADE_LAND"] = "{1_From} a {2_To}, commercio terrestre"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HISTORIC_TRADE_SEA"] = "{1_From} a {2_To}, commercio marittimo"
-- ===== Hotkey help =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HOTKEY_HELP_KEY"] = "Control più C"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_HOTKEY_HELP_DESC"] = "Apri Panoramica culturale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CO_DISABLED"] = "La Panoramica culturale è disattivata in questa partita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MAP_SETTINGS"] = "Impostazioni mappa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAP_SETTINGS_HOTKEY_HELP_KEY"] = "Control più M"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAP_SETTINGS_HOTKEY_HELP_DESC"] =
    "Apri le impostazioni di visualizzazione della mappa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAP_SETTINGS_HELP_DESC_CLOSE"] = "Chiudi impostazioni mappa"
-- ===== League Overview (World Congress / United Nations) =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_LEAGUE_OVERVIEW"] = "Congresso Mondiale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_HOTKEY_HELP_KEY"] = "Control più L"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_HOTKEY_HELP_DESC"] = "Apri panoramica Congresso Mondiale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_TAB_STATUS"] = "Stato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_TAB_PROPOSALS"] = "Proposte"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_TAB_EFFECTS"] = "Effetti"
-- ===== Tab 1: Status / Members =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_RENAME"] = "Rinomina"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_MEMBER_YOU"] = "(tu)"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_MEMBER_HOST"] = "host"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_MEMBER_DELEGATES"] = {
    one = "{1_N} delegato",
    other = "{1_N} delegati",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_MEMBER_CAN_PROPOSE"] = "può proporre"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_MEMBER_DIPLOMAT_VISITING"] = "Diplomatico nella loro capitale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_NO_LEAGUE"] = "Nessun Congresso Mondiale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_NO_ACTIONS"] = "Nessuna azione disponibile questa seduta."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSALS_AVAILABLE"] = {
    one = "{1_N} proposta disponibile.",
    other = "{1_N} proposte disponibili.",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_DELEGATES_REMAINING"] = {
    one = "{1_N} delegato rimanente.",
    other = "{1_N} delegati rimanenti.",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_NO_PROPOSALS_THIS_SESSION"] = "Nessuna proposta questa seduta."
-- ===== Proposal rows =====
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_ENACT_PREFIX"] = "Approva: {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_REPEAL_PREFIX"] = "Abroga: {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSED_BY_CIV"] = "Proposta da {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSED_BY_YOU"] = "Proposta da te"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_ON_HOLD"] = "Sospesa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_STATE_LABEL"] = "il tuo voto: {1_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_ABSTAIN"] = "astensione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_YEA"] = {
    one = "{1_N} Sì",
    other = "{1_N} Sì",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_NAY"] = {
    one = "{1_N} No",
    other = "{1_N} No",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_FOR_CIV"] = "{1_N} per {2_Civ}"

-- Footer button labels reuse engine keys verbatim
-- (TXT_KEY_LEAGUE_OVERVIEW_RESET_PROPOSALS / _COMMIT_PROPOSALS /
-- _RESET_VOTES / _COMMIT_VOTES / _VIEW_ALL_RESOLUTIONS).
-- Slot picker (Propose mode).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_SLOT_EMPTY"] = "Slot proposta {1_N} vuoto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_SLOT_FILLED"] = "Slot {1_N}: {2_Body}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_SLOT_PICKER"] = "Slot proposta {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSE_SECTION_ACTIVE"] = "Risoluzioni attive da abrogare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSE_SECTION_INACTIVE"] = "Risoluzioni da proporre"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSE_SECTION_OTHER"] = "Altre risoluzioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_VOTE_COUNTS_PREFACE"] =
    "Il nostro conteggio stimato per questa proposta è:"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSE_GRATEFUL_LIST"] = "Civiltà che approverebbero: {1_Civs}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEAGUE_PROPOSE_ANGRY_LIST"] = "Civiltà che si opporrebbero: {1_Civs}"
-- View All sections reuse the engine's TXT_KEY_LEAGUE_OVERVIEW_*_RESOLUTIONS
-- keys directly (Enacted Resolutions / Possible Resolutions / Other Resolutions).
-- Religion Overview. TabbedShell over the engine's BUTTONPOPUP_RELIGION_OVERVIEW:
-- tab 1 Your Religion (status / beliefs / faith / great people / auto-purchase),
-- tab 2 World Religions (one row per founded religion plus OVERALL STATUS footer),
-- tab 3 Beliefs (one Group per religion / pantheon, drilling into beliefs).
-- Screen title and tab names reuse engine TXT_KEY_RELIGION_OVERVIEW and
-- TXT_KEY_RO_TAB_*; only the hotkey-help pair and the world-row composition
-- have no engine equivalent.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_HOTKEY_HELP_KEY"] = "Control più R"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_HOTKEY_HELP_DESC"] = "Apri Panoramica Religioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_STATUS_FOUNDER"] = "Sei il fondatore di {1_Religion}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_STATUS_CONTROLLER"] = "Controlli la religione {1_Religion}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_BELIEF_TYPE"] = "credenza {1_Type}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_WORLD_ROW"] = {
    one = "{1_Religion}, città santa {2_HolyCity}, fondata da {3_Founder}, {4_NumCities} città",
    other = "{1_Religion}, città santa {2_HolyCity}, fondata da {3_Founder}, {4_NumCities} città",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_WORLD_ROW_CONTROLLED"] = {
    one = "{1_Religion}, città santa {2_HolyCity}, controllata da {3_Controller}, {4_NumCities} città",
    other = "{1_Religion}, città santa {2_HolyCity}, controllata da {3_Controller}, {4_NumCities} città",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_FOUNDED"] = "fondata {1_Date}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_FOLLOWERS"] = {
    one = "{1_N} seguace",
    other = "{1_N} seguaci",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_RELIGION_YOU_HOLD"] = "controlli {1_Cities} città, {2_Followers} seguaci"
-- Espionage Overview (BNW only). TabbedShell over the engine's
-- BUTTONPOPUP_ESPIONAGE_OVERVIEW: tab 1 agents (flat list, drill in for
-- actions), tab 2 cities (Your / Their groups, drill in for per-column
-- detail with engine tooltips), tab 3 intrigue messages. Screen title and
-- the Your / Their / Agents / View / Coup / Relocate row labels reuse
-- engine TXT_KEY_EO_* keys directly.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_HOTKEY_HELP_KEY"] = "Control più E"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_HOTKEY_HELP_DESC"] = "Apri Panoramica Spionaggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EVENTS_HOTKEY_HELP_KEY"] = "Control più Shift più E"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EVENTS_HOTKEY_HELP_DESC"] = "Apri Panoramica avvenimenti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_EVENTS_DISABLED"] = "Gli avvenimenti sono disattivati in questa partita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VASSALAGE_HOTKEY_HELP_KEY"] = "Control più V"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VASSALAGE_HOTKEY_HELP_DESC"] = "Apri Panoramica vassalli"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VASSALAGE_DISABLED"] = "Il vassallaggio è disattivato in questa partita"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VO_TAB_CIVS"] = "Civiltà"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VO_TAB_DETAILS"] = "Dettagli"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VO_VASSAL_OF"] = "Sei un vassallo di {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORPORATIONS_HOTKEY_HELP_KEY"] = "Control più Shift più C"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORPORATIONS_HOTKEY_HELP_DESC"] = "Apri Panoramica corporazioni"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_TAB_WORLD_FRANCHISES"] = "Franchising mondiali"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_STATE_GLOBAL"] = "monopolio globale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_STATE_STRATEGIC"] = "monopolio strategico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_SHARE_STATE"] = "{1_Num}%, {2_State}, {3_Owned} di {4_Total} sulla mappa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_SHARE"] = "{1_Num}%, {2_Owned} di {3_Total} sulla mappa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_FOUNDED_BY"] = "fondata da {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_CIV_LOCKED"] = "sede esclusiva di un'altra civiltà"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_RESOURCE_SHARE"] = "{1_Resource}, controlli il {2_Num}%"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_NONE"] = "Non hai fondato una corporazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_OFFICE_ROW"] = {
    one = "{1_City}, {2_Num} rotta commerciale estera",
    other = "{1_City}, {2_Num} rotte commerciali estere",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_FRANCHISE_ROW"] = "{1_City}, {2_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_PERSPECTIVE_HELP_KEY"] = "Su dalla riga intestazioni colonna"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CORP_PERSPECTIVE_HELP_DESC"] =
    "Seleziona la civiltà di cui mostrare le quote risorse nella tabella Monopoli"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_TAB_AGENTS"] = "Agenti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_TAB_CITIES"] = "Città"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_TAB_INTRIGUE"] = "Intrigo"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_DISABLED"] = "Lo spionaggio è disattivato in questa partita"
-- Agent row. {1_Rank} is the engine's tier name (Recruit, Agent, Special
-- Agent, ...); {2_Name} is the spy's proper name; {3_Where} is either a
-- city name (when stationed) or the engine's "in your hideout" / "in
-- transit" phrase; {4_Activity} is the current mission verb from the
-- engine (e.g. "establishing surveillance", "stealing technology",
-- "rigging election"). The _TURNS variant adds the time remaining.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_LINE"] = "{1_Rank} {2_Name}, {3_Where}, {4_Activity}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_LINE_TURNS"] = {
    one = "{1_Rank} {2_Name}, {3_Where}, {4_Activity}, {5_Turns} turno",
    other = "{1_Rank} {2_Name}, {3_Where}, {4_Activity}, {5_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_KIA"] = "{1_Rank} {2_Name} caduto in missione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_DIPLOMAT_TAIL"] = ", diplomatico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_ACTIONS_DISPLAY"] = "Azioni di {1_Rank} {2_Name}"
-- City row pieces. Civ + city + potential + population + spy clause.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_CIV_LABEL"] = "civiltà {1_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_CITY_LABEL"] = "città {1_City}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_POPULATION"] = "popolazione {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_VALUE"] = "potenziale {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_BASE"] = "potenziale base {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_BREAKDOWN"] = "dettaglio: {1_Items}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_UNKNOWN"] = "potenziale sconosciuto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_RIG_ELECTION_AVAILABLE"] = "città-stato, elezione manipolabile"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_RIG_ELECTION_ACTIVE"] =
    "città-stato, elezione in corso di manipolazione"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_CITY_AGENT_CLAUSE"] = "agente {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_CITY_DIPLOMAT_CLAUSE"] = "diplomatico {1_Name}"
-- Intrigue row.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_TURN"] = "Turno {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_FROM_OWN"] = "dalla tua spia {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_FROM_OTHER"] = "condiviso da {1_Leader}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_FROM_UNKNOWN"] = "sconosciuto"
-- Move-agent sub.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_MOVE_DISPLAY"] = "Sposta {1_Rank} {2_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_PROGRESS_TURNS"] = {
    one = "{1_Turns} turno",
    other = "{1_Turns} turni",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_SECURITY"] = "sicurezza {1_N}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_BONUS_LOCKED"] = "bloccato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_BONUS_UNLOCKED"] = "sbloccato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_MISSION_SUB"] = "{1_Rank} {2_Name} missioni in {3_City}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_COUNTERSPY_SUB"] = "{1_Rank} {2_Name} controspia"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_DIPLOMAT_SUB"] = "{1_Rank} {2_Name} diplomatico in {3_City}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_UL_STRENGTH"] = "forza"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ESPIONAGE_UL_RANGED"] = "forza a distanza"

-- Bookmarks: per-session digit-keyed cursor positions. Ctrl + 1-0 saves
-- the cursor cell, Shift + 1-0 jumps there (with scanner backspace return),
-- Alt + 1-0 speaks distance and direction (and capital-relative coord when
-- the scanner coord setting is on -- so empty / saved direction / coord
-- fragments stay byte-identical with the scanner's End readout).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_ADDED"] = "segnalibro aggiunto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_EMPTY"] = "nessun segnalibro"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_KEY_SAVE"] = "Control più un tasto numerico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_DESC_SAVE"] =
    "Salva un segnalibro sul cursore nello slot corrispondente"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_KEY_JUMP"] = "Shift più un tasto numerico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_DESC_JUMP"] =
    "Sposta il cursore al segnalibro in quello slot, Backspace per tornare"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_KEY_DIRECTION"] = "Alt più un tasto numerico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_DESC_DIRECTION"] =
    "Distanza e direzione dal cursore al segnalibro in quello slot"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_MODE_MAP"] = "segnalibri mappa"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_MODE_UNIT"] = "segnalibri unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_NO_UNIT"] = "nessuna unità selezionata"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_BOOKMARK_ADDED"] = "segnalibro unità impostato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_BOOKMARK_ADDED_NAMED"] = "segnalibro {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_BOOKMARK_EMPTY"] = "nessun segnalibro unità"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIT_BOOKMARK_GONE"] = "unità non esiste più"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_KEY_MODE"] = "Control più B"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOKMARK_HELP_DESC_MODE"] = "Passa tra segnalibri mappa e segnalibri unità"

-- Beacons: spatial-audio markers anchored at bookmarked cells. Ctrl+Shift
-- + 1-0 toggles the beacon for that slot. While a beacon is active, a
-- looping point source plays from the bookmark's position with the
-- cursor as listener: pan and pitch encode bearing, volume encodes
-- distance (silent past 30 hexes). The slot number is the same digit
-- the player pressed; phrasing leads with activated / deactivated so
-- the action verb is the distinguishing word per keystroke.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BEACON_ACTIVATED"] = "beacon {1_Slot} attivato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BEACON_DEACTIVATED"] = "beacon {1_Slot} disattivato"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BEACON_NO_BOOKMARK"] = "imposta prima un segnalibro in questo slot"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BEACON_HELP_KEY"] = "Control più Shift più un tasto numerico"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BEACON_HELP_DESC"] =
    "Attiva o disattiva un beacon audio spaziale al segnalibro in quello slot"

-- Message buffer: scrollable history of speech-worthy events
-- (notifications, reveals, foreign-unit-watch lines, combat resolutions).
-- [ / ] step within the active filter; Ctrl+ jumps to ends; Shift+ cycles
-- the filter category and re-anchors at the newest matching entry.
-- Filter labels lead the announcement on Shift+, comma-joined to the
-- newest matching entry. Walking off either end of the buffer re-speaks
-- the current entry rather than announcing a separate edge marker, so
-- only the "no messages" key remains for the empty-buffer case.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_ALL"] = "Tutti i messaggi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_NOTIFICATION"] = "Notifiche"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_REVEAL"] = "Scoperte"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_COMBAT"] = "Combattimento"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_MOVEMENT"] = "Movimenti"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_FILTER_CHAT"] = "Chat"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_EMPTY"] = "nessun messaggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_NAV"] = "Parentesi quadra sinistra e destra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_NAV_AZERTY"] = "Parentesi chiusa e uguale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_NAV_QWERTZ"] = "U dieresi e segno più"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_NAV_ITALIAN"] = "E grave e segno più"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_DESC_NAV"] = "Messaggio precedente e successivo nel buffer"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_EDGE"] = "Control più parentesi quadra sinistra e destra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_EDGE_AZERTY"] = "Control più parentesi chiusa e uguale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_EDGE_QWERTZ"] = "Control più u dieresi e segno più"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_EDGE_ITALIAN"] = "Control più e grave e segno più"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_DESC_EDGE"] = "Messaggio più vecchio e più recente nel buffer"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_FILTER"] = "Shift più parentesi quadra sinistra e destra"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_FILTER_AZERTY"] = "Shift più parentesi chiusa e uguale"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_FILTER_QWERTZ"] = "Shift più u dieresi e segno più"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_KEY_FILTER_ITALIAN"] = "Shift più e grave e segno più"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MSGBUF_HELP_DESC_FILTER"] =
    "Cambia categoria filtro del buffer, saltando le categorie vuote"

-- Multiplayer chat. Backslash toggles a two-tab BaseMenu over DiploCorner's
-- existing chat panel: Messages reads civvaccess_shared._inGameChatLog
-- (newest-first), Compose wraps Controls.ChatEntry as a Textfield committed
-- via base's SendChat. Single-player no-ops with a spoken marker. Chat
-- target types (all / team / whisper) format the inline announce and the
-- MessageBuffer "chat" entries so the user can tell whom a message went to.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_KEY"] = "Backslash"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_KEY_AZERTY"] = "Asterisco"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_KEY_QWERTZ"] = "Cancelletto"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_KEY_ITALIAN"] = "U grave"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_DESC"] =
    "Apri chat multigiocatore, nessuna funzione in single player"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHAT_SP_NOOP"] = "La chat è solo per il multigiocatore"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_PANEL"] = "Chat"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_MESSAGES_TAB"] = "Messaggi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_COMPOSE_TAB"] = "Componi"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_COMPOSE"] = "Messaggio"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_EMPTY"] = "Nessun messaggio in chat"
-- {1_Name} sender, {2_Text} message body. Same shape used for the inline
-- speech announce, the MessageBuffer "chat" category entry, and the
-- Messages-tab list item, so the user hears one consistent line.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_MSG"] = "{1_Name}: {2_Text}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_MSG_TEAM"] = "{1_Name} alla squadra: {2_Text}"
-- {2_To} recipient name (or "you" when the local player is the target).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_MSG_WHISPER"] = "{1_Name} a {2_To}: {3_Text}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_HELP_KEY_CLOSE"] = "Backslash o Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_HELP_KEY_CLOSE_AZERTY"] = "Asterisco o Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_HELP_KEY_CLOSE_QWERTZ"] = "Cancelletto o Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_HELP_KEY_CLOSE_ITALIAN"] = "U grave o Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_INGAME_CHAT_HELP_DESC_CLOSE"] = "Chiudi pannello chat"
