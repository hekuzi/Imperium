// ============================================================
//  OVERFLOW PROTECTION
// ============================================================

//BO3 has two separate HUD limits, and both are handled here:
//
//  Elements - each player can see about 31 archived and 31 non-archived HUD
//             elements, shared with the game's own HUD. newHudElement() spreads
//             the menu over both pools and stops at MAX_POOL in each.
//  Strings  - every different piece of text stays in memory until the match
//             restarts, and BO3 has no function to clear it. safeString() counts
//             them and stops adding new ones at MAX_STRINGS, before the game crashes.
//
//The base uses 50 elements at most (with search open), so there is room for 6 more.
//Create HUD with createRect() / createText() and store it in self.rx.hud so it is
//counted. They return undefined when the menu is out of room. For numbers that
//change often, use setValue() instead of setText(): it uses no strings.

newHudElement()
{
    archived = 0;
    live = 0;
    foreach(elem in self allElements())
    {
        if(elem.archived)
            archived++;
        else
            live++;
    }

    useArchived = archived < live;
    if((useArchived && archived >= MAX_POOL) || (!useArchived && live >= MAX_POOL))
        return undefined;

    elem = newClientHudElem(self);
    if(isDefined(elem))
        elem.archived = useArchived;
    return elem;
}

//Returns text that is safe to pass to setText()
safeString(text)
{
    if(isDefined(level.rxStrings[text]))
        return level.rxStrings[text];

    if(level.rxStrings.size >= MAX_STRINGS)
    {
        if(!level.rxLimitShown)
        {
            level.rxLimitShown = true;
            self iprintln("^1HUD text limit reached. ^7Restart the match to reset it.");
        }
        return LIMIT_TEXT;
    }

    //Localized strings get far more room than plain ones
    level.rxStrings[text] = makeLocalizedString(text);
    return level.rxStrings[text];
}

//Typing creates the most new text, so search stops early to leave room for browsing
searchBlocked()
{
    if(level.rxStrings.size < SEARCH_STRINGS)
        return false;

    self iprintln("^1Search is off until the match restarts ^7(HUD text limit)");
    return true;
}
