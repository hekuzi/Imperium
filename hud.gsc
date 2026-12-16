// ============================================================
//  WINDOW
// ============================================================

createWindow()
{
    dark = (0.098, 0.098, 0.098);
    bar = (0.125, 0.125, 0.125);
    tool = (0.172, 0.172, 0.172);
    box = (0.23, 0.23, 0.23);
    white = (1, 1, 1);

    //The body opens first, then everything else appears on top of it
    self.rx.hud["body"]     = self createRect(WIN_X, WIN_Y, WIN_W, WIN_H, dark, 0.98, 1);
    self playLocalSound("uin_main_enter");
    wait 0.18;

    self.rx.hud["title"]    = self createRect(WIN_X, WIN_Y, WIN_W, 20, bar, 1, 2);
    self.rx.hud["tab"]      = self createRect(WIN_X + 6, WIN_Y + 4, 100, 16, tool, 1, 3);
    self.rx.hud["tabIcon"]  = self createRect(WIN_X + 11, WIN_Y + 8, 10, 8, (1, 0.8, 0.3), 1, 4);
    self.rx.hud["nav"]      = self createRect(WIN_X, WIN_Y + 20, WIN_W, 36, tool, 1, 2);
    self.rx.hud["address"]  = self createRect(WIN_X + 56, WIN_Y + 23, WIN_W - 62, 14, box, 1, 3);
    self.rx.hud["search"]   = self createRect(WIN_X + WIN_W - 90, WIN_Y + 40, 84, 14, box, 1, 3);
    self.rx.hud["divider"]  = self createRect(WIN_X, WIN_Y + 56, WIN_W, 1, self themeColor(), 0.85, 3);
    self.rx.hud["sideLine"] = self createRect(WIN_X + SIDE_W, WIN_Y + 57, 1, 120, box, 1, 3);
    self.rx.hud["sidePick"] = self createRect(WIN_X + 4, WIN_Y + 155, SIDE_W - 8, 12, box, 1, 3);
    self.rx.hud["footer"]   = self createRect(WIN_X, WIN_Y + 177, WIN_W, 15, bar, 1, 2);
    self.rx.hud["selector"] = self createRect(WIN_X + SIDE_W + 4, WIN_Y + ROW_TOP, WIN_W - SIDE_W - 8, ROW_H, box, 1, 3);
    self.rx.hud["marker"]   = self createRect(WIN_X + SIDE_W + 4, WIN_Y + ROW_TOP + 2, 2, 8, self themeColor(), 1, 4);

    self createWindowButtons(bar);

    for(i = 0; i < MAX_ROWS; i++)
    {
        self.rx.icons[i] = self createRect(WIN_X + SIDE_W + 10, WIN_Y + ROW_TOP, 10, 7, white, 0, 4);
        self.rx.tabs[i]  = self createRect(WIN_X + SIDE_W + 10, WIN_Y + ROW_TOP, 5, 2, white, 0, 5);
    }
}

//Minimize, maximize and close icons, centred 25 units apart in the title bar
createWindowButtons(barColor)
{
    white = (0.9, 0.9, 0.9);

    self.rx.hud["minimize"] = self createRect(WIN_X + WIN_W - 67, WIN_Y + 10, 8, 1, white, 1, 4);

    //A box in the title bar's colour on top of a white one leaves a thin outline
    self.rx.hud["maximize"]     = self createRect(WIN_X + WIN_W - 42, WIN_Y + 6, 8, 8, white, 1, 4);
    self.rx.hud["maximizeFill"] = self createRect(WIN_X + WIN_W - 41, WIN_Y + 7, 6, 6, barColor, 1, 5);

    closeIcon = self createText(WIN_X + WIN_W - 13, WIN_Y + 10, "X", white);
    if(isDefined(closeIcon))
        closeIcon.alignX = "center";
    self.rx.hud["close"] = closeIcon;
}

createTextBlocks()
{
    white = (1, 1, 1);
    soft = (0.82, 0.82, 0.84);
    grey = (0.62, 0.62, 0.64);

    self addTextBlock("tabText", 25, 12, PROJECT_TITLE, white);
    self addTextBlock("arrows", 9, 30, "<    >    ^", grey);
    self addTextBlock("addressText", 61, 30, ROOT_PATH, white);
    self addTextBlock("commands", 9, 47, COMMANDS + "Search " + PROJECT_TITLE, grey);
    self addTextBlock("sideText", 9, 65, self sidebarText(), soft);
    self addTextBlock("names", SIDE_W + 25, 65, "Name", white);
    self addTextBlock("status", STATUS_X, 65, "Status", soft);
    self addTextBlock("types", TYPE_X, 65, "Type", grey);
}

addTextBlock(key, x, y, text, color)
{
    self.rx.hud[key] = self createText(WIN_X + x, WIN_Y + y, text, color);
    self.rx.hudText[key] = text;
}

// ============================================================
//  RENDERING
// ============================================================

renderFolder()
{
    self.rx.cursor = 0;
    self.rx.scroll = 0;

    self setHudText("addressText", self buildBreadcrumbs());
    self setHudText("tabText", self.rx.folder);
    self renderList(self getSortedItems(self.rx.folder), true);
}

renderList(items, animate)
{
    self.rx.activeList = items;
    self.rx.view = [];

    names = "Name";
    types = "Type";

    for(i = 0; i < MAX_ROWS; i++)
    {
        index = self.rx.scroll + i;
        if(index < items.size)
        {
            item = items[index];
            self.rx.view[i] = item;
            names += "\n" + item.name;
            types += "\n" + typeName(item.kind);
            self drawIcon(i, item.kind, animate);
        }
        else
        {
            setHudAlpha(self.rx.icons[i], 0);
            setHudAlpha(self.rx.tabs[i], 0);
        }
    }

    self setHudText("names", names);
    self setHudText("types", types);
    self updateStatusColumn();
    self updateStatusBar();
    self moveSelector();

    if(animate)
    {
        fadeIn(self.rx.hud["names"]);
        fadeIn(self.rx.hud["status"]);
        fadeIn(self.rx.hud["types"]);
    }
}

drawIcon(row, kind, animate)
{
    icon = self.rx.icons[row];
    tab = self.rx.tabs[row];
    if(!isDefined(icon) || !isDefined(tab))
        return;

    y = WIN_Y + ROW_TOP + (row * ROW_H);

    if(kind == "folder")
    {
        icon setShader("white", 10, 7);
        icon.y = y + 3;
        icon.color = (1, 0.8, 0.3);
        tab setShader("white", 5, 2);
        tab.y = y + 1;
        tab.color = (0.85, 0.62, 0.15);
    }
    else
    {
        icon setShader("white", 7, 9);
        icon.y = y + 2;
        icon.color = (0.88, 0.88, 0.9);
        tab setShader("white", 7, 2);
        tab.y = y + 2;

        if(kind == "app")
            tab.color = self themeColor();
        else if(kind == "script")
            tab.color = (0.35, 0.35, 0.38);
        else
            tab.color = (0.55, 0.4, 0.85);
    }

    if(animate)
    {
        fadeIn(icon);
        fadeIn(tab);
    }
    else
    {
        icon.alpha = 1;
        tab.alpha = 1;
    }
}

updateStatusColumn()
{
    status = "Status";

    foreach(item in self.rx.view)
    {
        status += "\n";

        if(self isRunning(item))
            status += GREEN + "Running^7";
        else if(item.kind == "app")
            status += "Off";
        else if(item.name == "Controls.cfg")
            status += self controlModeName();
        else
            status += " ";
    }

    self setHudText("status", status);
}

//The footer text shares the sidebar's element, so both are set together
updateStatusBar()
{
    total = self.rx.activeList.size;
    footer = total + " items";

    if(total > MAX_ROWS)
        footer += " (" + (self.rx.scroll + 1) + "-" + (self.rx.scroll + self.rx.view.size) + ")";

    if(self.rx.sortMode == 1)
        footer += "  |  Sort: A-Z";
    else if(self.rx.sortMode == 2)
        footer += "  |  Sort: Active";

    if(self.rx.ctrlMode == 1)
        footer += "  |  [ADS] Up [Fire] Down [Use] OK [Melee] Back";
    else
        footer += "  |  [Fire] Click  [Melee] Back";

    self setHudText("sideText", self sidebarText() + "\n\n" + footer);
}

sidebarText()
{
    user = self.name;
    if(user.size > MAX_NAME)
        user = getSubStr(user, 0, MAX_NAME);

    return "Home\nGallery\n\nDesktop\nDownloads\nDocuments\n\nThis PC\n   " + user;
}

buildBreadcrumbs()
{
    if(self.rx.folder == PROJECT_TITLE)
        return ROOT_PATH;

    //history[0] is the root folder, which ROOT_PATH already includes
    path = ROOT_PATH;
    for(i = 1; i < self.rx.history.size; i++)
        path += "\\" + self.rx.history[i];
    path += "\\" + self.rx.folder;

    if(path.size <= MAX_ADDR_CHARS)
        return path;

    //Too long: keep the end, cut at a folder boundary where possible
    tail = getSubStr(path, path.size - (MAX_ADDR_CHARS - 3), path.size);
    for(i = 0; i < tail.size; i++)
    {
        if(getSubStr(tail, i, i + 1) == "\\")
            return "..." + getSubStr(tail, i, tail.size);
    }
    return "..." + tail;
}

moveSelector()
{
    y = WIN_Y + ROW_TOP + (self.rx.cursor * ROW_H);

    selector = self.rx.hud["selector"];
    if(isDefined(selector))
    {
        selector.alpha = self.rx.view.size > 0;
        selector moveOverTime(0.1);
        selector.y = y;
    }

    marker = self.rx.hud["marker"];
    if(isDefined(marker))
    {
        marker moveOverTime(0.1);
        marker.y = y + 2;
    }
}

//Slowly fades the accent bar beside the selected row
pulseAccent()
{
    self endon("disconnect");
    self endon("imperium_closed");

    marker = self.rx.hud["marker"];
    while(isDefined(marker))
    {
        marker fadeOverTime(0.8);
        marker.alpha = 0.45 * (self.rx.view.size > 0);
        wait 0.8;

        marker fadeOverTime(0.8);
        marker.alpha = self.rx.view.size > 0;
        wait 0.8;
    }
}

// ============================================================
//  HUD HELPERS
// ============================================================

//Updates a text block, skipping text that is already showing
setHudText(key, text)
{
    elem = self.rx.hud[key];
    if(!isDefined(elem) || self.rx.hudText[key] == text)
        return;

    self.rx.hudText[key] = text;
    elem setText(self safeString(text));
}

createRect(x, y, width, height, color, alpha, sort)
{
    elem = self newHudElement();
    if(!isDefined(elem))
        return undefined;

    elem.elemType = "icon";
    elem.alignX = "left";
    elem.alignY = "top";
    elem.horzAlign = "center";
    elem.vertAlign = "middle";
    elem.x = x;
    elem.y = y;
    elem.color = color;
    elem.alpha = 0;
    elem.sort = sort;
    elem.hideWhenInMenu = true;
    elem setShader("white", width, 1);
    elem scaleOverTime(0.18, width, height);
    elem fadeOverTime(0.18);
    elem.alpha = alpha;
    return elem;
}

createText(x, y, text, color)
{
    elem = self newHudElement();
    if(!isDefined(elem))
        return undefined;

    elem.elemType = "font";
    elem.font = "default";
    elem.fontScale = 1;
    elem.alignX = "left";
    elem.alignY = "middle";
    elem.horzAlign = "center";
    elem.vertAlign = "middle";
    elem.x = x;
    elem.y = y;
    elem.sort = 6;
    elem.color = color;
    elem.hideWhenInMenu = true;
    elem setText(self safeString(text));
    elem.alpha = 0;
    elem fadeOverTime(0.2);
    elem.alpha = 1;
    return elem;
}

fadeIn(elem)
{
    if(!isDefined(elem))
        return;

    elem.alpha = 0;
    elem fadeOverTime(0.15);
    elem.alpha = 1;
}

setHudColor(elem, color)
{
    if(isDefined(elem))
        elem.color = color;
}

setHudAlpha(elem, alpha)
{
    if(isDefined(elem))
        elem.alpha = alpha;
}

destroyAll(elems)
{
    foreach(elem in elems)
    {
        if(isDefined(elem))
            elem destroy();
    }
}

//Every HUD element the menu owns is stored in one of these arrays
clearHudRefs()
{
    self.rx.hud = [];     //window pieces, text blocks and pointer
    self.rx.hudText = []; //current text of each text block
    self.rx.icons = [];   //row icons
    self.rx.tabs = [];    //coloured strip on each row icon
    self.rx.keys = [];    //on-screen keyboard
}

allElements()
{
    groups = [];
    groups[0] = self.rx.hud;
    groups[1] = self.rx.icons;
    groups[2] = self.rx.tabs;
    groups[3] = self.rx.keys;

    all = [];
    foreach(group in groups)
    {
        foreach(elem in group)
        {
            if(isDefined(elem))
                all[all.size] = elem;
        }
    }
    return all;
}
