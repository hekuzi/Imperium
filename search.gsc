// ============================================================
//  SEARCH
// ============================================================

openSearch()
{
    if(self.rx.searching || self searchBlocked())
        return;

    self.rx.searching = true;
    self.rx.query = "";
    self playLocalSound("uin_main_enter");

    self createKeyboard();
    self runSearch();
}

//Callers render a folder afterwards to replace the search results
closeSearch()
{
    self.rx.searching = false;

    destroyAll(self.rx.keys);
    self.rx.keys = [];

    self.rx.py = math::clamp(self.rx.py, 0, WIN_H - 2);
    self setHudText("commands", COMMANDS + "Search " + PROJECT_TITLE);
}

createKeyboard()
{
    self.rx.keys["panel"] = self createRect(WIN_X, WIN_Y + WIN_H + 4, WIN_W, (KEY_H * KEY_ROWS) + 12, (0.125, 0.125, 0.125), 0.98, 1);
    self.rx.keys["glow"]  = self createRect(WIN_X + KEY_X + 8, WIN_Y + KEY_Y, KEY_W - 18, KEY_H, self themeColor(), 0, 3);

    //One text element per column keeps the HUD count low
    columns = [];
    columns[0] = "A\nG\nM\nS\nY";
    columns[1] = "B\nH\nN\nT\nZ";
    columns[2] = "C\nI\nO\nU\nDel";
    columns[3] = "D\nJ\nP\nV\nClear";
    columns[4] = "E\nK\nQ\nW\nDone";
    columns[5] = "F\nL\nR\nX";

    for(i = 0; i < columns.size; i++)
        self.rx.keys["column" + i] = self createText(WIN_X + KEY_X + (i * KEY_W) + 18, WIN_Y + KEY_Y + 6, columns[i], (1, 1, 1));
}

//Keys are numbered left to right, top to bottom: 0-25 are letters
pressKey(key)
{
    if(key > KEY_DONE)
        return;

    if(key == KEY_DONE)
    {
        self goBack();
        return;
    }

    self playLocalSound("uin_main_nav");
    length = self.rx.query.size;

    if(key == KEY_CLEAR)
    {
        if(length == 0)
            return;
        self.rx.query = "";
    }
    else if(key == KEY_DEL)
    {
        if(length == 0)
            return;
        self.rx.query = getSubStr(self.rx.query, 0, length - 1);
    }
    else
    {
        if(length >= MAX_QUERY || self searchBlocked())
            return;
        self.rx.query += getSubStr("ABCDEFGHIJKLMNOPQRSTUVWXYZ", key, key + 1);
    }

    self runSearch();
}

runSearch()
{
    everything = self collectItems(PROJECT_TITLE);
    query = toLower(self.rx.query);
    matches = [];

    foreach(item in everything)
    {
        if(query == "" || isSubStr(toLower(item.name), query))
            matches[matches.size] = item;
    }

    self.rx.cursor = 0;
    self.rx.scroll = 0;
    self setHudText("commands", COMMANDS + self.rx.query + "_");
    self setHudText("tabText", "Search");
    self renderList(matches, true);
}

//Returns everything in a folder, including the contents of its subfolders
collectItems(folder)
{
    list = [];
    if(!isDefined(self.rx.items[folder]))
        return list;

    foreach(item in self.rx.items[folder])
    {
        list[list.size] = item;

        if(item.kind == "folder")
        {
            children = self collectItems(item.name);
            foreach(child in children)
                list[list.size] = child;
        }
    }
    return list;
}
