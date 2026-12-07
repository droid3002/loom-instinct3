//
// ColorSettings — Persistent color palette selection for Loom
// Compatible with API level 3.0+ (FR745 support)
//

using Toybox.Application as App;
using Toybox.Lang as Lang;

class ColorSettings {
    static const PALETTE_DEFAULT  = "classic";
    static const PALETTE_DOOM     = "doom";
    static const PALETTE_HELL     = "hell";
    static const PALETTE_MATRIX   = "matrix";
    static const PALETTE_COLD     = "cold";
    static const PALETTE_SUNSET   = "sunset";
    static const PALETTE_AMBER    = "amber";
    static const PALETTE_RGB      = "rgb";

    static const STORAGE_KEY = "LoomColorPalette";

    // Build palettes using compatible dictionary syntax
    static function getPalettes() {
        var p = {};
        var classic = {};
        classic["bg"] = 0xFFFFFF; classic["wallNear"] = 0x000000; classic["wallMid"] = 0x555555;
        classic["wallFar"] = 0xAAAAAA; classic["floor"] = 0x888888; classic["ceiling"] = 0xCCCCCC;
        classic["enemyBody"] = 0x000000; classic["enemyEyes"] = 0xFFFFFF; classic["enemyFade"] = 0x888888;
        classic["hudText"] = 0x000000; classic["hudBg"] = 0xFFFFFF; classic["crosshair"] = 0x000000;
        classic["hitFlash"] = 0x000000; classic["menuBg"] = 0x000000; classic["menuText"] = 0xFFFFFF;
        classic["menuSel"] = 0x888888;
        p["classic"] = classic;

        var doom = {};
        doom["bg"] = 0x1A1A1A; doom["wallNear"] = 0x8B4513; doom["wallMid"] = 0x6B3A13;
        doom["wallFar"] = 0x4A2A10; doom["floor"] = 0x3A3A2A; doom["ceiling"] = 0x2A2A2A;
        doom["enemyBody"] = 0x550000; doom["enemyEyes"] = 0xFFFF00; doom["enemyFade"] = 0xAA0000;
        doom["hudText"] = 0xFFD700; doom["hudBg"] = 0x1A1A1A; doom["crosshair"] = 0xFFD700;
        doom["hitFlash"] = 0xFF0000; doom["menuBg"] = 0x1A1A1A; doom["menuText"] = 0xFFD700;
        doom["menuSel"] = 0x550000;
        p["doom"] = doom;

        var hell = {};
        hell["bg"] = 0x330000; hell["wallNear"] = 0xAA0000; hell["wallMid"] = 0x880000;
        hell["wallFar"] = 0x550000; hell["floor"] = 0x440000; hell["ceiling"] = 0x220000;
        hell["enemyBody"] = 0x000000; hell["enemyEyes"] = 0xFF4400; hell["enemyFade"] = 0xFF8800;
        hell["hudText"] = 0xFF4400; hell["hudBg"] = 0x330000; hell["crosshair"] = 0xFF4400;
        hell["hitFlash"] = 0xFF0000; hell["menuBg"] = 0x220000; hell["menuText"] = 0xFF4400;
        hell["menuSel"] = 0xFF8800;
        p["hell"] = hell;

        var matrix = {};
        matrix["bg"] = 0x001100; matrix["wallNear"] = 0x00FF00; matrix["wallMid"] = 0x00AA00;
        matrix["wallFar"] = 0x005500; matrix["floor"] = 0x003300; matrix["ceiling"] = 0x002200;
        matrix["enemyBody"] = 0x004400; matrix["enemyEyes"] = 0x00FF00; matrix["enemyFade"] = 0x008800;
        matrix["hudText"] = 0x00FF00; matrix["hudBg"] = 0x001100; matrix["crosshair"] = 0x00FF00;
        matrix["hitFlash"] = 0x00FF00; matrix["menuBg"] = 0x000000; matrix["menuText"] = 0x00FF00;
        matrix["menuSel"] = 0x008800;
        p["matrix"] = matrix;

        var cold = {};
        cold["bg"] = 0x000033; cold["wallNear"] = 0x0088FF; cold["wallMid"] = 0x0066CC;
        cold["wallFar"] = 0x004488; cold["floor"] = 0x002244; cold["ceiling"] = 0x001133;
        cold["enemyBody"] = 0x000044; cold["enemyEyes"] = 0x00FFFF; cold["enemyFade"] = 0x00AAFF;
        cold["hudText"] = 0x00FFFF; cold["hudBg"] = 0x000033; cold["crosshair"] = 0x00FFFF;
        cold["hitFlash"] = 0x0088FF; cold["menuBg"] = 0x000022; cold["menuText"] = 0x00FFFF;
        cold["menuSel"] = 0x0066CC;
        p["cold"] = cold;

        var sunset = {};
        sunset["bg"] = 0x331122; sunset["wallNear"] = 0xFF6600; sunset["wallMid"] = 0xCC4400;
        sunset["wallFar"] = 0x992200; sunset["floor"] = 0x661122; sunset["ceiling"] = 0x441133;
        sunset["enemyBody"] = 0x220033; sunset["enemyEyes"] = 0xFF8800; sunset["enemyFade"] = 0xFF4444;
        sunset["hudText"] = 0xFF8800; sunset["hudBg"] = 0x331122; sunset["crosshair"] = 0xFF8800;
        sunset["hitFlash"] = 0xFF4444; sunset["menuBg"] = 0x220033; sunset["menuText"] = 0xFF8800;
        sunset["menuSel"] = 0xFF4444;
        p["sunset"] = sunset;

        var amber = {};
        amber["bg"] = 0x221100; amber["wallNear"] = 0xFFBF00; amber["wallMid"] = 0xCC9900;
        amber["wallFar"] = 0x996600; amber["floor"] = 0x664400; amber["ceiling"] = 0x443300;
        amber["enemyBody"] = 0x332200; amber["enemyEyes"] = 0xFFFF00; amber["enemyFade"] = 0xFFCC00;
        amber["hudText"] = 0xFFBF00; amber["hudBg"] = 0x221100; amber["crosshair"] = 0xFFBF00;
        amber["hitFlash"] = 0xFFFF00; amber["menuBg"] = 0x111100; amber["menuText"] = 0xFFBF00;
        amber["menuSel"] = 0xCC9900;
        p["amber"] = amber;

        var rgb = {};
        rgb["bg"] = 0x000000; rgb["wallNear"] = 0xFF0000; rgb["wallMid"] = 0x00FF00;
        rgb["wallFar"] = 0x0000FF; rgb["floor"] = 0xFFFF00; rgb["ceiling"] = 0xFF00FF;
        rgb["enemyBody"] = 0x00FFFF; rgb["enemyEyes"] = 0xFFFFFF; rgb["enemyFade"] = 0x888888;
        rgb["hudText"] = 0xFFFFFF; rgb["hudBg"] = 0x000000; rgb["crosshair"] = 0xFFFFFF;
        rgb["hitFlash"] = 0xFFFFFF; rgb["menuBg"] = 0x000000; rgb["menuText"] = 0xFFFFFF;
        rgb["menuSel"] = 0x888888;
        p["rgb"] = rgb;

        return p;
    }

    static function getCurrentPaletteName() {
        var storage = App.Storage;
        var name = storage.getValue(STORAGE_KEY);
        if (name == null) { name = PALETTE_DEFAULT; }
        return name;
    }

    static function setCurrentPaletteName(name) {
        var palettes = getPalettes();
        var keys = palettes.keys();
        var i;
        for (i = 0; i < keys.size(); i++) {
            if (keys[i] == name) {
                var storage = App.Storage;
                storage.setValue(STORAGE_KEY, name);
                return true;
            }
        }
        return false;
    }

    static function getPalette(name) {
        if (name == null) { name = getCurrentPaletteName(); }
        var palettes = getPalettes();
        var p = palettes[name];
        if (p == null) { p = palettes[PALETTE_DEFAULT]; }
        return p;
    }

    static function getPaletteKeys() {
        return [PALETTE_DEFAULT, PALETTE_DOOM, PALETTE_HELL, PALETTE_MATRIX,
                PALETTE_COLD, PALETTE_SUNSET, PALETTE_AMBER, PALETTE_RGB];
    }

    static function getDisplayName(key) {
        var names = {};
        names["classic"] = "Classic B&W";
        names["doom"] = "Doom Brown";
        names["hell"] = "Hell Red";
        names["matrix"] = "Matrix Green";
        names["cold"] = "Cold Blue";
        names["sunset"] = "Sunset";
        names["amber"] = "Amber Mono";
        names["rgb"] = "RGB Test";
        var n = names[key];
        return n ? n : key;
    }
}
