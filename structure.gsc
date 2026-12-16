// ============================================================
//  FILE SYSTEM (add your folders and files here)
// ============================================================

//addFolder(parent, name)             - a folder; names must be unique
//addToggle(parent, name, key, func)  - an on/off file; func receives true or false
//addAction(parent, name, func)       - a file that runs once when clicked
//addConfig(parent, name, func)       - a file that changes a menu setting
buildFileSystem()
{
    self addFolder(PROJECT_TITLE, "Examples");
    self addFolder(PROJECT_TITLE, "System");

    //Examples
    self addFolder("Examples", "Subfolder");
    self addToggle("Examples", "Toggle.exe", "example", ::exampleToggle);
    self addAction("Examples", "Action.bat", ::exampleAction);

    //Examples -> Subfolder
    self addAction("Subfolder", "Nested.bat", ::exampleAction);

    //System
    self addConfig("System", "Theme.cfg", ::cycleTheme);
    self addConfig("System", "SortMode.cfg", ::cycleSortMode);
    self addConfig("System", "Controls.cfg", ::cycleControlMode);
    self addAction("System", "RestartMap.bat", ::restartMap);
    self addAction("System", "CloseWindow.bat", ::imperiumClose);
}

addItem(parent, name, kind)
{
    if(!isDefined(self.rx.items[parent]))
        self.rx.items[parent] = [];

    item = spawnStruct();
    item.name = name;
    item.kind = kind;

    index = self.rx.items[parent].size;
    self.rx.items[parent][index] = item;
    return item;
}

addFolder(parent, name)
{
    self addItem(parent, name, "folder");
}

addToggle(parent, name, key, func)
{
    item = self addItem(parent, name, "app");
    item.key = key;
    item.func = func;
    self.rx.state[key] = false;
}

addAction(parent, name, func)
{
    item = self addItem(parent, name, "script");
    item.func = func;
}

addConfig(parent, name, func)
{
    item = self addItem(parent, name, "config");
    item.func = func;
}
