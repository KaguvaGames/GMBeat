/// @desc The demo, or the autotest's progress
if (film != undefined) film.draw();
else if (menu)
{
    var _got = demo_menu();
    if (_got >= 0) { open_page(_got, demo_pages()[_got].song); menu = false; }
}
else if (player != undefined)
{
    player.draw();
    // back to the menu, by touch too
    demo_box(24, 22, 126, 52, DEMO_PANEL, 0.85);
    road_text(87, 34, "Menu", DEMO_TEXT, 0.9, fa_center);
}
else
{
    demo_box(0, 0, DEMO_W, DEMO_H, DEMO_BACK);
    demo_text(40, 24, "GMBeat autotest", DEMO_HOT, 2);
    var _t = global.bt, _n = array_length(_t.lines);
    for (var _i = max(0, _n - 24); _i < _n; _i++) demo_text(40, 80 + (_i - max(0, _n - 24)) * 25, _t.lines[_i], string_pos("FAIL", _t.lines[_i]) > 0 ? DEMO_BAD : DEMO_TEXT, 1);
    demo_text(40, DEMO_H - 40, $"{_t.passed} passed, {_t.failed} failed", _t.failed == 0 ? DEMO_GOOD : DEMO_BAD, 1.5);
}

// the autotest's picture of the demo: a file beside the log (desktop and phones), and a line the browser script waits for
if (shot != "")
{
    if (os_browser == browser_not_a_browser) screen_save($"gmbeat_autotest_{shot}.png");
    show_debug_message($"GBT: shot {shot} ");
    shot = "";
}
