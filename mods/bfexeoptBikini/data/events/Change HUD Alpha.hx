var hudTween:FlxTween;

function onEvent(eventEvent) {
    var params:Array = eventEvent.event.params;
    if (eventEvent.event.name != "Change HUD Alpha") return;

    var targetAlpha:Float = params[1];
    var duration:Float = ((Conductor.crochet / 4) / 1000) * params[2];
    var flxease:String = params[3] + (params[3] == "linear" ? "" : params[4]);
    var easeFunc = Reflect.field(FlxEase, flxease);

    var objs = [healthBar, healthBarBG, iconP1, iconP2, scoreTxt, accuracyTxt, missesTxt];
    var e1 = PlayState.instance.scripts.get("iconP1Static");
    var e2 = PlayState.instance.scripts.get("iconP2Static");
    if (e1 != null) objs.push(e1);
    if (e2 != null) objs.push(e2);
    for (s in playerStrums.members) if (s != null) objs.push(s);
    for (s in cpuStrums.members) if (s != null) objs.push(s);
    for (sl in strumLines) for (n in sl.notes) objs.push(n);

    if (hudTween != null) hudTween.cancel();

    if (params[0] == false) {
        for (o in objs) o.alpha = targetAlpha;
        return;
    }

    var starts = [];
    for (o in objs) starts.push(o.alpha);

    hudTween = FlxTween.num(0, 1, duration, {ease: easeFunc}, function(t) {
        for (i in 0...objs.length)
            objs[i].alpha = starts[i] + (targetAlpha - starts[i]) * t;
    });
}