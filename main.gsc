/*
*	 Infinity Loader :: When only the best will do
*
*	 Project : Imperium (Base)
*	 Author :
*	 Game : Call of Duty: Black Ops 3
*	 Description : Imperium - a File Explorer themed Zombies mod menu base
*	 Date : 12/15/2026
*
*	 Adding your own content:
*	   1. Register folders and files in structure.gsc
*	   2. Write the functions they run in features.gsc
*
*	 Files:
*	   main.gsc       - includes, settings and startup
*	   structure.gsc  - the folders and files shown in the menu
*	   features.gsc   - your own functions
*	   menu.gsc       - opening, closing, clicking and moving between folders
*	   controls.gsc   - button input and the pointer
*	   search.gsc     - the search box and on-screen keyboard
*	   settings.gsc   - theme, sort mode and control mode
*	   hud.gsc        - the window and everything drawn in it
*	   overflow.gsc   - keeps the menu inside BO3's HUD limits
*	   utilities.gsc  - small helper functions
*
*	 Keep every #include and #define in this file. The other files share them.
*
*/

#include scripts\shared\callbacks_shared;
#include scripts\shared\math_shared;

#namespace infinityloader;

//Preprocessor definition chaining
#define WELCOME_MSG = BASE_MSG + GREEN + PROJECT_TITLE;

//General (PROJECT_TITLE is also the name of the root folder)
#define GREEN = "^2";
#define BASE_MSG = "Infinity Loader | Project: ";
#define PROJECT_TITLE = "Imperium";
#define ROOT_PATH = "C:\\Program Files (x86)\\Steam\\steamapps\\common\\Call of Duty Black Ops III\\Imperium";
#define COMMANDS = "+ New     Cut     Copy     Paste     Rename     |     Sort     View                                                         ";
#define MAX_NAME = 16;
#define MAX_ADDR_CHARS = 74;
#define MAX_QUERY = 12;

//HUD limits (explained in overflow.gsc)
#define MAX_POOL = 28;
#define MAX_STRINGS = 1400;
#define SEARCH_STRINGS = 1100;
#define LIMIT_TEXT = "Restart match";

//Window layout (640x480 HUD space, measured from screen centre)
#define WIN_X = -200;
#define WIN_Y = -140;
#define WIN_W = 400;
#define WIN_H = 192;
#define SIDE_W = 80;
#define ROW_TOP = 71;
#define ROW_H = 12;
#define MAX_ROWS = 8;
#define STATUS_X = 240;
#define TYPE_X = 310;

//Pointer
#define CURSOR_SPEED = 4.2;
#define CURSOR_SIZE = 1.4;
#define CURSOR_PRESSED = 1.05;

//On-screen keyboard (measured from the window's top left)
#define KEY_X = 56;
#define KEY_Y = 202;
#define KEY_W = 48;
#define KEY_H = 12;
#define KEY_COLS = 6;
#define KEY_ROWS = 5;
#define KEY_DEL = 26;
#define KEY_CLEAR = 27;
#define KEY_DONE = 28;

// ============================================================
//  STARTUP
// ============================================================

//Infinity Loader starts the menu here. The callback is added directly, not through
//system::register, which does nothing if the game's own startup has already finished.
init()
{
    callback::on_spawned(::onPlayerSpawned);

    //Catch anyone who spawned before this ran, which can happen on a restart
    if(!isDefined(level.players))
        return;

    foreach(player in level.players)
    {
        if(isAlive(player))
            player thread onPlayerSpawned();
    }
}

onPlayerSpawned()
{
    self endon("disconnect");
    level endon("game_ended");

    //Only run on the first spawn of each match. This is stored on level because
    //level is always wiped by a restart.
    if(!isDefined(level.rxSpawned))
        level.rxSpawned = [];

    id = self getEntityNumber();
    if(isDefined(level.rxSpawned[id]))
        return;

    level.rxSpawned[id] = true;

    self freezeControls(false);
    self iprintlnbold(WELCOME_MSG);

    //Only the host gets the menu
    if(!self isHost())
        return;

    self iprintln("Press " + GREEN + "ADS + Melee^7 to open " + PROJECT_TITLE);

    self initMenu();
    self buildFileSystem();
    self thread inputLoop();
    self thread closeOnGameEnd();
}

//All menu state lives on self.rx
initMenu()
{
    if(!isDefined(level.rxStrings))
    {
        level.rxStrings = [];
        level.rxLimitShown = false;
    }

    self.rx = spawnStruct();

    //File system
    self.rx.items = [];      //folder name -> files inside it
    self.rx.state = [];      //toggle key  -> true / false

    //Settings
    self.rx.theme = 0;
    self.rx.sortMode = 0;    //0 = Default, 1 = A-Z, 2 = Active first
    self.rx.ctrlMode = 0;    //0 = Cursor, 1 = Classic

    //Navigation
    self.rx.isOpen = false;
    self.rx.searching = false;
    self.rx.folder = PROJECT_TITLE;
    self.rx.history = [];
    self.rx.cursor = 0;
    self.rx.scroll = 0;
    self.rx.activeList = []; //every item in the current list
    self.rx.view = [];       //the rows currently on screen

    self.rx.closing = [];    //HUD elements still fading out
    self clearHudRefs();
}
