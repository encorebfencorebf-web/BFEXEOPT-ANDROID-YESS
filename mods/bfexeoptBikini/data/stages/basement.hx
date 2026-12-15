//Script by Ug32t :v (versi ringan)
import openfl.display.BlendMode;
import hxvlc.flixel.FlxVideoSprite;

var isDownscroll:Bool = camHUD.downscroll;

// ===== SETTINGS =====
// Step saat video sirope/bg mulai diputar (posisinya x = 7400, sama dengan cris_steam).
// -1 = langsung diputar di awal lagu (seperti script lama, paling berat).
// Atur ke beberapa step sebelum bagian steam muncul.
var videoStartStep:Int = 3900;
// Video juga dimulai otomatis saat kamera mendekati area video (x = 7400).
var videoTriggerX:Float = 5500;

// ===== PENGATURAN SCALE DAD =====
// Aset di-resize 40% sekali, jadi dikalikan 1 / 0.4 = 2.5.
// Scale akhir = dadScale * dadResizeFix (dadScale dihitung seperti aset asli, sama seperti script lama).
var dadResizeFix:Float = 2.5;

// true = SEMUA karakter dad (strumline 0, termasuk cris_grande dll) ikut dibesarkan x dadResizeFix.
// Dad utama memakai dadScale di bawah, karakter dad lain dikali dadResizeFix dari ukuran default-nya.
var allDads1:Bool = false;      // untuk step dadBigStep1
var allDads2:Bool = true;       // untuk step dadBigStep2 (3743)

// ----- Besar #1: dibesarkan di dadBigStep1 -----
var dadBigStep1:Int = 964;
var dadScale1:Float = 4;        // hasil akhir 4 x 2.5 = 10
var dadX1:Float = 750;
var dadY1:Float = 420;
var dadYAdjust1:Float = 150;    // turunkan dad: + = ke BAWAH, - = ke ATAS (sebelumnya 0)
var dadCamX1:Float = -700;      // offset kamera dad. Y lebih KECIL = kamera lebih ke ATAS, lebih BESAR = lebih ke BAWAH
var dadCamY1:Float = -450;

// ----- Besar #2: dibesarkan lagi (terakhir) -----
var dadBigStep2:Int = 3743;
var dadScale2:Float = 1.25;     // hasil akhir 1.25 x 2.5 = 3.125
var dadX2:Float = 1666;
var dadY2:Float = 1200;
var dadYAdjust2:Float = 250;    // turunkan dad: + = ke BAWAH, - = ke ATAS (sebelumnya 30)
var dadCamX2:Float = -700;
var dadCamY2:Float = -450;

// (otomatis) data untuk mengembalikan ukuran
var dadCamBaseX:Float = 0;
var dadCamBaseY:Float = 0;
var dadCamSaved:Bool = false;
var dadEnlarged:Bool = false;   // true setelah dad pernah dibesarkan
var dadList:Array<Dynamic> = []; // karakter dad lain yang sudah dibesarkan (supaya tidak dobel)

// true = sprite besar dengan alpha hampir 0 disembunyikan (tidak digambar) -> intro lebih ringan.
// Kalau muncul patah-patah (stutter) saat pergantian scene, ubah ke false.
var hideTinySprites:Bool = true;
var visList:Array<Dynamic> = [];

//Glitch shader stuff
/* [dihapus] */
var glitchTimer:Float = 0;
var glitchValues:Array<Float> = [0.1, 0.15, 0.2, 0.01];
var glitchActive:Bool = false;
var glitchWait:Float = 0.1;

//Pixel transition shader stuff
/* [dihapus] */
var pixelStrength:Float = 1;

//For manually handling cam zooms when needed
var activateCamZoom:Bool = true;

//Storing positions n all that
var flowersBaseY:Float = 0;
var povCrisBaseX: Float = 0;
var povIsaacBaseX: Float = 0;
var blackOverlay : FlxSprite;
var whiteOverlay : FlxSprite;
var notResponding : FlxSprite;

// Video (dibuat hanya saat dibutuhkan)
var v:FlxVideoSprite = null;

function startVideo()
{
    if (v != null) return;

    v = new FlxVideoSprite();
    v.antialiasing = true;
    v.bitmap.onFormatSetup.add(() -> {
        v.setGraphicSize(2040, 1148);
        v.updateHitbox();
        v.setPosition(7400, -300);
    });
    v.load(Paths.video("sirope/bg"), [":hwdec=auto", ":input-repeat=65535"]);
    v.play();
    insert(0, v);
}

function create()
{
    if (videoStartStep < 0)
        startVideo();

    /* [dihapus] */
}

var colored:FunkinSprite;

function postCreate(){
    /* [dihapus] */

    colored = strumLines.members[1].characters[1];
    strumLines.members[1].characters.remove(colored);

    //hide other characters pls thank you code
    for(i in 3...strumLines.members.length)
        strumLines.members[i].characters[0].alpha = 0.0001;

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);
    remove(healthBar);
    remove(healthBarBG);

    iconP1.visible = false;
    iconP2.visible = false;
    flowersBaseY = flowersglitch.y;
    /* [dihapus] */
    /* [dihapus] */
    /* [dihapus] */
    /* [dihapus] */
    /* [dihapus] */
    FlxTween.tween(
        fly,
        { y: fly.y + 30 },
        1.1,
        {
            ease: FlxEase.sineInOut,
            type: FlxTween.PINGPONG
        }
    );

    //For looping
    skyLayers = [
        { sprites: [columnaIzq1, columnaIzq2], height: 0, speedFactor: 1 },
        { sprites: [columnaDer1, columnaDer2], height: 0, speedFactor: -1 },
    ];

    for (layer in skyLayers) {

        layer.height = getHeight(layer.sprites[0]);

        for (i in 0...layer.sprites.length) {
            layer.sprites[i].y = layer.sprites[0].y + layer.height * i;
        }
    }

    if (hideTinySprites) {
        visList = [
            pixelBasement, pixelEvil, transitionBG, povBg,
            downpourFloor, downpourWalls, downpourLight, downpourColumn,
            flowersDownpour, rainImpact, front_glitch,
            columnaIzq1, columnaIzq2, columnaDer1, columnaDer2,
            voidBg, tijuana, isaacShadow, meatboyShadow, castleShadow
        ];
        syncVis();
    }

    // kamera tambahan hanya dinyalakan saat dipakai (modchart.hx)
}

function update(elapsed:Float)
{
    //gotta move that text outta the way!!
    accuracyTxt.x = 20;
    accuracyTxt.y = 20;
    missesTxt.x = 20;
    missesTxt.y = 45;
    scoreTxt.x = 20;
    scoreTxt.y = 70;

    if (activateCamZoom == false){
        camZooming = false;
    }

    /* [dihapus] */

    // Video dimulai otomatis saat kamera mendekati area video
    if (v == null && (camFollow.x > videoTriggerX || camGame.scroll.x > videoTriggerX - 1000))
        startVideo();

    if (hideTinySprites)
        syncVis();

    //for looping (hanya saat scene kolom aktif)
    if (skyActive) {
        for (i in 0...skyLayers.length)
            moveLayerVertical(skyLayers[i], elapsed);
    }
}

var crisGrande:FunkinSprite;
var crisNormal:FunkinSprite;

var baseVoidX:Float=0;

function stepHit(curStep:Int) {
    if (curStep == dadBigStep1)
        enlargeDad(dadScale1, dadX1, dadY1, dadCamX1, dadCamY1, dadYAdjust1, allDads1);
    else if (curStep == dadBigStep2)
        enlargeDad(dadScale2, dadX2, dadY2, dadCamX2, dadCamY2, dadYAdjust2, allDads2);

    if (curStep == videoStartStep)
        startVideo();

    switch (curStep) {
        case 0:
            crisNormal = strumLines.members[0].characters[0];
            crisGrande = strumLines.members[0].characters[1];
            strumLines.members[0].characters.remove(crisGrande);
            crisGrande.alpha = 0.01;

            rain1.alpha = 1;
            rain2.alpha = 1;
            reflection.alpha = 1;
            ripple.alpha = 1;
            camGame.target = null;
            camGame.zoom = 1;
            camGame.scroll.x = 1100;
            camGame.scroll.y = 600;
            bg_glitch.cameras = [bgCam];
            lightGlitch.cameras = [bgCam];
            flowersglitch.cameras = [bgCam];
        case 1:
            feathers.playAnim("feathers");
            rain1.alpha = 0.05;
            rain2.alpha = 0.05;
            reflection.alpha = 0.05;
            ripple.alpha = 0.05;
            FlxTween.tween(camGame, {zoom: 0.5}, 3.25, {ease:FlxEase.quartInOut});
            FlxTween.tween(blackOverlay, {alpha:0}, 3.5);
            FlxTween.num(1, 0, 3.5,
            {
                ease: FlxEase.quadInOut
            },
            function(v:Float)
            {
                pixelStrength = v;
            });
        case 10:
            colored.alpha = 0.001;
            feathers.alpha = 0.001;
        case 32:
            camGame.target = camFollow;
        case 64:
            feathers.alpha = 1;
            colored.playAnim("wings");
        case 284:
            camZooming = false;
            activateCamZoom = false;
            FlxTween.tween(camGame, {zoom:0.9}, 3.5, {ease:FlxEase.quartInOut});
        case 320:
            camGame.zoom = 0.7;
        case 324:
            camGame.zoom = 0.6;
            FlxTween.tween(camGame, {zoom:0.55}, 0.5, {ease:FlxEase.expoIn});
        case 328:
            fly.cameras = [bgCam];
            bgCam.visible = true;   // kamera glitch dinyalakan hanya saat dipakai
            activateCamZoom = true;
            camZooming = true;
            bg_glitch.alpha = 1;
            lightGlitch.alpha = 0.5;
            front_glitch.alpha = 1;
            bg_basement.alpha = 0;
            front.alpha = 0;
            light.alpha = 0;
            applyGlitch(bg_glitch);
        case 332:
            remove(front);
            front.destroy();
            remove(light);
            light.destroy();
            remove(bg_basement);
            bg_basement.destroy();
        case 452:
            camGame.target = null;
            FlxTween.tween(camGame.scroll, {x:710, y:475}, 0.75, {ease:FlxEase.quartInOut});
        case 456:
            camGame.target = camFollow;
            glitchWait = 0.08;
            flowersglitch.y -= 200;
            FlxTween.tween(flowersglitch, {alpha:0.5, y: flowersBaseY}, 1, {ease: FlxEase.expoOut});
            applyGlitch(flowersglitch);
        case 700:
            notesEffectEnabled = true;
        case 712:
            glitchValues = [0.01, 0.1, 0.2, 0.3, 0.4];
            camGame.target = camFollow;
        case 708:
            camGame.target = null;
            FlxTween.tween(camGame.scroll, {x:710, y:475}, 0.75, {ease:FlxEase.quartInOut});
        case 922:
            FlxTween.cancelTweensOf(fly);
            FlxTween.tween(bg_glitch, {alpha:0, y: bg_glitch.y + 400}, 1, {ease:FlxEase.quartIn});
            FlxTween.tween(lightGlitch, {alpha:0, y: lightGlitch.y + 100}, 0.9, {ease:FlxEase.quartIn});
            FlxTween.tween(front_glitch, {alpha:0, y: front_glitch.y + 500}, 1.3, {ease:FlxEase.quartIn});
            FlxTween.tween(fly, {alpha:0, y: fly.y + 500}, 1, {ease:FlxEase.quartIn});
            FlxTween.tween(flowersglitch, {alpha:0, y: flowersglitch.y + 1000}, 1, {ease:FlxEase.quartIn});
            FlxTween.tween(transitionBG, {alpha:1}, 2);
        case 940:
            notesEffectEnabled = false;
            glitchValues = [0.01, 0.3, 0.5, 0.7, 1, 2];
        case 960:
            remove(bg_glitch);
            bg_glitch.destroy();
            remove(lightGlitch);
            lightGlitch.destroy();
        case 968:
            remove(front_glitch);
            front_glitch.destroy();
            remove(fly);
            fly.destroy();
            remove(flowersglitch);
            flowersglitch.destroy();
            bgCam.visible = false;
        case 971:
            downpourWalls.alpha = 1;
            downpourFloor.alpha = 1;
            reflection.alpha = 1;
            ripple.alpha = 1;
            rain1.alpha = 1;
            rain2.alpha = 1;
            rainImpact.alpha = 1;
            downpourLight.alpha = 0.5;
            downpourColumn.alpha = 1;
            flowersDownpour.alpha = 1;
        case 972:
            if (dadEnlarged) {
                dad.x = dadX1;
                dad.y = dadY1 + dadYAdjust1;
            } else {
                dad.x = 821;
                dad.y = 480;
            }

            transitionBG.alpha = 0;

            camGame.scroll.x = 821 + 100;
            camGame.scroll.y = 480 + 70;

        case 1090:
            glitchValues = [0.01, 0.05, 0.1, 0.15, 0.2];
        case 1096:
            applyGlitch(downpourWalls);
            applyGlitch(downpourFloor);
            applyGlitch(reflection);
            applyGlitch(ripple);
            applyGlitch(rain1);
            applyGlitch(rain2);
        case 1352:
            applyGlitch(dad);
        case 1477:
            downpourWalls.alpha = 0;
            downpourFloor.alpha = 0;
            reflection.alpha = 0;
            ripple.alpha = 0;
            rain1.alpha = 0;
            rain2.alpha = 0;
            flowersDownpour.alpha = 0;
            rainImpact.alpha = 0;
            downpourLight.alpha = 0;
            downpourColumn.alpha = 0;
            camGame.target = null;
            boyfriend.alpha = 0;
        case 1478:
            skyActive = true;
            camGame.scroll.x = 421;
            camGame.scroll.y = -1778;
            columnaDer1.alpha = 1;
            columnaIzq1.alpha = 1;
            columnaDer2.alpha = 1;
            columnaIzq2.alpha = 1;
            povBg.alpha = 1;
            boyfriend.alpha = 0;
        case 1479:
            boyfriend.alpha = 0;
        case 1488:
            povIsaacBaseX = boyfriend.x;
            povCrisBaseX = dad.x;
            boyfriend.x -= 1800;
            boyfriend.alpha = 1;
        case 1510:
            FlxTween.tween(boyfriend, {x:povIsaacBaseX}, 1, {ease:FlxEase.quartInOut});
            FlxTween.tween(dad, {x:povCrisBaseX + 1800}, 1, {ease:FlxEase.quartInOut});
        case 1540:
            dad.x = povCrisBaseX - 1800;
            FlxTween.tween(dad, {x:povCrisBaseX}, 1, {ease:FlxEase.quartInOut});
            FlxTween.tween(boyfriend, {x:povIsaacBaseX+1800}, 1, {ease:FlxEase.quartInOut});
        case 1560:
            boyfriend.x = povIsaacBaseX - 1800;
            FlxTween.tween(boyfriend, {x:povIsaacBaseX}, 0.75, {ease:FlxEase.quartInOut});
            FlxTween.tween(dad, {x:povCrisBaseX + 1800}, 0.75, {ease:FlxEase.quartInOut});
        case 1580:
            dad.x = povCrisBaseX - 1800;
            FlxTween.tween(dad, {x:povCrisBaseX}, 0.5, {ease:FlxEase.quartInOut});
            FlxTween.tween(boyfriend, {x:povIsaacBaseX+1800}, 0.5, {ease:FlxEase.quartInOut});
        case 1608:
            boyfriend.x = povIsaacBaseX - 1800;
            FlxTween.tween(boyfriend, {x:povIsaacBaseX}, 1, {ease:FlxEase.quartInOut});
            FlxTween.tween(dad, {x:povCrisBaseX + 1800}, 1, {ease:FlxEase.quartInOut});
        case 1638:
            dad.x = povCrisBaseX - 1800;
            FlxTween.tween(boyfriend, {x:povIsaacBaseX + 1800}, 1, {ease:FlxEase.quartInOut});
            FlxTween.tween(dad, {x:povCrisBaseX}, 1, {ease:FlxEase.quartInOut});
        case 1668:
            boyfriend.x = povIsaacBaseX - 1800;
            FlxTween.tween(boyfriend, {x:povIsaacBaseX}, 1, {ease:FlxEase.quartInOut});
            FlxTween.tween(dad, {x:povCrisBaseX + 1800}, 1, {ease:FlxEase.quartInOut});
        case 1728:
            FlxTween.tween(blackOverlay, {alpha:1}, 0.7);
            FlxTween.num(0, 1, 0.7,
            {
                ease: FlxEase.quadInOut
            },
            function(v:Float)
            {
                pixelStrength = v;
            });
        case 1740:
            camGame.target = null;
            camGame.scroll.x = -1950;
            camGame.scroll.y = 1200;
        case 1752:
            pixelBasement.alpha = 1;
            FlxTween.tween(blackOverlay, {alpha:0}, 1.5);
            FlxTween.num(1, 0, 1.5,
            {
                ease: FlxEase.quadInOut
            },
            function(v:Float)
            {
                pixelStrength = v;
            });
            accuracyTxt.alpha = 0;
            missesTxt.alpha = 0;
            scoreTxt.alpha = 0;
        case 1800:
            FlxTween.tween(arrowsWarning, {alpha:0}, 1);
        case 2200:
            pixelBasement.alpha = 0;
            pixelEvil.alpha = 1;
        case 2250:
            whiteOverlay = new FlxSprite();
            whiteOverlay.makeGraphic(1, 1, FlxColor.WHITE);
            whiteOverlay.scale.set(1280, 720);
            whiteOverlay.updateHitbox();
            whiteOverlay.antialiasing = false;
            whiteOverlay.scrollFactor.set(0, 0);
            whiteOverlay.alpha = 0;
            whiteOverlay.cameras = [camHUD];
            add(whiteOverlay);
        case 2256:
            FlxTween.tween(whiteOverlay, {alpha:0.5}, 1);
        case 2264:
            notResponding = new FlxSprite(0,0,Paths.image("sirope/not_responding"));
            notResponding.scrollFactor.set(0, 0);
            notResponding.screenCenter();
            notResponding.alpha = 0;
            notResponding.cameras = [camHUD];
            insert(members.length-1, notResponding);
            blackOverlay.alpha = 1;
            FlxTween.tween(notResponding, {alpha:1}, 0.07);
        case 2268:
            FlxTween.tween(blackOverlay, {alpha:1}, 1.5);
            FlxTween.tween(notResponding, {alpha:0}, 1.5);
            FlxTween.tween(whiteOverlay, {alpha:0}, 1.5);
        case 2293:
            remove(notResponding);
            notResponding.destroy();
            feathers.alpha = 0;
        case 2288:
            camGame.target = camFollow;
            voidBg.alpha = 1;
            isaacShadow.alpha = 1;
        case 2298:
            remove(pixelBasement);
            pixelBasement.destroy();
            pixelEvil.alpha = 0;
            hidePool();
        case 2300:
            FlxTween.tween(blackOverlay, {alpha:0}, 1);
        case 2506:
            baseVoidX = camGame.scroll.x;
            camGame.target = null;
            FlxTween.tween(camGame.scroll, {x:camGame.scroll.x + 300}, 1.5, {ease:FlxEase.quartInOut});
            FlxTween.tween(strumLines.members[3].characters[0], {alpha:1}, 1);
            FlxTween.tween(meatboyShadow, {alpha:1}, 1);
        case 2604:
            FlxTween.tween(camGame.scroll, {x:camGame.scroll.x - 600}, 1.5, {ease:FlxEase.quartInOut});
            FlxTween.tween(strumLines.members[4].characters[0], {alpha:1}, 1);
            FlxTween.tween(castleShadow, {alpha:1}, 1);
        case 2648:
            FlxTween.tween(strumLines.members[5].characters[0], {alpha:1}, 1);
            FlxTween.tween(camGame.scroll, {x:camGame.scroll.x - 1000}, 1.5, {ease:FlxEase.quartInOut});
        case 2678:
            FlxTween.tween(camGame.scroll, {x:baseVoidX}, 1.5, {ease:FlxEase.quartInOut});
        case 2690:
            activateCamZoom = false;
            FlxTween.tween(camGame.scroll, {y:camGame.scroll.y - 700}, 4, {ease:FlxEase.quartOut});
            FlxTween.tween(camGame, {zoom:0.18}, 4, {ease:FlxEase.quartOut});
        case 2696:
            FlxTween.tween(tijuana, {alpha:1}, 1);
        case 2788:
            strumLines.members[1].characters.push(colored);
            FlxTween.tween(camGame, {zoom:0.35}, 4, {ease:FlxEase.quadInOut});
            FlxTween.tween(camGame.scroll, {y:camGame.scroll.y + 700}, 4, {ease:FlxEase.quartOut});
            FlxTween.tween(tijuana, {alpha:0}, 2);
        case 2799:
            FlxTween.tween(strumLines.members[1].characters[0], {alpha:0}, 3);
            FlxTween.tween(colored, {alpha:1}, 3);
        case 2790:
            FlxTween.tween(strumLines.members[3].characters[0], {alpha:0}, 3);
            FlxTween.tween(strumLines.members[4].characters[0], {alpha:0}, 3);
            FlxTween.tween(meatboyShadow, {alpha:0}, 3);
            FlxTween.tween(castleShadow, {alpha:0}, 3);
        case 2840:
            skyActive = false;
            feathers.alpha = 1;
            colored.playAnim("wings");
            feathers.playAnim("feathers");
            FlxTween.tween(isaacShadow, {alpha:0}, 2);
            columnaDer1.alpha = 0;
            columnaDer2.alpha = 0;
            columnaIzq1.alpha = 0;
            columnaIzq2.alpha = 0;
        case 2874:
            FlxTween.tween(camGame.scroll,{y: camGame.scroll.y - 1000}, 1.5, {ease:FlxEase.expoIn});
            if (isDownscroll){
               
            }
            else{
            }
        case 2904:
            voidBg.alpha = 0;
        case 2908:
            blackOverlay.alpha = 0;
            strumLines.members[1].characters.remove(colored);
        case 3077:
            camGame.target = camFollow;
            activateCamZoom = true;
            camZooming = true;
            //applyGlitch(pillars);
            //glitchValues = [0.01, 0.05, 0.1, 0.15, 0.2];
            //glitchWait = 0.03;
        case 3501:
            dad.x = 1666;
            dad.y = 1300;
        case 3513:
            dad.x = 1666;
            dad.y = 1300;
        case 3587:
            activateCamZoom = true;
            camZooming = true;

            dad.x = 1666;
            dad.y = 1300;
            glitchValues = [0.01, 0.1, 0.5, 0.75, 1, 2, 3];
            glitchTimer = 0.02;
            downpourWalls.alpha = 1;
            downpourFloor.alpha = 1;
            reflection.alpha = 1;
            ripple.alpha = 1;
            rain1.alpha = 1;
            rain2.alpha = 1;
            rainImpact.alpha = 1;
            downpourLight.alpha = 0.5;
            downpourColumn.alpha = 1;
        case 3875:
            new FlxTimer().start(0.06, function(_) {
                dad.x = dadEnlarged ? dadX2 : 1666;
                dad.y = dadEnlarged ? (dadY2 + dadYAdjust2) : 1300;
            });
        case 3876:
            dad.x = dadEnlarged ? dadX2 : 1666;
            dad.y = dadEnlarged ? (dadY2 + dadYAdjust2) : 1300;
        case 3880:
            applyGlitch(dad);
        case 3940:
            downpourWalls.alpha = 0.001;
            downpourFloor.alpha = 0.001;
            reflection.alpha = 0.001;
            ripple.alpha = 0.001;
            rain1.alpha = 0.001;
            rain2.alpha = 0.001;
            rainImpact.alpha = 0.001;
            downpourLight.alpha = 0.001;
            downpourColumn.alpha = 0.001;
        case 3944:
            downpourWalls.alpha = 1;
            downpourFloor.alpha = 1;
            reflection.alpha = 1;
            ripple.alpha = 1;
            rain1.alpha = 1;
            rain2.alpha = 1;
            rainImpact.alpha = 1;
            downpourLight.alpha = 0.5;
            downpourColumn.alpha = 1;
    }

    if (hideTinySprites)
        syncVis();
}

function applyGlitch(obj:FlxSprite)
{
    return;

    /* [dihapus] */
    glitchActive = true;
}

//looping code
var skySpeed = 1000;
var skyLayers = [];
var skyActive:Bool = false;   // true hanya saat scene kolom (step 1478 - 2840)
var leftColOffset:Float = -3500;
var rightColOffset:Float = 0;


function getHeight(spr) {
    return spr.frameHeight * spr.scale.y;
}

function moveLayerVertical(layer, elapsed) {
    var h = layer.height;
    var sprites = layer.sprites;
    var n = sprites.length;
    var step = skySpeed * layer.speedFactor * elapsed;

    for (i in 0...n) {
        var spr = sprites[i];
        spr.y += step;

        if (step < 0) {
            if (spr.y + h < -h + rightColOffset)
                spr.y += h * n;
        } else if (spr.y > FlxG.height + h + leftColOffset) {
            spr.y -= h * n;
        }
    }
}

function setskySpeed(value, time) {
    value = Std.parseFloat(value);
    time = Std.parseFloat(time);

    FlxTween.num(skySpeed, value, time, { ease: FlxTween.quadOut }, function(v:Float) {
        skySpeed = v;
    });
}

function moveNotes(percent:Float) {
    var strums = PlayState.instance.playerStrums.members;
    var totalWidth = strums[3].x + strums[3].width - strums[0].x;
    var targetCenter = FlxG.width * percent;
    var offset = targetCenter - (strums[0].x + totalWidth / 2);

    for (i in 0...4) {
        var strum = strums[i];

        FlxTween.tween(strum, {
            x: strum.x + offset
        }, Conductor.crochet / 1000 * 2, {
            ease: FlxEase.quadInOut
        });
    }
}

// ============================================================
//  HELPERS BARU
// ============================================================

// Besarkan dad. updateHitbox dulu supaya x/y menjadi pojok kiri-atas gambar (seperti aset asli),
// baru posisi dan offset kamera diatur. yAdjust menggeser posisi Y (+ = turun).
function enlargeDad(scale:Float, px:Float, py:Float, camX:Float, camY:Float, yAdjust:Float, all:Bool) {
    if (!dadCamSaved) {
        dadCamBaseX = dad.cameraOffset.x;
        dadCamBaseY = dad.cameraOffset.y;
        dadCamSaved = true;
    }

    if (all)
        enlargeOtherDads();

    var sc = scale * dadResizeFix;
    dad.scale.set(sc, sc);
    dad.updateHitbox();
    dad.x = px;
    dad.y = py + yAdjust;
    dad.cameraOffset.x = dadCamBaseX + camX;
    dad.cameraOffset.y = dadCamBaseY + camY;

    dadEnlarged = true;
}

// Karakter dad lain (strumline 0 + cris_grande) dikali dadResizeFix dari ukuran default-nya
function enlargeOtherDads() {
    var chars = [];
    for (c in strumLines.members[0].characters)
        chars.push(c);
    if (crisGrande != null && chars.indexOf(crisGrande) == -1)
        chars.push(crisGrande);

    for (i in 0...chars.length) {
        var c = chars[i];
        if (c == null || c == dad || dadList.indexOf(c) != -1) continue;

        dadList.push(c);

        var sc = c.scale.x * dadResizeFix;
        c.scale.set(sc, sc);
        c.updateHitbox();
    }
}

// Sprite dengan alpha hampir 0 disembunyikan supaya tidak digambar GPU
function syncVis() {
    for (i in 0...visList.length) {
        var spr = visList[i];
        if (spr != null && spr.exists)
            spr.visible = spr.alpha > 0.02;
    }
}
