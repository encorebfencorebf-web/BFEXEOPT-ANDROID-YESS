var eye1:FlxSprite;
var eye2:FlxSprite;
var eye3:FlxSprite;
var eye4:FlxSprite;
var eye5:FlxSprite;
var eye6:FlxSprite;
var eye7:FlxSprite;

var eyeHorror1:FlxSprite;
var eyeHorror2:FlxSprite;

function postCreate()
{
    eye1 = new FlxSprite(590, 10);
    eye1.frames = Paths.getSparrowAtlas('game/HOLA/dumped_eye');
    eye1.animation.addByPrefix('idle', 'idle', 24, true);
    eye1.animation.addByPrefix('open', 'open', 24, false);
    eye1.animation.addByPrefix('look', 'look', 24, true);
    eye1.animation.addByPrefix('close', 'close', 24, false);
    eye1.animation.finishCallback = function(name:String) {
        if (name == 'open') eye1.animation.play('look', true);
    };
    eye1.cameras = [camHUD];
    eye1.scale.set(0.85, 0.85);
    eye1.updateHitbox();
    eye1.animation.play('idle');
    add(eye1);


    eye2 = new FlxSprite(900, 570);
    eye2.frames = Paths.getSparrowAtlas('game/HOLA/dumped_eye');
    eye2.animation.addByPrefix('idle', 'idle', 24, true);
    eye2.animation.addByPrefix('open', 'open', 24, false);
    eye2.animation.addByPrefix('look', 'look', 24, true);
    eye2.animation.addByPrefix('close', 'close', 24, false);
    eye2.animation.finishCallback = function(name:String) {
        if (name == 'open') eye2.animation.play('look', true);
    };
    eye2.cameras = [camHUD];
    eye2.scale.set(0.4, 0.4);
    eye2.updateHitbox();
    eye2.animation.play('idle');
    add(eye2);


    eye3 = new FlxSprite(990, 400);
    eye3.frames = Paths.getSparrowAtlas('game/HOLA/dumped_eye');
    eye3.animation.addByPrefix('idle', 'idle', 24, true);
    eye3.animation.addByPrefix('open', 'open', 24, false);
    eye3.animation.addByPrefix('look', 'look', 24, true);
    eye3.animation.addByPrefix('close', 'close', 24, false);
    eye3.animation.finishCallback = function(name:String) {
        if (name == 'open') eye3.animation.play('look', true);
    };
    eye3.cameras = [camHUD];
    eye3.scale.set(0.7, 0.7);
    eye3.updateHitbox();
    eye3.animation.play('idle');
    add(eye3);


    eye4 = new FlxSprite(900, 300);
    eye4.frames = Paths.getSparrowAtlas('game/HOLA/dumped_eye');
    eye4.animation.addByPrefix('idle', 'idle', 24, true);
    eye4.animation.addByPrefix('open', 'open', 24, false);
    eye4.animation.addByPrefix('look', 'look', 24, true);
    eye4.animation.addByPrefix('close', 'close', 24, false);
    eye4.animation.finishCallback = function(name:String) {
        if (name == 'open') eye4.animation.play('look', true);
    };
    eye4.cameras = [camHUD];
    eye4.scale.set(0.2, 0.2);
    eye4.updateHitbox();
    eye4.animation.play('idle');
    add(eye4);


    eye5 = new FlxSprite(620, 340);
    eye5.frames = Paths.getSparrowAtlas('game/HOLA/dumped_eye');
    eye5.animation.addByPrefix('idle', 'idle', 24, true);
    eye5.animation.addByPrefix('open', 'open', 24, false);
    eye5.animation.addByPrefix('look', 'look', 24, true);
    eye5.animation.addByPrefix('close', 'close', 24, false);
    eye5.animation.finishCallback = function(name:String) {
        if (name == 'open') eye5.animation.play('look', true);
    };
    eye5.cameras = [camHUD];
    eye5.scale.set(0.625, 0.625);
    eye5.updateHitbox();
    eye5.animation.play('idle');
    add(eye5);


    eye6 = new FlxSprite(940, 130);
    eye6.frames = Paths.getSparrowAtlas('game/HOLA/dumped_eye');
    eye6.animation.addByPrefix('idle', 'idle', 24, true);
    eye6.animation.addByPrefix('open', 'open', 24, false);
    eye6.animation.addByPrefix('look', 'look', 24, true);
    eye6.animation.addByPrefix('close', 'close', 24, false);
    eye6.animation.finishCallback = function(name:String) {
        if (name == 'open') eye6.animation.play('look', true);
    };
    eye6.cameras = [camHUD];
    eye6.scale.set(0.55, 0.55);
    eye6.updateHitbox();
    eye6.animation.play('idle');
    add(eye6);


    eye7 = new FlxSprite(580, 90);
    eye7.frames = Paths.getSparrowAtlas('game/HOLA/dumped_eye');
    eye7.animation.addByPrefix('idle', 'idle', 24, true);
    eye7.animation.addByPrefix('open', 'open', 24, false);
    eye7.animation.addByPrefix('look', 'look', 24, true);
    eye7.animation.addByPrefix('close', 'close', 24, false);
    eye7.animation.finishCallback = function(name:String) {
        if (name == 'open') eye7.animation.play('look', true);
    };
    eye7.cameras = [camHUD];
    eye7.scale.set(1.5, 1.5);
    eye7.updateHitbox();
    eye7.animation.play('idle');
    add(eye7);

    //HORROR BOB

    eyeHorror1 = new FlxSprite(890, 10);
    eyeHorror1.frames = Paths.getSparrowAtlas('game/HOLA/horror_eye');
    eyeHorror1.animation.addByPrefix('idle', 'idle', 24, true);
    eyeHorror1.animation.addByPrefix('open', 'open', 24, false);
    eyeHorror1.animation.addByPrefix('look', 'look', 24, true);
    eyeHorror1.animation.addByPrefix('close', 'close', 24, false);
    eyeHorror1.animation.finishCallback = function(name:String) {
        if (name == 'open') eyeHorror1.animation.play('look', true);
    };
    eyeHorror1.cameras = [camHUD];
    eyeHorror1.scale.set(0.85, 0.85);
    eyeHorror1.updateHitbox();
    eyeHorror1.animation.play('idle');
    add(eyeHorror1);


    eyeHorror2 = new FlxSprite(590, 310);
    eyeHorror2.frames = Paths.getSparrowAtlas('game/HOLA/horror_eye');
    eyeHorror2.animation.addByPrefix('idle', 'idle', 24, true);
    eyeHorror2.animation.addByPrefix('open', 'open', 24, false);
    eyeHorror2.animation.addByPrefix('look', 'look', 24, true);
    eyeHorror2.animation.addByPrefix('close', 'close', 24, false);
    eyeHorror2.animation.finishCallback = function(name:String) {
        if (name == 'open') eyeHorror2.animation.play('look', true);
    };
    eyeHorror2.cameras = [camHUD];
    eyeHorror2.scale.set(0.85, 0.85);
    eyeHorror2.updateHitbox();
    eyeHorror2.animation.play('idle');
    add(eyeHorror2);

    
    eyeHorror3 = new FlxSprite(890, 610);
    eyeHorror3.frames = Paths.getSparrowAtlas('game/HOLA/horror_eye');
    eyeHorror3.animation.addByPrefix('idle', 'idle', 24, true);
    eyeHorror3.animation.addByPrefix('open', 'open', 24, false);
    eyeHorror3.animation.addByPrefix('look', 'look', 24, true);
    eyeHorror3.animation.addByPrefix('close', 'close', 24, false);
    eyeHorror3.animation.finishCallback = function(name:String) {
        if (name == 'open') eyeHorror3.animation.play('look', true);
    };
    eyeHorror3.cameras = [camHUD];
    eyeHorror3.scale.set(0.5, 0.5);
    eyeHorror3.updateHitbox();
    eyeHorror3.animation.play('idle');
    add(eyeHorror3);
}

function stepHit(step:Int) 
{
    if (FlxG.save.data.mech == false) {
        switch (step) {
            case 1976:
                if (eye1 != null) eye1.animation.play('open', true);
            case 1980:
                if (eye3 != null) eye3.animation.play('open', true);
            case 1984:
                if (eye4 != null) eye4.animation.play('open', true);
                if (eye2 != null) eye2.animation.play('open', true);
                if (eye5 != null) eye5.animation.play('open', true);
                if (eye6 != null) eye6.animation.play('open', true);
            case 2112:
                if (eye1 != null) eye1.animation.play('close', true);
                if (eye2 != null) eye2.animation.play('close', true);
                if (eye3 != null) eye3.animation.play('close', true);
                if (eye4 != null) eye4.animation.play('close', true);
                if (eye5 != null) eye5.animation.play('close', true);
                if (eye6 != null) eye6.animation.play('close', true);
            case 2368:
                if (eye1 != null) eye1.animation.play('open', true);
                if (eye2 != null) eye2.animation.play('open', true);
                if (eye3 != null) eye3.animation.play('open', true);
                if (eye4 != null) eye4.animation.play('open', true);
                if (eye5 != null) eye5.animation.play('open', true);
                if (eye6 != null) eye6.animation.play('open', true);
            case 2496:
                if (eye7 != null) eye7.animation.play('open', true);
            case 2742:
                if (eye1 != null) eye1.animation.play('close', true);
                if (eye2 != null) eye2.animation.play('close', true);
                if (eye3 != null) eye3.animation.play('close', true);
                if (eye4 != null) eye4.animation.play('close', true);
                if (eye5 != null) eye5.animation.play('close', true);
                if (eye6 != null) eye6.animation.play('close', true);
                if (eye7 != null) eye7.animation.play('close', true);
            case 3008:
                if (eyeHorror1 != null) eyeHorror1.animation.play('open', true);
                if (eyeHorror2 != null) eyeHorror2.animation.play('open', true);
                if (eyeHorror2 != null) eyeHorror3.animation.play('open', true);
            case 3256:
                if (eyeHorror1 != null) eyeHorror1.animation.play('close', true);
                if (eyeHorror2 != null) eyeHorror2.animation.play('close', true);
                if (eyeHorror2 != null) eyeHorror3.animation.play('close', true);
        }
    }
}

function destroy() {
    // [OPT] pembersihan otomatis
    if (eye1 != null) eye1.destroy();
    if (eye2 != null) eye2.destroy();
    if (eye3 != null) eye3.destroy();
    if (eye4 != null) eye4.destroy();
    if (eye5 != null) eye5.destroy();
    if (eye6 != null) eye6.destroy();
    if (eye7 != null) eye7.destroy();
    if (eyeHorror1 != null) eyeHorror1.destroy();
    if (eyeHorror2 != null) eyeHorror2.destroy();
}
