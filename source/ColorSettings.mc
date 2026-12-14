//
// ColorSettings — persistent color palette selection for Loom.
// Compatible with the FR745, Instinct 2 and Instinct 3 Solar APIs.
//

using Toybox.Application as App;

class ColorSettings {
    static const PALETTE_DEFAULT = "classic";
    static const PALETTE_DOOM    = "doom";
    static const PALETTE_HELL    = "hell";
    static const PALETTE_MATRIX  = "matrix";
    static const PALETTE_COLD    = "cold";
    static const PALETTE_SUNSET  = "sunset";
    static const PALETTE_AMBER   = "amber";
    static const PALETTE_RGB     = "rgb";

    static const STORAGE_KEY = "LoomColorPalette";

    // The renderer reads symbol keys (:bg, :wallNear, ...). Keep those keys
    // consistent with DoomEngine/DoomView; string keys return null at runtime.
    static function makePalette(c) {
        return {
            :bg => c[0],
            :wallNear => c[1],
            :wallMid => c[2],
            :wallFar => c[3],
            :floor => c[4],
            :ceiling => c[5],
            :enemyBody => c[6],
            :enemyEyes => c[7],
            :enemyFade => c[8],
            :hudText => c[9],
            :hudBg => c[10],
            :crosshair => c[11],
            :hitFlash => c[12],
            :menuBg => c[13],
            :menuText => c[14],
            :menuSel => c[15]
        };
    }

    // Build only the selected palette. Constructing all eight at once needlessly
    // pressures the Instinct 2's 98 KB watch-app memory limit.
    static function getPalette(name) {
        if (name == null) { name = getCurrentPaletteName(); }

        if (name.equals(PALETTE_DOOM)) {
            return makePalette([
                0x000000, 0xAA5500, 0x555500, 0x555555, 0x555500, 0x000000,
                0x550000, 0xFFFF00, 0xAA0000, 0xFFAA00, 0x000000, 0xFFAA00,
                0xFF0000, 0x000000, 0xFFAA00, 0x550000]);
        }
        if (name.equals(PALETTE_HELL)) {
            return makePalette([
                0x550000, 0xAA0000, 0xAA5500, 0x550000, 0x550000, 0x000000,
                0x000000, 0xFF5500, 0xFFAA00, 0xFF5500, 0x550000, 0xFF5500,
                0xFF0000, 0x000000, 0xFF5500, 0xFFAA00]);
        }
        if (name.equals(PALETTE_MATRIX)) {
            return makePalette([
                0x000000, 0x00FF00, 0x00AA00, 0x005500, 0x005500, 0x000000,
                0x005500, 0x00FF00, 0x00AA00, 0x00FF00, 0x000000, 0x00FF00,
                0x00FF00, 0x000000, 0x00FF00, 0x00AA00]);
        }
        if (name.equals(PALETTE_COLD)) {
            return makePalette([
                0x000055, 0x00AAFF, 0x0055AA, 0x000055, 0x000055, 0x000000,
                0x000055, 0x00FFFF, 0x00AAFF, 0x00FFFF, 0x000055, 0x00FFFF,
                0x00AAFF, 0x000000, 0x00FFFF, 0x0055AA]);
        }
        if (name.equals(PALETTE_SUNSET)) {
            return makePalette([
                0x550055, 0xFF5500, 0xAA5500, 0xAA0000, 0x550000, 0x550055,
                0x550055, 0xFFAA00, 0xFF5555, 0xFFAA00, 0x550055, 0xFFAA00,
                0xFF5555, 0x550055, 0xFFAA00, 0xFF5555]);
        }
        if (name.equals(PALETTE_AMBER)) {
            return makePalette([
                0x000000, 0xFFAA00, 0xAAAA00, 0x555500, 0x555500, 0x000000,
                0x555500, 0xFFFF00, 0xFFAA00, 0xFFAA00, 0x000000, 0xFFAA00,
                0xFFFF00, 0x000000, 0xFFAA00, 0xAAAA00]);
        }
        if (name.equals(PALETTE_RGB)) {
            return makePalette([
                0x000000, 0xFF0000, 0x00FF00, 0x0000FF, 0xFFFF00, 0xFF00FF,
                0x00FFFF, 0xFFFFFF, 0xAAAAAA, 0xFFFFFF, 0x000000, 0xFFFFFF,
                0xFFFFFF, 0x000000, 0xFFFFFF, 0xAAAAAA]);
        }

        // Strictly black and white: valid on Instinct 2/3 as well as FR745.
        // Mid/far wall shading still comes from the renderer's dither patterns.
        return makePalette([
            0xFFFFFF, 0x000000, 0x000000, 0x000000, 0xFFFFFF, 0xFFFFFF,
            0x000000, 0xFFFFFF, 0xFFFFFF, 0x000000, 0xFFFFFF, 0x000000,
            0x000000, 0x000000, 0xFFFFFF, 0xAAAAAA]);
    }

    static function getCurrentPaletteName() {
        var name = App.Storage.getValue(STORAGE_KEY);
        if (name == null) { return PALETTE_DEFAULT; }
        return name;
    }

    static function setCurrentPaletteName(name) {
        var keys = getPaletteKeys();
        for (var i = 0; i < keys.size(); i++) {
            if (keys[i].equals(name)) {
                App.Storage.setValue(STORAGE_KEY, name);
                return true;
            }
        }
        return false;
    }

    static function getPaletteKeys() {
        return [PALETTE_DEFAULT, PALETTE_DOOM, PALETTE_HELL, PALETTE_MATRIX,
                PALETTE_COLD, PALETTE_SUNSET, PALETTE_AMBER, PALETTE_RGB];
    }

    static function getDisplayName(key) {
        if (key.equals(PALETTE_DOOM)) { return "Doom Brown"; }
        if (key.equals(PALETTE_HELL)) { return "Hell Red"; }
        if (key.equals(PALETTE_MATRIX)) { return "Matrix Green"; }
        if (key.equals(PALETTE_COLD)) { return "Cold Blue"; }
        if (key.equals(PALETTE_SUNSET)) { return "Sunset"; }
        if (key.equals(PALETTE_AMBER)) { return "Amber Mono"; }
        if (key.equals(PALETTE_RGB)) { return "RGB Test"; }
        return "Classic B&W";
    }
}
