"""Writes the demo's .yy files and GMBeat.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMBeat_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_bt_app')
write(os.path.join(d, 'obj_bt_app.yy'), object_yy('obj_bt_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_bt_demo", "scr_bt_road", "scr_bt_scenes", "scr_bt_film", "scr_bt_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_bt_demo', 'rm_bt_demo.yy'), room_yy('rm_bt_demo', ['obj_bt_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMBeat", "extensions/GMBeat/GMBeat.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMBeat_API", "GMBeat_Tools"] + SCRIPTS]
res += [("obj_bt_app", "objects/obj_bt_app/obj_bt_app.yy"), ("rm_bt_demo", "rooms/rm_bt_demo/rm_bt_demo.yy")]
res += [(f, f"fonts/{f}/{f}.yy") for f in ["fnt_bt", "fnt_bt_big"]]  # tools/make_fonts.py
res += [(s, f"shaders/{s}/{s}.yy") for s in ["shd_bt_road", "shd_bt_bounce", "shd_bt_march", "shd_bt_dance"]]
files = [("", "ofl-notosans.txt")] + [(f, n) for f in ["gmbeat_songs", "gmbeat_test"] for n in sorted(os.listdir(os.path.join(G, 'datafiles', f)))]
write(os.path.join(G, 'GMBeat.yyp'), project_yy('GMBeat', res, ['rm_bt_demo'], files))
t = open(os.path.join(G, 'GMBeat.yyp'), encoding='utf-8').read()
write(os.path.join(G, 'GMBeat.yyp'), t.replace('"datafiles/"', '"datafiles"'))
print('ok', len(res), 'resources')
