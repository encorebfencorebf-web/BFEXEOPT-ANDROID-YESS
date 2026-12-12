import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;

// ============================================================
//  OPTIMIZED (tanpa shader) - untuk HP low-end
// ============================================================

// ===== SETTINGS (silakan diubah) =====
var disableAntialiasing:Bool = true;   // true = lebih ringan, tepi sprite sedikit kasar
var obstacleInterval:Float = 0.3;      // aslinya 0.25
var maxObstacles:Int = 14;             // batas obstacle aktif sekaligus
var minionCullY:Float = 4000;          // minion yang jatuh melewati Y ini dihapus
var parrilaBgColor:Int = 0xFF000000;   // pengganti background shader (hitam)

// ===== TOMBOL LAYAR (fake key SPACE) =====
var btnLabel:String = "JUMP";
var btnFontSize:Int = 28;
var btnSize:Float = 100;
var btnMarginX:Float = 30;
var btnMarginY:Float = 30;
var btnExtra:Float = 20;           // area sentuh tambahan di sekeliling kotak
var btnOnlyWhenReady:Bool = true;  // true = tombol hanya muncul saat lompat bisa dipakai
var btn:FlxSprite;
var btnText:FlxText;
var btnHeld:Bool = false;
var btnPrev:Bool = false;

function btnBuild() {
    var bx:Float = FlxG.width - btnSize - btnMarginX;
    var by:Float = FlxG.height - btnSize - btnMarginY;

    btn = new FlxSprite(bx, by);
    btn.makeGraphic(Std.int(btnSize), Std.int(btnSize), 0x66FFFFFF);
    btn.scrollFactor.set(0, 0);
    btn.cameras = [camHUD];
    btn.visible = !btnOnlyWhenReady;
    add(btn);

    btnText = new FlxText(bx, by, btnSize, btnLabel, btnFontSize);
    btnText.setFormat(null, btnFontSize, 0xFFFFFFFF, "center");
    btnText.y = by + (btnSize - btnText.height) / 2;
    btnText.scrollFactor.set(0, 0);
    btnText.cameras = [camHUD];
    btnText.visible = btn.visible;
    add(btnText);
}

// true kalau ada jari/mouse yang sedang menyentuh tombol
function btnTouching():Bool {
    if (btn == null || !btn.visible) return false;

    var pts = [];
    for (t in FlxG.touches.list)
        if (t.pressed) pts.push(t.getScreenPosition(camHUD));
    if (FlxG.mouse.pressed) pts.push(FlxG.mouse.getScreenPosition(camHUD));

    var hit:Bool = false;
    for (p in pts) {
        if (p.x >= btn.x - btnExtra && p.x <= btn.x + btn.width + btnExtra
            && p.y >= btn.y - btnExtra && p.y <= btn.y + btn.height + btnExtra)
            hit = true;
        p.put();
    }
    return hit;
}

// ===== STATE =====
var seaSpeed = -3000;

var dayGroup = [];
var sunsetGroup = [];
var nightGroup = [];

var dayLayers = [];
var sunsetLayers = [];
var nightLayers = [];
var activeLayers = [];   // hanya layer di scene aktif yang digerakkan

var hasselhoffStartY:Float;
var bfStartY:Float;
var hasselhoffSineAmmount:Float = 50;
var hasselhoffSineTime:Float = 0;
var hasselhoffSineSpeed:Float = 5;
var hasselhoffActive:Bool = false;
var horrorActive:Bool = false;

var dadBaseY:Float = 0;
var dadSineTime:Float = 0;
var dadSineSpeed:Float = 5.0;
var dadSineAmount:Float = 70;

var ogStrumX:Array<Float> = [];

var phanesFloat:Bool = false;
var warriorFloat:Bool = false;

var blackOverlay:FlxSprite;

var jumpOgY:Float;
var canjump:Bool = true;

var obstacleSpawnActive:Bool = false;
var obstacleSpawnTimer:Float = 0;
var obstacles:Array<FlxSprite> = [];
var obstaclePool:Array<FlxSprite> = [];

var minionsActive:Bool = false;
var minionCullTimer:Float = 0;
var minions:Array<{spr:FlxSprite, data:{name:String, spin:Bool, goesUp:Bool}}> = [];

var minionImages:Array<{name:String, spin:Bool, goesUp:Bool}> = [
    {name:"bobdoll_brine", spin:false, goesUp:true},
    {name:"bobkiller", spin:true, goesUp:false},
    {name:"bobosome_fatal", spin:false, goesUp:true},
    {name:"buv", spin:true, goesUp:false},
    {name:"bystaxx", spin:true, goesUp:false},
    {name:"corruption", spin:false, goesUp:false},
    {name:"crisbobal", spin:true, goesUp:false},
    {name:"cucaracha", spin:true, goesUp:false},
    {name:"dpongepanti", spin:true, goesUp:false},
    {name:"dvd", spin:false, goesUp:false},
    {name:"jellyfish", spin:false, goesUp:false},
    {name:"josejuan_dbtg", spin:false, goesUp:true},
    {name:"kenny_frank", spin:false, goesUp:false},
    {name:"lover_kevin", spin:false, goesUp:true},
    {name:"luis", spin:false, goesUp:false},
    {name:"mermaid_ketchup", spin:false, goesUp:true},
    {name:"michael", spin:false, goesUp:false},
    {name:"playa", spin:false, goesUp:false},
    {name:"poja", spin:true, goesUp:false},
    {name:"popbob", spin:true, goesUp:false},
    {name:"realbob", spin:true, goesUp:false},
    {name:"retrobob", spin:true, goesUp:false},
    {name:"sanded", spin:false, goesUp:false},
    {name:"satanpants", spin:true, goesUp:false},
    {name:"spongebud", spin:false, goesUp:false},
    {name:"starved", spin:true, goesUp:false},
    {name:"temubob", spin:true, goesUp:false},
    {name:"triste_lord", spin:false, goesUp:false},
    {name:"trong", spin:true, goesUp:false},
    {name:"tryson", spin:false, goesUp:false},
    {name:"usa", spin:false, goesUp:false},
    {name:"void", spin:false, goesUp:true}
];

// ============================================================
//  HELPERS
// ============================================================

function setSeaSpeed(value, time) {
    value = Std.parseFloat(value);
    time = Std.parseFloat(time);

    FlxTween.num(seaSpeed, value, time, { ease: FlxTween.quadOut }, function(v:Float) {
        seaSpeed = v;
    });
}

function getWidth(spr) {
    return spr.frameWidth * spr.scale.x;
}

// Tampilkan / sembunyikan satu scene. Yang disembunyikan juga di-nonaktifkan (visible + active = false)
function setGroup(group, on:Bool) {
    for (i in 0...group.length) {
        var s = group[i];
        s.alpha = on ? 1 : 0;
        s.visible = on;
        s.active = on;
    }
}

function applyAA(group) {
    if (!disableAntialiasing) return;
    for (i in 0...group.length)
        group[i].antialiasing = false;
}

function fadeHide(spr, time:Float) {
    FlxTween.tween(spr, {alpha: 0}, time, {
        ease: FlxEase.linear,
        onComplete: function(_) {
            spr.visible = false;
            spr.active = false;
        }
    });
}

function fadeHideAll(list, time:Float) {
    for (i in 0...list.length)
        fadeHide(list[i], time);
}

function makeLayer(sprites, factor:Float) {
    var w = getWidth(sprites[0]);
    var baseX = sprites[0].x;
    for (i in 0...sprites.length)
        sprites[i].x = baseX + w * i;
    return { sprites: sprites, width: w, speedFactor: factor };
}

// dx = seaSpeed * elapsed (dihitung sekali per frame)
function moveLayer(layer, dx:Float) {
    var w = layer.width;
    var sprites = layer.sprites;
    var n = sprites.length;
    var step = dx * layer.speedFactor;

    for (i in 0...n) {
        var spr = sprites[i];
        spr.x += step;

        if (step < 0) {
            if (spr.x + w < -w)
                spr.x += w * n;
        } else {
            if (spr.x > FlxG.width + w)
                spr.x -= w * n;
        }
    }
}

// ===== Obstacle (object pooling, tidak membuat sprite baru terus-menerus) =====
function makeObstacle() {
    var obs = new FlxSprite();
    obs.loadGraphic(Paths.image("obstucalo"));
    if (disableAntialiasing) obs.antialiasing = false;
    obs.visible = false;
    obs.active = false;
    insert(members.indexOf(space), obs);
    return obs;
}

function spawnObstacle() {
    if (obstacles.length >= maxObstacles) return;

    var obs = obstaclePool.length > 0 ? obstaclePool.pop() : makeObstacle();

    obs.visible = true;
    obs.active = true;

    obs.x = 3000;
    obs.y = FlxG.random.float(-450, -1000);
    obs.velocity.x = FlxG.random.float(-2500, -2000);
    obs.angle = FlxG.random.float(0, 360);
    obs.angularVelocity = FlxG.random.float(-60, 60);

    obstacles.push(obs);
}

function recycleObstacles() {
    var i = obstacles.length - 1;
    while (i >= 0) {
        var obs = obstacles[i];
        if (obs.x < -obs.width - 4000) {
            obs.visible = false;
            obs.active = false;
            obstacles.splice(i, 1);
            obstaclePool.push(obs);
        }
        i--;
    }
}

// ===== Minions =====
function createMinions() {
    var padding = 200;
    var insertIdx = members.indexOf(sea2);

    for (data in minionImages) {
        var spr = new FlxSprite();
        spr.loadGraphic(Paths.image("minions/" + data.name));
        if (disableAntialiasing) spr.antialiasing = false;

        var placed = false;
        var attempts = 0;

        while (!placed && attempts < 40) {
            spr.x = FlxG.random.float(-3000, 1300);

            if (!data.goesUp)
                spr.y = FlxG.random.float(-9000, -2500);
            else
                spr.y = FlxG.random.float(-500, -200);

            if (data.name == "josejuan_dbtg") {
                spr.x = -3000;
                spr.y = -300;
            }

            placed = true;

            for (other in minions) {
                if (spr.x < other.spr.x + other.spr.width + padding &&
                    spr.x + spr.width + padding > other.spr.x &&
                    spr.y < other.spr.y + other.spr.height + padding &&
                    spr.y + spr.height + padding > other.spr.y) {
                    placed = false;
                    break;
                }
            }

            attempts++;
        }

        spr.velocity.set(0, 0);

        if (data.spin)
            spr.angularVelocity = FlxG.random.float(-360, 360);
        else {
            spr.angularVelocity = 0;
            spr.angle = 0;
        }

        insert(insertIdx, spr);
        insertIdx++;

        spr.alpha = 0;
        spr.visible = false;
        spr.active = false;

        minions.push({spr: spr, data: data});
    }
}

function startMinions() {
    for (m in minions) {
        var spr = m.spr;
        spr.alpha = 1;
        spr.visible = true;
        spr.active = true;

        if (!m.data.goesUp)
            spr.velocity.y = FlxG.random.float(400, 500);
        else if (m.data.name == "josejuan_dbtg")
            spr.velocity.y = 0;
        else
            spr.velocity.y = FlxG.random.float(-40, -100);

        if (m.data.name == "usa")
            spr.velocity.x = FlxG.random.float(-50, -100);
        else if (m.data.name == "lover_kevin")
            spr.velocity.x = FlxG.random.float(50, 100);
        else if (m.data.name == "josejuan_dbtg")
            spr.velocity.x = 200;
        else
            spr.velocity.x = FlxG.random.float(-50, 50);
    }
    minionsActive = true;
}

// Hapus minion yang sudah jatuh jauh di luar layar
function cullMinions() {
    var i = minions.length - 1;
    while (i >= 0) {
        var spr = minions[i].spr;
        if (spr.y > minionCullY) {
            remove(spr);
            spr.destroy();
            minions.splice(i, 1);
        }
        i--;
    }
}

// ============================================================
//  CREATE
// ============================================================

function create() {
    nick = new FlxSprite();
    nick.loadGraphic(Paths.image('logos/nick'));
    nick.scale.set(0.08, 0.08);
    nick.updateHitbox();
    nick.alpha = 0.8;
    nick.scrollFactor.set(0, 0);
    nick.cameras = [camHUD];

    nick.x = FlxG.width - nick.width - 30;
    nick.y = FlxG.height - nick.height - 30;

    add(nick);
}

function postCreate() {
    camGame.bgColor = FlxColor.BLACK;
    dadBaseY = dad.y;
    hasselhoffStartY = hasselhoff.y;
    bfStartY = boyfriend.y;

    obstucalo.x += 2000;

    // ----- Grup scene -----
    dayGroup = [
        sea0, sea1, sea2, sea3, sea4, sea5, sea6, sea7, sea8, sea9, sea10, sea11,
        clouds1, clouds2, clouds3, clouds4, clouds5, clouds6, clouds7, clouds8, clouds9,
        patrickHouse, island, pineapple, krusty, fondo
    ];

    sunsetGroup = [
        atardecer_sea0, atardecer_sea1, atardecer_sea2, atardecer_sea3, atardecer_sea4, atardecer_sea5,
        atardecer_sea6, atardecer_sea7, atardecer_sea8, atardecer_sea9, atardecer_sea10, atardecer_sea11,
        atardecer_clouds1, atardecer_clouds2, atardecer_clouds4, atardecer_clouds5, atardecer_clouds7, atardecer_clouds8,
        atardecer_patrickHouse, atardecer_island, atardecer_pineapple, atardecer_krusty,
        atardecer_fondo, atardecer_sol
    ];

    nightGroup = [
        noche_sea0, noche_sea1, noche_sea2, noche_sea3, noche_sea4, noche_sea5,
        noche_sea6, noche_sea7, noche_sea8, noche_sea9, noche_sea10, noche_sea11,
        noche_clouds1, noche_clouds2, noche_clouds4, noche_clouds5, noche_clouds7, noche_clouds8,
        noche_patrickHouse, noche_island, noche_pineapple, noche_krusty,
        noche_fondo
    ];

    // ----- Layer (hanya yang bergerak masuk list; awan speed 0 cukup diposisikan sekali) -----
    var staticLayers = [
        makeLayer([clouds1, clouds4, clouds7], 0),
        makeLayer([clouds2, clouds5, clouds8], 0),
        makeLayer([clouds3, clouds6, clouds9], 0),
        makeLayer([atardecer_clouds1, atardecer_clouds4, atardecer_clouds7], 0),
        makeLayer([atardecer_clouds2, atardecer_clouds5, atardecer_clouds8], 0),
        makeLayer([noche_clouds1, noche_clouds4, noche_clouds7], 0),
        makeLayer([noche_clouds2, noche_clouds5, noche_clouds8], 0)
    ];
    for (i in 0...staticLayers.length)
        moveLayer(staticLayers[i], 0);

    dayLayers = [
        makeLayer([krusty, patrickHouse, island, pineapple], 0.5),
        makeLayer([sea0, sea4, sea8], 0.4),
        makeLayer([sea1, sea5, sea9], 0.6),
        makeLayer([sea2, sea6, sea10], 0.8),
        makeLayer([sea3, sea7, sea11], 1.0)
    ];

    sunsetLayers = [
        makeLayer([atardecer_krusty, atardecer_patrickHouse, atardecer_island, atardecer_pineapple], 0.5),
        makeLayer([atardecer_sea0, atardecer_sea4, atardecer_sea8], 0.4),
        makeLayer([atardecer_sea1, atardecer_sea5, atardecer_sea9], 0.6),
        makeLayer([atardecer_sea2, atardecer_sea6, atardecer_sea10], 0.8),
        makeLayer([atardecer_sea3, atardecer_sea7, atardecer_sea11], 1.0)
    ];

    nightLayers = [
        makeLayer([noche_krusty, noche_patrickHouse, noche_island, noche_pineapple], 0.5),
        makeLayer([noche_sea0, noche_sea4, noche_sea8], 0.4),
        makeLayer([noche_sea1, noche_sea5, noche_sea9], 0.6),
        makeLayer([noche_sea2, noche_sea6, noche_sea10], 0.8),
        makeLayer([noche_sea3, noche_sea7, noche_sea11], 1.0)
    ];

    activeLayers = [];

    // ----- Strum -----
    ogStrumX = [];
    for (strum in playerStrums.members)
        ogStrumX.push(strum.x);

    // ----- Sembunyikan semua scene (visible + active false) -----
    applyAA(dayGroup);
    applyAA(sunsetGroup);
    applyAA(nightGroup);
    setGroup(dayGroup, false);
    setGroup(sunsetGroup, false);
    setGroup(nightGroup, false);

    rock.alpha = 0;
    hasselhoff.alpha = 0;
    hasselhoff.visible = false;
    horror_bob.alpha = 0;
    horror_bob.visible = false;

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.visible = false;
    iconP2.visible = false;
    warriorFloat = true;
    red.alpha = 0;

    // ----- Minion & obstacle pool -----
    createMinions();
    for (i in 0...12)
        obstaclePool.push(makeObstacle());

    // ----- Overlay hitam (1x1 di-scale, hemat memori dibanding bitmap 1280x720) -----
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    jumpOgY = space.y;
    space.y += 900;
    space.alpha = 0;
    space.visible = false;

    // tombol layar dibuat paling akhir supaya berada di atas overlay lain
    btnBuild();
}

// ============================================================
//  UPDATE
// ============================================================

function update(elapsed) {
    // --- Dad float ---
    if (phanesFloat) {
        dadSineTime += elapsed * dadSineSpeed;
        dad.y = dadBaseY + Math.sin(dadSineTime) * dadSineAmount;
    }

    // --- Layer: hanya scene aktif ---
    var n = activeLayers.length;
    if (n > 0) {
        var dx = seaSpeed * elapsed;
        for (i in 0...n)
            moveLayer(activeLayers[i], dx);
    }

    // --- Float hasselhoff / horror_bob / boyfriend (sin & cos dihitung sekali) ---
    hasselhoffSineTime += elapsed * hasselhoffSineSpeed;

    if (hasselhoffActive || horrorActive || warriorFloat) {
        var s = Math.sin(hasselhoffSineTime) * hasselhoffSineAmmount;

        if (hasselhoffActive || horrorActive) {
            var a = Math.cos(hasselhoffSineTime) * 2;

            if (hasselhoffActive) {
                hasselhoff.y = hasselhoffStartY + s;
                hasselhoff.angle = a;
            }
            if (horrorActive) {
                horror_bob.y = hasselhoffStartY + s - 160;
                horror_bob.angle = a;
            }
        }

        if (warriorFloat)
            boyfriend.y = bfStartY + s;
    }

    // --- Obstacle ---
    if (obstacleSpawnActive) {
        obstacleSpawnTimer += elapsed;

        if (obstacleSpawnTimer >= obstacleInterval) {
            obstacleSpawnTimer = 0;
            spawnObstacle();
        }
    }

    if (obstacles.length > 0)
        recycleObstacles();

    // --- Minion cull (dicek 1x per detik) ---
    if (minionsActive) {
        minionCullTimer += elapsed;
        if (minionCullTimer >= 1) {
            minionCullTimer = 0;
            cullMinions();
        }
    }

    // --- Tombol layar + keyboard (fake key SPACE) ---
    if (btn == null) btnBuild(); // cadangan kalau postCreate berhenti sebelum tombol dibuat
    btnPrev = btnHeld;

    if (btnOnlyWhenReady) {
        var show = canjump && space.visible; // hanya muncul saat fase lompat (step 1376-1504)
        btn.visible = show;
        btnText.visible = show;
    }

    btnHeld = btnTouching();
    btn.alpha = btnHeld ? 1 : 0.55;
    btnText.alpha = btnHeld ? 1 : 0.8;

    if (canjump && (FlxG.keys.justPressed.SPACE || (btnHeld && !btnPrev)))
        boyfriend.playAnim("jump", false);
}

// ============================================================
//  STRUMLINE HELPERS
// ============================================================

function tweenPlayerStrumlineCustom(
    centerX:Float,
    offsets:Array<Float>,
    duration:Float = 0.5,
    ease = FlxEase.expoOut
) {
    var firstStrum = playerStrums.members[0];
    if (firstStrum == null) return;

    var leftEdge:Float = Math.POSITIVE_INFINITY;
    var rightEdge:Float = Math.NEGATIVE_INFINITY;

    for (i in 0...offsets.length) {
        var strum = playerStrums.members[i];
        if (strum == null) continue;

        var left = offsets[i];
        var right = offsets[i] + strum.width;

        if (left < leftEdge) leftEdge = left;
        if (right > rightEdge) rightEdge = right;
    }

    var visualCenter = (leftEdge + rightEdge) / 2;
    var correction = centerX - visualCenter;

    for (i in 0...playerStrums.members.length) {
        var strum = playerStrums.members[i];
        if (strum == null || offsets[i] == null) continue;

        FlxTween.tween(strum, {
            x: offsets[i] + correction
        }, duration, { ease: ease });
    }
}

function resetPlayerStrumline(duration:Float = 0.5, ease = FlxEase.expoOut) {
    if (ogStrumX.length < 4) return;

    for (i in 0...playerStrums.members.length) {
        var strum = playerStrums.members[i];
        if (strum == null) continue;

        FlxTween.tween(strum, {
            x: ogStrumX[i]
        }, duration, { ease: ease });
    }
}

function fadeOutStrumline(id:Int, duration:Float = 1) {
    var line = strumLines.members[id];
    if (line == null) return;

    for (strum in line.members) {
        if (strum == null) continue;

        FlxTween.tween(strum, { alpha: 0 }, duration, {
            ease: FlxEase.quadOut
        });
    }
    line.visible = false;
}

function fadeInStrumline(id:Int, duration:Float = 1) {
    var line = strumLines.members[id];
    if (line == null) return;

    line.visible = true;

    for (strum in line.members) {
        if (strum == null) continue;

        strum.visible = true;
        strum.alpha = 0;

        FlxTween.tween(strum, { alpha: 1 }, duration, {
            ease: FlxEase.quadOut
        });
    }
}

function resetStrumXByID(id:Int, duration:Float = 0.2) {
    if (ogStrumX[id] == null) return;

    tweenStrumByID(id, ogStrumX[id], -1, duration);
}

function tweenStrumByID(
    id:Int,
    targetX:Float,
    targetY:Float = -1,
    duration:Float = 0.5,
    ease = FlxEase.expoOut,
    ?onComplete:Void->Void
) {
    var strum = playerStrums.members[id];
    if (strum == null) return;

    var props:Dynamic = { x: targetX };
    if (targetY != -1) props.y = targetY;

    FlxTween.tween(strum, props, duration, {
        ease: ease,
        onComplete: function(_) {
            if (onComplete != null) onComplete();
        }
    });
}

// ============================================================
//  STEP HIT
// ============================================================

function stepHit(curStep:Int) {
    switch (curStep) {
        case 5:
            FlxTween.tween(blackOverlay, { alpha: 0 }, 1.5, {
                onComplete: function(twn:FlxTween) {
                    remove(blackOverlay);
                    blackOverlay.destroy();
                }
            });
            obstacleSpawnActive = false;
            tweenPlayerStrumlineCustom(FlxG.width / 2, [-300, -150, 150, 300], 1, FlxEase.quadOut);

        case 198:
            healthBar.alpha = 0;
            healthBarBG.alpha = 0;

        case 456:
            FlxTween.tween(red, {alpha: 1}, 1, {ease: FlxEase.expoIn});

        case 472:
            resetPlayerStrumline(0.03);
            setGroup(dayGroup, true);
            activeLayers = dayLayers;

            rock.alpha = 0;
            hasselhoff.alpha = 1;
            hasselhoff.visible = true;
            hasselhoffActive = true;

            healthBar.alpha = 1;
            healthBarBG.alpha = 1;
            iconP1.visible = true;
            iconP2.visible = true;
            red.alpha = 0;
            phanesFloat = true;
            marco.alpha = 0;

        case 1112:
            startMinions();

        case 1376:
            space.visible = true;
            FlxTween.tween(space, {y: jumpOgY}, 2, {ease: FlxEase.quadInOut});
            FlxTween.tween(space, {alpha: 1}, 2, {ease: FlxEase.quadInOut});
            boyfriend.cameraOffset.x += 600;
            obstacleSpawnActive = true;

        case 1504:
            canjump = false;
            FlxTween.tween(space, {y: space.y + 150, angle: 15}, 4, {ease: FlxEase.quadOut});

        case 1552:
            FlxTween.tween(space, {alpha: 0}, 6, {
                ease: FlxEase.quadInOut,
                onComplete: function(_) {
                    space.visible = false;
                }
            });

        case 1624:
            FlxTween.tween(obstucalo, {x: obstucalo.x - 2000}, 0.8, {ease: FlxEase.linear});

        case 1632:
            obstucalo.alpha = 0;
            obstacleSpawnActive = false;

            setGroup(dayGroup, false);
            activeLayers = [];

            rock.alpha = 0;
            hasselhoff.alpha = 0;
            hasselhoff.visible = false;
            hasselhoffActive = false;

            healthBar.alpha = 0;
            healthBarBG.alpha = 0;
            red.alpha = 0;
            phanesFloat = false;
            warriorFloat = false;
            iconP1.visible = false;
            iconP2.visible = false;

        case 2252:
            iconP1.visible = true;
            iconP2.visible = true;
            parrila2.alpha = 1;
            parrila1.alpha = 1;
            players_1.alpha = 1;
            players_2.alpha = 1;
            players_3.alpha = 1;
            camGame.bgColor = parrilaBgColor;   // pengganti background shader

        case 2456:
            parrila2.alpha = 0;
            parrila1.alpha = 0;
            players_1.alpha = 0;
            players_2.alpha = 0;
            players_3.alpha = 0;

            look_phanes.alpha = 1;
            look_phanes_eyes.alpha = 1;
            look_warrior.alpha = 1;
            camGame.bgColor = FlxColor.BLACK;

        case 2670:
            look_phanes.alpha = 0;
            look_phanes_eyes.alpha = 0;
            look_warrior.alpha = 0;

            healthBar.alpha = 1;
            healthBarBG.alpha = 1;
            iconP1.visible = true;
            iconP2.visible = true;
            phanesFloat = true;
            warriorFloat = true;

            setGroup(sunsetGroup, true);
            activeLayers = sunsetLayers;

            FlxTween.tween(atardecer_sol, {y: atardecer_sol.y + 300}, 120, {ease: FlxEase.linear});

            horror_bob.alpha = 1;
            horror_bob.visible = true;
            horrorActive = true;

        case 3180:
            setGroup(sunsetGroup, false);
            camGame.bgColor = FlxColor.WHITE;

            setGroup(nightGroup, true);
            activeLayers = nightLayers;
            obstacleSpawnActive = true;

            FlxTween.tween(horror_bob, {alpha: 0}, 2, {
                ease: FlxEase.linear,
                onComplete: function(_) {
                    horror_bob.visible = false;
                    horrorActive = false;
                }
            });

        case 3248:
            fadeHideAll([noche_patrickHouse, noche_island, noche_pineapple, noche_krusty], 2);

        case 3264:
            fadeHideAll([noche_clouds8, noche_clouds7, noche_clouds5, noche_clouds4, noche_clouds2, noche_clouds1], 2);

        case 3311:
            fadeHide(noche_fondo, 5);

        case 3436:
            fadeHideAll([noche_sea11, noche_sea10, noche_sea9], 2);

        case 3488:
            fadeHideAll([noche_sea8, noche_sea7, noche_sea6], 2);

        case 3504:
            fadeHideAll([noche_sea5, noche_sea4, noche_sea3, noche_sea2, noche_sea1, noche_sea0], 2);
            obstacleSpawnActive = false;

        case 3536:
            phanesFloat = false;
            warriorFloat = false;
            activeLayers = [];

        case 3548:
            FlxTween.tween(healthBar, {alpha: 0}, 0.5, {ease: FlxEase.linear});
            FlxTween.tween(healthBarBG, {alpha: 0}, 0.5, {ease: FlxEase.linear});
            FlxTween.tween(iconP1, {alpha: 0}, 0.5, {ease: FlxEase.linear});
            FlxTween.tween(iconP2, {alpha: 0}, 0.5, {ease: FlxEase.linear});

        case 3557:
            FlxTween.tween(boyfriend, {x: boyfriend.x + 600}, 1, {ease: FlxEase.linear});

        case 3566:
            healthBar.alpha = 0;
            healthBarBG.alpha = 0;
            iconP1.visible = false;
            iconP2.visible = false;

        case 3584:
            boyfriend.y = -270;
            boyfriend.x -= 600;
            dad.y = -270;

        case 3824:
            papeles.alpha = 1;

        case 4080:
            dad.cameraOffset.y -= 1400;

        case 4124:
            saveSongScore();

        case 4128:
            camGame.bgColor = FlxColor.BLACK;
            FlxG.switchState(new ModState("AfterCorreCorre"));
    }
}

// ============================================================
//  DESTROY
// ============================================================

function destroy() {
    if (btn != null) btn.destroy();
    if (btnText != null) btnText.destroy();
}
