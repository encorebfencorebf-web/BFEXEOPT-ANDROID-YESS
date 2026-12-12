import flixel.FlxG;
import flixel.text.FlxText;
import flixel.text.FlxTextAlign;
import flixel.text.FlxTextBorderStyle;
import flixel.util.FlxColor;
import flixel.util.FlxAxes;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import SaveChecker;

var bgCam:FlxCamera = new FlxCamera();
var mainCam:FlxCamera = new FlxCamera();
var bgImg:FlxSprite;

var FONT:String = "fonts/KrabbyPatty.otf";
var BORDER_COLOR:FlxColor = FlxColor.BLACK;
var BORDER_SIZE:Float = 2;

var dialogueTexts:Array<FlxText> = [];

var yesText:FlxText;
var noText:FlxText;
var questionText:FlxText;

var selectedYes:Bool = true;
var waitingForAnswer:Bool = false;
var answerCallback:Bool->Void;

var yesLabel:String = "YES";
var noLabel:String = "NO";

var water:CustomShader = null;
var water2:CustomShader = null;

var bgMusic;

var blackCover:FlxSprite;

function create() {
    blackCover = new FlxSprite();
    blackCover.makeGraphic(1280, 720, FlxColor.BLACK);
    blackCover.scrollFactor.set(0, 0);
    blackCover.alpha = 0;

    bgMusic = FlxG.sound.play(Paths.sound("beach"), 0.45, true);

    FlxG.cameras.add(bgCam, false);
    FlxG.cameras.add(mainCam, true);
    
    mainCam.bgColor = 0x00000000;

    var bgArt = new FlxSprite();
    bgArt.loadGraphic(Paths.image('title-bg'));
    bgArt.scale.set(0.65, 0.65);
    bgArt.alpha = 1;
    bgArt.updateHitbox();
    bgArt.camera = bgCam;
    bgArt.color = FlxColor.GRAY;
    add(bgArt);

    askQuestion("Have you ever played BIKINI HORRORS?", function(answer:Bool) {
        clearText();

        if (answer) {
            askQuestion("It seems like your save data wasn't found.\nWould you like to set Story-Mode to complete?\n(This will not affect DLC content)", function(nextAnswer:Bool) {
                clearText();

                if (nextAnswer) {
                    showText("Story-Mode has been set to complete.", FlxTextAlign.CENTER, 50);
                    SaveChecker.completeEverything();
                }
                else {
                    showText("The mod will now start from the beginning.\nYou can also skip Story-Mode in the options menu.", FlxTextAlign.CENTER, 45);
                    SaveChecker.startSaveKeys();
                }

                new FlxTimer().start(2.5, function(_) {
                    startGame();
                });
                
            });
        }
        else {
            startGame();
        }
    });

    if (Options.gameplayShaders) {
        water = new CustomShader("waterDistortion");
        water.strength = 0.5;
        bgCam.addShader(water);

        water2 = new CustomShader("waterDistortion");
        water2.strength = 0.1;
        mainCam.addShader(water2);
    }
}

function showText(content:String,alignment:FlxTextAlign = FlxTextAlign.CENTER,size:Int = 24):FlxText {
    var text = new FlxText(0, 0, FlxG.width, content);
    text.antialiasing = true;

    text.setFormat(
        FONT,
        size,
        FlxColor.fromRGB(175, 70, 235),
        alignment,
        FlxTextBorderStyle.OUTLINE,
        BORDER_COLOR
    );

    text.borderSize = BORDER_SIZE;
    text.screenCenter(FlxAxes.Y);

    add(text);
    dialogueTexts.push(text);

    return text;
}

function clearText():Void {
    for (text in dialogueTexts) {
        remove(text, true);
        text.destroy();
    }

    dialogueTexts = [];

    questionText = null;
    yesText = null;
    noText = null;

    waitingForAnswer = false;
    answerCallback = null;
}

function askQuestion(question:String,callback:Bool->Void):Void {
    if (questionText != null) {
        remove(questionText, true);
        dialogueTexts.remove(questionText);
        questionText.destroy();
    }

    if (yesText != null) {
        remove(yesText, true);
        dialogueTexts.remove(yesText);
        yesText.destroy();
    }

    if (noText != null) {
        remove(noText, true);
        dialogueTexts.remove(noText);
        noText.destroy();
    }

    var questionY:Float = FlxG.height * 0.25;

    questionText = showText(question, FlxTextAlign.CENTER, 45);
    questionText.y = questionY - questionText.height / 2;

    answerCallback = callback;
    selectedYes = true;
    waitingForAnswer = true;

    var optionY:Float = FlxG.height * 0.65;
    var optionWidth:Float = 200;
    var optionGap:Float = 60;
    var totalWidth:Float = optionWidth * 2 + optionGap;
    var startX:Float = (FlxG.width - totalWidth) / 2;

    yesText = new FlxText(
        startX, optionY, optionWidth, ""
    );

    noText = new FlxText(
        startX + optionWidth + optionGap, optionY, optionWidth, ""
    );

    yesText.setFormat(
        FONT, 34, FlxColor.WHITE, FlxTextAlign.CENTER,
        FlxTextBorderStyle.OUTLINE, BORDER_COLOR
    );

    noText.setFormat(
        FONT, 34, FlxColor.WHITE, FlxTextAlign.CENTER,
        FlxTextBorderStyle.OUTLINE, BORDER_COLOR
    );

    yesText.borderSize = BORDER_SIZE;
    noText.borderSize = BORDER_SIZE;

    add(yesText);
    add(noText);

    dialogueTexts.push(yesText);
    dialogueTexts.push(noText);

    updateSelection();
}

function updateSelection():Void {
    FlxG.sound.play(Paths.sound("menu/scroll"), 1).pitch = FlxG.random.float(0.9, 1.1);

    yesText.text = (selectedYes ? "> " : "") + yesLabel + (selectedYes ? " <" : "");
    noText.text = (!selectedYes ? "> " : "") + noLabel + (!selectedYes ? " <" : "");

    yesText.color = selectedYes ? FlxColor.YELLOW : FlxColor.WHITE;
    noText.color = !selectedYes ? FlxColor.YELLOW : FlxColor.WHITE;

    FlxTween.cancelTweensOf(yesText.scale);
    FlxTween.cancelTweensOf(noText.scale);

    FlxTween.tween(
        yesText.scale,
        {x: selectedYes ? 1.4 : 1.0, y: selectedYes ? 1.4 : 1.0},
        0.2,
        {ease: FlxEase.backOut}
    );

    FlxTween.tween(
        noText.scale,
        {x: selectedYes ? 1.0 : 1.4, y: selectedYes ? 1.0 : 1.4},
        0.2,
        {ease: FlxEase.backOut}
    );
}

var totalTimer:Float = FlxG.random.float(100, 1000);

function update(elapsed:Float):Void {
    water?.time = (totalTimer += elapsed);
    water2?.time = (totalTimer += elapsed);

    if (!waitingForAnswer)
        return;

    if (FlxG.keys.justPressed.LEFT || FlxG.keys.justPressed.A) {
        selectedYes = true;
        updateSelection();
    }

    if (FlxG.keys.justPressed.RIGHT || FlxG.keys.justPressed.D) {
        selectedYes = false;
        updateSelection();
    }

    if (FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.SPACE) {
        if (selectedYes)
            FlxG.sound.play(Paths.sound("menu/guateraccept"), 0.6).pitch = 1.1;
        else
            FlxG.sound.play(Paths.sound("menu/guatercancel"), 0.6).pitch = 1.1;

        waitingForAnswer = false;
        new FlxTimer().start(1.5, function(_) {
            var result = selectedYes;
            var callback = answerCallback;
            answerCallback = null;

            if (callback != null)
                callback(result);
        });
    }
}

function startGame() {
    add(blackCover);
    FlxTween.tween(blackCover, {alpha: 1}, 2);
    FlxTween.tween(bgMusic, {volume: 0}, 2, {onComplete: function(_) {
        FlxG.game._requestedState = new ModState("BHWarningState");
    }});
}