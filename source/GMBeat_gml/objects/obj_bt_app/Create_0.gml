/// The demo's controller: one song at a time, and the autotest
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);
draw_set_circle_precision(48);
page_w = 0;
page_h = 0;

// Unattended run: GMBEAT_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. The tests, a picture of the demo, the
// log file, and the game ends. It is silent: nothing plays out loud
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMBEAT_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
if (autotest) audio_master_gain(0);
// the film: GMBEAT_SHOW=<take>, see scr_bt_film
var _film = os_browser == browser_not_a_browser ? environment_get_variable("GMBEAT_SHOW") : "";
film = undefined;
/// Another page, or the same page with another song
open_page = function(_page, _song)
{
    if (player != undefined) player.clean();
    page = _page;
    song = _song;
    player = new DemoPlayer(song, false, false, demo_pages()[page].id);
};
page = 0;                       // the demo starts on its first page
menu = false;
song = demo_pages()[page].song;
player = undefined;
if (_film != "") { audio_master_gain(0); film = new BeatFilm(_film); }
else if (!autotest) player = new DemoPlayer(song, false, false, demo_pages()[page].id);
frames = 0;
shot = "";
finished = false;

if (autotest)
{
    bt_start();
    exception_unhandled_handler(function(_e)
    {
        show_debug_message($"GBT: exception {_e.longMessage}");
        if (os_browser == browser_not_a_browser)
        {
            var _f = file_text_open_write("gmbeat_autotest_log.txt");
            if (variable_global_exists("bt")) for (var _i = 0; _i < array_length(global.bt.lines); _i++) file_text_write_string(_f, global.bt.lines[_i] + "\n");
            file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
            file_text_close(_f);
        }
        return 1;
    });
}
