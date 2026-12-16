// ============================================================
//  INPUT
// ============================================================

inputLoop()
{
    self endon("disconnect");
    level endon("game_ended");

    for(;;)
    {
        wait 0.05;

        if(!self.rx.isOpen)
        {
            if(self adsButtonPressed() && self meleeButtonPressed() && !self isDowned())
            {
                self imperiumOpen();
                self waitForRelease();
            }
            continue;
        }

        if(self isDowned())
        {
            self imperiumClose();
        }
        else if(self.rx.ctrlMode == 0 && self attackButtonPressed())
        {
            self click();
            self waitForRelease();
        }
        else if(self meleeButtonPressed())
        {
            self goBack();
            self waitForRelease();
        }
        else if(!self.rx.searching)
        {
            if(self upPressed())
            {
                self moveSelection(-1);
                wait 0.14;
            }
            else if(self downPressed())
            {
                self moveSelection(1);
                wait 0.14;
            }
            else if(self useButtonPressed())
            {
                self selectItem();
                self waitForRelease();
            }
        }
    }
}

//D-Pad Up, or ADS in Classic mode
upPressed()
{
    return self actionSlotOneButtonPressed() || (self.rx.ctrlMode == 1 && self adsButtonPressed());
}

//D-Pad Down, or Fire in Classic mode
downPressed()
{
    return self actionSlotTwoButtonPressed() || (self.rx.ctrlMode == 1 && self attackButtonPressed());
}

// ============================================================
//  POINTER
// ============================================================

pointerLoop()
{
    self endon("disconnect");
    self endon("imperium_closed");
    level endon("game_ended");

    for(;;)
    {
        //Reapplied every tick in case the game resets them
        self enableInvulnerability();
        self setMoveSpeedScale(0);

        if(self.rx.ctrlMode == 0)
            self updatePointer();
        wait 0.05;
    }
}

//Turns view movement into pointer movement
updatePointer()
{
    angles = self getPlayerAngles();

    //The view was just recentred, so this tick's movement isn't real input
    if(self.rx.skipFrame)
    {
        self.rx.skipFrame = false;
        self.rx.lastAngles = angles;
        self.rx.velX = 0;
        self.rx.velY = 0;
        return;
    }

    moveX = angleClamp180(self.rx.lastAngles[1] - angles[1]) * CURSOR_SPEED;
    moveY = angleClamp180(angles[0] - self.rx.lastAngles[0]) * CURSOR_SPEED;
    self.rx.lastAngles = angles;

    self.rx.velX = smoothVelocity(self.rx.velX, moveX);
    self.rx.velY = smoothVelocity(self.rx.velY, moveY);

    bottom = WIN_H - 2;
    if(self.rx.searching)
        bottom = KEY_Y + (KEY_ROWS * KEY_H);

    self.rx.px = math::clamp(self.rx.px + self.rx.velX, 0, WIN_W - 2);
    self.rx.py = math::clamp(self.rx.py + self.rx.velY, 0, bottom);

    self edgeScroll();

    //Recentre before the view reaches its pitch limit
    driftX = angleClamp180(angles[1] - self.rx.home[1]);
    driftY = angleClamp180(angles[0] - self.rx.home[0]);
    if(abs(driftX) > 40 || abs(driftY) > 40)
    {
        self setPlayerAngles(self.rx.home);
        self.rx.skipFrame = true;
    }

    self drawPointer();
    self hover();
}

//Scrolls long lists while the pointer rests just above or below the rows
edgeScroll()
{
    maxScroll = self.rx.activeList.size - MAX_ROWS;
    if(self.rx.searching || maxScroll <= 0 || getTime() < self.rx.nextScrollTime)
        return;

    left = SIDE_W + 4;
    width = WIN_W - SIDE_W - 8;

    if(self.rx.scroll > 0 && self inBox(left, ROW_TOP - 8, width, 8))
        self scrollList(-1);
    else if(self.rx.scroll < maxScroll && self inBox(left, ROW_TOP + (MAX_ROWS * ROW_H), width, 10))
        self scrollList(1);
    else
        return;

    self.rx.nextScrollTime = getTime() + 140;
}

//Levels the view and makes it the pointer's new neutral position
recentreView()
{
    angles = self getPlayerAngles();
    self.rx.home = (math::clamp(angles[0], -45, 45), angles[1], 0);
    self setPlayerAngles(self.rx.home);

    self.rx.lastAngles = self.rx.home;
    self.rx.skipFrame = true;
    self.rx.velX = 0;
    self.rx.velY = 0;
}

createPointer()
{
    pointer = self createText(WIN_X + self.rx.px, WIN_Y + self.rx.py - 1, "o", self themeColor());
    if(!isDefined(pointer))
        return;

    pointer.alignX = "center";
    pointer.fontScale = CURSOR_SIZE;
    pointer.sort = 10;
    self.rx.hud["pointer"] = pointer;

    if(self.rx.ctrlMode == 1)
        self setPointerVisible(false);
}

drawPointer()
{
    pointer = self.rx.hud["pointer"];
    if(!isDefined(pointer) || (self.rx.velX == 0 && self.rx.velY == 0))
        return;

    //Gliding over two server ticks hides the 20Hz stepping
    pointer moveOverTime(0.1);
    pointer.x = WIN_X + self.rx.px;
    pointer.y = WIN_Y + self.rx.py - 1;
}

setPointerVisible(visible)
{
    pointer = self.rx.hud["pointer"];
    if(!isDefined(pointer))
        return;

    pointer.x = WIN_X + self.rx.px;
    pointer.y = WIN_Y + self.rx.py - 1;

    if(visible)
        pointer.alpha = 1;
    else
        pointer.alpha = 0;
}

clickPulse()
{
    self endon("disconnect");
    self endon("imperium_closed");
    self notify("imperium_click");
    self endon("imperium_click");

    pointer = self.rx.hud["pointer"];
    if(!isDefined(pointer))
        return;

    pointer changeFontScaleOverTime(0.06);
    pointer.fontScale = CURSOR_PRESSED;
    wait 0.07;
    pointer changeFontScaleOverTime(0.1);
    pointer.fontScale = CURSOR_SIZE;
}

//Highlights whatever is under the pointer
hover()
{
    row = self hoveredRow();
    if(row >= 0 && row != self.rx.cursor)
    {
        self.rx.cursor = row;
        self playLocalSound("uin_main_nav");
        self moveSelector();
    }

    glow = self.rx.keys["glow"];
    if(!isDefined(glow))
        return;

    key = self hoveredKey();
    if(key < 0)
    {
        glow.alpha = 0;
        return;
    }

    glow.x = WIN_X + KEY_X + ((key % KEY_COLS) * KEY_W) + 8;
    glow.y = WIN_Y + KEY_Y + (int(key / KEY_COLS) * KEY_H);
    glow.alpha = 1;
}

hoveredRow()
{
    for(i = 0; i < self.rx.view.size; i++)
    {
        if(self inBox(SIDE_W + 4, ROW_TOP + (i * ROW_H), WIN_W - SIDE_W - 8, ROW_H))
            return i;
    }
    return -1;
}

hoveredKey()
{
    if(!self.rx.searching || !self inBox(KEY_X, KEY_Y, KEY_W * KEY_COLS, KEY_H * KEY_ROWS))
        return -1;

    col = int((self.rx.px - KEY_X) / KEY_W);
    row = int((self.rx.py - KEY_Y) / KEY_H);
    return (row * KEY_COLS) + col;
}
