/// @desc The song, and the autotest
if (os_browser != browser_not_a_browser && (page_w != browser_width || page_h != browser_height))
{
    page_w = browser_width;
    page_h = browser_height;
    var _scale = min(page_w / DEMO_W, page_h / DEMO_H);
    window_set_size(floor(DEMO_W * _scale), floor(DEMO_H * _scale));
    window_center();
}
if (film != undefined) exit;
var _dt = min(delta_time / 1000000, 0.1);
if (!autotest)
{
    var _x = device_mouse_x_to_gui(0), _y = device_mouse_y_to_gui(0);
    if (!menu && (keyboard_check_pressed(ord("M")) || keyboard_check_pressed(vk_escape) || (device_mouse_check_button_pressed(0, mb_left) && _x < 160 && _y < 84)))
    {
        menu = true;            // the song stops; a page starts its own
        player.clean();
        player = undefined;
    }
    if (menu) exit;
    for (var _k = 0; _k < array_length(demo_songs()); _k++) if (keyboard_check_pressed(ord(string(_k + 1))) && _k != song) open_page(page, _k);
    if (keyboard_check_pressed(vk_tab)) { var _next = (page + 1) mod array_length(demo_pages()); open_page(_next, demo_pages()[_next].song); }
    player.step(_dt);
    exit;
}
if (finished) exit;
frames++;
if (frames < 20) exit; // let the window appear (browsers: the module start)
if (!global.bt.done) { bt_step(); exit; }
// the tests are over: the pages of the demo, silent, for pictures and a few checks
if (player == undefined) { player = new DemoPlayer(0, true); frames = 0; exit; }
player.step(_dt);
if (player.map <= 0 && player.error == "" && frames < 1800) exit;
if (frames < 420) exit; // 7 s: the first notes are in the lanes
if (frames == 420) { shot = "demo"; exit; }
if (frames < 430) exit;
if (!bt_pages(self, _dt)) exit;
var _t = global.bt;
var _result = _t.failed == 0 && _t.passed > 100 ? "PASS" : "FAIL";
var _text = "";
for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
_text += $"checks: {_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
show_debug_message($"GBT: checks: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
finished = true;
if (os_browser == browser_not_a_browser)
{
    var _f = file_text_open_write("gmbeat_autotest_log.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
    if (os_type != os_ios && os_type != os_android) game_end(); // phones: the scripts read the file and take a picture
}
