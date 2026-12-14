import flixel.input.keyboard.FlxKey;
import openfl.display.BlendMode;

var camStrumOpp:FlxCamera;
var camStrumMtt:FlxCamera;
var camStrumPly:FlxCamera;
var mattFirstX:Float;
var matt;
var bf;
var elespiritu;
var zarriornight;

var espiritoso:Bool = false;
var canShake:Bool = false;
var verySHAKE:Bool = false;
var use6KControls:Bool = false;

// cache (dibaca sekali, bukan tiap note / tiap step)
var noMech:Bool = false;     // FlxG.save.data.mech == true
var isMobile:Bool = false;   // FlxG.onMobile

// =====================================================================
// LAYAR HITAM (diambil dari script lama: hitam di awal lagu, hilang di step 64)
// Kamera khusus di atas game & HUD, tapi DI BAWAH note -> note tetap terlihat.
// =====================================================================
var camCover:FlxCamera;
var blackOverlay:FlxSprite;
var coverTween:FlxTween = null;

// true  = event 'Screen Coverer' dari chart dihapus, layar hitam diatur tabel di bawah
// false = event 'Screen Coverer' dari chart dibiarkan jalan
var removeChartCovers:Bool = false;

// [step, alpha tujuan (1 = hitam penuh, 0 = hilang), durasi fade dalam detik (0 = langsung)]
var coverSteps = [
    [64, 0, 0]          // dari script lama: layar hitam di awal, hilang di step 64
    // contoh tambahan, hapus "//" untuk memakai:
    // , [1313, 1, 0.5]  // hitam lagi di step 1313 (fade 0,5 detik)
    // , [1342, 0, 2]    // hilang lagi di step 1342 (fade 2 detik)
    // , [3700, 1, 1.5]  // hitam di akhir lagu (ganti angka step sesuai chart)
];

function setCover(alpha:Float, dur:Float) {
    if (blackOverlay == null) return;
    if (coverTween != null) {
        coverTween.cancel();
        coverTween = null;
    }
    if (dur <= 0) blackOverlay.alpha = alpha;
    else coverTween = FlxTween.tween(blackOverlay, {alpha: alpha}, dur, {ease: FlxEase.quadOut});
}

// =====================================================================
// ZOOM
// =====================================================================
// true = kamera note ikut zoom HUD (bump beat engine & zoom dari tabel di bawah)
var syncStrumZoom:Bool = true;

// Zoom hentak sekali: [step, tambahan zoom kamera game, tambahan zoom HUD]
var zoomBumps = [
    [64, 0.04, 0.03],    // layar hitam hilang
    [438, 0.03, 0.02],   // Matt masuk
    [1841, 0.06, 0.04],  // mulai 6 key
    [3025, 0.08, 0.05]   // fase 2
];

// Zoom setiap beat di bagian tertentu: [step mulai, step selesai]
var beatZoomSections = [
    [1825, 3546]         // bagian shake
];
var beatZoomGame:Float = 0.015;
var beatZoomHud:Float = 0.03;

// Ganti zoom dasar kamera game secara halus: [step, selisih dari zoom awal, durasi]
// Kosong secara bawaan. Contoh: [3025, 0.1, 1.5] = zoom masuk sedikit di fase 2
var zoomChanges = [];

var baseCamZoom:Float = 1;

function zoomBump(g:Float, h:Float) {
    try { PlayState.instance.camZooming = true; } catch (e:Dynamic) {}
    FlxG.camera.zoom += g;
    camHUD.zoom += h;
}

function zoomTo(target:Float, dur:Float) {
    var st = PlayState.instance;
    FlxTween.num(st.defaultCamZoom, target, dur, {ease: FlxEase.quadInOut}, function(v) {
        st.defaultCamZoom = v;
    });
}

function runEffectTables(curStep:Int) {
    for (c in coverSteps)
        if (c[0] == curStep) setCover(c[1], c[2]);

    for (z in zoomBumps)
        if (z[0] == curStep) zoomBump(z[1], z[2]);

    for (z in zoomChanges)
        if (z[0] == curStep) zoomTo(baseCamZoom + z[1], z[2]);

    if (curStep % 4 == 0) {
        for (s in beatZoomSections) {
            if (curStep >= s[0] && curStep < s[1]) {
                zoomBump(beatZoomGame, beatZoomHud);
                break;
            }
        }
    }
}

// true = karakter roh pakai efek cahaya (blend ADD) seperti script lama
var spiritAddBlend:Bool = true;

// =====================================================================
// MODE ANDROID (aktif HANYA kalau checkbox "mfnf" di options dicentang)
// Note pemain di bawah tengah, hitbox tepat di kolom note (4 lalu 6)
// =====================================================================
var middle:Bool = false;
var optionId = "mfnf";          // id checkbox di XML options
var midBig:Float = 1.25;        // ukuran note
var midSpacing:Float = 112;     // jarak antar note (sebelum diperbesar)
var liftUp:Float = 40;          // naikkan strum dari tepi bawah (px)
var midShowZones:Bool = true;   // false = hitbox tidak digambar (sentuhan tetap jalan)
var midTouchHeight:Float = 0.6; // tinggi area sentuh dari bawah layar
var midOffsetX:Float = 0;       // koreksi sentuhan: negatif = kiri, positif = kanan
var midOffsetY:Float = 0;       // koreksi sentuhan: negatif = naik, positif = turun

var camTouch:FlxCamera;
var midZones = [];
var midZonesOn:Bool = true;
var midY = [];
var midWidth:Float = 0;
var midMoving:Bool = false;     // true hanya saat strum bergeser 4 -> 6 key
var fourColumns = [0, 1, 2, 3];

// hasil layout (dihitung sekali setiap layout berubah, bukan tiap frame)
var midCols = [0, 1, 2, 3];
var midN:Int = 4;
var midLeft:Float = 0;
var midZW:Float = 0;
var midTop:Float = 0;
var midTargets = [];

var hideTimer:Float = 0;
var hitboxAvailable:Bool = true;

// Baca checkbox dari save data saja. Mencoba banyak cara sekaligus menghasilkan
// error yang dicatat engine dan bisa memunculkan console debug.
function readOption():Bool {
    var v = null;
    try {
        if (FlxG.save.data != null) v = Reflect.field(FlxG.save.data, optionId);
    } catch (e:Dynamic) {}
    return v == true;
}

// posisi X strum untuk kolom col dari total n kolom
function midStrumX(col:Int, n:Int):Float {
    return FlxG.width / 2 + (col - (n - 1) / 2) * midSpacing - midWidth / 2;
}

function layoutMiddle() {
    midN = use6KControls ? 6 : 4;
    midCols = use6KControls ? touchColumns : fourColumns;
    midZW = midSpacing * midBig;
    midLeft = FlxG.width / 2 - (midN / 2) * midZW;
    midTop = FlxG.height * (1 - midTouchHeight);

    midTargets = [];
    for (col in 0...midN)
        midTargets.push(midStrumX(col, midN));

    var laneColors = [0xC24B99, 0x00FFFF, 0x12FA05, 0xF9393F, 0xFFD700, 0xFF8C00];
    for (i in 0...midZones.length) {
        var z = midZones[i];
        z.visible = midZonesOn && i < midN;
        z.alpha = zoneIdleAlpha;
        if (i < midN) {
            z.x = midLeft + i * midZW + 2;
            z.color = laneColors[midCols[i]];
        }
    }
}

// Kalau hitbox bawaan tidak ada di build ini, berhenti mencoba (cegah error berulang)
function hideEngineHitbox() {
    if (!hitboxAvailable) return;
    try {
        for (h in mobileManager.hitboxes) {
            h.visible = false;
            h.alpha = 0;
        }
    } catch (e:Dynamic) {
        hitboxAvailable = false;
    }
}

// kamera note selalu paling depan (cek murah, ubah urutan hanya kalau perlu)
function keepFront() {
    var list = FlxG.cameras.list;
    if (list[list.length - 1] == camStrumPly) return;
    try {
        FlxG.cameras.remove(camStrumPly, false);
        FlxG.cameras.add(camStrumPly, false);
    } catch (e:Dynamic) {}
}

function setupMiddle() {
    var pl = strumLines.members[1];
    midWidth = pl.members[0].width;

    // sembunyikan strum lawan
    camStrumOpp.visible = false;
    camStrumMtt.visible = false;

    camStrumPly.x = 0;
    camStrumPly.y = -liftUp;
    camStrumPly.zoom = midBig;
    camStrumPly.downscroll = true;

    // posisi awal 4 key, lane 4/5 disiapkan di posisi 6 key (disembunyikan sampai 6K)
    for (col in 0...4)
        pl.members[col].x = midStrumX(col, 4);
    pl.members[4].x = midStrumX(2, 6);
    pl.members[5].x = midStrumX(3, 6);
    pl.members[4].visible = false;
    pl.members[5].visible = false;

    if (isMobile) {
        useTouch = true;
        hideEngineHitbox();

        // kamera khusus hitbox: tanpa zoom & tanpa flip downscroll
        camTouch = new FlxCamera();
        camTouch.bgColor = 0;
        FlxG.cameras.add(camTouch, false);

        if (midShowZones) {
            var zh:Float = FlxG.height * midTouchHeight;
            for (i in 0...6) {
                var z = new FlxSprite(0, 0);
                z.makeGraphic(1, 1, FlxColor.WHITE);
                z.setGraphicSize(Math.ceil(midSpacing * midBig) - 4, Math.ceil(zh));
                z.updateHitbox();
                z.y = FlxG.height - zh;
                z.scrollFactor.set(0, 0);
                z.cameras = [camTouch];
                add(z);
                midZones.push(z);
            }
        }
    }

    layoutMiddle();
    keepFront();
}

function readMidTouches() {
    for (i in 0...6) {
        touchPrev[i] = touchHeld[i];
        touchHeld[i] = false;
    }

    var right:Float = midLeft + midZW * midN;

    for (t in FlxG.touches.list) {
        if (t == null || !t.pressed) continue;

        var p = t.getWorldPosition(camTouch);
        var x:Float = p.x + midOffsetX;
        var y:Float = p.y + midOffsetY;
        p.put();

        if (y < midTop || x < midLeft || x >= right) continue;

        var col:Int = Math.floor((x - midLeft) / midZW);
        if (col >= 0 && col < midN) touchHeld[midCols[col]] = true;
    }

    // nyalakan zona hanya kalau statusnya berubah
    if (midShowZones) {
        for (col in 0...midN) {
            var lane:Int = midCols[col];
            if (touchHeld[lane] != touchPrev[lane])
                midZones[col].alpha = touchHeld[lane] ? zonePressAlpha : zoneIdleAlpha;
        }
    }
}

// simpan posisi tinggi strum saat lagu dimulai
function onSongStart() {
    if (!middle) return;

    midY = [];
    for (s in strumLines.members[1].members)
        midY.push(s.y);
}

// Dijalankan setelah engine memperbarui zoom:
// - kamera note ikut zoom HUD (beat & efek)
// - mode Android: kunci posisi strum
function postUpdate(elapsed:Float) {
    var hz:Float = syncStrumZoom ? camHUD.zoom : 1;

    if (camStrumOpp != null) camStrumOpp.zoom = hz;
    if (camStrumMtt != null) camStrumMtt.zoom = hz;

    if (!middle) {
        if (camStrumPly != null) camStrumPly.zoom = hz;
        return;
    }

    if (camStrumPly.x != 0) camStrumPly.x = 0;
    if (camStrumPly.y != -liftUp) camStrumPly.y = -liftUp;
    camStrumPly.zoom = midBig * hz;

    var pl = strumLines.members[1];

    if (midMoving) {
        // geser halus saat pindah dari 4 key ke 6 key, berhenti kalau sudah sampai
        var speed:Float = Math.min(1, elapsed * 12);
        var done:Bool = true;
        for (col in 0...midN) {
            var s = pl.members[midCols[col]];
            var tx:Float = midTargets[col];
            var d:Float = tx - s.x;
            if (Math.abs(d) < 0.5) {
                s.x = tx;
            } else {
                s.x += d * speed;
                done = false;
            }
        }
        if (done) midMoving = false;
    } else {
        for (col in 0...midN) {
            var s2 = pl.members[midCols[col]];
            var tx2:Float = midTargets[col];
            if (s2.x != tx2) s2.x = tx2;
        }
    }

    if (midY.length == 6) {
        for (i in 0...6) {
            var st = pl.members[i];
            if (st.y != midY[i]) st.y = midY[i];
            if (st.angle != 0) st.angle = 0;
        }
    }
}

// =====================================================================
// CACHE LANE (hitung sekali, bukan tiap note)
// =====================================================================
var laneMap:Map<Int, Int> = [];
var laneBuilt:Map<Int, Bool> = [];

var sixKeyLines = [1];
var fourKeyMap = [0, 2, 1, 3, -1, -1];
var sixKeyMap  = [0, 2, 1, 3, 2, 1];

// =====================================================================
// INPUT TERPADU: sentuhan + keyboard dihitung SEKALI per frame di update().
// Strum cuma membaca hasilnya (inHeld / inJust / inRel), tanpa fungsi berat.
// Indeks tombol keyboard k: 0 = kiri, 1 = atas, 2 = bawah, 3 = kanan
// =====================================================================
var inHeld = [false, false, false, false, false, false];
var inJust = [false, false, false, false, false, false];
var inRel  = [false, false, false, false, false, false];

var kH = [false, false, false, false];
var kP = [false, false, false, false];
var kR = [false, false, false, false];

var soloKeys = [];
var hasKeys:Bool = false;
var ctrl = null;

// ambil tombol sesuai setting kamu (SOLO_NOTE_*), buang NONE/ANY
function loadSoloKeys() {
    var defaults = [[37], [38], [40], [39]]; // kiri, atas, bawah, kanan
    var opts = [null, null, null, null];
    try {
        opts = [Options.SOLO_NOTE_LEFT, Options.SOLO_NOTE_UP, Options.SOLO_NOTE_DOWN, Options.SOLO_NOTE_RIGHT];
    } catch (e:Dynamic) {}

    soloKeys = [];
    for (k in 0...4) {
        var arr = [];
        var o = opts[k];
        if (o != null) {
            for (v in o)
                if (v > 0) arr.push(v);
        }
        soloKeys.push(arr.length > 0 ? arr : defaults[k]);
    }

    try { hasKeys = FlxG.keys != null; } catch (e:Dynamic) { hasKeys = false; }
}

function refreshInput() {
    var n:Int = use6KControls ? 6 : 4;

    if (useTouch && hasKeys) {
        // HP dengan hitbox buatan sendiri: keyboard dibaca langsung,
        // jadi hitbox bawaan engine tidak ikut campur
        for (k in 0...4) {
            var ks = soloKeys[k];
            kH[k] = FlxG.keys.anyPressed(ks);
            kP[k] = FlxG.keys.anyJustPressed(ks);
            kR[k] = FlxG.keys.anyJustReleased(ks);
        }
    } else {
        // PC, atau HP sebelum hitbox buatan aktif: lewat controls engine
        if (ctrl == null) ctrl = strumLines.members[1].controls;
        kH[0] = ctrl.NOTE_LEFT;  kP[0] = ctrl.NOTE_LEFT_P;  kR[0] = ctrl.NOTE_LEFT_R;
        kH[1] = ctrl.NOTE_UP;    kP[1] = ctrl.NOTE_UP_P;    kR[1] = ctrl.NOTE_UP_R;
        kH[2] = ctrl.NOTE_DOWN;  kP[2] = ctrl.NOTE_DOWN_P;  kR[2] = ctrl.NOTE_DOWN_R;
        kH[3] = ctrl.NOTE_RIGHT; kP[3] = ctrl.NOTE_RIGHT_P; kR[3] = ctrl.NOTE_RIGHT_R;
    }

    var map = use6KControls ? sixKeyMap : fourKeyMap;

    for (lane in 0...n) {
        var k:Int = map[lane];
        var th:Bool = touchHeld[lane];
        var tp:Bool = touchPrev[lane];
        var kh:Bool = k >= 0 && kH[k];

        inHeld[lane] = th || kh;
        inJust[lane] = (th && !tp) || (k >= 0 && kP[k]);
        inRel[lane]  = (tp && !th && !kh) || (!th && k >= 0 && kR[k]);
    }
}

// =====================================================================
// TOUCH 6 LANE BUATAN SENDIRI (mode normal, aktif setelah step 1841, hanya di HP)
// Urutan kolom -> lane:
//   kiri(0), bawah(1), plusleft(4), plusright(5), atas(2), kanan(3)
// =====================================================================
var useTouch:Bool = false;                 // true = hitbox buatan sendiri aktif (HP)
var touchColumns = [0, 1, 4, 5, 2, 3];    // kolom layar -> lane
var touchHeld = [false, false, false, false, false, false];
var touchPrev = [false, false, false, false, false, false];
var pauseZoneW:Float = 140;                // sentuhan di pojok kanan atas diabaikan (tombol pause)
var pauseZoneH:Float = 90;

// Hitbox TIDAK digeser: area sentuh = zona yang digambar (3 di kiri, 3 di kanan layar).
// Koreksi kecil pembacaan jari (jarang perlu): NEGATIF = ke kiri / naik
var touchOffsetX:Float = 0;
var touchOffsetY:Float = 0;

// ============================================================
// GESER NOTE / ARROW (satuan piksel game, 1280 = lebar game)
//   NEGATIF = geser ke KIRI, POSITIF = geser ke KANAN
// arrowLeftMove  : 3 arrow kiri  (kiri, bawah, plusleft)
// arrowRightMove : 3 arrow kanan (plusright, atas, kanan)
// ============================================================
var arrowLeftMove:Float = 0;
var arrowRightMove:Float = 0;

function arrowShift(lane:Int):Float {
    return (lane == 0 || lane == 1 || lane == 4) ? arrowLeftMove : arrowRightMove;
}

var touchZones = [];
var zoneColors = [0xC24B99, 0x00FFFF, 0xFFD700, 0xFF8C00, 0x12FA05, 0xF9393F];
var zoneIdleAlpha:Float = 0.10;
var zonePressAlpha:Float = 0.38;

// Lebar tiap zona = 12.5% layar -> 3 zona kiri, tengah kosong, 3 zona kanan
var zoneFrac:Float = 0.125;

// showZones      : false = gambar zona tidak dibuat sama sekali (sentuhan tetap jalan)
// zoneHeightFrac : tinggi gambar zona, 1.0 = penuh layar, 0.4 = 40% bagian bawah (lebih ringan)
var showZones:Bool = true;
var zoneHeightFrac:Float = 1.0;

// konstanta sentuhan (dihitung sekali di startTouch6)
var tZW:Float = 160;
var tZW3:Float = 480;
var tRightStart:Float = 800;

function setZonesVisible(v:Bool) {
    for (z in touchZones)
        z.visible = v;

    midZonesOn = v;
    for (i in 0...midZones.length)
        midZones[i].visible = v && i < midN;

    // kamera hitbox tidak perlu digambar kalau zona disembunyikan
    if (camTouch != null) camTouch.visible = v;
}

// Hapus SEMUA event 'Screen Coverer' (layar hitam) dari daftar event yang sedang berjalan.
// File chart TIDAK diubah, hanya daftar event di memori saat lagu dimainkan.
// Layar hitam sekarang diatur sendiri lewat tabel coverSteps.
function removeBlackCovers() {
    if (!removeChartCovers) return;

    var list = null;
    try {
        list = PlayState.instance.events;
    } catch (err:Dynamic) {}

    if (list == null) return;

    var i:Int = list.length - 1;
    while (i >= 0) {
        var ev = list[i];
        if (ev != null && ev.name == "Screen Coverer")
            list.splice(i, 1);
        i--;
    }
}

// posisi X kiri zona untuk kolom c (0-2 = kiri, 3-5 = kanan)
function zoneX(c:Int):Float {
    if (c < 3) return c * tZW;
    return FlxG.width - (6 - c) * tZW;
}

function buildTouchZones() {
    if (!showZones) return;
    if (touchZones.length == 6) return;

    var zh:Float = FlxG.height * zoneHeightFrac;

    for (c in 0...6) {
        var z = new FlxSprite(0, 0);
        z.makeGraphic(1, 1, FlxColor.WHITE);
        z.setGraphicSize(Math.ceil(tZW) - 4, Math.ceil(zh));
        z.updateHitbox();
        z.x = zoneX(c) + 2;
        z.y = FlxG.height - zh;
        z.color = zoneColors[c];
        z.alpha = zoneIdleAlpha;
        z.scrollFactor.set(0, 0);
        z.cameras = [camTouch];
        add(z);
        touchZones.push(z);
    }
}

function startTouch6() {
    if (!isMobile) return;

    useTouch = true;

    // kamera khusus hitbox: tanpa zoom, jadi posisi jari = posisi zona
    if (camTouch == null) {
        camTouch = new FlxCamera();
        camTouch.bgColor = 0;
        FlxG.cameras.add(camTouch, false);
        keepFront(); // note tetap di atas zona
    }

    tZW = FlxG.width * zoneFrac;
    tZW3 = tZW * 3;
    tRightStart = FlxG.width - tZW3;

    // sembunyikan hitbox 4 bawaan
    hideEngineHitbox();

    // gambar 6 zona buatan sendiri
    try {
        buildTouchZones();
    } catch (e:Dynamic) {}
}

function readTouches() {
    for (i in 0...6) {
        touchPrev[i] = touchHeld[i];
        touchHeld[i] = false;
    }

    var w:Float = FlxG.width;
    var maxX:Float = w - 1;

    for (t in FlxG.touches.list) {
        if (t == null || !t.pressed) continue;

        // posisi jari di ruang koordinat game (sama seperti mode Android)
        var p = t.getWorldPosition(camTouch);
        var x:Float = p.x + touchOffsetX;
        var y:Float = p.y + touchOffsetY;
        p.put();

        // lewati area tombol pause
        if (x > w - pauseZoneW && y < pauseZoneH) continue;

        // sentuhan di bar hitam / luar layar dihitung zona terdekat
        if (x < 0) x = 0;
        if (x > maxX) x = maxX;

        // 3 zona kiri + 3 zona kanan, bagian tengah diabaikan
        var col:Int = -1;
        if (x < tZW3)
            col = Math.floor(x / tZW);
        else if (x >= tRightStart)
            col = 3 + Math.floor((x - tRightStart) / tZW);

        if (col < 0) continue;
        if (col > 5) col = 5;

        touchHeld[touchColumns[col]] = true;
    }

    // nyalakan zona yang ditekan (hanya kalau statusnya berubah)
    if (touchZones.length == 6) {
        for (c in 0...6) {
            var l:Int = touchColumns[c];
            if (touchHeld[l] != touchPrev[l])
                touchZones[c].alpha = touchHeld[l] ? zonePressAlpha : zoneIdleAlpha;
        }
    }
}

function update(elapsed:Float) {
    if (useTouch) {
        // hitbox bawaan dijaga tetap tersembunyi, cukup 2x per detik
        if (hitboxAvailable) {
            hideTimer += elapsed;
            if (hideTimer > 0.5) {
                hideTimer = 0;
                hideEngineHitbox();
            }
        }

        if (middle) readMidTouches();
        else readTouches();
    }

    if (middle) keepFront();

    refreshInput();
}

function getKeyNames(k:Int) {
    var keys = null;
    if (k == 0) keys = Options.SOLO_NOTE_LEFT;
    else if (k == 1) keys = Options.SOLO_NOTE_UP;
    else if (k == 2) keys = Options.SOLO_NOTE_DOWN;
    else keys = Options.SOLO_NOTE_RIGHT;

    var first = "?";
    var second = "";

    if (keys != null && keys.length > 0) {
        var r = FlxKey.toStringMap.get(keys[0]);
        if (r != null) first = r;
    }
    if (keys != null && keys.length > 1) {
        var r2 = FlxKey.toStringMap.get(keys[1]);
        if (r2 != null && r2 != first) second = r2;
    }
    return [first, second];
}

// Kunci angka (bukan string) -> tidak ada alokasi string per note
function laneKey(lineID:Int, id:Int, time:Float):Int {
    return (Math.round(time) * 8 + id) * 4 + lineID;
}

// Bangun peta lane SEKALI per strumline (hanya dipakai kalau mode tanpa mekanik).
function buildLaneMap(lineID:Int) {
    laneBuilt.set(lineID, true);

    var chartLine = PlayState.SONG.strumLines[lineID];
    if (chartLine == null || chartLine.notes == null) return;

    var notes = chartLine.notes;
    var total:Int = notes.length;

    // cek cepat: sudah urut waktu & tidak ada null?
    var isSorted:Bool = true;
    var lastTime:Float = -999999999;
    for (i in 0...total) {
        var n = notes[i];
        if (n == null || n.time < lastTime) {
            isSorted = false;
            break;
        }
        lastTime = n.time;
    }

    var list = notes;
    if (!isSorted) {
        list = [];
        for (n in notes)
            if (n != null) list.push(n);

        list.sort(function(a, b) {
            return a.time < b.time ? -1 : (a.time > b.time ? 1 : 0);
        });
        total = list.length;
    }

    var previousLane:Int = -1;

    for (i in 0...total) {
        var cur = list[i];
        var lane:Int = cur.id;

        if (lane == 4 || lane == 5) {
            var target:Int = lane == 4 ? 0 : 3;
            var fallback:Int = lane == 4 ? 1 : 2;

            var occupied:Bool = previousLane == target;

            // note lain di waktu yang sama pada lane target (list urut -> cukup cek tetangga)
            if (!occupied) {
                var j:Int = i - 1;
                while (j >= 0 && list[j].time == cur.time) {
                    if (list[j].id == target) {
                        occupied = true;
                        break;
                    }
                    j--;
                }
            }

            if (!occupied) {
                var k:Int = i + 1;
                while (k < total && list[k].time == cur.time) {
                    if (list[k].id == target) {
                        occupied = true;
                        break;
                    }
                    k++;
                }
            }

            // note berikutnya (waktu beda) sudah di lane target
            if (!occupied && i + 1 < total) {
                var next = list[i + 1];
                if (next.id == target && next.time != cur.time)
                    occupied = true;
            }

            lane = occupied ? fallback : target;

            var key:Int = laneKey(lineID, cur.id, cur.time);
            if (!laneMap.exists(key)) laneMap.set(key, lane);
        }

        previousLane = lane;
    }
}

function onPreGenerateStrums(event) {
    event.amount = 6;
}

function onPostGenerateStrums(event) {
    for (i in 0...strumLines.members.length) {
        if (sixKeyLines.contains(i)) continue;

        var line = strumLines.members[i];
        while (line.members.length > 4) {
            var extra = line.members[line.members.length - 1];
            line.remove(extra, true);
            extra.destroy();
        }
    }
}

// Pasang input ke satu strum. Fungsi terpisah supaya nomor lane terkunci
// benar untuk tiap strum (closure di dalam loop bisa berbagi variabel).
function bindStrum(strum, lane:Int) {
    strum.getPressed = function(line) { return inHeld[lane]; };
    strum.getJustPressed = function(line) { return inJust[lane]; };
    strum.getJustReleased = function(line) { return inRel[lane]; };
}

function postCreate() {
    noMech = FlxG.save.data.mech == true;
    try { isMobile = FlxG.onMobile; } catch (e:Dynamic) { isMobile = false; }
    loadSoloKeys();

    try { baseCamZoom = PlayState.instance.defaultCamZoom; } catch (e:Dynamic) {}

    matt = strumLines.members[2].characters[0];
    bf = strumLines.members[1].characters[0];

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.alpha = 0;
    iconP2.alpha = 0;
    scoreTxt.alpha = 0;
    accuracyTxt.alpha = 0;
    missesTxt.alpha = 0;

    jeepeta.cameras = [camHUD];
    jeepeta.alpha = 0;

    mattFirstX = matt.x;
    matt.x -= 2000;

    // layar hitam: kamera dibuat SEBELUM kamera note, jadi posisinya
    // di atas game & HUD tapi di bawah note
    camCover = new FlxCamera();
    camCover.bgColor = 0;
    FlxG.cameras.add(camCover, false);

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1; // hitam saat lagu mulai
    blackOverlay.cameras = [camCover];
    add(blackOverlay);

    camStrumOpp = new HudCamera();
    camStrumOpp.bgColor = 0;
    FlxG.cameras.add(camStrumOpp, false);
    strumLines.members[0].cameras = [camStrumOpp];
    camStrumOpp.alpha = 0;

    camStrumMtt = new HudCamera();
    camStrumMtt.bgColor = 0;
    FlxG.cameras.add(camStrumMtt, false);
    strumLines.members[2].cameras = [camStrumMtt];
    camStrumMtt.alpha = 0;
    camStrumMtt.x = -200;

    camStrumPly = new HudCamera();
    camStrumPly.bgColor = 0;
    FlxG.cameras.add(camStrumPly, false);
    strumLines.members[1].cameras = [camStrumPly];
    camStrumPly.alpha = 0;
    camStrumPly.x += 200;

    camStrumOpp.downscroll = PlayState.instance.downscroll;
    camStrumMtt.downscroll = PlayState.instance.downscroll;
    camStrumPly.downscroll = PlayState.instance.downscroll;

    ibg.alpha = 0;
    imontes.alpha = 0;
    isand.alpha = 0;
    ifloor.alpha = 0;

    // 4 Key pos
    strumLines.members[1].members[0].x = 535;
    strumLines.members[1].members[1].x = 649;
    strumLines.members[1].members[4].x = 647;
    strumLines.members[1].members[5].x = 759;
    strumLines.members[1].members[2].x = 759;
    strumLines.members[1].members[3].x = 873;

    // strum cuma membaca hasil refreshInput() (sentuhan + keyboard)
    var playerLine = strumLines.members[1];
    for (i in 0...playerLine.members.length)
        bindStrum(playerLine.members[i], i);

    zarriornight = strumLines.members[1].characters[1];

    var anims = [
        "singLEFT",
        "singDOWN",
        "singUP",
        "singRIGHT",
        "singEXTRA1",
        "singEXTRA2"
    ];
    bf.singAnims = anims;
    zarriornight.singAnims = anims;
    zarriornight.visible = false;

    elespiritu = strumLines.members[1].characters[2];
    if (spiritAddBlend) elespiritu.blend = BlendMode.ADD;
    elespiritu.alpha = 0;

    // Hitung peta lane di awal supaya tidak lag saat lagu jalan
    if (noMech)
        for (id in sixKeyLines)
            buildLaneMap(id);

    removeBlackCovers();

    // mode Android: hanya kalau option dicentang
    middle = readOption();
    if (middle)
        setupMiddle();

    // label tombol disiapkan di awal (bukan dibuat saat 6K mulai -> tidak ada hitch)
    if (!isMobile && !middle && !noMech)
        buildKeybindLabels();
}

function stepHit(curStep:Int) {
    // layar hitam & zoom dari tabel di atas
    runEffectTables(curStep);

    switch (curStep) {
        case 0:
            removeBlackCovers();
        case 10:
            removeBlackCovers();
            round2.cameras = [camHUD];
            round2.alpha = 0;
            strumLines.members[1].members[4].alpha = 0;
            strumLines.members[1].members[5].alpha = 0;
        case 117:
            healthBar.alpha = 1;
            healthBarBG.alpha = 1;
            iconP1.alpha = 1;
            iconP2.alpha = 1;
            scoreTxt.alpha = 1;
            accuracyTxt.alpha = 1;
            missesTxt.alpha = 1;
            FlxTween.tween(camStrumOpp, {alpha : 1}, .75);
            FlxTween.tween(camStrumPly, {alpha : 1}, .75);

        case 438:
            FlxTween.tween(matt, {x : mattFirstX}, 1, {ease: FlxEase.expoOut});

        case 443, 890, 1585:
            FlxTween.tween(camStrumOpp, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumMtt, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
        case 737, 1057:
            FlxTween.tween(camStrumOpp, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumMtt, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});

        case 705:
            FlxTween.tween(matt, {x : matt.x + 200}, .1, {ease: FlxEase.quadOut});
        case 711:
            FlxTween.tween(matt, {x : matt.x - 150}, .5, {ease: FlxEase.quadOut});
        case 717:
            FlxTween.tween(matt, {y : matt.y - 100}, .33, {ease: FlxEase.expoOut, onComplete:function(_){
                FlxTween.tween(matt, {y : matt.y + 100}, .2, {ease: FlxEase.expoOut});
            }});
        case 721:
            FlxTween.tween(matt, {x : matt.x + 200}, .2, {ease: FlxEase.quadOut});
        case 725:
            FlxTween.tween(matt, {y : matt.y - 150}, .33, {ease: FlxEase.expoOut});
        case 729:
            FlxTween.tween(matt, {y : matt.y + 150}, .25, {ease: FlxEase.quadOut});
        case 733:
            FlxTween.tween(matt, {x : matt.x - 250}, .4, {ease: FlxEase.quadOut, onComplete:function(_){
                matt.x = 400;
                matt.y = 130;
            }});
        case 1313:
            camHUD.alpha = 0;
            camStrumOpp.alpha = 0;
            camStrumPly.alpha = 0;
        case 1342:
            FlxTween.tween(camStrumOpp, {alpha : 1}, 4, {ease: FlxEase.quadOut});
            FlxTween.tween(camHUD, {alpha : 1}, 4, {ease: FlxEase.quadOut});
            FlxTween.tween(camStrumPly, {alpha : 1}, 4, {ease: FlxEase.quadOut});
        case 1825:
            canShake = true;
        case 2766:
            FlxTween.tween(camHUD, {alpha : 0}, .66, {ease: FlxEase.quadOut});
            FlxTween.tween(camStrumPly, {alpha : 0}, .66, {ease: FlxEase.quadOut});
        case 2785:
            FlxTween.tween(camHUD, {alpha : 1}, .33, {ease: FlxEase.quadOut});
            FlxTween.tween(camStrumPly, {alpha : 1}, .33, {ease: FlxEase.quadOut});
        case 3025:
            sol.alpha = 0;
            torre.alpha = 0;
            montes.alpha = 0;
            montes2.alpha = 0;
            suelo.alpha = 0;
            suelo2.alpha = 0;

            ibg.alpha = 1;
            imontes.alpha = 1;
            isand.alpha = 1;
            ifloor.alpha = 1;
            ibg.visible = true;
            imontes.visible = true;
            isand.visible = true;
            ifloor.visible = true;
            verySHAKE = true;
            matt.x -= 390;
            matt.y -= 30;
            zarriornight.visible = true;
            zarriornight.alpha = 1;
            bf.visible = false;

            // tulisan "round 2" dari script lama
            round2.visible = true;
            FlxTween.tween(round2, {alpha : 1}, .2, {ease: FlxEase.quadOut});
            FlxTween.tween(round2, {y : round2.y - 125}, 1, {ease: FlxEase.quadOut});
        case 3035:
            FlxTween.tween(round2, {alpha : 0}, .5, {ease: FlxEase.quadOut});
        case 3421:
            FlxTween.tween(elespiritu, {alpha : 1}, .5, {ease: FlxEase.quadOut});
        case 3546:
            canShake = false;
            setZonesVisible(false);
            FlxTween.tween(camHUD, {alpha : 0}, 1, {ease: FlxEase.quadOut});
            FlxTween.tween(camStrumPly, {alpha : 0}, 1, {ease: FlxEase.quadOut});
        case 3554:
            FlxTween.tween(elespiritu, {alpha : 0}, .5, {ease: FlxEase.quadOut});
        case 3721:
            FlxTween.tween(camHUD, {alpha : 1}, 1, {ease: FlxEase.quadOut});
            jeepeta.visible = true;
            jeepeta.alpha = 1;
            healthBar.alpha = 0;
            healthBarBG.alpha = 0;
            iconP1.alpha = 0;
            iconP2.alpha = 0;
            scoreTxt.alpha = 0;
            accuracyTxt.alpha = 0;
            missesTxt.alpha = 0;
    }

    if (noMech) { // NO MECHANICS
        switch (curStep) {
            case 2766:
                FlxTween.tween(camStrumOpp, {alpha : 0}, .66, {ease: FlxEase.quadOut});
            case 2785:
                FlxTween.tween(camStrumOpp, {alpha : 1}, .33, {ease: FlxEase.quadOut});
            case 3546, 3701:
                FlxTween.tween(camStrumOpp, {alpha : 0}, 1, {ease: FlxEase.quadOut});
            case 3625:
                FlxTween.tween(camStrumOpp, {alpha : 1}, .5, {ease: FlxEase.quadOut});
        }
    } else {
        switch (curStep) {
            case 1841:
                use6KControls = true;

                FlxTween.tween(camStrumOpp, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
                FlxTween.tween(camStrumMtt, {alpha : 0, x : -200}, .45);
                FlxTween.tween(comboGroup, {x : 115}, .55, {ease: FlxEase.expoOut});

                var pl = strumLines.members[1];

                if (middle) {
                    // hitung ulang layout 6 kolom, strum bergeser halus lewat postUpdate
                    pl.members[4].visible = true;
                    pl.members[5].visible = true;
                    layoutMiddle();
                    midMoving = true;

                    FlxTween.tween(pl.members[4], {alpha : 1}, .5, {ease: FlxEase.expoOut});
                    FlxTween.tween(pl.members[5], {alpha : 1}, .5, {ease: FlxEase.expoOut});
                } else {
                    startTouch6();

                    FlxTween.tween(camStrumPly, {x : camStrumPly.x - 310}, .5, {ease: FlxEase.expoOut});
                    FlxTween.tween(pl.members[0], {x : 425 + arrowShift(0)}, .5, {ease: FlxEase.expoOut});
                    FlxTween.tween(pl.members[1], {x : 539 + arrowShift(1)}, .5, {ease: FlxEase.expoOut});
                    FlxTween.tween(pl.members[2], {x : 869 + arrowShift(2)}, .5, {ease: FlxEase.expoOut});
                    FlxTween.tween(pl.members[3], {x : 983 + arrowShift(3)}, .5, {ease: FlxEase.expoOut});
                    FlxTween.tween(pl.members[4], {alpha : 1, x : 647 + arrowShift(4)}, .5, {ease: FlxEase.expoOut});
                    FlxTween.tween(pl.members[5], {alpha : 1, x : 759 + arrowShift(5)}, .5, {ease: FlxEase.expoOut});

                    new FlxTimer().start(0.52, function(tmr) {
                        show6KKeybinds(strumLines.members[1]);
                    });
                }
            case 2401, 2913, 3201:
                FlxTween.tween(camStrumOpp, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});
                FlxTween.tween(camStrumMtt, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
            case 2529, 3041, 3297:
                FlxTween.tween(camStrumOpp, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
                FlxTween.tween(camStrumMtt, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});
            case 1880:
                camStrumOpp.visible = false;
                camStrumMtt.visible = false;
        }
    }
}

// Setelah event "Alt Animation Toggle" lawan memakai animasi "-alt". Kalau animasi alt
// tidak ada di karakter itu, pakai animasi biasa.
var singBase = ["singLEFT", "singDOWN", "singUP", "singRIGHT"];

function fixAltSuffix(event) {
    var sfx = event.animSuffix;
    if (sfx == null || sfx == "") return;

    try {
        var dir:Int = event.direction;
        if (dir < 0 || dir > 3) return;

        var ch = event.character;
        if (ch == null) return;

        if (!ch.animation.exists(singBase[dir] + sfx))
            event.animSuffix = "";
    } catch (err:Dynamic) {}
}

function onNoteHit(event) {
    fixAltSuffix(event);

    if (event.character != bf)
    {
        if (!canShake) return;

        var damage:Float = verySHAKE ? 0.02 : 0.01;
        var shakeIntensity:Float = verySHAKE ? 0.0045 : 0.0015;

        FlxG.camera.shake(shakeIntensity, 0.1);
        if (!noMech) {
            health = Math.max(0.32, health - damage);
        }
    }
}

function onNoteCreation(event) {
    // keluar secepat mungkin (dipanggil untuk SETIAP note)
    if (!noMech) return;
    if (!sixKeyLines.contains(event.strumLineID)) return;

    var note = event.note;

    if (note == null) return;
    if (note.noteData != 4 && note.noteData != 5) return;
    if (note.strumLine == null || note.strumLine.members.length != 6) return;

    // Sustain: ikut lane note induk
    if (note.isSustainNote) {
        var parent = note.prevNote;
        while (parent != null && parent.isSustainNote)
            parent = parent.prevNote;

        if (parent != null) {
            note.noteData = parent.noteData;
            event.strumID = parent.noteData;
        }
        return;
    }

    // Ringan: tinggal lookup dari cache
    var lineID = event.strumLineID;
    if (!laneBuilt.exists(lineID)) buildLaneMap(lineID);

    var result = laneMap.get(laneKey(lineID, note.noteData, note.strumTime));

    if (result != null) {
        note.noteData = result;
        event.strumID = result;
    }
}

// =====================================================================
// LABEL TOMBOL 6K (hanya PC / keyboard). Dibuat SEKALI di awal lagu, lalu dipakai ulang,
// jadi tidak ada pembuatan teks (berat) tepat saat 6K dimulai.
// =====================================================================
var kbLabels1 = [];
var kbLabels2 = [];
var kbWarning = null;

function makeKeyText(txt:String, size:Int, w:Float) {
    var l = new FunkinText(0, 0, w, txt, size, true);

    l.font = Paths.font("KrabbyPatty.otf");
    l.color = FlxColor.WHITE;
    l.borderSize = 2;
    l.borderColor = FlxColor.BLACK;
    l.alignment = "center";
    l.antialiasing = true;
    l.updateHitbox();
    l.visible = false;
    l.active = false;
    return l;
}

function buildKeybindLabels() {
    var group = strumLines.members[1];
    var state = PlayState.instance;
    var layer = state.members.indexOf(strumLines);

    for (lane in 0...6) {
        var names = getKeyNames(sixKeyMap[lane]);

        var l1 = makeKeyText(names[0], 30, 180);
        l1.cameras = group.cameras;
        if (layer >= 0) state.insert(layer, l1); else state.add(l1);
        kbLabels1.push(l1);

        var l2 = null;
        if (names[1] != "") {
            l2 = makeKeyText(names[1], 20, 180);
            l2.cameras = group.cameras;
            if (layer >= 0) state.insert(layer, l2); else state.add(l2);
        }
        kbLabels2.push(l2);
    }

    var cleared:Bool = false;
    try {
        cleared = FlxG.save.data.clearedSongs != null && FlxG.save.data.clearedSongs.indexOf("rempalago") != -1;
    } catch (e:Dynamic) {}

    if (!cleared) {
        kbWarning = makeKeyText("UP & DOWN HIT 2 LANES", 48, 618);
        kbWarning.cameras = group.cameras;
        if (layer >= 0) state.insert(layer, kbWarning); else state.add(kbWarning);
    }
}

function show6KKeybinds(strumGroup) {
    // HP: label keyboard tidak dipakai
    if (useTouch || kbLabels1.length == 0) return;

    var order = [0, 1, 4, 5, 2, 3];
    var positions = [425, 539, 869, 983, 647, 759];

    for (i in 0...order.length) {
        var lane = order[i];

        new FlxTimer().start(i * 0.12, function(tmr) {
            showKeybind(strumGroup, lane, positions[lane] + arrowShift(lane));
        });
    }

    if (kbWarning == null) return;

    new FlxTimer().start(1.05, function(tmr) {
        showWarning(strumGroup);
    });
}

function showWarning(strumGroup) {
    var warning = kbWarning;

    warning.x = (FlxG.width - 618) / 2 + 105;

    var strumY = strumGroup.members[0].y;
    var targetY = strumY + 175;

    warning.y = strumY;
    warning.angle = 12;
    warning.alpha = 0;
    warning.visible = true;

    FlxTween.tween(warning, {y: targetY, angle: 0, alpha: 1}, 0.65, {ease: FlxEase.expoOut, onComplete: function(tween){
        new FlxTimer().start(1.8, function(tmr) {
            FlxTween.tween(warning, {y: targetY + 25, alpha: 0}, 0.65, {ease: FlxEase.quadIn, onComplete: function(tween){
                warning.visible = false;
            }});
        });
    }});
}

function showKeybind(strumGroup, lane:Int, posX:Float) {
    var strum = strumGroup.members[lane];

    if (strum == null)
        return;

    var label1 = kbLabels1[lane];
    var label2 = kbLabels2[lane];

    var finalX = posX;
    var finalY = strum.y + 120;

    label1.x = finalX + (112 - label1.width) / 2;
    label1.y = finalY - 25;
    label1.angle = 180;
    label1.alpha = 0;
    label1.visible = true;

    if (label2 != null) {
        label2.x = finalX + (112 - label2.width) / 2;
        label2.y = finalY + 5;
        label2.angle = 180;
        label2.alpha = 0;
        label2.visible = true;
    }

    FlxTween.tween(label1, {y: finalY, angle: 0, alpha: 1}, 0.38, {ease: FlxEase.expoOut});

    if (label2 != null)
        FlxTween.tween(label2, {y: finalY + 30, angle: 0, alpha: 1}, 0.38, {ease: FlxEase.expoOut});

    new FlxTimer().start(3, function(tmr) {
        FlxTween.tween(label1, {alpha: 0, y: finalY + 30}, 0.55, {ease: FlxEase.quadIn, onComplete: function(tween){
            label1.visible = false;
        }});

        if (label2 != null) {
            FlxTween.tween(label2, {alpha: 0, y: finalY + 60}, 0.55, {ease: FlxEase.quadIn, onComplete: function(tween){
                label2.visible = false;
            }});
        }
    });
}
