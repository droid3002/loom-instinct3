//
// DoomView — Main view with color palette support for FR745
// Handles Instinct 2/3 Solar (176x176 B&W) and FR745 (240x240 color round)
//

using Toybox.Graphics as Gfx;
using Toybox.WatchUi as Ui;
using Toybox.Timer as Timer;
using Toybox.Lang as Lang;
using Toybox.System as Sys;

const HUD_H = 34;       // top reserve: view starts below status ring
const HUD_SAFE = 26;    // bottom reserve: HUD text strip
const TIMER_MS = 200;

// Menu states
const MENU_NONE = 0;
const MENU_MAIN = 1;    // Resume / Quit (plus Colors on FR745)
const MENU_COLORS = 2;  // Color palette selector

class DoomView extends Ui.View {
    var mEngine;
    var mTimer;
    var mMenuOpen = false;
    var mMenuState = MENU_NONE;
    var mMenuSel = 0;
    var mHitFlash = 0;
    var mW = 0;
    var mH = 0;
    var mIsRound = false;
    var mIsColor = false;
    var mFontS = null;
    var mFontB = null;
    var mColorNames = [];
    var mColorKeys = [];

    function initialize() {
        View.initialize();
        mEngine = new DoomEngine();
        mEngine.initialize();
        mTimer = new Timer.Timer();

        // Load fonts
        mFontS = Ui.loadResource(Rez.Fonts.DoomSmall);
        mFontB = Ui.loadResource(Rez.Fonts.DoomBig);

        // Build color palette list for menu
        mColorKeys = ColorSettings.getPaletteKeys();
        mColorNames = [];
        var i;
        for (i = 0; i < mColorKeys.size(); i++) {
            mColorNames.add(ColorSettings.getDisplayName(mColorKeys[i]));
        }

        // Apply saved palette
        var palette = ColorSettings.getPalette(null);
        mEngine.setPalette(palette);
    }

    function onShow() {
        mTimer.start(method(:onTimer), TIMER_MS, true);
    }

    function onHide() {
        mTimer.stop();
    }

    function onTimer() {
        if (mHitFlash > 0) { mHitFlash = mHitFlash - 1; }
        Ui.requestUpdate();
    }

    // ---- Input entry points (called by DoomDelegate) ----

    function isMenuOpen() { return mMenuOpen; }

    function menuKey(key) {
        if (mMenuState == MENU_COLORS) {
            return menuColorKey(key);
        }

        // B&W devices keep the original RESUME / QUIT menu. Color devices
        // additionally get COLORS; the drawn order and these indexes must match.
        var itemCount = mIsColor ? 3 : 2;
        if (key == Ui.KEY_UP) {
            mMenuSel = (mMenuSel + itemCount - 1) % itemCount;
        } else if (key == Ui.KEY_DOWN) {
            mMenuSel = (mMenuSel + 1) % itemCount;
        } else if (key == Ui.KEY_MENU || key == Ui.KEY_ESC) {
            mMenuOpen = false;
            mMenuState = MENU_NONE;
        } else if (key == Ui.KEY_ENTER || key == Ui.KEY_START) {
            if (mMenuSel == 0) {
                mMenuOpen = false;
                mMenuState = MENU_NONE;
            } else if (mMenuSel == 1) {
                quitGame();
            } else {
                openColorMenu();
            }
        }
        Ui.requestUpdate();
        return true;
    }

    function menuColorKey(key) {
        var n = mColorKeys.size();
        if (key == Ui.KEY_UP) { mMenuSel = (mMenuSel + n - 1) % n; }
        else if (key == Ui.KEY_DOWN) { mMenuSel = (mMenuSel + 1) % n; }
        else if (key == Ui.KEY_MENU || key == Ui.KEY_ESC) {
            mMenuState = MENU_MAIN;
            mMenuSel = 0;
        }
        else if (key == Ui.KEY_ENTER || key == Ui.KEY_START) {
            var keyName = mColorKeys[mMenuSel];
            ColorSettings.setCurrentPaletteName(keyName);
            var palette = ColorSettings.getPalette(keyName);
            mEngine.setPalette(palette);
            mMenuState = MENU_MAIN;
            mMenuSel = 0;
        }
        Ui.requestUpdate();
        return true;
    }

    function openMenu() {
        mMenuOpen = true;
        mMenuState = MENU_MAIN;
        mMenuSel = 0;
        Ui.requestUpdate();
    }

    function openColorMenu() {
        mMenuOpen = true;
        mMenuState = MENU_COLORS;
        // Set selection to current palette
        var cur = ColorSettings.getCurrentPaletteName();
        var idx = 0;
        var i;
        for (i = 0; i < mColorKeys.size(); i++) {
            if (mColorKeys[i].equals(cur)) { idx = i; break; }
        }
        mMenuSel = idx;
        Ui.requestUpdate();
    }

    function openDoor() {
        mEngine.toggleDoor();
        Ui.requestUpdate();
    }

    function keyAction(key) {
        if (key == Ui.KEY_UP) { mEngine.moveForward(); }
        else if (key == Ui.KEY_DOWN) {
            if (mEngine.getTurn() != :none) {
                if (mEngine.getTurn() == :left) { mEngine.turn(-10); }
                else { mEngine.turn(10); }
            } else { mEngine.moveBack(); }
        }
        else if (key == Ui.KEY_ESC) { mEngine.cycleTurn(); }
        else if (key == Ui.KEY_START || key == Ui.KEY_ENTER) {
            mEngine.fire();
            mHitFlash = 4;
        }
        else if (key == Ui.KEY_LIGHT) { mEngine.toggleDoor(); }
        else { return; }
        Ui.requestUpdate();
    }

    function quitGame() { Ui.popView(Ui.SLIDE_IMMEDIATE); }

    function drawTextS(dc, x, y, text) {
        if (mFontS != null) { dc.drawText(x, y, mFontS, text, Gfx.TEXT_JUSTIFY_LEFT); }
    }

    function drawTextC(dc, x, y, text) {
        if (mFontS != null) { dc.drawText(x, y, mFontS, text, Gfx.TEXT_JUSTIFY_CENTER); }
    }

    function drawTextB(dc, x, y, text) {
        if (mFontB != null) { dc.drawText(x, y, mFontB, text, Gfx.TEXT_JUSTIFY_LEFT); }
    }

    function drawHud(dc) {
        var p = mEngine.mPalette;
        if (p == null) { p = ColorSettings.getPalette(null); }
        dc.setColor(p[:hudText], p[:hudBg]);

        // Top: turn direction
        var turn = mEngine.getTurn();
        var turnText = "T:-";
        if (turn == :left) { turnText = "T:<"; }
        else if (turn == :right) { turnText = "T:>"; }
        drawTextC(dc, mW / 2, HUD_H - 4, turnText);

        // Bottom: HP and Ammo (safe zone above bezel)
        var stats = "HP:" + mEngine.getHealth() + "  AMMO:" + mEngine.getAmmo();
        drawTextC(dc, mW / 2, mH - HUD_SAFE, stats);
    }

    function drawMenu(dc) {
        var p = mEngine.mPalette;
        if (p == null) { p = ColorSettings.getPalette(null); }
        dc.setColor(p[:menuBg], p[:menuBg]);

        var mw, mh, mx, my;
        if (mIsRound) {
            // Round screen: center a circle-ish menu
            mw = (mW * 3) / 4;
            mh = (mH * 2) / 3;
        } else {
            mw = 118; mh = 76;
        }
        mx = Math.floor((mW - mw) / 2).toNumber();
        my = Math.floor((mH - mh) / 2).toNumber();

        dc.fillRectangle(mx, my, mw, mh);
        dc.setColor(p[:menuText], p[:menuBg]);

        if (mMenuState == MENU_COLORS) {
            drawTextC(dc, mx + mw / 2, my + 10, "COLOR PALETTE");
            var i;
            for (i = 0; i < mColorNames.size(); i++) {
                var item = mColorNames[i];
                if (i == mMenuSel) { item = "> " + item + " <"; }
                drawTextC(dc, mx + mw / 2, my + 30 + i * 14, item);
            }
            drawTextC(dc, mx + mw / 2, my + mh - 12, "BACK=Back ENTER=Select");
        } else {
            drawTextC(dc, mx + mw / 2, my + 10, "PAUSED");
            var items;
            if (mIsColor) {
                items = ["RESUME", "QUIT", "COLORS"];
            } else {
                items = ["RESUME", "QUIT"];
            }
            var i;
            for (i = 0; i < items.size(); i++) {
                var item = items[i];
                if (i == mMenuSel) { item = "> " + item + " <"; }
                drawTextC(dc, mx + mw / 2, my + 30 + i * 18, item);
            }
            drawTextC(dc, mx + mw / 2, my + mh - 12, "BACK=Resume ENTER=Select");
        }
    }

    function onUpdate(dc) {
        View.onUpdate(dc);
        // Detect device capabilities on first frame
        if (mW == 0) {
            mW = dc.getWidth();
            mH = dc.getHeight();
            mIsRound = (mW == mH && mW >= 240);  // FR745 is 240x240 round
            mIsColor = (mW > 176 || mH > 176);   // FR745 is 240x240 color
        }
        var viewH = mH - HUD_H - HUD_SAFE;

        // Clear entire screen with palette background
        var p = mEngine.mPalette;
        if (p == null) { p = ColorSettings.getPalette(null); }
        dc.setColor(p[:bg], p[:bg]);
        dc.clear();

        // Game world
        mEngine.render(dc, 0, HUD_H, mW, viewH);
        mEngine.renderSprites(dc, 0, HUD_H, mW, viewH);

        // Crosshair
        var cx = Math.floor(mW / 2).toNumber();
        var cy = Math.floor(HUD_H + viewH / 2).toNumber();
        dc.setColor(p[:crosshair], p[:bg]);
        dc.drawLine(cx - 4, cy, cx + 4, cy);
        dc.drawLine(cx, cy - 4, cx, cy + 4);

        // Hit flash
        if (mHitFlash > 0) {
            dc.setColor(p[:hitFlash], p[:hitFlash]);
            dc.fillRectangle(0, 0, mW, mH);
        }

        drawHud(dc);

        if (mMenuOpen) { drawMenu(dc); }
    }
}
