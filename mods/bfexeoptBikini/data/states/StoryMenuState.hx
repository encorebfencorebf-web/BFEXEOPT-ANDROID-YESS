var changedState:Bool = false;

function update(elapsed:Float) {
    if (changedState) return;
    changedState = true;
    FlxG.switchState(new ModState("VSelectionState"));
}