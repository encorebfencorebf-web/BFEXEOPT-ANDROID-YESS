import hxvlc.util.Handle;
import lime.graphics.Image;
import funkin.backend.utils.WindowUtils;
import funkin.savedata.FunkinSave;

import flixel.addons.transition.FlxTransitionableState;
import flixel.addons.transition.FlxTransitionSprite.GraphicTransTileCircle;
import flixel.addons.transition.FlxTransitionSprite.GraphicTransTileDiamond;
import flixel.addons.transition.FlxTransitionSprite.GraphicTransTileSquare;
import flixel.addons.transition.TransitionType;
import flixel.addons.transition.TransitionData;
import flixel.FlxG;
import flixel.graphics.FlxGraphic;
import flixel.util.FlxColor;
import funkin.backend.MusicBeatTransition;
import funkin.backend.utils.NdllUtil;
import openfl.Lib;
import lime.app.Application;
importScript("data/states/BFEXEOPT");

import flixel.FlxCamera;
import openfl.text.TextField;
import openfl.text.TextFormat;

import funkin.backend.system.framerate.Framerate;

function postStateSwitch() {
  if (Framerate.isLoaded) {
    Framerate.instance.visible = false;
  }
}

if (FlxG.save.data.adUnlocked == null)
    FlxG.save.data.adUnlocked = false;

//FOR GENERAL STATE-TO-STATE COMUNICATION
//DEPRECATED, USE "FlxG.save.data" for all communication purposes pls
static public var publicArray:Array<Dynamic> = [];

function new() {
    FlxG.save.data.cg ??= false;
    FlxG.save.data.mech ??= false;
    FlxG.save.data.priv ??= false;
    
    window.setIcon(Image.fromBytes(Assets.getBytes(Paths.image('menus/icon'))));
    WindowUtils.winTitle = window.title = "BIKINI HORRORS - FIESTA EN LA PISCINA";
}

function preStateSwitch() {
    if (FlxG.game._requestedState is TitleState) 
        startModState();
    if (FlxG.game._requestedState is MainMenuState) 
        FlxG.game._requestedState = new ModState("BHTitleState");
    if (FlxG.game._requestedState is FreeplayState){
        FlxG.game._requestedState = new ModState("VersionHandler");
    }
}

function postGameStart(){
    startModState();
}

function startModState(){
    MusicBeatTransition.script = "data/scripts/customTransitions";

    FlxG.game._requestedState = new ModState('BHWarningState'); // cutscene dulu, lalu BHTitleState
}

function destroy() {
    WindowUtils.winTitle = window.title = "Friday Night Funkin' - Codename Engine";
    if (fpsText != null) {
        FlxG.stage.removeChild(fpsText);
        fpsText = null;
    }
}

static function transparentFlxCamera(camera:FlxCamera) {
	if (camera != null) camera.bgColor = 0x00FF0000;
}

static public function checkStoryProgression()
{
    FlxG.save.data.clearedSongs ??= [];
    FlxG.save.data.lastSeenStage ??= 0;
    FlxG.save.data.hasMetPrisoner ??= false;

    var act1:Array<String> = ["vash-a-morir", "paracetamol", "ups-me-caigo", "rent-due", "rumbeling"];
    var act2:Array<String> = ["powerscaling", "barnacles", "steamunlocked", "made-in-china", "flintstone"];
    var act3:Array<String> = ["pool-parti"];
    var act4:Array<String> = ["mega-mortal-madness"];
    var act5:Array<String> = [
        "i-am-back",
        "wordle",
        "fertility",
        "so-retro",
        "no-phone-zone",
        "chromosome",
        "daddatel",
        "try-and-trong",          
        "aloha-aloha",
        "unheard",
        "go-to-eat",
        "pneumonoultramicroscopicsilicovolcanoconiosis",
        "carmaland-retake",
        "pop-a-corn",
        "spotting",
        "kaka",
        "ayuda-por-favor",
        "la-playa",
        "for-you-someday"
    ];

    var clearedList:Array<String> = FlxG.save.data.clearedSongs;
    var currentStage:Int = 0;

    var milestone1Count:Int = 0;
    for (song in act1) {
        if (clearedList.contains(song)) milestone1Count++;
    }

    var milestone2Count:Int = 0;
    for (song in act2) {
        if (clearedList.contains(song)) milestone2Count++;
    }

    var milestone3Count:Int = 0;
    for (song in act3) {
        if (clearedList.contains(song)) milestone3Count++;
    }

    var milestone4Count:Int = 0;
    for (song in act4) {
        if (clearedList.contains(song)) milestone4Count++;
    }

    var milestone5Count:Int = 0;
    for (song in act5) {
        if (clearedList.contains(song)) milestone5Count++;
    }

    if (milestone1Count >= 5 && milestone2Count < 5) {
        currentStage = 1;
    } else if (milestone2Count >= 5 && milestone3Count < 1) {
        currentStage = 2;
    } else if (milestone3Count == 1 && milestone4Count < 1){
        FlxG.save.data.megaMortalMode = true;
        currentStage = 2;
        FlxG.save.data.lastSeenStage = 2;
        FlxG.save.data.hasMetPrisoner = true;
    } else if (milestone4Count >= 1 && milestone5Count < act5.length) {
        FlxG.save.data.megaMortalMode = false;
        FlxG.save.data.unlockedV2 = true;
        FlxG.save.data.hasMetPrisoner = true;
        FlxG.save.data.lastSeenStage = 2;
    } else if (milestone5Count >= act5.length - 1 && !FlxG.save.data.clearedSongs.contains("corre-corre-que-te-pillo")){
        FlxG.save.data.correCorreMode = true;
        FlxG.save.data.hasMetPrisoner = true;
        FlxG.save.data.lastSeenStage = 2;
    } else if (FlxG.save.data.clearedSongs.contains("corre-corre-que-te-pillo")) {
        FlxG.save.data.correCorreMode = false;
        FlxG.save.data.hasMetPrisoner = true;
        FlxG.save.data.lastSeenStage = 2;
    }

    FlxG.save.data.storyStage = currentStage;
    FlxG.save.flush();

    if (currentStage > FlxG.save.data.lastSeenStage || !FlxG.save.data.hasMetPrisoner) {
        trace("NEW STORY ENCOUNTER UNLOCKED!");
        return true;
    }
    return false;
}

// ============================================================
// FPS + TEKS (menempel di layar, tetap ada di semua state)
// ============================================================
var fpsText:TextField = null;
var fpsFrames:Int = 0;
var fpsTime:Float = 0;

function update(elapsed:Float) {
    if (fpsText == null) {
        var size:Float = FlxG.stage.stageHeight / 720; // ukuran mengikuti layar HP
        fpsText = new TextField();
        fpsText.defaultTextFormat = new TextFormat("_sans", 16, 0xFFFFFF);
        fpsText.selectable = false;
        fpsText.mouseEnabled = false;
        fpsText.width = 320;
        fpsText.height = 50;
        fpsText.x = 10;
        fpsText.y = 5;
        fpsText.scaleX = size;
        fpsText.scaleY = size;
        fpsText.text = "FPS: --\nPORT OPTIMIZED| BF.EXE_OPT";
        FlxG.stage.addChild(fpsText);
    }

    // teks hanya diperbarui 2x per detik supaya ringan
    fpsFrames++;
    fpsTime += elapsed;
    if (fpsTime >= 0.5) {
        fpsText.text = "FPS: " + Math.round(fpsFrames / fpsTime) + "\nPORT OPTIMIZED| BF.EXE_OPT";
        fpsFrames = 0;
        fpsTime = 0;
    }
}
