// ============================================================
//  MENU SETTINGS
// ============================================================

themeColor()
{
    switch(self.rx.theme)
    {
        case 1:
            return (0.6, 0.35, 1);    //Violet
        case 2:
            return (1, 0.25, 0.3);    //Crimson
        case 3:
            return (0.2, 0.85, 0.5);  //Emerald
        default:
            return (0, 0.47, 0.84);   //Windows Blue
    }
}

cycleTheme()
{
    self.rx.theme = (self.rx.theme + 1) % 4;
    self playLocalSound("uin_main_nav");

    accent = self themeColor();
    setHudColor(self.rx.hud["marker"], accent);
    setHudColor(self.rx.hud["divider"], accent);
    setHudColor(self.rx.hud["pointer"], accent);
    setHudColor(self.rx.keys["glow"], accent);

    for(i = 0; i < self.rx.view.size; i++)
    {
        if(self.rx.view[i].kind == "app")
            setHudColor(self.rx.tabs[i], accent);
    }
}

cycleSortMode()
{
    self.rx.sortMode = (self.rx.sortMode + 1) % 3;
    self playLocalSound("uin_main_nav");

    if(self.rx.sortMode == 0)
        self iprintln("Sort: ^2Default");
    else if(self.rx.sortMode == 1)
        self iprintln("Sort: ^2Name (A-Z)");
    else
        self iprintln("Sort: ^2Active First");

    //Search results aren't sorted, so only the footer changes there
    if(self.rx.searching)
        self updateStatusBar();
    else
        self renderFolder();
}

controlModeName()
{
    if(self.rx.ctrlMode == 1)
        return "Classic";
    return "Cursor";
}

cycleControlMode()
{
    self.rx.ctrlMode = (self.rx.ctrlMode + 1) % 2;
    self playLocalSound("uin_main_nav");

    if(self.rx.ctrlMode == 1)
    {
        //The on-screen keyboard needs the pointer
        if(self.rx.searching)
        {
            self closeSearch();
            self renderFolder();
        }

        self setPointerVisible(false);
        self iprintln("Controls: ^2Classic (ADS/Fire, Use)");
    }
    else
    {
        self recentreView();
        self setPointerVisible(true);
        self iprintln("Controls: ^2Cursor");
    }

    self updateStatusColumn();
    self updateStatusBar();
}

//Reloads the whole map instead of fast restarting. Click twice to confirm.
restartMap()
{
    if(!isDefined(self.rx.restartUntil) || getTime() > self.rx.restartUntil)
    {
        self.rx.restartUntil = getTime() + 3000;
        self iprintln("Click again to ^1restart the map");
        return;
    }

    map(level.script);
}
