var middle = false;       // checkbox "mfnf" (Official mobile arrow)
var mUp = false;          // checkbox "mscrollup" (middlescroll atas)
var mDown = false;        // checkbox "mscrolldown" (middlescroll bawah)
var debugOption = false;  // tampilkan hasil pembacaan checkbox (matikan kalau sudah beres)
var dbg = "";

// true = strum lawan disembunyikan saat middlescroll
var hideCpu = true;

// baca checkbox dari beberapa lokasi, true kalau salah satu true
function readOption(id:String):Bool {
    var res = false;
    var getters = [
        function() { return Reflect.field(Options.customOptions, id); },
        function() { return Options.customOptions.get(id); },
        function() { return Reflect.getProperty(Options, id); },
        function() { return Reflect.field(FlxG.save.data.customOptions, id); },
        function() { return Reflect.field(FlxG.save.data, id); }
    ];
    var n = 0;
    for (g in getters) {
        var v = null;
        try { v = g(); } catch (e:Dynamic) { v = "ERR"; }
        dbg += id + " #" + n + " = " + Std.string(v) + "\n";
        if (v == true) res = true;
        n++;
    }
    return res;
}

// Lagu yang mengatur note-nya sendiri lewat script lagu (script ini dilewati total)
var skipSongs = ["rempalago"];

function isSkipSong():Bool {
    var names = [];
    try { names.push(Std.string(PlayState.SONG.meta.name)); } catch (e:Dynamic) {}
    try { names.push(Std.string(PlayState.SONG.meta.displayName)); } catch (e:Dynamic) {}

    for (n in names) {
        var low = n.toLowerCase();
        for (s in skipSongs)
            if (low.indexOf(s) != -1) return true;
    }
    return false;
}

var big = 1.25;           // ukuran note (zoom kamera) untuk Official mobile arrow
var liftUp = 40;          // naikkan strum dari tepi bawah (px) untuk Official mobile arrow
var showZones = true;     // false = zona tidak digambar (sentuhan tetap jalan)
var showTouchDot = false; // titik putih di posisi jari, untuk kalibrasi

// true = note selalu digambar paling depan
var forceFront = true;

// true = posisi strum pemain dikunci, walaupun script lain mencoba menggerakkannya
var lockStrum = true;
// true = angle strum ikut dikunci
var lockAngle = true;
var locked = [];
var camY = 0;

// ============================================================
// AREA SENTUH (satuan piksel game, lebar game = 1280)
//   NEGATIF = geser ke KIRI / naik, POSITIF = geser ke KANAN / turun
// ============================================================
var touchHeightFrac = 0.6; // tinggi area sentuh dari bawah layar (0.6 = 60% layar)
var touchTopMove   = 0;
var touchWidthAdd  = 0;
var touchOffsetX   = 0;
var touchOffsetY   = 0;

// 1 = screenX/screenY, 2 = getScreenPosition(camHUD), 3 = getWorldPosition(camHUD)
var touchMode   = 3;
var touchScaleX = 1;
var touchScaleY = 1;

var touchMoveLeft  = 0;
var touchMoveDown  = 0;
var touchMoveUp    = 0;
var touchMoveRight = 0;

var touchMove = [];
var camStrum;
var pl;
var useTouch = false;
var touchHeld = [false, false, false, false];
var touchPrev = [false, false, false, false];
var zx = [];
var edgeL = [];
var edgeR = [];
var zones = [];
var dots = [];
var touchTop = 0;
var zoneColors = [0xC24B99, 0x00FFFF, 0x12FA05, 0xF9393F];

var hideTimer = 0;

// mode middlescroll atas/bawah (kamera note sendiri, tanpa ubah hitbox/HUD)
var msCam = null;
var msActive = false;

function hideEngineHitbox() {
    try {
        for (h in mobileManager.hitboxes) {
            h.visible = false;
            h.alpha = 0;
        }
    } catch (e:Dynamic) {}
}

// Pindahkan kamera note ke urutan paling atas.
function keepFront() {
    if (camStrum == null) return;
    try {
        var list = FlxG.cameras.list;
        if (list[list.length - 1] == camStrum) return;
        FlxG.cameras.remove(camStrum, false);
        FlxG.cameras.add(camStrum, false);
    } catch (e:Dynamic) {}
}

// Kembalikan semua yang dijaga ke nilai yang disimpan di postCreate
function enforce() {
    if (!middle || !lockStrum || camStrum == null || pl == null) return;

    for (d in locked) {
        d.s.x = d.x;
        d.s.y = d.y;
        if (lockAngle) d.s.angle = d.a;
    }

    pl.cameras = [camStrum];
    camStrum.zoom = big;
    camStrum.y = camY;
    strumLines.members[0].visible = false;
}

// MIDDLESCROLL ATAS / BAWAH: strum pemain ke tengah, arah ditentukan kamera note
function setupMiddlescroll(down:Bool) {
    var line = strumLines.members[1];
    var first = line.members[0];
    var last = line.members[line.members.length - 1];
    var shift = (FlxG.width / 2) - ((first.x + last.x + last.width) / 2);
    for (s in line.members) s.x += shift;

    if (hideCpu) strumLines.members[0].visible = false;

    msCam = new HudCamera();
    msCam.bgColor = 0;
    msCam.downscroll = down;
    msCam.zoom = camHUD.zoom;
    FlxG.cameras.add(msCam, false);
    line.cameras = [msCam];

    msActive = true;
}

function postCreate() {
    // baca checkbox
    middle = false;
    mUp = false;
    mDown = false;
    dbg = "";
    middle = readOption("mfnf");
    mUp = readOption("mscrollup");
    mDown = readOption("mscrolldown");

    if (debugOption) {
        var dt = new FlxText(10, 10, 0, "mfnf: " + middle + "\nup: " + mUp + "\ndown: " + mDown + "\n" + dbg, 14);
        dt.scrollFactor.set(0, 0);
        dt.cameras = [camHUD];
        add(dt);
    }

    // lagu dengan script note sendiri (rempalago): jangan ikut campur
    if ((middle || mUp || mDown) && isSkipSong()) {
        middle = false;
        mUp = false;
        mDown = false;
        return;
    }

    // middlescroll atas/bawah (hanya kalau Official mobile arrow mati)
    // kalau dua-duanya dicentang, bawah yang dipakai
    if (!middle && (mUp || mDown)) {
        setupMiddlescroll(mDown);
        return;
    }

    if (!middle) return;

    touchMove = [touchMoveLeft, touchMoveDown, touchMoveUp, touchMoveRight];

    strumLines.members[0].visible = false;
    pl = strumLines.members[1];

    // 4 strum ke tengah
    var first = pl.members[0];
    var last = pl.members[pl.members.length - 1];
    var shift = (FlxG.width / 2) - ((first.x + last.x + last.width) / 2);
    for (s in pl.members) s.x += shift;

    // kamera sendiri: besar + di bawah
    camStrum = new HudCamera();
    camStrum.bgColor = 0;
    FlxG.cameras.add(camStrum, false);
    pl.cameras = [camStrum];
    camStrum.downscroll = true;
    camStrum.zoom = big;
    camStrum.y -= liftUp;

    // simpan nilai awal untuk dikunci
    camY = camStrum.y;
    locked = [];
    for (s in pl.members)
        locked.push({s: s, x: s.x, y: s.y, a: s.angle});

    if (forceFront) keepFront();

    // posisi layar tiap kolom (zoom dari tengah layar)
    var cx = FlxG.width / 2;
    for (i in 0...4)
        zx.push(cx + (pl.members[i].x - cx) * big);

    try { useTouch = FlxG.onMobile; } catch (e:Dynamic) {}
    if (!useTouch) return;

    // pusat tiap kolom + jarak antar kolom
    var c = [];
    for (i in 0...4) c.push(zx[i] + (first.width * big) / 2 + touchMove[i]);
    var sp = (c[3] - c[0]) / 3;

    // batas zona = titik tengah antar kolom
    for (i in 0...4) {
        edgeL.push(i == 0 ? c[0] - sp / 2 - touchWidthAdd : (c[i - 1] + c[i]) / 2);
        edgeR.push(i == 3 ? c[3] + sp / 2 + touchWidthAdd : (c[i] + c[i + 1]) / 2);
    }

    touchTop = FlxG.height * (1 - touchHeightFrac) + touchTopMove;

    hideEngineHitbox();

    // input strum player dari zona sentuh
    for (strum in pl.members) {
        var lane = strum.ID;
        strum.getPressed = function(line) { return touchHeld[lane]; };
        strum.getJustPressed = function(line) { return touchHeld[lane] && !touchPrev[lane]; };
        strum.getJustReleased = function(line) { return !touchHeld[lane] && touchPrev[lane]; };
    }

    // gambar zona = persis area sentuh
    if (showZones) {
        for (i in 0...4) {
            var w = Math.ceil(edgeR[i] - edgeL[i]) - 4;
            var h = Math.ceil(FlxG.height - touchTop);
            var z = new FlxSprite(0, 0);
            z.makeGraphic(1, 1, FlxColor.WHITE);
            z.setGraphicSize(w, h);
            z.updateHitbox();
            z.x = edgeL[i] + 2;
            z.y = touchTop;
            z.color = zoneColors[i];
            z.alpha = 0.10;
            z.scrollFactor.set(0, 0);
            z.cameras = [camHUD];
            add(z);
            zones.push(z);
        }
    }

    // titik kalibrasi posisi jari
    if (showTouchDot) {
        for (i in 0...5) {
            var d = new FlxSprite(0, 0);
            d.makeGraphic(24, 24, FlxColor.WHITE);
            d.scrollFactor.set(0, 0);
            d.cameras = [camHUD];
            d.visible = false;
            add(d);
            dots.push(d);
        }
    }
}

function update(elapsed) {
    // middlescroll atas/bawah: samakan zoom dan alpha kamera note dengan kamera HUD
    if (msActive && msCam != null) {
        msCam.zoom = camHUD.zoom;
        msCam.alpha = camHUD.alpha;
        return;
    }

    if (!middle) return;

    enforce();

    if (forceFront) keepFront();

    if (!useTouch) return;

    hideTimer += elapsed;
    if (hideTimer > 0.5) {
        hideTimer = 0;
        hideEngineHitbox();
    }

    for (i in 0...4) {
        touchPrev[i] = touchHeld[i];
        touchHeld[i] = false;
    }

    for (d in dots) d.visible = false;
    var n = 0;

    for (t in FlxG.touches.list) {
        if (t == null || !t.pressed) continue;

        var rx = t.screenX;
        var ry = t.screenY;
        try {
            if (touchMode == 2) {
                var p = t.getScreenPosition(camHUD);
                rx = p.x; ry = p.y;
                p.put();
            } else if (touchMode == 3) {
                var p = t.getWorldPosition(camHUD);
                rx = p.x; ry = p.y;
                p.put();
            }
        } catch (e:Dynamic) {}

        var x = rx * touchScaleX + touchOffsetX;
        var y = ry * touchScaleY + touchOffsetY;

        if (showTouchDot && n < dots.length) {
            dots[n].x = x - 12;
            dots[n].y = y - 12;
            dots[n].visible = true;
            n++;
        }

        if (y < touchTop) continue;

        for (i in 0...4) {
            if (x >= edgeL[i] && x < edgeR[i]) {
                touchHeld[i] = true;
                break;
            }
        }
    }

    if (showZones)
        for (i in 0...4)
            if (touchHeld[i] != touchPrev[i])
                zones[i].alpha = touchHeld[i] ? 0.38 : 0.10;
}

// dijalankan setelah update: kembalikan lagi kalau script lain menggeser
function postUpdate(elapsed) {
    enforce();
}