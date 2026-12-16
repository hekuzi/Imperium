// ============================================================
//  OPEN / CLOSE
// ============================================================

imperiumOpen()
{
    //Clear a fade-out that is still running so two windows never exist at once
    destroyAll(self.rx.closing);
    self clearHudRefs();

    self.rx.isOpen = true;
    self.rx.searching = false;
    self.rx.folder = PROJECT_TITLE;
    self.rx.history = [];
    self.rx.view = [];
    self.rx.px = 200;
    self.rx.py = 120;
    self.rx.nextScrollTime = 0;

    //Hold the player still and safe while the menu is open
    self setMoveSpeedScale(0);
    self allowJump(false);
    self allowSprint(false);
    self allowSlide(false);
    self disableWeapons();
    self disableOffhandWeapons();
    self enableInvulnerability();

    self.rx.savedAngles = self getPlayerAngles();
    self recentreView();

    self createWindow();
    self createTextBlocks();
    self createPointer();
    self renderFolder();

    self thread pointerLoop();
    self thread pulseAccent();
}

imperiumClose()
{
    self endon("disconnect");

    if(!self.rx.isOpen)
        return;

    self.rx.isOpen = false;
    self.rx.searching = false;
    self notify("imperium_closed");

    //If a feature of yours changes move speed or invulnerability, reapply it here
    self setMoveSpeedScale(1);
    self disableInvulnerability();
    self allowJump(true);
    self allowSprint(true);
    self allowSlide(true);

    if(self.rx.ctrlMode == 0)
        self setPlayerAngles(self.rx.savedAngles);

    //Drop the references first so reopening mid-fade starts clean
    elems = self allElements();
    self clearHudRefs();
    self.rx.closing = elems;

    foreach(elem in elems)
    {
        elem fadeOverTime(0.15);
        elem.alpha = 0;
    }
    wait 0.16;
    destroyAll(elems);

    //Don't fire the weapon with the click that closed the menu
    while(self attackButtonPressed())
        wait 0.05;

    if(self.rx.isOpen)
        return;

    self enableWeapons();
    self enableOffhandWeapons();
}

closeOnGameEnd()
{
    self endon("disconnect");
    level waittill("game_ended");
    self imperiumClose();
}

// ============================================================
//  NAVIGATION
// ============================================================

click()
{
    self thread clickPulse();

    //Close button (X)
    if(self inBox(WIN_W - 26, 0, 26, 20))
    {
        self thread imperiumClose();
        return;
    }

    //Back and up arrows (< > ^)
    if(self inBox(0, 23, 46, 14))
    {
        if(self.rx.searching || self.rx.folder != PROJECT_TITLE)
            self goBack();
        return;
    }

    //Toolbar: Sort
    if(self inBox(160, 40, 32, 14))
    {
        self cycleSortMode();
        return;
    }

    //Toolbar: View
    if(self inBox(194, 40, 34, 14))
    {
        self cycleTheme();
        return;
    }

    //Search box
    if(self inBox(WIN_W - 90, 40, 84, 14))
    {
        self openSearch();
        return;
    }

    //Sidebar: Home and This PC
    if(self inBox(0, 59, SIDE_W, 12) || self inBox(0, 143, SIDE_W, 24))
    {
        self playLocalSound("uin_main_enter");
        self openFolder(PROJECT_TITLE);
        return;
    }

    key = self hoveredKey();
    if(key >= 0)
    {
        self pressKey(key);
        return;
    }

    row = self hoveredRow();
    if(row >= 0)
    {
        self.rx.cursor = row;
        self moveSelector();
        self selectItem();
    }
}

selectItem()
{
    if(self.rx.view.size == 0)
        return;

    item = self.rx.view[self.rx.cursor];
    self playLocalSound("uin_main_enter");

    if(item.kind == "folder")
    {
        self openFolder(item.name);
    }
    else if(item.kind == "app")
    {
        self.rx.state[item.key] = !self.rx.state[item.key];
        self thread [[item.func]](self.rx.state[item.key]);
        self updateStatusColumn();
    }
    else
    {
        self thread [[item.func]]();
    }
}

openFolder(name)
{
    if(self.rx.searching)
        self closeSearch();

    if(name == PROJECT_TITLE)
        self.rx.history = [];
    else if(name != self.rx.folder)
        self.rx.history[self.rx.history.size] = self.rx.folder;

    self.rx.folder = name;
    self renderFolder();
}

goBack()
{
    self playLocalSound("uin_main_exit");

    if(self.rx.searching)
    {
        self closeSearch();
        self renderFolder();
    }
    else if(self.rx.history.size > 0)
    {
        last = self.rx.history.size - 1;
        self.rx.folder = self.rx.history[last];
        self.rx.history[last] = undefined;
        self renderFolder();
    }
    else
    {
        self imperiumClose();
    }
}

//Moves the selection one row, scrolling and wrapping around the ends
moveSelection(dir)
{
    total = self.rx.activeList.size;
    if(total == 0)
        return;

    self playLocalSound("uin_main_nav");

    index = self.rx.scroll + self.rx.cursor + dir;
    if(index < 0)
        index = total - 1;
    else if(index >= total)
        index = 0;

    scroll = self.rx.scroll;
    if(index < scroll)
        scroll = index;
    else if(index >= scroll + MAX_ROWS)
        scroll = index - MAX_ROWS + 1;

    self.rx.cursor = index - scroll;

    if(scroll != self.rx.scroll)
    {
        self.rx.scroll = scroll;
        self renderList(self.rx.activeList, false);
    }
    else
    {
        self moveSelector();
    }
}

scrollList(dir)
{
    self.rx.scroll += dir;
    self playLocalSound("uin_main_nav");
    self renderList(self.rx.activeList, false);
}
