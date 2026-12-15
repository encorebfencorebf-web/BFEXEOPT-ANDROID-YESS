import openfl.display.BlendMode;

function postCreate()
{
    halokill = new FlxSprite(500, 155);
    halokill.loadGraphic(Paths.image("killCount/hallokill"));
    halokill.cameras = [camHUD];
    halokill.scale.set(0.7, 0.7);
    halokill.alpha = 0;
    halokill.updateHitbox();
    halokill.screenCenter();
    add(halokill);

    slendybob = new FlxSprite(840, 640);
    slendybob.loadGraphic(Paths.image("killCount/slendybob"));
    slendybob.cameras = [camHUD];
    slendybob.scale.set(0.6, 0.6);
    slendybob.alpha = 0;
    slendybob.updateHitbox();
    add(slendybob);

    dumped = new FlxSprite(840, 640);
    dumped.loadGraphic(Paths.image("killCount/dumped"));
    dumped.cameras = [camHUD];
    dumped.scale.set(0.6, 0.6);
    dumped.alpha = 0;
    dumped.updateHitbox();
    add(dumped);

    redMist = new FlxSprite(840, 640);
    redMist.loadGraphic(Paths.image("killCount/redMist"));
    redMist.cameras = [camHUD];
    redMist.scale.set(0.6, 0.6);
    redMist.alpha = 0;
    redMist.updateHitbox();
    add(redMist);

    messenger = new FlxSprite(840, 640);
    messenger.loadGraphic(Paths.image("killCount/messenger"));
    messenger.cameras = [camHUD];
    messenger.scale.set(0.6, 0.6);
    messenger.alpha = 0;
    messenger.updateHitbox();
    add(messenger);

    horror = new FlxSprite(840, 640);
    horror.loadGraphic(Paths.image("killCount/horror"));
    horror.cameras = [camHUD];
    horror.scale.set(0.6, 0.6);
    horror.alpha = 0;
    horror.updateHitbox();
    add(horror);

}


function stepHit(step:Int) {

    if (curStep == 1472) {
        slendybob.alpha = 1;

        new FlxTimer().start(5, function(timer:FlxTimer) {
            FlxTween.tween(slendybob, {alpha: 0}, 1);
        });
    }

    if (curStep == 2752) {
        dumped.alpha = 1;

        new FlxTimer().start(5, function(timer:FlxTimer) {
            FlxTween.tween(dumped, {alpha: 0}, 1);
        });
    }

    if (curStep == 3326) {
        redMist.alpha = 1;

        new FlxTimer().start(5, function(timer:FlxTimer) {
            FlxTween.tween(redMist, {alpha: 0}, 1);
        });
    }

    if (curStep == 4560) {
        messenger.alpha = 1;

        new FlxTimer().start(5, function(timer:FlxTimer) {
            FlxTween.tween(messenger, {alpha: 0}, 1);
        });
    }

    if (curStep == 5392) {
        halokill.alpha = 1;

        horror.alpha = 1;

        new FlxTimer().start(5, function(timer:FlxTimer) {
            FlxTween.tween(horror, {alpha: 0}, 1);
        });
    }
}
