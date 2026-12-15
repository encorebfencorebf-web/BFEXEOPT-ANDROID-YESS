// ============================================================
// BIKINI HORRORS V4 - ANDROID MERGED MENU
// Based on V3 Android-compatible menu
// Port / optimization: BFEXEOPT
// BACKGROUND 40%: hanya background (stages/island + title-bg) yang di-resize,
// jadi hanya scale background yang dikompensasi (x 2.5)
// Versi ringan: tanpa vignette, warna polos = 1x1 lalu di-scale
// ============================================================

import funkin.backend.MusicBeatState;
import funkin.menus.credits.CreditsMain;
import funkin.options.OptionsMenu;
import funkin.editors.EditorPicker;
import funkin.menus.ModSwitchMenu;
import funkin.savedata.FunkinSave;
import funkin.savedata.HighscoreEntry;

import lime.system.System;
import lime.app.Application;

import haxe.Json;
import Date;
import openfl.utils.Assets;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxCamera;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.text.FlxTextBorderStyle;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import flixel.util.FlxColor;

import funkin.backend.utils.DiscordUtil;

importScript("data/states/BFEXEOPT");


// ============================================================
// KOMPENSASI RESIZE ASET
// ============================================================

// Hanya BACKGROUND yang sudah diperkecil jadi 40% -> scale-nya dikali 1 / 0.4 = 2.5
// (fondo, sol, nubes, mar, title-bg). Logo, penjara, truk tetap ukuran asli.
var assetFix:Float = 1 / 0.4;


// ============================================================
// V4 SETTINGS
// ============================================================

// true = selalu pakai menu baru (laut, awan, matahari, logo baru, musik new_menu)
// false = menu lama (title-bg + logo lama). Shader air sudah dihapus.
var useNewMenu:Bool = true;

var selectedColor = 0x7A1A26;

// pengaman supaya kode tidak dicek 2-3x dari satu tekan Enter
var lastCheckTime:Float = -1;


// ============================================================
// CAMERAS
// ============================================================

var bgCam:FlxCamera = new FlxCamera();
var gameCam:FlxCamera = new FlxCamera();

var transitioning:Bool = false;
var logo:FlxSprite;
var jailSprite:FunkinSprite = null;

// handler disimpan supaya bisa dilepas di destroy() (tidak dobel saat balik ke menu)
var textInputHandler = null;
var keyDownHandler = null;


// ============================================================
// V4 BACKGROUND / SEA
// ============================================================

var menuSeaLayers:Array = [];
var menuSeaSpeed:Float = -400;
var menuSeaActive:Bool = false;

var menuFondo:FlxSprite;
var menuSun:FlxSprite;

var menuCloudLayers:Array = [];


// ============================================================
// MENU
// ============================================================

var menuActive:Bool = false;
var menuItems:Array = [];

var selectedIndex:Int = 0;

var itemLabels:Array<String> = [
    "Free Pay",
    "DLCs",
    "Optiones",
    "Credits"
];

var menuInputDelay:Float = 0;
var navCooldown:Float = 0;

var textWidth;

var shadow = new FlxSprite();
var warn:FlxText;


// ============================================================
// SHAKE
// ============================================================

var shake_time:Float = 0;
var shake_duration:Float = 0;
var shake_power:Float = 0;

var shakeSeedX:Float = FlxG.random.float(0, 9999);
var shakeSeedY:Float = FlxG.random.float(0, 9999);

var selecPrisonMusic = null;
var loop_prison_hit;

var storyEventFound:Bool = false;


// ============================================================
// V3 SECRET CODE
// ============================================================

var secretHint1:FlxText;
var secretHint2:FlxText;
var secretHint3:FlxText;
var secretHint4:FlxText;

var secretHint1X:Float = 0;
var secretHint1Y:Float = 0;

var secretHint2X:Float = 0;
var secretHint2Y:Float = 20;

var secretHint3X:Float = 0;
var secretHint3Y:Float = 40;

var secretHint4X:Float = 0;
var secretHint4Y:Float = 60;

var secretCodeOpen:Bool = false;
var secretInput:String = "";

var secretButton:FlxText;

var secretPanelBorder:FlxSprite;
var secretPanel:FlxSprite;

var secretInputText:FlxText;
var secretStatus:FlxText;


// ============================================================
// V4 BACKGROUND FUNCTIONS
// ============================================================

function createMenuBackground(prefix:String)
{
    menuFondo = new FlxSprite();

    menuFondo.loadGraphic(
        Paths.image("stages/island/" + prefix + "fondo")
    );

    // skala desain (0.5 x assetFix), tapi minimal harus menutupi layar penuh
    var fondoScale:Float = Math.max(
        0.5 * assetFix,
        Math.max(
            FlxG.width / menuFondo.frameWidth,
            FlxG.height / menuFondo.frameHeight
        )
    );

    menuFondo.scale.set(fondoScale, fondoScale);
    menuFondo.updateHitbox();

    menuFondo.camera = bgCam;

    menuFondo.x = (FlxG.width - menuFondo.width) / 2;
    menuFondo.y = (FlxG.height - menuFondo.height) / 2;

    add(menuFondo);


    if (prefix == "atardecer/")
    {
        menuSun = new FlxSprite();

        menuSun.loadGraphic(
            Paths.image("stages/island/atardecer/sol")
        );

        menuSun.scale.set(0.25 * assetFix, 0.25 * assetFix);
        menuSun.updateHitbox();

        menuSun.camera = bgCam;

        menuSun.x = (FlxG.width - menuSun.width) / 2 + 150;
        menuSun.y = (FlxG.height - menuSun.height) / 2 - 200;

        add(menuSun);
    }
}


function createMenuClouds(prefix:String)
{
    menuCloudLayers = [];

    var clouds = [
        {name: prefix + "nubes_1", y: 40, scroll: 0.05},
        {name: prefix + "nubes_2", y: 140, scroll: 0.2}
    ];

    for (cloudData in clouds)
    {
        var sprites = [];
        var tileCount:Int = 3;
        var i:Int = 0;

        while (i < tileCount)
        {
            var spr = new FlxSprite();

            spr.loadGraphic(
                Paths.image("stages/island/" + cloudData.name)
            );

            spr.scale.set(0.5 * assetFix, 0.5 * assetFix);
            spr.updateHitbox();

            spr.camera = bgCam;

            if (i == 0)
                tileCount = Math.ceil(FlxG.width / spr.width) + 2;

            spr.x = i * spr.width;
            spr.y = cloudData.y;

            sprites.push(spr);

            add(spr);

            i++;
        }

        menuCloudLayers.push({
            sprites: sprites,
            width: sprites[0].width,
            speedFactor: cloudData.scroll
        });
    }
}


function createMenuSea(prefix:String)
{
    menuSeaLayers = [];

    var layers = [
        {name: prefix + "mar_atras", speedFactor: 0.2},
        {name: prefix + "no_tan_atras", speedFactor: 0.4},
        {name: prefix + "no_tan_alante", speedFactor: 0.7},
        {name: prefix + "mar_alante", speedFactor: 1.0}
    ];

    for (layerData in layers)
    {
        var sprites = [];
        var tileCount:Int = 3;
        var i:Int = 0;

        while (i < tileCount)
        {
            var spr = new FlxSprite();

            spr.loadGraphic(
                Paths.image("stages/island/" + layerData.name)
            );

            spr.scale.set(0.5 * assetFix, 0.5 * assetFix);
            spr.updateHitbox();

            spr.camera = bgCam;

            if (i == 0)
                tileCount = Math.ceil(FlxG.width / spr.width) + 2;

            spr.x = i * spr.width;
            spr.y = FlxG.height * 0.9 - spr.height / 2;

            sprites.push(spr);

            add(spr);

            i++;
        }

        menuSeaLayers.push({
            sprites: sprites,
            width: sprites[0].width,
            speedFactor: layerData.speedFactor
        });
    }

    // jaga-jaga: kalau laut terlalu pendek, geser turun sampai menyentuh dasar layar
    var maxBottom:Float = 0;

    for (layer in menuSeaLayers)
        for (spr in layer.sprites)
            if (spr.y + spr.height > maxBottom)
                maxBottom = spr.y + spr.height;

    if (maxBottom < FlxG.height)
    {
        for (layer in menuSeaLayers)
            for (spr in layer.sprites)
                spr.y += FlxG.height - maxBottom;
    }

    menuSeaActive = true;
}


// ============================================================
// CREATE
// ============================================================

function create()
{
    trace("Save name: " + FlxG.save.name);
    trace("Save path: " + FlxG.save.path);
    trace("Is bound: " + FlxG.save.isBound);

    trace(FlxG.save.data.clearedSongs);


    // --------------------------------------------------------
    // STORY / SAVE
    // --------------------------------------------------------

    checkStoryProgression();


    menuActive = false;
    transitioning = false;

    selectedIndex = 0;

    menuItems = [];

    menuSeaActive = false;

    secretCodeOpen = false;
    secretInput = "";


    // --------------------------------------------------------
    // SECRET INPUT: ANDROID KEYBOARD
    // --------------------------------------------------------

    textInputHandler = function(text:String)
        {
            if (!secretCodeOpen)
                return;


            if (
                (text == "\n" || text == "\r") &&
                secretInput.length > 0
            )
            {
                checkSecretCode();
                return;
            }


            for (i in 0...text.length)
            {
                var char = text.charAt(i).toLowerCase();

                if (
                    (char >= "0" && char <= "9") ||
                    (char >= "a" && char <= "z")
                )
                {
                    if (secretInput.length < 20)
                    {
                        secretInput += char;

                        secretInputText.text = secretInput + "_";

                        secretStatus.text = "";

                        FlxG.sound.play(
                            Paths.sound("menu/scroll"),
                            0.4
                        );
                    }
                }
            }
        };

    FlxG.stage.window.onTextInput.add(textInputHandler);


    // --------------------------------------------------------
    // SECRET INPUT: ENTER KEY
    // --------------------------------------------------------

    keyDownHandler = function(keyCode, modifier)
        {
            if (!secretCodeOpen)
                return;

            if (keyCode == 13)
            {
                if (secretInput.length > 0)
                    checkSecretCode();
            }
        };

    FlxG.stage.window.onKeyDown.add(keyDownHandler);


    // --------------------------------------------------------
    // MUSIC
    // --------------------------------------------------------

    var targetSong:String = "freakyMenu";

    if (useNewMenu)
    {
        targetSong = "new_menu";
        selectedColor = FlxColor.fromRGB(200, 0, 200);
    }


    if (
        FlxG.sound.music == null ||
        FlxG.sound.music.assetPath != Paths.music(targetSong)
    )
    {
        FlxG.sound.playMusic(
            Paths.music(targetSong),
            1.0,
            true
        );
    }


    // --------------------------------------------------------
    // CAMERAS
    // --------------------------------------------------------

    bgCam.bgColor = 0x00000000;
    gameCam.bgColor = 0x00000000;

    bgCam.useBgAlphaBlending = true;
    gameCam.useBgAlphaBlending = true;


    // (shader air dihapus supaya ringan)

    FlxG.cameras.add(bgCam, false);
    FlxG.cameras.add(gameCam, false);


    // --------------------------------------------------------
    // BACKGROUND
    // --------------------------------------------------------

    if (useNewMenu)
    {
        var time = getTime();

        createMenuBackground(time);
        createMenuSea(time);
        createMenuClouds(time);
    }
    else
    {
        // title-bg hanya dimuat kalau memang dipakai (hemat memori)
        var bgArt = new FlxSprite();

        bgArt.loadGraphic(
            Paths.image("title-bg")
        );

        bgArt.scale.set(0.65 * assetFix, 0.65 * assetFix);

        bgArt.alpha = 0;

        bgArt.updateHitbox();

        bgArt.camera = bgCam;

        add(bgArt);

        FlxTween.tween(
            bgArt,
            {alpha: 0.7},
            6.2,
            {ease: FlxEase.quartOut}
        );
    }


    // --------------------------------------------------------
    // LOGO SHADOW
    // --------------------------------------------------------

    shadow = new FlxSprite();

    if (useNewMenu)
    {
        shadow.loadGraphic(
            Paths.image("menus/titlescreen/terror_y_diversion")
        );
    }
    else
    {
        shadow.loadGraphic(
            Paths.image("menus/titlescreen/SPONGEFUNESLOGO")
        );
    }

    shadow.scale.set(0.5, 0.5);

    shadow.updateHitbox();

    shadow.color = 0xFF000000;

    shadow.alpha = 0.5;

    shadow.x = (FlxG.width - shadow.width) / 2 + 14;

    shadow.y = -shadow.height + 14;

    shadow.camera = gameCam;

    add(shadow);


    FlxTween.tween(
        shadow,
        {
            y: (FlxG.height - shadow.height) / 2 + 14
        },
        4.2,
        {
            ease: FlxEase.quartOut,

            onComplete: (_) ->
            {
                FlxTween.tween(
                    shadow,
                    {y: shadow.y - 15},
                    1.4,
                    {
                        type: FlxTween.PINGPONG,
                        ease: FlxEase.sineInOut
                    }
                );
            }
        }
    );


    // --------------------------------------------------------
    // LOGO
    // --------------------------------------------------------

    logo = new FlxSprite();

    if (useNewMenu)
    {
        logo.loadGraphic(
            Paths.image("menus/titlescreen/terror_y_diversion")
        );
    }
    else
    {
        logo.loadGraphic(
            Paths.image("menus/titlescreen/SPONGEFUNESLOGO")
        );
    }

    logo.scale.set(0.5, 0.5);

    logo.updateHitbox();

    logo.x = (FlxG.width - logo.width) / 2;

    logo.y = -logo.height;

    logo.camera = gameCam;

    add(logo);


    FlxTween.tween(
        logo,
        {
            y: (FlxG.height - logo.height) / 2
        },
        4.2,
        {
            ease: FlxEase.quartOut,

            onComplete: (_) ->
            {
                FlxTween.tween(
                    logo,
                    {y: logo.y - 15},
                    1.4,
                    {
                        type: FlxTween.PINGPONG,
                        ease: FlxEase.sineInOut
                    }
                );
            }
        }
    );


    // --------------------------------------------------------
    // PRISON SPRITE
    // --------------------------------------------------------

    jailSprite = new FunkinSprite(
        650,
        85,
        Paths.image("menus/prison/horror_bob_jail")
    );

    jailSprite.camera = gameCam;

    jailSprite.scale.set(0.5, 0.5);

    jailSprite.x =
        1260 -
        jailSprite.width / 2 -
        150 * 0.5;

    jailSprite.y =
        FlxG.height -
        jailSprite.height / 2 -
        150 * 0.5;

    add(jailSprite);

    jailSprite.visible = false;

    jailSprite.animation.addByPrefix(
        "horror_jail",
        "horror_jail",
        24,
        true
    );

    jailSprite.animation.addByPrefix(
        "sound",
        "sound",
        24,
        false
    );

    jailSprite.addOffset(
        "sound",
        36,
        15
    );


    if (FlxG.save.data.unlockedV2)
        jailSprite.alpha = 0;


    jailSprite.playAnim("horror_jail");


    // --------------------------------------------------------
    // WARNING TEXT
    // --------------------------------------------------------

    warn = new FlxText(
        0,
        0,
        FlxG.width,
        "Press enter to play me game\nPort Opt By BFEXEOPT",
        25
    );

    warn.setFormat(
        Paths.font("KrabbyPatty.otf"),
        25,
        0xFFFFFFFF,
        FlxTextAlign.CENTER,
        FlxTextBorderStyle.SHADOW,
        0xFF000000
    );

    warn.borderSize = 2;

    warn.screenCenter();

    warn.antialiasing = true;

    warn.y += 300;

    warn.camera = gameCam;

    add(warn);


    var baseY = warn.y;

    FlxTween.num(
        0,
        1,
        2,
        {
            type: FlxTween.PINGPONG,
            ease: FlxEase.sineInOut
        },
        (val:Float) ->
        {
            warn.y = baseY - 10 + (val * 20);
        }
    );


    // --------------------------------------------------------
    // MENU ITEMS
    // --------------------------------------------------------

    for (i in 0...itemLabels.length)
    {
        textWidth = 400;

        var item = new FlxText(
            0,
            230 + i * 70,
            textWidth,
            itemLabels[i],
            85
        );

        item.setFormat(
            Paths.font("KrabbyPatty.otf"),
            32,
            0xFFFFFF,
            FlxTextAlign.RIGHT,
            0x000000
        );

        item.antialiasing = true;

        item.borderSize = 2;

        item.borderColor = 0xFF170E41;

        item.borderStyle = FlxTextBorderStyle.OUTLINE;

        item.visible = false;

        item.camera = gameCam;

        item.x = FlxG.width / 2 + 120 - textWidth;

        add(item);

        menuItems.push(item);
    }


    // --------------------------------------------------------
    // PRISON MENU ITEM
    // --------------------------------------------------------

    menuItems.push(jailSprite);

    if (FlxG.save.data.unlockedV2)
        menuItems.remove(jailSprite);


    // --------------------------------------------------------
    // STORY EVENT
    // --------------------------------------------------------

    storyEventFound =
        FlxG.save.data.storyStage >
        FlxG.save.data.lastSeenStage ||
        !FlxG.save.data.hasMetPrisoner;

    if (storyEventFound)
        playPrisonHitLoop();


    // ========================================================
    // SECRET CODE BUTTON
    // ========================================================

    secretButton = new FlxText(
        25,
        FlxG.height - 300,
        220,
        "SECRET CODE",
        28
    );

    secretButton.setFormat(
        Paths.font("KrabbyPatty.otf"),
        28,
        0xFFFFFFFF,
        "center"
    );

    secretButton.antialiasing = false;

    secretButton.borderSize = 2;

    secretButton.borderColor = 0xFF170E41;

    secretButton.borderStyle = FlxTextBorderStyle.OUTLINE;

    secretButton.camera = gameCam;

    add(secretButton);


    // --------------------------------------------------------
    // SECRET PANEL BORDER
    // --------------------------------------------------------

    // warna polos: 1x1 lalu diperbesar (hemat memori)
    secretPanelBorder = new FlxSprite().makeGraphic(
        1,
        1,
        0xFF4AA3FF
    );

    secretPanelBorder.setGraphicSize(624, 244);

    secretPanelBorder.updateHitbox();

    secretPanelBorder.screenCenter();

    secretPanelBorder.camera = gameCam;

    secretPanelBorder.visible = false;

    add(secretPanelBorder);


    // --------------------------------------------------------
    // SECRET PANEL
    // --------------------------------------------------------

    secretPanel = new FlxSprite().makeGraphic(
        1,
        1,
        0xFF071A33
    );

    secretPanel.setGraphicSize(610, 230);

    secretPanel.updateHitbox();

    secretPanel.x = secretPanelBorder.x + 7;

    secretPanel.y = secretPanelBorder.y + 7;

    secretPanel.camera = gameCam;

    secretPanel.visible = false;

    add(secretPanel);


    // --------------------------------------------------------
    // SECRET HINTS
    // --------------------------------------------------------

    secretHint1 = makeSecretHint(secretHint1X, secretHint1Y, "Kode semua lagu: BFEXEOPT");
    secretHint2 = makeSecretHint(secretHint2X, secretHint2Y, "Unlock all songs: BFEXEOPT");
    secretHint3 = makeSecretHint(secretHint3X, secretHint3Y, "Desbloquear todas as músicas: BFEXEOPT");
    secretHint4 = makeSecretHint(secretHint4X, secretHint4Y, "Desbloquear todas las canciones: BFEXEOPT");


    // --------------------------------------------------------
    // SECRET INPUT TEXT
    // --------------------------------------------------------

    secretInputText = new FlxText(
        secretPanel.x + 20,
        secretPanel.y + 105,
        secretPanel.width - 40,
        "_",
        32
    );

    secretInputText.setFormat(
        Paths.font("KrabbyPatty.otf"),
        32,
        0xFFEAF4F4,
        "center"
    );

    secretInputText.antialiasing = false;

    secretInputText.camera = gameCam;

    secretInputText.visible = false;

    add(secretInputText);


    // --------------------------------------------------------
    // SECRET STATUS
    // --------------------------------------------------------

    secretStatus = new FlxText(
        secretPanel.x + 20,
        secretPanel.y + 170,
        secretPanel.width - 40,
        "",
        19
    );

    secretStatus.setFormat(
        Paths.font("KrabbyPatty.otf"),
        19,
        0xFFFFFFFF,
        "center"
    );

    secretStatus.antialiasing = false;

    secretStatus.camera = gameCam;

    secretStatus.visible = false;

    add(secretStatus);
    addDPad("UP_DOWN");
    addButton("A_B");      // B = tutup panel kode rahasia
    addDPadCamera();
    addButtonCamera();
}


function makeSecretHint(offX:Float, offY:Float, str:String)
{
    var hint = new FlxText(
        secretPanel.x + offX,
        secretPanel.y + offY,
        secretPanel.width - 30,
        str,
        17
    );

    hint.setFormat(
        Paths.font("KrabbyPatty.otf"),
        17,
        0xFFEAF4F4,
        "center"
    );

    hint.antialiasing = false;

    hint.camera = gameCam;

    hint.visible = false;

    add(hint);

    return hint;
}


// ============================================================
// TIMER
// ============================================================

var tottalTimer:Float =
    FlxG.random.float(100, 1000);


// ============================================================
// SECRET CODE FUNCTIONS
// ============================================================

function openSecretCode()
{
    secretHint1.visible = true;
    secretHint2.visible = true;
    secretHint3.visible = true;
    secretHint4.visible = true;

    secretCodeOpen = true;

    secretInput = "";

    secretInputText.text = "_";

    secretStatus.text = "ENTER SECRET CODE";

    secretPanelBorder.visible = true;
    secretPanel.visible = true;

    secretInputText.visible = true;
    secretStatus.visible = true;

    FlxG.stage.window.textInputEnabled = true;
}


function closeSecretCode()
{
    secretHint1.visible = false;
    secretHint2.visible = false;
    secretHint3.visible = false;
    secretHint4.visible = false;

    secretCodeOpen = false;

    secretInput = "";

    secretPanelBorder.visible = false;
    secretPanel.visible = false;

    secretInputText.visible = false;
    secretStatus.visible = false;

    FlxG.stage.window.textInputEnabled = false;
}


function checkSecretCode()
{
    // Enter terbaca di onTextInput + onKeyDown + update sekaligus -> abaikan yang dobel
    if (tottalTimer - lastCheckTime < 0.2) return;
    lastCheckTime = tottalTimer;

    var code = secretInput.toLowerCase();

    if (code == "bfexeopt")
    {
        // Unlock all songs
        FlxG.save.data.allSongsUnlocked = true;

        FlxG.save.flush();

        secretStatus.text = "ALL 46 SONGS UNLOCKED!";

        FlxG.sound.play(
            Paths.sound("menu/confirm")
        );

        FlxTween.cancelTweensOf(secretPanel);

        FlxTween.tween(
            secretPanel,
            {alpha: 0},
            0.4,
            {
                startDelay: 1.5,

                onComplete: (_) ->
                {
                    closeSecretCode();

                    secretPanel.alpha = 1;
                }
            }
        );
    }
    else
    {
        secretStatus.text = "WRONG CODE";

        FlxG.sound.play(
            Paths.sound("menu/cancelMenu"),
            1
        );

        secretInput = "";

        secretInputText.text = "_";
    }
}


// ============================================================
// UPDATE
// ============================================================

function update(elapsed:Float)
{
    // --------------------------------------------------------
    // SEA / CLOUD MOVEMENT
    // --------------------------------------------------------

    if (menuSeaActive)
    {
        for (layer in menuSeaLayers)
            moveMenuSeaLayer(layer, elapsed);

        for (layer in menuCloudLayers)
            moveMenuCloudLayer(layer, elapsed);
    }


    // --------------------------------------------------------
    // CAMERA SHAKE
    // --------------------------------------------------------

    if (shake_time > 0)
    {
        shake_time -= elapsed;

        var strength =
            shake_power * (shake_time / shake_duration);

        var t = tottalTimer * 35;

        var offsetX =
            Math.sin(t + shakeSeedX) *
            strength *
            FlxG.width;

        var offsetY =
            Math.cos(t + shakeSeedY) *
            strength *
            FlxG.height;

        gameCam.x = offsetX;
        gameCam.y = offsetY;

        bgCam.x = offsetX;
        bgCam.y = offsetY;


        if (shake_time <= 0)
        {
            gameCam.x = 0;
            gameCam.y = 0;

            bgCam.x = 0;
            bgCam.y = 0;
        }
    }


    tottalTimer += elapsed;


    // --------------------------------------------------------
    // SECRET CODE MODE
    // --------------------------------------------------------

    if (secretCodeOpen)
    {
        // BACKSPACE
        // Dicek DULUAN lalu return: di Codename, Backspace juga terhitung
        // controls.BACK, jadi dulu menghapus huruf malah menutup panel.

        if (FlxG.keys.justPressed.BACKSPACE)
        {
            if (secretInput.length > 0)
            {
                secretInput = secretInput.substring(0, secretInput.length - 1);
                secretInputText.text = secretInput.length > 0 ? secretInput + "_" : "_";
                FlxG.sound.play(Paths.sound("menu/scroll"), 0.4);
            }
            return;
        }


        // ENTER / tombol A: cek kode hanya kalau sudah diisi

        if (controls.ACCEPT)
        {
            if (secretInput.length > 0) checkSecretCode();
            return;
        }


        // BACK

        if (controls.BACK)
        {
            closeSecretCode();
            return;
        }


        // MOUSE / TOUCH

        if (FlxG.mouse.justPressed)
        {
            var insidePanel:Bool =
                FlxG.mouse.overlaps(
                    secretPanelBorder,
                    gameCam
                );

            if (insidePanel)
            {
                FlxG.stage.window.textInputEnabled = false;
                FlxG.stage.window.textInputEnabled = true;

                return;
            }
            else
            {
                closeSecretCode();
                return;
            }
        }

        return;
    }

    // --------------------------------------------------------
    // MENU DELAY
    // --------------------------------------------------------

    if (menuInputDelay > 0)
    {
        menuInputDelay -= elapsed;

        if (menuInputDelay <= 0)
            menuInputDelay = 0;
    }


    // --------------------------------------------------------
    // SECRET CODE BUTTON
    // --------------------------------------------------------

    if (
        FlxG.mouse.justPressed &&
        FlxG.mouse.overlaps(secretButton, gameCam)
    )
    {
        openSecretCode();
        return;
    }


    // --------------------------------------------------------
    // OPEN MAIN MENU
    // --------------------------------------------------------

    if (
        controls.ACCEPT &&
        !menuActive &&
        !transitioning
    )
    {
        FlxG.sound.play(
            Paths.sound("menu/scroll")
        );

        menuActive = true;

        menuInputDelay = 0.4;

        startMenuTransition();
    }


    // --------------------------------------------------------
    // MAIN MENU CONTROLS
    // --------------------------------------------------------

    if (
        menuActive &&
        !transitioning &&
        menuInputDelay <= 0
    )
    {
        if (navCooldown > 0)
            navCooldown -= elapsed;

        if (controls.UP_P && navCooldown <= 0)
        {
            navCooldown = 0.15;

            FlxG.sound.play(
                Paths.sound("menu/scroll")
            );

            selectedIndex =
                (
                    selectedIndex - 1 + menuItems.length
                ) % menuItems.length;

            updateMenuVisuals();
        }


        if (controls.DOWN_P && navCooldown <= 0)
        {
            navCooldown = 0.15;

            FlxG.sound.play(
                Paths.sound("menu/scroll")
            );

            selectedIndex =
                (selectedIndex + 1) % menuItems.length;

            updateMenuVisuals();
        }


        if (controls.ACCEPT)
        {
            if (selectedIndex != 3)
            {
                transitioning = true;

                startPixelTransition(selectedIndex);
            }
            else
            {
                try {
                    FlxG.openURL("https://bikinihorrors.neocities.org/credits");
                } catch (e:Dynamic) {
                    trace("Gagal membuka URL: " + e);
                }
            }

            FlxG.sound.play(
                Paths.sound("menu/confirm")
            );
        }
    }
}


// ============================================================
// SEA / CLOUD MOVEMENT
// ============================================================

function moveMenuSeaLayer(layer, elapsed)
{
    var w = layer.width;
    var n = layer.sprites.length;

    var speed = menuSeaSpeed * layer.speedFactor;

    for (spr in layer.sprites)
        spr.x += speed * elapsed;


    for (i in 0...n)
    {
        var spr = layer.sprites[i];

        if (speed < 0)
        {
            if (spr.x + w < 0)
                spr.x += w * n;
        }
        else
        {
            if (spr.x > FlxG.width)
                spr.x -= w * n;
        }
    }
}


function moveMenuCloudLayer(layer, elapsed)
{
    var w = layer.width;
    var n = layer.sprites.length;

    var speed = menuSeaSpeed * layer.speedFactor;

    for (spr in layer.sprites)
        spr.x += speed * elapsed;


    for (i in 0...n)
    {
        var spr = layer.sprites[i];

        if (speed < 0)
        {
            if (spr.x + w < 0)
                spr.x += w * n;
        }
        else
        {
            if (spr.x > FlxG.width)
                spr.x -= w * n;
        }
    }
}


// ============================================================
// PIXEL TRANSITION
// ============================================================

var fade = new FlxSprite(0, 0);


function startPixelTransition(index:Int)
{
    // layar hitam: 1x1 lalu diperbesar (hemat memori)
    fade.makeGraphic(
        1,
        1,
        0xFF000000
    );

    fade.setGraphicSize(FlxG.width, FlxG.height);

    fade.updateHitbox();

    fade.alpha = 0;

    fade.scrollFactor.set();

    fade.camera = gameCam;

    trace(index);


    // DLC
    if (index == 1)
    {
        handleShopEnter();
    }
    else
    {
        add(fade);

        FlxTween.tween(
            fade,
            {alpha: 1},
            1.5,
            {
                ease: FlxEase.quadInOut,

                onComplete: (_) ->
                {
                    switch (index)
                    {
                        // FREE PLAY
                        case 0:
                            FlxG.switchState(
                                new ModState("VSelectionState")
                            );

                        // OPTIONS
                        case 2:
                            FlxG.switchState(
                                new OptionsMenu()
                            );

                        // PRISON
                        case 4:
                            FlxG.switchState(
                                new ModState("PrisonState")
                            );
                    }
                }
            }
        );
    }
}


// ============================================================
// DLC TRUCK TRANSITION
// ============================================================

var furgo:FunkinSprite;


function handleShopEnter()
{
    furgo = new FunkinSprite(
        FlxG.width,
        FlxG.height,
        Paths.image("menus/camioneta")
    );

    furgo.scale.set(0.5, 0.5);

    furgo.updateHitbox();

    furgo.addAnim(
        "idle",
        "motorola",
        20,
        true
    );

    furgo.playAnim("idle");

    furgo.camera = gameCam;

    furgo.y -= furgo.height;

    add(furgo);

    add(fade);

    furgo.alpha = 1;

    var duration:Float = 1.5;


    for (item in menuItems)
    {
        FlxTween.tween(
            item,
            {alpha: 0},
            duration
        );
    }


    FlxTween.tween(
        logo,
        {alpha: 0},
        duration
    );

    FlxTween.tween(
        shadow,
        {alpha: 0},
        duration
    );

    FlxTween.tween(
        FlxG.sound.music,
        {volume: 0},
        5
    );


    new FlxTimer().start(
        0.5,
        function(_)
        {
            FlxTween.tween(
                furgo,
                {x: 510},
                1.75,
                {ease: FlxEase.quartOut}
            );


            new FlxTimer().start(
                1.5,
                function(_)
                {
                    furgo.stopAnim();

                    FlxG.sound.play(
                        Paths.sound("una_cucaracha"),
                        0.75,
                        false
                    );


                    FlxTween.tween(
                        gameCam,
                        {zoom: 3},
                        2,
                        {ease: FlxEase.quartInOut}
                    );


                    FlxTween.tween(
                        gameCam.scroll,
                        {
                            y: furgo.y - furgo.height - 60
                        },
                        2,
                        {ease: FlxEase.quartInOut}
                    );


                    FlxTween.tween(
                        fade,
                        {alpha: 1},
                        2,
                        {
                            ease: FlxEase.quartIn,

                            onComplete: function(_)
                            {
                                FlxG.switchState(
                                    new ModState("ShopState")
                                );
                            }
                        }
                    );
                }
            );
        }
    );
}


// ============================================================
// PRISON HIT LOOP
// ============================================================

function playPrisonHitLoop()
{
    jailSprite.playAnim("sound", false);

    startShake(0.005, 0.1);

    loop_prison_hit = FlxG.sound.play(
        Paths.sound("prison-hit"),
        1.0,
        false,
        null,
        true,
        () ->
        {
            playPrisonHitLoop();
        }
    );
}


// ============================================================
// MENU TRANSITION
// ============================================================

function startMenuTransition()
{
    var targetLogoX = logo.x - 120;


    FlxTween.tween(
        logo,
        {x: targetLogoX},
        1.2,
        {ease: FlxEase.quartInOut}
    );


    FlxTween.tween(
        shadow,
        {x: targetLogoX + 14},
        1.2,
        {ease: FlxEase.quartInOut}
    );


    FlxTween.tween(
        warn,
        {alpha: 0},
        0.6,
        {ease: FlxEase.quartInOut}
    );


    if (loop_prison_hit != null)
    {
        FlxTween.tween(
            loop_prison_hit,
            {volume: 1.0},
            0.6
        );
    }


    for (i in 0...menuItems.length)
    {
        var item = menuItems[i];

        if (Std.isOfType(item, FlxText))
        {
            item.visible = true;

            item.alpha = 0;

            item.x = FlxG.width + 100;


            FlxTween.tween(
                item,
                {
                    x: FlxG.width - 60 - textWidth,
                    alpha: 1
                },
                1.0 + i * 0.05,
                {
                    ease: FlxEase.quartOut,

                    onComplete: (_) ->
                    {
                        updateMenuVisuals();
                    }
                }
            );
        }
        else
        {
            item.visible = true;

            item.alpha = 0;

            FlxTween.tween(
                item,
                {alpha: 1},
                1,
                {ease: FlxEase.quartOut}
            );
        }
    }
}


// ============================================================
// MENU VISUALS
// ============================================================

function updateMenuVisuals()
{
    for (i in 0...menuItems.length)
    {
        var item = menuItems[i];

        var isSelected = (i == selectedIndex);

        FlxTween.cancelTweensOf(item);


        if (item == jailSprite)
        {
            if (selecPrisonMusic != null)
                FlxTween.cancelTweensOf(selecPrisonMusic);


            FlxTween.cancelTweensOf(FlxG.sound.music);

            FlxTween.cancelTweensOf(item.scale);


            // 0.57 = hover, 0.5 = normal
            FlxTween.tween(
                item.scale,
                {
                    x: isSelected ? 0.57 : 0.5,
                    y: isSelected ? 0.57 : 0.5
                },
                0.5,
                {ease: FlxEase.elasticOut}
            );


            if (isSelected)
            {
                jailSprite.playAnim("sound", false);

                startShake(0.01, 0.13);

                FlxG.sound.play(
                    Paths.sound("prison-hit"),
                    1.0,
                    false
                );


                FlxTween.tween(
                    FlxG.sound.music,
                    {volume: 0.05},
                    0.1
                );


                if (selecPrisonMusic == null)
                {
                    selecPrisonMusic = FlxG.sound.play(
                        Paths.music("prison_select"),
                        0.5,
                        true
                    );
                }
                else
                {
                    FlxTween.tween(
                        selecPrisonMusic,
                        {volume: 0.5},
                        0.4
                    );
                }
            }
            else
            {
                if (!storyEventFound)
                    jailSprite.playAnim("horror_jail", false);


                FlxTween.tween(
                    FlxG.sound.music,
                    {volume: 1},
                    0.4
                );


                if (selecPrisonMusic != null)
                {
                    FlxTween.tween(
                        selecPrisonMusic,
                        {volume: 0},
                        0.4
                    );
                }
            }
        }
        else
        {
            // teks menu tidak di-resize, jadi scale tetap
            FlxTween.tween(
                item.scale,
                {
                    x: isSelected ? 1.3 : 1.0,
                    y: isSelected ? 1.3 : 1.0
                },
                0.25,
                {ease: FlxEase.quartOut}
            );


            item.color =
                isSelected
                    ? selectedColor
                    : 0xFFFFFFFF;

            item.borderColor = 0xFF170E41;


            FlxTween.tween(
                item,
                {
                    x:
                        (FlxG.width - 60 - item.width) +
                        (isSelected ? -60 : 0)
                },
                0.25,
                {ease: FlxEase.quartOut}
            );
        }
    }
}


// ============================================================
// SHAKE
// ============================================================

function startShake(power:Float, duration:Float)
{
    shake_power = power;

    shake_duration = duration;

    shake_time = duration;
}


// ============================================================
// TIME / BACKGROUND VARIANT
// ============================================================

function getTime():String
{
    // jam perangkat (lokal). Kalau gagal dibaca, pakai siang.
    var hours:Int = 12;

    try
    {
        hours = Date.now().getHours();
    }
    catch (e:Dynamic)
    {
        trace("Gagal membaca jam: " + Std.string(e));
    }

    var prefix:String = "";

    // Atur jam di sini (format 24 jam):
    //   fajar/sore : dayStart-1 .. dayStart dan duskStart .. nightStart
    //   siang      : dayStart .. duskStart
    //   malam      : nightStart .. dayStart-1
    var dawnStart:Int = 5;   // 05:00 - 06:00 = atardecer (matahari terbit)
    var dayStart:Int = 6;    // 06:00 - 17:00 = siang
    var duskStart:Int = 17;  // 17:00 - 19:00 = atardecer (sore)
    var nightStart:Int = 19; // 19:00 - 05:00 = malam

    if (hours >= dayStart && hours < duskStart)
        prefix = "";

    else if (
        (hours >= duskStart && hours < nightStart) ||
        (hours >= dawnStart && hours < dayStart)
    )
        prefix = "atardecer/";

    else
        prefix = "noche/";


    // kalau aset variasi itu tidak ada, jatuh ke versi siang
    // supaya tidak muncul layar kosong / error asset
    try
    {
        if (
            prefix != "" &&
            !Assets.exists(Paths.image("stages/island/" + prefix + "fondo"))
        )
        {
            trace("Aset '" + prefix + "' tidak ada, pakai siang");
            prefix = "";
        }
    }
    catch (e:Dynamic)
    {
        prefix = "";
    }

    trace("Jam: " + hours + " -> '" + prefix + "'");

    return prefix;
}


// ============================================================
// DESTROY - lepas listener supaya tidak menumpuk
// ============================================================

function destroy()
{
    if (textInputHandler != null)
        FlxG.stage.window.onTextInput.remove(textInputHandler);

    if (keyDownHandler != null)
        FlxG.stage.window.onKeyDown.remove(keyDownHandler);

    FlxG.stage.window.textInputEnabled = false;
}
