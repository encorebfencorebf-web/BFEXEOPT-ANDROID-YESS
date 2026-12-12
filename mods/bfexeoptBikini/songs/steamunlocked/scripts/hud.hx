var hearts:Array<FlxSprite> = [];
var heartState:Array<Int> = [];   // 2 = penuh, 1 = setengah, 0 = kosong
var maxHearts:Int = 5;

var HEART_FULL:String = "game/ui/sirope/1";
var HEART_HALF:String = "game/ui/sirope/0.5";
var HEART_EMPTY:String = "game/ui/sirope/0";

// cache supaya updateHearts tidak bekerja kalau tidak ada yang berubah
var lastHealth:Float = -999;
var lastHeartAlpha:Float = -999;
var heartAlphaSrc:Dynamic = null;

function create() {
    createHearts(maxHearts, 35, FlxG.height - 45, 5);
}

function postCreate(){
    health = 2;
    heartAlphaSrc = strumLines.members[1].members[0];
}

function createHearts(amount:Int, posX:Float, posY:Float, scale:Float) {
    for (i in 0...amount) {
        var heart:FlxSprite = new FlxSprite();
        heart.loadGraphic(Paths.image(HEART_FULL));
        heart.ID = i;
        heart.cameras = [camHUD];
        heart.scale.set(scale, scale);
        heart.x = posX + i * heart.width * (scale / 1.25);
        heart.y = posY;
        heart.antialiasing = false;

        add(heart);
        hearts.push(heart);
        heartState.push(2);
    }
    lastHealth = -999;
}

function postUpdate(elapsed:Float) {
    updateHearts();
}

function updateHearts() {
    if (hearts.length == 0) return;

    var a:Float = (heartAlphaSrc != null) ? heartAlphaSrc.alpha : 1;
    if (health == lastHealth && a == lastHeartAlpha) return;
    lastHealth = health;
    lastHeartAlpha = a;

    var currentHealth:Float = (health / 2) * hearts.length;

    for (i in 0...hearts.length) {
        var heart = hearts[i];
        heart.alpha = a;

        var value:Float = currentHealth - i;
        var s:Int = value >= 1 ? 2 : (value >= 0.5 ? 1 : 0);

        if (s != heartState[i]) {
            heartState[i] = s;
            heart.loadGraphic(Paths.image(s == 2 ? HEART_FULL : (s == 1 ? HEART_HALF : HEART_EMPTY)));
        }
    }
}

function killHearts() {
    for (heart in hearts) {
        remove(heart);
        heart.destroy();
    }
    hearts = [];
    heartState = [];
    lastHealth = -999;
}

var gameplayHudElements:Array<Dynamic> = [];

var dice:FunkinSprite;
var map:FunkinSprite;
var redDice:FunkinSprite;
var redMap:FunkinSprite;

function createGameplayHud(){
    if (dice != null) return;

    dice = new FunkinSprite(40, 100, Paths.image("game/ui/sirope/gameplay/hud_d6"));
    map = new FunkinSprite(FlxG.width - 130, 80, Paths.image("game/ui/sirope/gameplay/hud_map"));
    redDice = new FunkinSprite(40, 100, Paths.image("game/ui/sirope/gameplay/hud_d6_red"));
    redMap = new FunkinSprite(FlxG.width - 130, 80, Paths.image("game/ui/sirope/gameplay/hud_map_red"));
    dice.addAnim("anim", "hud_d6", 24, true);
    map.addAnim("anim", "hud_map", 24, true);
    redDice.addAnim("anim", "hud_d6_red", 24, true);
    redMap.addAnim("anim", "hud_map_red", 24, true);

    gameplayHudElements = [dice, map, redDice, redMap];
    for (element in gameplayHudElements){
        element.cameras = [camHUD];
        element.scale.set(3, 3);
        element.alpha = 0;
        element.playAnim("anim");
        insert(0, element);
    }
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 1745:
            createGameplayHud();
            dice.alpha = 1;
            map.alpha = 1;
            killHearts();
            createHearts(maxHearts, 150, 45, 3);
        case 2200:
            dice.alpha = 0;
            map.alpha = 0;
            redDice.alpha = 1;
            redMap.alpha = 1;
        case 2264:
            redDice.alpha = 0;
            redMap.alpha = 0;
            killHearts();
        case 3092:
            createHearts(maxHearts, 35, FlxG.height - 45, 5);
            accuracyTxt.alpha = 1;
            missesTxt.alpha = 1;
            scoreTxt.alpha = 1;
    }
}

function destroy() {
    if (dice != null) dice.destroy();
    if (map != null) map.destroy();
    if (redDice != null) redDice.destroy();
    if (redMap != null) redMap.destroy();
}