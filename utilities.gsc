// ============================================================
//  GENERAL
// ============================================================

waitForRelease()
{
    while(self attackButtonPressed() || self meleeButtonPressed() || self useButtonPressed() || self adsButtonPressed())
        wait 0.05;
}

isDowned()
{
    return isDefined(self.laststand) && self.laststand;
}

isRunning(item)
{
    return item.kind == "app" && self.rx.state[item.key];
}

typeName(kind)
{
    if(kind == "folder")
        return "File folder";
    if(kind == "app")
        return "Application";
    if(kind == "script")
        return "Batch file";
    return "CFG file";
}

//Blends new movement into the current velocity, ignoring tiny jitters
smoothVelocity(velocity, movement)
{
    if(abs(movement) < 0.12)
        movement = 0;

    velocity = (velocity * 0.48) + (movement * 0.52);

    if(abs(velocity) < 0.04)
        return 0;
    return velocity;
}

//Is the pointer inside this box? (measured from the window's top left)
inBox(left, top, width, height)
{
    return self.rx.px >= left && self.rx.px < left + width && self.rx.py >= top && self.rx.py < top + height;
}

// ============================================================
//  SORTING
// ============================================================

getSortedItems(folder)
{
    sorted = [];
    if(!isDefined(self.rx.items[folder]))
        return sorted;

    foreach(item in self.rx.items[folder])
        sorted[sorted.size] = item;

    if(self.rx.sortMode == 0)
        return sorted;

    for(i = 0; i < sorted.size - 1; i++)
    {
        for(j = 0; j < sorted.size - i - 1; j++)
        {
            first = sorted[j];
            second = sorted[j + 1];

            if(self shouldSwap(first, second))
            {
                sorted[j] = second;
                sorted[j + 1] = first;
            }
        }
    }
    return sorted;
}

shouldSwap(first, second)
{
    //Active first
    if(self.rx.sortMode == 2)
        return !self isRunning(first) && self isRunning(second);

    //A-Z, with folders above files
    if(first.kind != "folder" && second.kind == "folder")
        return true;
    if(first.kind == "folder" && second.kind != "folder")
        return false;
    return comesAfter(toLower(first.name), toLower(second.name));
}

//GSC's > operator is for numbers, so names are compared one character at a time
comesAfter(a, b)
{
    for(i = 0; i < a.size && i < b.size; i++)
    {
        orderA = charOrder(getSubStr(a, i, i + 1));
        orderB = charOrder(getSubStr(b, i, i + 1));

        if(orderA != orderB)
            return orderA > orderB;
    }
    return a.size > b.size;
}

charOrder(character)
{
    order = " ._-0123456789abcdefghijklmnopqrstuvwxyz";

    for(i = 0; i < order.size; i++)
    {
        if(getSubStr(order, i, i + 1) == character)
            return i;
    }
    return order.size;
}
