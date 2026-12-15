import BaseFreeplay;
import flixel.text.FlxText;
import flixel.text.FlxTextBorderStyle;
import flixel.util.FlxColor;
import flixel.text.FlxTextAlign;
import flixel.text.FlxTextBorderStyle;
import flixel.util.FlxColor;

var baseFree:BaseFreeplay;

var group:FlxSpriteGroup = new FlxSpriteGroup();

var angleVelocity:Float = 0;
var stiffness:Float = 0.1;
var damping:Float = 0.82;
var targetAngle:Float = 0;

var shakeStrength:Float = 0;
var groupDefaultY:Float = 0;

//Song exclusives
var fevilMode:Bool = false;

var unheardMode:Bool = false;
var unheardSong;

var blackOverlay;
var whiteBg;

//for megamortalmadness

var megamortalMode:Bool=false;

var isMMM:Bool = false;
var mmmSpeedX:Float = 200;
var mmmSpeedY:Float = 200;
var mmmHue:Float = 0;

var horrorNotif:FlxSprite;
var showNotif:Bool = false;

// Warna judul MMM tidak perlu diganti tiap frame (FlxText digambar ulang
// setiap warna berubah). ~20x per detik sudah terlihat mulus.
var mmmTimer:Float = 0;

// RINGAN: kotak warna polos = 1 pixel putih (cache bersama) yang diperbesar & diwarnai.
function kotakPolos(warna:FlxColor):FlxSprite {
    var s = new FlxSprite();
    s.makeGraphic(1, 1, FlxColor.WHITE, false, "px_putih");
    s.scale.set(FlxG.width, FlxG.height);
    s.updateHitbox();
    s.color = warna;
    s.scrollFactor.set(0, 0);
    s.active = false;
    return s;
}

function create(){
    baseFree = new BaseFreeplay(this,3);
}

function postCreate()
{
    trace(FlxG.save.data.lastSeenStage);
    trace(FlxG.save.data.storyStage);
    showNotif = checkStoryProgression(); 

    megamortalMode = FlxG.save.data.megaMortalMode;
    trace(FlxG.save.data.megaMortalMode);
    horrorNotif = new FlxSprite(10, FlxG.height, Paths.image("menus/horror_notif"));
    horrorNotif.alpha = 0;

    if (megamortalMode)
        baseFree.music="prison_select";
    else
        baseFree.music="freeplay";
    baseFree.music="freeplay";
    baseFree.playSong();

    if (showNotif){
        horrorNotif.alpha = 1;
        FlxG.sound.play(Paths.sound('prison-hit'), 0.5, true);
    }

    //Data for songs
    baseFree.songMixes = [
        "infinete" => ["infinete", "infinete-es-mix"]
    ];

    baseFree.songCutscenes = [
        "pool-parti" => "pizza_tower",
        "for-you-someday" => "for-you-someday",
        "Fertility" => "fertility-5",
        "kaka" => "vent-art",
        "steamunlocked" => "sirope/cinematicaintrosirope"
    ];

    whiteBg = kotakPolos(FlxColor.WHITE);
    whiteBg.alpha = 0;
    add(whiteBg);

    blackOverlay = kotakPolos(FlxColor.BLACK);
    blackOverlay.alpha = 0;

    //background creation
    createBG();

    //initialize the baseFreeplay

    baseFree.createEyes();
    baseFree.createUI();

    add(horrorNotif);

    //add items to the group
    group.add(signSprite);
    group.add(baseFree.songTitle);
    for (cover in baseFree.covers){
        group.add(cover);
    }
    group.add(baseFree.border);

    if (freeze != null){
        group.add(freeze);
        freeze.origin.set(freeze.width / 2, freeze.height / 2);
    }

    //gotta set the callback or else...
    baseFree.onSelectionChanged = onSelectionChanged;

    if (freeze != null){
        add(freeze);
        baseFree.moveFreeze = true;
        baseFree.selectSong("mega-mortal-madness");
    }   

    baseFree.changeSelection(0);
    add(blackOverlay);
    FlxTween.tween(horrorNotif, {y:FlxG.height - 80}, 1, {startDelay: 1, ease:FlxEase.expoOut});

    baseFree.onAccept = function()
    {
        tryEnterSong();
    };

    var targetTexts:Array = [baseFree.songScore, baseFree.songMiss, baseFree.songAcc];

    var i:Int = 0;
    for (target in targetTexts){
        target.alignment = FlxTextAlign.RIGHT;
        target.color = FlxColor.WHITE;
        target.borderStyle = FlxTextBorderStyle.OUTLINE;
        target.borderColor = FlxColor.BLACK;
        target.borderSize = 2;
        target.font = baseFree.songTitle.font;
        target.size = 18;
        target.y = 10 + i * 25;
        target.x = -10;
        i++;
    }
    baseFree.songTitle.borderStyle = FlxTextBorderStyle.SHADOW;
    baseFree.songTitle.borderSize = 1;
    baseFree.songTitle.borderColor = FlxColor.BLACK;

    // ---------- TOMBOL MOBILE ----------
    addDPad("FULL");   // arah (dipakai BaseFreeplay untuk pindah lagu)
    addButton("A_B");  // A = pilih lagu, B = kembali
    addDPadCamera();
    addButtonCamera();
}

function tryEnterSong(){
    FlxTween.tween(group, {y: group.y-1000}, 2, {ease:FlxEase.quadIn});
    baseFree.enterSong();
}

function update(elapsed:Float)
{
    baseFree.update(elapsed);

    if (baseFree.selectFreeze){
        return;
    }
    shakeStrength *= 0.99;

    //sign physics update

    group.y += (groupDefaultY - group.y) * elapsed * 15;

    var displacement = group.angle - targetAngle;

    var springForce = -stiffness * displacement;

    angleVelocity += springForce;

    angleVelocity *= damping;

    group.angle += angleVelocity;

    //Megamortal update
    updateMMM(elapsed);
}

//Callback

function onSelectionChanged(change:Int)
{
    //shake the sign
    shakeStrength += 1.05;
    //sounds
    FlxG.sound.play(
        Paths.sound(
            "chains" + FlxG.random.int(1,4)
        ),
        2
    );

    group.y = groupDefaultY + 15 + ((shakeStrength-1)*10);
    angleVelocity += change * shakeStrength;

    //song specials
    updateSongModes();
}


function updateSongModes()
{
    var selectedName = baseFree.songs[baseFree.curSelected].name.toLowerCase();

    //Unheard

    if (selectedName == "unheard")
    {
        if (unheardSong == null){
        unheardSong = FlxG.sound.play(Paths.music('unheard_fp'), 0.2, true);
        }
        FlxTween.tween(unheardSong, {volume:0.2}, 2);
        
        unheardMode = true;
        FlxG.sound.music.volume = 0;

        whiteBg.alpha = 1;
        blackOverlay.alpha = 1;
        FlxTween.tween(blackOverlay, {alpha:0}, 2);

        bgSprite.alpha = 0;
        boatSprite.alpha = 0;
    }
    else if (unheardMode)
    {
            if (unheardSong != null){
                FlxTween.cancelTweensOf(unheardSong);
                unheardSong.volume = 0;
                unheardSong = null;
            }
            FlxTween.cancelTweensOf(blackOverlay);
            blackOverlay.alpha = 0;
            whiteBg.alpha = 0;
            unheardMode = false;
            FlxG.sound.music.volume = 1.0;
            bgSprite.alpha = 1;
            boatSprite.alpha = 1;
    }

    //Fevil

    if (selectedName == "f-is-for-fevil")
    {
        fevilMode = true;

        FlxG.sound.music.volume = 0;

        bgSprite.alpha = 0;
        boatSprite.alpha = 0;
    }
    else if (fevilMode)
    {
        fevilMode = false;

        FlxG.sound.music.volume = 1;

        bgSprite.alpha = 1;
        boatSprite.alpha = 1;
    }
}

//mmm

function updateMMM(elapsed:Float)
{
    if (
        baseFree.songTitle.text != "< MEGA MORTAL MADNESS >"
    )
    {
        if (isMMM)
        {
            isMMM = false;

            baseFree.songTitle.color =
                0xFF592004;
        }

        return;
    }

    isMMM = true;

    mmmHue += elapsed * 100;

    if (mmmHue > 360)
        mmmHue = 0;

    mmmTimer += elapsed;
    if (mmmTimer < 0.05)
        return;
    mmmTimer = 0;

    baseFree.songTitle.color =
        FlxColor.fromHSB(
            mmmHue,
            1,
            1
        );
}

var freeze:FlxSprite;

function createBG()
{
    var path_bg:String="states/freeplay/bg";
    var path_boat:String="states/freeplay/boat";
    var path_sign:String="states/freeplay/sign";

    if (megamortalMode){
        path_bg = "states/freeplay_frozen/bg";
        path_boat = "states/freeplay_frozen/boat";
        path_sign = "states/freeplay_frozen/sign";
        freeze = new FlxSprite(50, -150, Paths.image("states/freeplay_frozen/freeze"));
        freeze.scale.set(0.75, 0.75);
        freeze.updateHitbox();
    }

    bgSprite = new FlxSprite(-95, -430);
    bgSprite.loadGraphic(Paths.image(path_bg));
    bgSprite.scale.set(0.75, 0.75);
    bgSprite.updateHitbox();
    add(bgSprite);

    boatSprite = new FlxSprite(-100, -430);
    boatSprite.loadGraphic(Paths.image(path_boat));
    boatSprite.scale.set(0.75, 0.75);
    boatSprite.updateHitbox();
    add(boatSprite);

    signSprite = new FlxSprite(50, -150);
    signSprite.loadGraphic(Paths.image(path_sign));
    signSprite.scale.set(0.75, 0.75);
    signSprite.updateHitbox();
    add(signSprite);

    border = new FlxSprite();
    border.makeGraphic(1,1,0xFF532A14);
    add(border);

    if (megamortalMode){
        
        freeze.x -= 55;
        freeze.y += 50;
    }
}

