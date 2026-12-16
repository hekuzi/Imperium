// ============================================================
//  FEATURES (write your own functions here)
// ============================================================

//Toggle template: runs in its own thread and receives true or false.
//The notify/endon pair stops the old loop when the toggle is switched off.
exampleToggle(on)
{
    self notify("imperium_example");
    self endon("imperium_example");
    self endon("disconnect");

    while(on)
    {
        //Code to repeat while the toggle is running
        wait 0.25;
    }

    //Code to undo the effect when it is switched off
}

//Action template: runs once per click
exampleAction()
{
    self iprintln("Example: ^2Action ran");
}
