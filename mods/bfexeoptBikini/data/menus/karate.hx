import flixel.input.keyboard.FlxKey;
import openfl.display.BlendMode;

var camStrumOpp:FlxCamera;
var camStrumMtt:FlxCamera;
var camStrumPly:FlxCamera;
var blackOverlay:FlxSprite;
var mattFirstX:Float;
var matt;
var bf;
var elespiritu;
var zarriornight;

var espiritoso:Bool = false;
var canShake:Bool = false;
var verySHAKE:Bool = false;
var use6KControls:Bool = false;

// =====================================================================
// SKIN 6K + HITBOX 6 (plusleft / plusright)
// =====================================================================
// skin rempalago dihapus (bug) -> pakai skin bawaan stage/engine

// =====================================================================
// CACHE LANE (hitung sekali, bukan tiap note)
// =====================================================================
var laneMap:Map<Int, Int> = [];
var laneBuilt:Map<Int, Bool> = [];

var sixKeyLines = [1];
var fourKeyMap = [0, 2, 1, 3, -1, -1];
var sixKeyMap  = [0, 2, 1, 3, 2, 1];

function keyHeld(c, k:Int):Bool {
    if (k == 0) return c.NOTE_LEFT;
    if (k == 1) return c.NOTE_UP;
    if (k == 2) return c.NOTE_DOWN;
    if (k == 3) return c.NOTE_RIGHT;
    return false;
}

function keyDown(c, k:Int):Bool {
    if (k == 0) return c.NOTE_LEFT_P;
    if (k == 1) return c.NOTE_UP_P;
    if (k == 2) return c.NOTE_DOWN_P;
    if (k == 3) return c.NOTE_RIGHT_P;
    return false;
}

function keyUp(c, k:Int):Bool {
    if (k == 0) return c.NOTE_LEFT_R;
    if (k == 1) return c.NOTE_UP_R;
    if (k == 2) return c.NOTE_DOWN_R;
    if (k == 3) return c.NOTE_RIGHT_R;
    return false;
}

// =====================================================================
// TOUCH 6 LANE BUATAN SENDIRI (tanpa hitbox engine, tanpa sprite, tanpa kamera)
// Layar dibagi 6 kolom sama lebar. Urutan kolom -> lane:
//   kiri(0), bawah(1), plusleft(4), plusright(5), atas(2), kanan(3)
// =====================================================================
var useTouch:Bool = false;                 // aktif setelah step 1841, hanya di HP
var touchColumns = [0, 1, 4, 5, 2, 3];    // kolom layar -> lane
var touchHeld = [false, false, false, false, false, false];
var touchPrev = [false, false, false, false, false, false];
var pauseZoneW:Float = 140;                // sentuhan di pojok kanan atas diabaikan (tombol pause)
var pauseZoneH:Float = 90;

// Visual 6 zona sentuh: 6 sprite 1x1 piksel yang di-scale (hampir tanpa memori)
// Urutan warna per kolom layar: kiri, bawah, plusleft, plusright, atas, kanan
var touchZones = [];
var zoneColors = [0xC24B99, 0x00FFFF, 0xFFD700, 0xFF8C00, 0x12FA05, 0xF9393F];
var zoneIdleAlpha:Float = 0.10;
var zonePressAlpha:Float = 0.38;

function buildTouchZones() {
    if (touchZones.length == 6) return;

    var w:Float = FlxG.width / 6;

    for (c in 0...6) {
        var z = new FlxSprite(0, 0);
        z.makeGraphic(1, 1, FlxColor.WHITE);
        z.setGraphicSize(Math.ceil(w) - 4, FlxG.height);
        z.updateHitbox();
        z.x = c * w + 2;
        z.y = 0;
        z.color = zoneColors[c];
        z.alpha = zoneIdleAlpha;
        z.scrollFactor.set(0, 0);
        z.cameras = [camHUD];
        add(z);
        touchZones.push(z);
    }
}

function startTouch6() {
    try {
        useTouch = FlxG.onMobile;
    } catch (e:Dynamic) {
        useTouch = false;
    }

    if (!useTouch) return;

    // sembunyikan hitbox 4 bawaan: hanya visual, input-nya tidak dipakai lagi
    try {
        for (h in mobileManager.hitboxes) {
            h.visible = false;
        }
    } catch (e:Dynamic) {}

    // gambar 6 hitbox buatan sendiri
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

    for (t in FlxG.touches.list) {
        if (t == null || !t.pressed) continue;

        var x:Float = t.screenX;
        var y:Float = t.screenY;

        // lewati area tombol pause
        if (x > w - pauseZoneW && y < pauseZoneH) continue;

        var col:Int = Math.floor(x / w * 6);
        if (col < 0) col = 0;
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
    if (useTouch && use6KControls)
        readTouches();
}

function lanePressed(line, lane:Int):Bool {
    if (useTouch && use6KControls) return touchHeld[lane];
    return keyHeld(line.controls, use6KControls ? sixKeyMap[lane] : fourKeyMap[lane]);
}

function laneJustPressed(line, lane:Int):Bool {
    if (useTouch && use6KControls) return touchHeld[lane] && !touchPrev[lane];
    return keyDown(line.controls, use6KControls ? sixKeyMap[lane] : fourKeyMap[lane]);
}

function laneJustReleased(line, lane:Int):Bool {
    if (useTouch && use6KControls) return !touchHeld[lane] && touchPrev[lane];
    return keyUp(line.controls, use6KControls ? sixKeyMap[lane] : fourKeyMap[lane]);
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

// Bangun peta lane SEKALI per strumline.
// Ringan: tanpa Map string, tanpa sort kalau chart sudah urut, hanya simpan note lane 4/5.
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

function postCreate() {
    matt = strumLines.members[2].characters[0];
    bf = strumLines.members[1].characters[0];

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1280, 720, FlxColor.BLACK);
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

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

    var playerLine = strumLines.members[1];

    for (strum in playerLine.members)
    {
        var lane = strum.ID;

        strum.getPressed = function(line)
        {
            return lanePressed(line, lane);
        };

        strum.getJustPressed = function(line)
        {
            return laneJustPressed(line, lane);
        };

        strum.getJustReleased = function(line)
        {
            return laneJustReleased(line, lane);
        };
    }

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
    elespiritu.alpha = 0;

    // Hitung peta lane di awal supaya tidak lag saat lagu jalan
    if (FlxG.save.data.mech == true)
        for (id in sixKeyLines)
            buildLaneMap(id);
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 10:
            round2.cameras = [camHUD];
            strumLines.members[1].members[4].alpha = 0;
            strumLines.members[1].members[5].alpha = 0;
        case 64:
            // bebaskan memori gambar 1280x720
            blackOverlay.alpha = 0;
            blackOverlay.visible = false;
            remove(blackOverlay, true);
            blackOverlay.destroy();
            blackOverlay = null;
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

            round2.visible = true;
            FlxTween.tween(round2, {alpha : 1}, .2, {ease: FlxEase.quadOut});
            FlxTween.tween(round2, {y : round2.y - 125}, 1, {ease: FlxEase.quadOut});
        case 3035:
            FlxTween.tween(round2, {alpha : 0}, .5, {ease: FlxEase.quadOut, onComplete: function(_){
                round2.visible = false;
            }});
        case 3421:
            FlxTween.tween(elespiritu, {alpha : 1}, .5, {ease: FlxEase.quadOut});
        case 3546:
            canShake = false;
            FlxTween.tween(camHUD, {alpha : 0}, 1, {ease: FlxEase.quadOut});
            FlxTween.tween(camStrumPly, {alpha : 0}, 1, {ease: FlxEase.quadOut});
        case 3554:
            FlxTween.tween(elespiritu, {alpha : 0}, .5, {ease: FlxEase.quadOut});
        case 3721:
            FlxTween.tween(camHUD, {alpha : 1}, 1, {ease: FlxEase.quadOut});
            jeepeta.alpha = 1;
            healthBar.alpha = 0;
            healthBarBG.alpha = 0;
            iconP1.alpha = 0;
            iconP2.alpha = 0;
            scoreTxt.alpha = 0;
            accuracyTxt.alpha = 0;
            missesTxt.alpha = 0;
    }

    if (FlxG.save.data.mech == true) { // NO MECHANICS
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
                startTouch6();

                FlxTween.tween(camStrumOpp, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
                FlxTween.tween(camStrumMtt, {alpha : 0, x : -200}, .45);
                FlxTween.tween(comboGroup, {x : 115}, .55, {ease: FlxEase.expoOut});
                FlxTween.tween(camStrumPly, {x : camStrumPly.x - 310}, .5, {ease: FlxEase.expoOut});

                var pl = strumLines.members[1];
                FlxTween.tween(pl.members[0], {x : 425}, .5, {ease: FlxEase.expoOut});
                FlxTween.tween(pl.members[1], {x : 539}, .5, {ease: FlxEase.expoOut});
                FlxTween.tween(pl.members[2], {x : 869}, .5, {ease: FlxEase.expoOut});
                FlxTween.tween(pl.members[3], {x : 983}, .5, {ease: FlxEase.expoOut});
                FlxTween.tween(pl.members[4], {alpha : 1, x : 647}, .5, {ease: FlxEase.expoOut});
                FlxTween.tween(pl.members[5], {alpha : 1, x : 759}, .5, {ease: FlxEase.expoOut});

                new FlxTimer().start(0.52, function(tmr) {
                    show6KKeybinds(strumLines.members[1]);
                });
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

function onNoteHit(event) {
    if (event.character != bf)
    {
        if (!canShake) return;

        var damage:Float = verySHAKE ? 0.02 : 0.01;
        var shakeIntensity:Float = verySHAKE ? 0.0045 : 0.0015;

        FlxG.camera.shake(shakeIntensity, 0.1);
        if (FlxG.save.data.mech != true) {
            health = Math.max(0.32, health - damage);
        }
    }
}

function onNoteCreation(event) {
    // keluar cepat untuk strumline non-6K
    if (!sixKeyLines.contains(event.strumLineID)) return;

    if (FlxG.save.data.mech != true) return;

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

function show6KKeybinds(strumGroup) {
    // Touch 6 aktif (HP): label keyboard & peringatan tidak dipakai
    if (useTouch) return;

    var order = [0, 1, 4, 5, 2, 3];

    var positions = [
        425,
        539,
        869,
        983,
        647,
        759
    ];

    for (i in 0...order.length) {
        var lane = order[i];

        new FlxTimer().start(i * 0.12, function(tmr) {
            spawn6KKeybind(strumGroup, lane, positions[lane]);
        });
    }

    if (FlxG.save.data.clearedSongs != null && FlxG.save.data.clearedSongs.indexOf("rempalago") != -1)
        return;

    new FlxTimer().start(1.05, function(tmr) {
        var warning = new FunkinText(0, 0, 618, "UP & DOWN HIT 2 LANES", 48, true);

        warning.font = Paths.font("KrabbyPatty.otf");
        warning.color = FlxColor.WHITE;
        warning.borderSize = 2;
        warning.borderColor = FlxColor.BLACK;
        warning.alignment = "center";
        warning.antialiasing = true;
        warning.updateHitbox();

        warning.x = (FlxG.width - 618) / 2 + 105;

        var strumY = strumGroup.members[0].y;
        var targetY = strumY + 175;

        warning.y = strumY;
        warning.angle = 12;
        warning.alpha = 0;

        warning.cameras = strumGroup.cameras;

        var state = PlayState.instance;
        var layer = state.members.indexOf(strumLines);

        if (layer >= 0)
            state.insert(layer, warning);
        else
            state.add(warning);

        FlxTween.tween(warning, {y: targetY, angle: 0, alpha: 1}, 0.65, {ease: FlxEase.expoOut, onComplete: function(tween){
            new FlxTimer().start(1.8, function(tmr) {
                FlxTween.tween(warning, {y: targetY + 25, alpha: 0}, 0.65, {ease: FlxEase.quadIn, onComplete: function(tween){
                    state.remove(warning, true);
                    warning.destroy();
                }});
            });
        }});
    });
}

function spawn6KKeybind(strumGroup, lane:Int, posX:Float) {
    var strum = strumGroup.members[lane];

    if (strum == null)
        return;

    var names = getKeyNames(sixKeyMap[lane]);
    var firstKey = names[0];
    var secondKey = names[1];

    var state = PlayState.instance;

    var finalX = posX;
    var finalY = strum.y + 120;

    var label1 = new FunkinText(0, 0, 180, firstKey, 30, true);

    label1.font = Paths.font("KrabbyPatty.otf");
    label1.color = FlxColor.WHITE;
    label1.borderSize = 2;
    label1.borderColor = FlxColor.BLACK;
    label1.alignment = "center";
    label1.antialiasing = true;
    label1.updateHitbox();

    label1.x = finalX + (112 - label1.width) / 2;
    label1.y = finalY - 25;
    label1.angle = 180;
    label1.alpha = 0;
    label1.cameras = strumGroup.cameras;

    var label2 = null;

    if (secondKey != "") {
        label2 = new FunkinText(0, 0, 180, secondKey, 20, true);

        label2.font = Paths.font("KrabbyPatty.otf");
        label2.color = FlxColor.WHITE;
        label2.borderSize = 2;
        label2.borderColor = FlxColor.BLACK;
        label2.alignment = "center";
        label2.antialiasing = true;
        label2.updateHitbox();

        label2.x = finalX + (112 - label2.width) / 2;
        label2.y = finalY + 5;
        label2.angle = 180;
        label2.alpha = 0;
        label2.cameras = strumGroup.cameras;
    }

    var layer = state.members.indexOf(strumLines);

    if (layer >= 0) {
        state.insert(layer, label1);

        if (label2 != null)
            state.insert(layer, label2);
    } else {
        state.add(label1);

        if (label2 != null)
            state.add(label2);
    }

    FlxTween.tween(label1, {y: finalY, angle: 0, alpha: 1}, 0.38, {ease: FlxEase.expoOut});

    if (label2 != null) {
        FlxTween.tween(label2, {y: finalY + 30, angle: 0, alpha: 1}, 0.38, {ease: FlxEase.expoOut});
    }

    new FlxTimer().start(3, function(tmr) {
        FlxTween.tween(label1, {alpha: 0, y: finalY + 30}, 0.55, {ease: FlxEase.quadIn, onComplete: function(tween){
            state.remove(label1, true);
            label1.destroy();
        }});

        if (label2 != null) {
            FlxTween.tween(label2, {alpha: 0, y: finalY + 60}, 0.55, {ease: FlxEase.quadIn, onComplete: function(tween){
                state.remove(label2, true);
                label2.destroy();
            }});
        }
    });
}
