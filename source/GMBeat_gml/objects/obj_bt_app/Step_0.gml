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
    for (var _k = 0; _k < 3; _k++) if (keyboard_check_pressed(ord(string(_k + 1))) && _k != song)
    {
        player.clean();
        song = _k;
        player = new DemoPlayer(song, false);
    }
    player.step(_dt);
    exit;
}
if (finished) { if (player != undefined) player.step(_dt); exit; }
frames++;
if (frames < 20) exit; // let the window appear (browsers: the module start)
if (!global.bt.done) { bt_step(); exit; }
// the tests are over: the demo, silent, for a picture
if (player == undefined) { player = new DemoPlayer(0, true); frames = 0; exit; }
player.step(_dt);
if (player.map <= 0 && frames < 1800) exit;
if (frames < 420) exit; // 7 s: the first notes are in the lanes
if (frames == 420 || player.map <= 0) shot = "demo";
if (frames == 450) player.show_road = true;
if (frames == 560) shot = "road";
if (frames < (os_browser == browser_not_a_browser ? 565 : 650)) exit;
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
