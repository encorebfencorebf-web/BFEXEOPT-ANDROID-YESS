import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import openfl.display.BlendMode;

var sabotage:FlxSprite;

// LAYAR HITAM (penutup layar penuh)
var layarHitam:FlxSprite = null;

// ---------------------------------------------------------------------
// KUALITAS OTOMATIS (pengganti mode lowEnd)
// Mulai dari efek penuh. Kalau FPS terus turun, efek berat dimatikan
// bertahap dan otomatis. Tidak perlu diatur manual.
//   level 0 = penuh (tampilan sama persis dengan versi asli)
//   level 1 = efek kamera ekstra mati, serpihan dikurangi, antialiasing efek mati
//   level 2 = serpihan minimum, antialiasing sprite stage mati
// ---------------------------------------------------------------------
var qLevel:Int = 0;
var qAA:Bool = true;
var fxExtra:Bool = true;
var maxShards:Int = 14;
var shardCap:Int = 40;
var graceTime:Float = 6;
var fpsTimer:Float = 0;
var fpsFrames:Int = 0;
var lagWindows:Int = 0;

// true  = sprite yang sudah selesai dipakai dibuang dari memori (hemat RAM, tapi berisiko crash)
// false = sprite hanya disembunyikan (aman)
var freeAfterUse:Bool = false;

// INTRO KAMERA
var introPosMode:String = "sun";
var introSunOffsetX:Float = 0;
var introSunOffsetY:Float = 0;
var introFocusX:Float = 0;
var introFocusY:Float = -1900;
var introHeight:Float = 1500;
var introSunWait:Float = 1.0;
var introSpinTime:Float = 1.5;
var introBirdTime:Float = 0.9;
var introDuration:Float = 3.5;
var introZoom:Float = 2.95;
var introBaseZoom:Float = 0.67;

// state intro kamera (jangan diubah)
var introCamActive:Bool = false;
var introOffsetY:Float = 0;
var introSavedTarget:Dynamic = null;

var sabotageAlpha:Float = 0.3;
var startSabotageStep:Int = 0;
var doSabotage:Bool = false;
var isDemon:Bool = true;

// ---------------------------------------------------------------------
// HELPER
// ---------------------------------------------------------------------
// Sembunyikan sprite dengan benar (tidak di-render, tidak di-update)
function setShown(spr:Dynamic, on:Bool) {
    if (spr == null)
        return;
    spr.alpha = on ? 1 : 0;
    spr.visible = on;
    spr.active = on;
}

// Sprite yang sudah selesai dipakai: sembunyikan lalu buang dari memori.
// Hanya dipanggil setelah semua tween sprite itu selesai.
function freeSprite(spr:Dynamic) {
    if (spr == null)
        return;
    setShown(spr, false);
    if (!freeAfterUse)
        return;
    try {
        PlayState.instance.remove(spr, true);
        spr.destroy();
    } catch (e:Dynamic) {
        trace("free gagal: " + e);
    }
}

// ---------------------------------------------------------------------
// LAYAR HITAM
// durasi 0 = langsung, durasi > 0 = memudar
// ---------------------------------------------------------------------
function buatLayarHitam() {
    layarHitam = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
    layarHitam.scale.set(FlxG.width * 4, FlxG.height * 4);
    layarHitam.updateHitbox();
    layarHitam.antialiasing = false;
    layarHitam.screenCenter();
    layarHitam.scrollFactor.set(0, 0);
    layarHitam.cameras = [camGame];
    layarHitam.alpha = 1;
    add(layarHitam);
}

function hitamkan(durasi:Float) {
    if (layarHitam == null)
        return;
    FlxTween.cancelTweensOf(layarHitam);
    layarHitam.visible = true;

    if (durasi <= 0) {
        layarHitam.alpha = 1;
        return;
    }
    FlxTween.tween(layarHitam, {alpha: 1}, durasi);
}

function terangkan(durasi:Float) {
    if (layarHitam == null)
        return;
    FlxTween.cancelTweensOf(layarHitam);

    if (durasi <= 0) {
        layarHitam.alpha = 0;
        layarHitam.visible = false;
        return;
    }
    FlxTween.tween(layarHitam, {alpha: 0}, durasi, {onComplete: function(_) {
        layarHitam.visible = false;
    }});
}

// ---------------------------------------------------------------------
// KUALITAS OTOMATIS
// ---------------------------------------------------------------------
function setQuality(level:Int) {
    if (level <= qLevel)
        return;
    qLevel = level;

    if (qLevel >= 1) {
        fxExtra = false;
        qAA = false;
        maxShards = 8;
    }
    if (qLevel >= 2) {
        maxShards = 4;
        try {
            for (s in [sky, sun, suelo, wheel, volcan, tree_bg, tree, purple, smallbob, holabob, sky2, sandy_back, table])
                if (s != null)
                    s.antialiasing = false;
        } catch (e:Dynamic) {}
    }

    if (chatBG != null) {
        chatBG.antialiasing = qAA;
        chatIcon.antialiasing = qAA;
        chatText.antialiasing = qAA;
    }
    trace("kualitas turun ke level " + qLevel);
}

function updateQuality(elapsed:Float) {
    if (qLevel >= 2)
        return;
    if (graceTime > 0) {
        graceTime -= elapsed;
        return;
    }

    fpsTimer += elapsed;
    fpsFrames++;
    if (fpsTimer >= 1) {
        var fps:Float = fpsFrames / fpsTimer;
        fpsTimer = 0;
        fpsFrames = 0;

        var target:Float = 60;
        try {
            target = Math.min(60, FlxG.drawFramerate);
        } catch (e:Dynamic) {}
        if (fps < target * 0.7)
            lagWindows++;
        else
            lagWindows = 0;

        // 3 detik berturut-turut lag -> turunkan satu level
        if (lagWindows >= 3) {
            lagWindows = 0;
            graceTime = 4;
            setQuality(qLevel + 1);
        }
    }
}

// ---------------------------------------------------------------------
// CREATE
// ---------------------------------------------------------------------
function create() {
    // Overlay merah: gambar 1x1 piksel lalu di-scale ke layar
    if (sabotageAlpha > 0) {
        sabotage = new FlxSprite().makeGraphic(1, 1, 0xFFFF0000);
        sabotage.origin.set(0, 0);
        sabotage.scale.set(FlxG.width, FlxG.height);
        sabotage.setPosition(0, 0);
        sabotage.scrollFactor.set(0, 0);
        sabotage.cameras = [camHUD];
        sabotage.alpha = 0;
        sabotage.visible = false;
        add(sabotage);
    }
}

function postCreate(){
    camHUD.alpha = 0;
    purple.alpha = 0;
    isDemon = FlxG.random.bool();

    // Sembunyikan semua sprite yang baru dipakai nanti
    // (visible=false dan active=false: tidak dirender dan animasinya tidak di-update)
    for (s in [report, defeat, gun, cup, nose, goat, holabob, treeMeeting, bluezerMeeting,
               sky2, sandy_back, table, purple, tree, cheezit, green, yellow_walk,
               granny, freddy, smallbob, josuke, demon, captain, kevin, black, ram, goggles])
        setShown(s, false);

    // Intro: kamera mulai di atas
    introSavedTarget = camGame.target;
    camGame.target = null;
    introCamActive = true;
    introOffsetY = -introHeight;
    introCamUpdate();

    // Intro zoom: mulai dekat, nanti zoom out ke zoom normal stage
    introBaseZoom = PlayState.instance.defaultCamZoom;
    PlayState.instance.defaultCamZoom = introZoom;
    camGame.zoom = introZoom;

    // layar hitam dibuat paling akhir supaya ada di atas semua sprite stage
    buatLayarHitam();
}

// Lepas tekstur yang tidak terpakai saat lagu/stage selesai
function destroy() {
    FlxG.bitmap.clearUnused();
}

function onCountdown(event) {
    event.scale = 0.5;
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 0:
            terangkan(0.5);

            var spinStart:Float = introSunWait;
            var birdStart:Float = spinStart + introSpinTime * 0.6;
            var descendStart:Float = birdStart + introBirdTime + 0.2;

            FlxTween.tween(sun, {angle: 360}, introSpinTime, {startDelay: spinStart, ease: FlxEase.quadInOut});

            amongBird.scale.set(0.25, 0.25);
            FlxTween.tween(amongBird, {x: -amongBird.x}, introBirdTime, {startDelay: birdStart, ease: FlxEase.linear, onComplete: function(_) {
                freeSprite(amongBird);
            }});

            FlxTween.num(-introHeight, 0, introDuration, {
                startDelay: descendStart,
                ease: FlxEase.sineInOut,
                onComplete: function(_) {
                    introOffsetY = 0;
                    introCamUpdate();
                    introCamActive = false;
                    camGame.target = introSavedTarget;
                }
            }, function(v:Float) {
                introOffsetY = v;
            });
            FlxTween.tween(PlayState.instance, {defaultCamZoom: introBaseZoom}, introDuration, {startDelay: descendStart, ease: FlxEase.sineInOut});
            FlxTween.tween(camGame, {zoom: introBaseZoom}, introDuration, {startDelay: descendStart, ease: FlxEase.sineInOut});
        case 118:
            FlxTween.tween(camHUD, {alpha : 1}, 0.5);
        case 256:
            greenWalk();
        case 400:
            handleCheezit();
        case 640:
            yellowAppear();
        case 698:
            yellowWave();
        case 736:
            handleGun();
            FlxTween.tween(boyfriend, {y: boyfriend.y - 200}, 0.3, {ease: FlxEase.quartOut, onComplete: function(){
                FlxTween.tween(boyfriend, {y: boyfriend.y + 200}, 0.2,{ease:FlxEase.quartIn});
            }});
        case 744:
            yellowRun();
        case 976:
            hitamkan(0);
            camHUD.alpha = 0;
        case 980:
            freeSprite(yellow_walk);
            setShown(sky2, true);
            setShown(sandy_back, true);
            setShown(table, true);
            setShown(treeMeeting, true);
            setShown(bluezerMeeting, true);
        case 1004:
            terangkan(0);
            healthBar.alpha = 0;
            healthBarBG.alpha = 0;
            accuracyTxt.alpha = 0;
            missesTxt.alpha = 0;
            scoreTxt.alpha = 0;
            iconP1.alpha = 0;
            iconP2.alpha = 0;
            setShown(report, false);
            camHUD.alpha = 1;
            gf.alpha = 0;
            useCup = true;
            createChatMessage("red", "Sorry, missclick", 2.0);
            treeMeeting.playAnim("idle", true);
            bluezerMeeting.playAnim("idle",true);
        case 1020:
            treeMeeting.playAnim("point", true);
            createChatMessage("tree", "anyone wanna blow bubbles w me", 2.0);
        case 1036:
            createChatMessage("bf", "IGNORE EVERYTHING RED SAYS\nI DIDN'T DO ANYTHING", 2.0);
        case 1054:
            createChatMessage("bluezer", "what", .66);
            bluezerMeeting.playAnim("what",true);
        case 1060:
            treeMeeting.playAnim("reset_idle", true);
        case 1064:
            createChatMessage("cabrona", "GUYS THIS IS SERIOUS.", 1);
        case 1068:
            treeMeeting.playAnim("poke", true);
        case 1072:
            createChatMessage("mahyo", "I saw Teal Kill Teal in Lobby", 2);
        case 1076:
            bluezerMeeting.playAnim("reset_idle",true);
        case 1078:
            bluezerMeeting.playAnim("idle",true);
        case 1092:
            createChatMessage("mahyo", "Holabob licked my dog\nand i dont know hwo to feel.", 1);
        case 1100:
            treeMeeting.playAnim("reset_idle", true);
        case 1106:
            createChatMessage("bluezer", "????????", 1);
            bluezerMeeting.playAnim("huh",true);
        case 1110:
            createChatMessage("leegee", "Can we just vote maroon", 1.15);
        case 1112:
            bluezerMeeting.playAnim("left_huh",true);
        case 1116:
            bluezerMeeting.playAnim("huh",true);
        case 1118:
            createChatMessage("leegee", "wait no pink.", 2);
            bluezerMeeting.playAnim("left_huh",true);
        case 1120:
            bluezerMeeting.playAnim("huh",true);
        case 1122:
            createChatMessage("leegee", "what color even is that", 1);
        case 1124:
            bluezerMeeting.playAnim("whatever",true);
        case 1136:
            createChatMessage("tree", "Anyone. please.", .66);
            treeMeeting.playAnim("sad", true);
        case 1140:
            bluezerMeeting.playAnim("reset_idle",true);
        case 1142:
            bluezerMeeting.playAnim("idle",true);
        case 1144:
            treeMeeting.playAnim("sad_point", true);
        case 1146:
            createChatMessage("holabob", "Uh guys.", 2.0);
        case 1152:
            createChatMessage("purp", "sorry was afk", 2);
        case 1170:
            createChatMessage("holabob", "I got stuck in the textbox", 2);
        case 1180:
            treeMeeting.playAnim("sad_poke", true);
        case 1184:
            createChatMessage("mahyo", "need help? if youd like,\ni can cover the basics of how to make\na joke, general comedy, and\neven the best medicine.", 2);
        case 1192:
            createChatMessage("cheezit", "you guys heard of top 10 among us pranks", 2);
        case 1208:
            createChatMessage("purp", "What I miss", 2);
        case 1216:
            createChatMessage("bluezer", "we all gon die", 2);
            bluezerMeeting.playAnim("die",true);
            treeMeeting.playAnim("sad", true);
        case 1224:
            createChatMessage("cheezit", "purple nothing happened", 2);
        case 1228:
            createChatMessage("cabrona", "GUYS. WE NEED TO VOTE.", 2);
        case 1252:
            if (fxExtra) {
                try {
                    cameraUpDown(250, 0.3, 0.3);
                } catch (e:Dynamic) {
                    camFxActive = false;
                    trace("cameraUpDown gagal: " + e);
                }
                FlxTween.tween(camGame, { angle: 360 }, 0.6, {ease: FlxEase.expoIn, onComplete: function(a){
                    camGame.angle = 0;
                    useCup = false;
                    setShown(cup, false);
                }});
            } else {
                useCup = false;
                setShown(cup, false);
            }
        case 1406:
            FlxTween.tween(camHUD, {alpha : 1}, 0.25, {ease:FlxEase.expoIn});
            // meeting selesai: buang semua sprite meeting dari memori
            freeSprite(sky2);
            freeSprite(sandy_back);
            freeSprite(table);
            freeSprite(treeMeeting);
            freeSprite(bluezerMeeting);
            gf.alpha = 1;
            setShown(tree, true);
            handleTreeAndPurple();
            handleCaptain();
            startSabotageStep = curStep;
            doSabotage = true;
            // activateChaoticBouncing tidak ada di file ini; dipanggil paling akhir
            // dan dibungkus try supaya kalau tidak ada, sabotage dan captain tetap jalan
            if (fxExtra) {
                try {
                    activateChaoticBouncing(true);
                } catch (e:Dynamic) {
                    trace("activateChaoticBouncing tidak ada/gagal: " + e);
                }
            }
        case 1445:
            handleKevinAndBlack();
        case 1600:
            if (!isDemon)
                handleSmall();
            else
                handleJosuke();
        case 1614:
            handleGrannyAndFreddy();
        case 1640:
            handleRamAndGoggles();
        case 1650:
            handleGoat();
        case 1660:
            FlxTween.tween(gf, {alpha:0}, 2);
        case 1686:
            if (!isDemon)
                handleHola();
            else
                handleDemon();
        case 2038:
            doSabotage = false;
            setShown(defeat, true);
        case 2214:
            hitamkan(0);
            FlxTween.tween(camHUD, {alpha : 0}, 0.5, {ease:FlxEase.expoIn});
    }

    if (doSabotage && (curStep - startSabotageStep) % 16 == 0)
        triggerSabotage();
}

function postUpdate(elapsed:Float) {
    if (camFxActive)
        camGame.followLerp = 1;
}

function introCamUpdate() {
    if (!introCamActive)
        return;

    var t:Float = 1 + introOffsetY / introHeight;
    var fx:Float = camFollow.x;
    var fy:Float = camFollow.y - introHeight;

    if (introPosMode == "sun") {
        fx = sun.x + sun.width * 0.5 + introSunOffsetX;
        fy = sun.y + sun.height * 0.5 + introSunOffsetY;
    } else if (introPosMode == "fixed") {
        fx = introFocusX;
        fy = introFocusY;
    }

    var cx:Float = fx + (camFollow.x - fx) * t;
    var cy:Float = fy + (camFollow.y - fy) * t;
    camGame.scroll.set(cx - camGame.width * 0.5, cy - camGame.height * 0.5);
}

function update(elapsed:Float) {
    if (introCamActive)
        introCamUpdate();

    if (isRamActive)
        updateGoggles(elapsed);

    if (shardLive.length > 0)
        updateShards(elapsed);

    updateQuality(elapsed);
}

// ---------------------------------------------------------------------
// KAMERA
// ---------------------------------------------------------------------
var camFxActive:Bool = false;
var camFxOldLerp:Float = 0.04;

function cameraUpDown(height:Float, upTime:Float, downTime:Float) {
    if (!camFxActive)
        camFxOldLerp = camGame.followLerp;
    camFxActive = true;
    camGame.targetOffset.y = 0;

    FlxTween.tween(camGame.targetOffset, {y: -height}, upTime, {
        ease: FlxEase.quartOut,
        onComplete: function(_) {
            FlxTween.tween(camGame.targetOffset, {y: 0}, downTime, {
                ease: FlxEase.quartIn,
                onComplete: function(_) {
                    camFxActive = false;
                    camGame.followLerp = camFxOldLerp;
                }
            });
        }
    });
}

// ---------------------------------------------------------------------
// CHAT (satu set sprite dipakai ulang untuk semua pesan)
// ---------------------------------------------------------------------
var chatGroup:FlxSpriteGroup = null;
var chatBG:FlxSprite = null;
var chatIcon:FlxSprite = null;
var chatText:FlxText = null;

var chatBgWidth:Int = 775;
var chatBgHeight:Int = 118;
var chatIconSize:Int = 92;
var chatFontSize:Int = 30;
var chatLeftPadding:Int = 21;
var chatSpacing:Int = 21;

function buildChat() {
    chatBG = new FlxSprite();
    chatBG.loadGraphic(Paths.image("missclick/diag"));
    chatBG.setGraphicSize(chatBgWidth, chatBgHeight);
    chatBG.updateHitbox();
    chatBG.antialiasing = qAA;

    chatIcon = new FlxSprite();
    chatIcon.antialiasing = qAA;

    var maxTextWidth:Int = chatBgWidth - (chatLeftPadding + chatIconSize + chatSpacing + 25);
    chatText = new FlxText(0, 0, maxTextWidth, "", chatFontSize);
    chatText.setFormat(Paths.font("KrabbyPatty.otf"), chatFontSize, 0xFF000000);
    chatText.antialiasing = qAA;

    chatGroup = new FlxSpriteGroup();
    chatGroup.add(chatBG);
    chatGroup.add(chatIcon);
    chatGroup.add(chatText);
    chatGroup.alpha = 0;
    chatGroup.visible = false;

    PlayState.instance.add(chatGroup);
    chatGroup.cameras = [PlayState.instance.camHUD];
}

function createChatMessage(iconName:String, messageText:String, duration:Float = 3.0):Void {
    if (chatGroup == null)
        buildChat();

    FlxTween.cancelTweensOf(chatGroup);

    // ikon: ganti gambar, hitung ulang skala
    chatIcon.loadGraphic(Paths.image('missclick/' + iconName));
    chatIcon.scale.set(1, 1);
    chatIcon.updateHitbox();
    var scale:Float = Math.min(chatIconSize / chatIcon.width, chatIconSize / chatIcon.height);
    chatIcon.scale.set(scale, scale);
    chatIcon.updateHitbox();

    // teks
    chatText.text = messageText;
    chatText.updateHitbox();

    var targetX:Float = (FlxG.width - chatBgWidth) / 2;
    var bottomMargin:Float = 20;
    var targetY:Float = FlxG.height - chatBgHeight - bottomMargin;

    // posisi awal: di bawah layar
    chatGroup.setPosition(targetX, FlxG.height);
    chatBG.setPosition(targetX, FlxG.height);
    chatIcon.setPosition(targetX + chatLeftPadding, FlxG.height + (chatBgHeight - chatIcon.height) / 2);
    chatText.setPosition(targetX + chatLeftPadding + chatIconSize + chatSpacing, FlxG.height + (chatBgHeight - chatText.height) / 2);

    chatGroup.alpha = 0;
    chatGroup.visible = true;

    FlxTween.tween(chatGroup, {alpha: 1}, 0.1);
    FlxTween.tween(chatGroup, {y: targetY - 12}, 0.15, {
        ease: FlxEase.cubeOut,
        onComplete: function(_) {
            FlxTween.tween(chatGroup, {y: targetY}, 0.1, {
                ease: FlxEase.elasticOut
            });
        }
    });

    FlxTween.tween(chatGroup, {alpha: 0}, 0.2, {
        startDelay: duration,
        ease: FlxEase.cubeIn,
        onComplete: function(_) {
            chatGroup.visible = false;
        }
    });
}

// ---------------------------------------------------------------------
// KARAKTER
// ---------------------------------------------------------------------
function greenWalk(){
    setShown(green, true);
    green.playAnim("walk");
    FlxTween.tween(green, {x : - green.x}, 15, {onComplete: function(_){
        freeSprite(green);
    }});
}

function yellowAppear() {
    setShown(yellow_walk, true);
    yellow_walk.playAnim("walk");
    FlxTween.tween(yellow_walk, {x : -520}, 4, {onComplete: function() {
        yellow_walk.playAnim("idle");
    }});
}

function yellowWave() {
    yellow_walk.playAnim("wave");
}

function yellowRun(){
    yellow_walk.playAnim("run");
    FlxTween.tween(yellow_walk, {x : -470}, 0.25, {ease:FlxEase.backIn, onComplete: function() {
        yellow_walk.playAnim("fall");
        new FlxTimer().start(0.06, function(_) {
            yellow_walk.playAnim("die");
        });
    }});
}

function handleCheezit(){
    setShown(cheezit, true);
    cheezit.playAnim("walk_one");
    FlxTween.tween(cheezit, {x : -1000}, 6, {onComplete: function(){
        cheezit.playAnim("open");
        cheezit.animation.finishCallback = function(a) {
            switch(a){
                case "open":
                    cheezit.playAnim("go_in");
                case "go_in":
                    cheezit.playAnim("clip");
                case "clip":
                    cheezit.playAnim("last_push");
                case "last_push":
                    cheezit.playAnim("hand_back");
                case "hand_back":
                    cheezit.playAnim("finger");
                case "finger":
                    cheezit.playAnim("spin_finger");
                case "spin_finger":
                    cheezit.playAnim("down");
                case "down":
                    cheezit.playAnim("walk_two");
                    cheezit.scale.x = -1;
                    FlxTween.tween(cheezit, {x: -1801}, 6, {onComplete: function(_){
                        freeSprite(cheezit);
                    }});
            }
        };
    }});
}

var useCup:Bool = false;

function onDadHit(event) {
    if (!event.note.isSustainNote && useCup){
        FlxTween.cancelTweensOf(cup);
        if (event.direction == 0) {
            setShown(cup, true);
            handleCup();
        }
        else{
            setShown(cup, false);
        }
    }
}

function handleCup(){
    cup.x = dad.x + 350;
    cup.y = dad.y + 250;
    FlxTween.cancelTweensOf(cup);
    FlxTween.tween(cup, {y: cup.y-200}, 0.25, {ease: FlxEase.expoOut, onComplete: function(a){
        FlxTween.tween(cup, {y: cup.y+200}, 0.25, {ease: FlxEase.quartIn, onComplete: function(a){
            setShown(cup, false);
        }});
    }});
}

function handleSmall() {
    setShown(smallbob, true);
    smallbob.playAnim("walk");

    FlxTween.tween(smallbob, {x: -400}, 7, {
        onComplete: function(_) {
            smallbob.playAnim("nose");
        }
    });
}

function spawnNose(){
    nose.x = smallbob.x + 200;
    nose.y = smallbob.y;
    setShown(nose, true);
    FlxTween.tween(nose, {x: nose.x + 1000}, 2);
    FlxTween.tween(nose, {y: nose.y - 1000}, 1.5, {ease:FlxEase.expoIn, onComplete: function(_){
        setShown(nose, false);
    }});
}

function handleHola() {
    holabob.visible = true;
    holabob.active = true;
    holabob.playAnim("run");

    holabob.scale.x = 0.5;
    holabob.scale.y = 0.5;
    holabob.alpha = 0;

    FlxTween.tween(holabob, {alpha: 1}, 1);

    FlxTween.tween(holabob, {y: holabob.y + 140}, 3);

    FlxTween.tween(holabob.scale, {x: 1, y: 1}, 3, {
        onComplete: function(_) {
            holabob.playAnim("trip");
            smallbob.playAnim("what");
            spawnNose();

            var startY:Float = holabob.y;
            var forwardDistance:Float = 180;
            var arcHeight:Float = 150;
            var jumpDuration:Float = 1;

            FlxTween.num(0, 1, jumpDuration, {
                ease: FlxEase.linear,
                onUpdate: function(tween) {
                    var t:Float = tween.value;

                    holabob.y = startY
                        + forwardDistance * t
                        - arcHeight * 4 * t * (1 - t);
                },
                onComplete: function(_) {
                    holabob.playAnim("fall");
                    smallbob.playAnim("sad");
                    FlxG.sound.play(Paths.sound("holabobtrip"), 1.25);
                    var slideStartY:Float = holabob.y;

                    FlxTween.tween(holabob, {
                        y: slideStartY + 500
                    }, 2, {
                        ease: FlxEase.quadOut
                    });

                    FlxTween.tween(holabob.scale, {
                        x: 1.5,
                        y: 1.5
                    }, 2, {
                        ease: FlxEase.quadOut,
                        onComplete: function(_) {
                            FlxTween.tween(holabob, {alpha: 0}, 0.5, {onComplete: function(_){
                                setShown(holabob, false);
                            }});
                        }
                    });
                }
            });
        }
    });
}

function handleGoat(){
    setShown(goat, true);
    goat.playAnim("parry");
    goat.animation.finishCallback = function(a) {
        switch(a){
            case "parry":
                goat.playAnim("wave");
            case "wave":
                goat.playAnim("hide");
            case "hide":
                setShown(goat, false);
        }
    };
}

function handleGun() {
    setShown(gun, true);

    var startPosX:Float = boyfriend.x + 30;
    var startPosY:Float = boyfriend.y;

    var endPosX:Float = yellow_walk.x;
    var endPosY:Float = yellow_walk.y;

    var length:Float = 1;
    var arcHeight:Float = 300;

    gun.x = startPosX;
    gun.y = startPosY;

    FlxTween.num(0, 1, length, {
        onUpdate: function(tween) {
            var t:Float = tween.value;

            gun.x = startPosX + (endPosX - startPosX) * t;
            gun.y = startPosY + (endPosY - startPosY) * t
                - arcHeight * 4 * t * (1 - t);
        },
        onComplete: function(_) {
            setShown(gun, false);
        }
    });

    FlxTween.tween(gun, {angle: 359}, length);
}

function handleCaptain() {
    var pos:Float = 200;

    setShown(captain, true);
    captain.playAnim("run");
    captain.scale.x = -1;

    FlxTween.tween(captain, {x: pos - 300}, 3, {
        onComplete: function turn(a) {
            captain.scale.x = 1;

            FlxTween.tween(captain, {x: pos + 300}, 1, {
                onComplete: function turnAgain(a) {
                    captain.scale.x = -1;

                    FlxTween.tween(captain, {x: pos + 100}, 0.4, {
                        onComplete: function brake(a) {
                            captain.playAnim("halt");

                            FlxTween.tween(captain, {x: pos}, 0.5, {
                                ease: FlxEase.quartOut,
                                onComplete: function(_) {
                                    handleCaptain2(pos);
                                }
                            });
                        }
                    });
                }
            });
        }
    });
}

function handleCaptain2(pos_:Float) {
    var pos:Float = pos_;

    captain.playAnim("stop", true);

    captain.animation.finishCallback = function(a) {
        switch (a) {
            case "stop":
                captain.playAnim("read", true);

                new FlxTimer().start(1, function(_) {
                    captain.playAnim("left_read", true);

                    new FlxTimer().start(1, function(_) {
                        captain.playAnim("read", true);

                        new FlxTimer().start(1, function(_) {
                            captain.playAnim("nod", true);

                            new FlxTimer().start(2, function(_) {
                                captain.playAnim("run", true);
                                captain.scale.x = -1;

                                FlxTween.tween(captain, {x: pos - 500}, 0.7, {
                                    onComplete: function(_) {
                                        captain.scale.x = 1;

                                        FlxTween.tween(captain, {x: 2000}, 4, {onComplete: function(_){
                                            freeSprite(captain);
                                        }});
                                    }
                                });
                            });
                        });
                    });
                });
        }
    };
}

function handleKevinAndBlack(){
    setShown(kevin, true);
    setShown(black, true);
    kevin.playAnim("run", true);
    FlxTween.tween(kevin, {x: -kevin.x}, 5.5);
    black.playAnim("run");
    FlxTween.tween(black, {x: -kevin.x - (Math.abs(black.x - kevin.x))}, 5.5, {onComplete:function(_){
        FlxTween.tween(black, {x:-2000}, 7, {onComplete: function(_){
            freeSprite(black);
        }});
        black.playAnim("walk", true);
        kevin.playAnim("die", true);
        FlxG.sound.play(Paths.sound("kevindie"), 1);
        FlxTween.tween(kevin, {x: -300}, 2, {ease:FlxEase.quartOut, onComplete:function(_){
            FlxTween.tween(kevin, {alpha:0}, 1, {onComplete: function(_){
                freeSprite(kevin);
            }});
        }});
    }});
}

function handleGrannyAndFreddy(){
    setShown(granny, true);
    granny.playAnim("drive", true);
    var grannyTime:Float = 10;
    var grannySpace:Float = Math.abs(2*granny.x);
    var grannyVel:Float = grannySpace / grannyTime;

    var freddyTime:Float = 1;

    FlxTween.tween(granny, {x: -granny.x}, grannyTime, {onComplete: function(_){
        freeSprite(granny);
    }});

    new FlxTimer().start(7, function(_){
        setShown(freddy, true);
        freddy.playAnim("dash", true);
        FlxG.sound.play(Paths.sound("fazrun"), 1);
        FlxTween.tween(freddy,{x: granny.x - grannyVel * freddyTime},freddyTime, {onComplete:function dustin(_){
            freddy.playAnim("die", true);
            FlxG.sound.play(Paths.sound("fazstop"), 1);
            FlxTween.tween(freddy, {x: freddy.x + 100}, 0.75, {ease:FlxEase.quartOut});
            new FlxTimer().start(1, function(_){
                freddy.playAnim("dust", true);
                freddy.animation.finishCallback = function(a) {
                    if (a == "dust")
                        freeSprite(freddy);
                };
            });
        }});
    });
}

var isRamActive:Bool = false;
function handleRamAndGoggles(){
    isRamActive = true;
    setShown(ram, true);
    setShown(goggles, true);
    ram.scale.x = -1;
    ram.playAnim("run", true);

    FlxTween.tween(ram, {x: -ram.x * 1.5}, 10, {onComplete:function(_){
        isRamActive = false;
        freeSprite(goggles);
        freeSprite(ram);
    }});
}

var gogglesVel:Float = 0;
var gogglesGravity:Float = 2500;
var gogglesRiseSpeed:Float = 1000;
var gogglesWasBelow:Bool = false;
var lastGogglesAnim:Int = 0;

function updateGoggles(delta:Float) {
    var targetY:Float = ram.y - 50;
    var isBelow:Bool = goggles.y > targetY;

    if (isBelow) {
        gogglesVel = -gogglesRiseSpeed;

        if (!gogglesWasBelow) {
            var randomNumber:Int;

            do {
                randomNumber = FlxG.random.int(1, 4);
            } while (randomNumber == lastGogglesAnim);

            lastGogglesAnim = randomNumber;
            goggles.playAnim(randomNumber + "die", true);
            FlxG.sound.play(Paths.sound("gogglehit" + randomNumber), 0.55);
        }
    } else {
        gogglesVel += gogglesGravity * delta;
    }

    gogglesWasBelow = isBelow;

    goggles.x = ram.x - ram.width / 2.5;
    goggles.y += gogglesVel * delta;
}

function handleTreeAndPurple() {
    setShown(purple, true);
    purple.playAnim("idle", true);

    var targetY:Float = tree.y;

    FlxTween.tween(tree, {x: purple.x - 350}, 5, {
        onComplete: function(_) {
            tree.playAnim("wag", true);

            new FlxTimer().start(1.5, function(_) {
                tree.playAnim("blow", true);
                FlxTween.tween(tree, {y: tree.y - 50}, 0.5, {onComplete: function(_){
                    tree.y = targetY;
                    handleTreeDeath();
                }});
                tree.animation.finishCallback = function(a) {
                    if (a == "blow") {
                        tree.y = targetY;
                    }
                };
            });
        }
    });
}

function handleTreeDeath() {
    purple.playAnim("freak", true);
    FlxG.sound.play(Paths.sound("popbubble"), 0.75);
    new FlxTimer().start(0.5, function(_) {
        var landingY:Float = purple.y;
        var jumpHeight:Float = 30 + purple.width / 2;
        purple.playAnim("run", true);
        FlxG.sound.play(Paths.sound("purplejump"), 0.75);
        FlxTween.tween(purple, {y: landingY - jumpHeight}, 0.25, {
            ease: FlxEase.quartOut,
            onComplete: function(_) {
                FlxTween.tween(purple, {y: landingY}, 0.25, {
                    ease: FlxEase.quartIn,
                    onComplete: function(_) {
                        FlxTween.tween(purple.scale, {x: -1}, 0.25);
                        var crushX:Float = tree.x;

                        FlxTween.tween(purple, {x: crushX}, 0.6, {
                            ease: FlxEase.backIn,
                            onComplete: function(_) {
                                tree.playAnim("die", true);
                                FlxG.sound.play(Paths.sound("treesplat"), 0.75);
                                FlxTween.tween(purple, {x: -2000}, 0.3, {ease: FlxEase.linear, onComplete:function(_){
                                    FlxG.sound.play(Paths.sound("shardpurple"), 0.75);
                                    spawnPurpleShards(purple.x + 200, purple.y);
                                    freeSprite(purple);
                                }});
                            }
                        });
                    }
                });
            }
        });
    });
}

// ---------------------------------------------------------------------
// SERPIHAN (pakai ulang sprite + satu loop update, bukan satu tween per serpihan)
// Tampilan dan fisikanya sama dengan versi asli.
// ---------------------------------------------------------------------
var glassShardTextures:Array<String> = [
    "1",
    "2",
    "3",
    "4",
    "5",
    "6"
];

var shardPool:Array<Dynamic> = [];
var shardLive:Array<Dynamic> = [];

function spawnPurpleShards(x:Float, y:Float) {
    for (i in 0...maxShards) {
        // batas otomatis: jumlah serpihan aktif tidak boleh melebihi shardCap
        if (shardLive.length >= shardCap)
            return;

        var shard:Dynamic = null;
        if (shardPool.length > 0) {
            shard = shardPool.pop();
        } else {
            shard = new FlxSprite();
            shard.cameras = [PlayState.instance.camGame];
            PlayState.instance.add(shard);
        }

        var texture:String = FlxG.random.getObject(glassShardTextures);
        shard.loadGraphic(Paths.image("stages/missclick/shards/purpleshard" + texture));
        shard.angle = 0;
        shard.x = x - shard.width / 2;
        shard.y = y - shard.height / 2;
        shard.antialiasing = qAA;
        shard.visible = true;
        shard.active = false; // posisi diatur manual di updateShards

        shardLive.push({
            spr: shard,
            vx: FlxG.random.float(550, 1650),
            vy: FlxG.random.float(-800, 150),
            g: FlxG.random.float(700, 2100),
            spin: FlxG.random.float(-600, 600),
            t: 0.0,
            life: FlxG.random.float(1.2, 2.0)
        });
    }
}

function updateShards(dt:Float) {
    var i:Int = shardLive.length - 1;
    while (i >= 0) {
        var d:Dynamic = shardLive[i];
        d.t += dt;

        if (d.t >= d.life) {
            d.spr.visible = false;
            shardPool.push(d.spr);
            shardLive.splice(i, 1);
        } else {
            d.vy += d.g * dt;
            d.spr.x += d.vx * dt;
            d.spr.y += d.vy * dt;
            d.spr.angle += d.spin * dt;
        }
        i--;
    }
}

function triggerSabotage() {
    if (sabotageAlpha <= 0 || sabotage == null)
        return;

    FlxTween.cancelTweensOf(sabotage);
    sabotage.visible = true;
    sabotage.alpha = sabotageAlpha;

    FlxTween.tween(sabotage, {alpha: 0}, 1.5, {
        ease: FlxEase.quartOut,
        onComplete: function(_) {
            sabotage.visible = false;
        }
    });
}

function handleJosuke() {
    setShown(josuke, true);
    josuke.playAnim("run", true);
    FlxTween.tween(josuke, {x: holabob.x}, 6, {onComplete: function(_){
        josuke.playAnim("idle");
    }});
}

function handleDemon() {
    setShown(josuke, true);
    setShown(demon, true);
    josuke.playAnim("look", true);
    demon.scale.x = -1;

    FlxTween.tween(demon, {x: holabob.x}, 2, {ease:FlxEase.quartIn, onComplete: function(_){
        freeSprite(josuke);
        FlxG.sound.play(Paths.sound("justhit"), 1);
        FlxTween.tween(demon, {x: -2000}, 2, {ease:FlxEase.backIn, onComplete: function(_){
            freeSprite(demon);
        }});
    }});
}