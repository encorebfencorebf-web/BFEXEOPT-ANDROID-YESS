import flixel.FlxG;
import flixel.group.FlxGroup;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxColor;
import haxe.Json;
import haxe.ds.StringMap;
import openfl.utils.Assets;
import funkin.objects.FunkinSprite;

class ShopkeeperManager {
    public var shopkeepers:Map<String, FunkinSprite> = new StringMap();
    public var targetPositions:Map<String, {x:Float, y:Float}> = new StringMap();
    public var textColors:Map<String, FlxColor> = new StringMap();
    public var animTypes:Map<String, String> = new StringMap();
    public var voiceBleeps:Map<String,String> = new StringMap();

    public var activeShopkeeper:FunkinSprite = null;
    public var prevShopkeeper:FunkinSprite = null;
    public var currentShopkeeperName:String = "";
    public var prevShopkeeperName:String = "";

    public var group:FlxGroup;

    public function new() {
        group = new FlxGroup();
    }

    public function addShopkeepers(parentState:Dynamic):Void {
        if (parentState != null && group != null) parentState.add(group);
    }

    public function loadShopkeeper(name:String):FunkinSprite {
        if (name == null || name == "") return null;
        if (shopkeepers.exists(name)) return shopkeepers.get(name);

        var configPath:String = Paths.json("menus/shopkeepers/" + name);
        var spr:FunkinSprite = null;

        if (Assets.exists(configPath)) {
            try {
                //In summary, we parse the data and store it in maps for later access
                var data:Dynamic = Json.parse(Assets.getText(configPath));
                var targetX:Float = data.x != null ? data.x : 900;
                var targetY:Float = data.y != null ? data.y : 340;

                targetPositions.set(name, {x: targetX, y: targetY});

                var textColor:Int = 0xFFFFFFFF;
                if (data.textColor != null) {
                    var colorString:String = Std.string(data.textColor);
                    if (StringTools.startsWith(colorString, "0x")) colorString = colorString.substr(2);

                    var parsedColor:Null<Int> = Std.parseInt("0x" + colorString);
                    if (parsedColor != null) textColor = parsedColor;
                }
                textColors.set(name, textColor);

                var animType:String = data.animType != null ? Std.string(data.animType) : "slide";
                animTypes.set(name, animType);

                var voiceBleep:String = data.voiceBleep != null ? Std.string(data.voiceBleep) : "sp";
                voiceBleeps.set(name, voiceBleep);

                var imgName:String = data.image != null && data.image != "" ? data.image : "sprite";
                var imgPath:String = Paths.image("menus/shopkeepers/" + imgName);

                spr = new FunkinSprite(targetX, targetY, imgPath);

                if (data.animations != null) {
                    for (anim in data.animations) {
                        var fps:Int = anim.fps != null ? anim.fps : 24;
                        var loop:Bool = anim.loop != null ? anim.loop : true;

                        spr.addAnim(anim.name, anim.prefix, fps, loop);

                        if (anim.offsets != null) spr.addOffset(anim.name, anim.offsets[0], anim.offsets[1]);
                    }
                }

                var sx:Float = 0.75;
                var sy:Float = 0.75;

                if (data.scale != null) {
                    if (Std.string(data.scale).charAt(0) == "[") {
                        sx = data.scale[0];
                        sy = data.scale.length > 1 ? data.scale[1] : data.scale[0];
                    }
                    else {
                        sx = data.scale;
                        sy = data.scale;
                    }
                }

                spr.scale.set(sx, sy);
                trace("[ShopkeeperManager] " + name + " scale: " + sx + ", " + sy);

                spr.antialiasing = data.antialiasing != null ? data.antialiasing : true;
            } catch (e:Dynamic) {
                trace("[ShopkeeperManager] Error parsing JSON for " + name + ": " + Std.string(e));
            }
        }
        else {
            trace("[ShopkeeperManager] Shopkeeper not found: " + name);
        }

        if (spr != null) {
            spr.visible = false;
            shopkeepers.set(name, spr);
            group.add(spr);
        }

        return spr;
    }

    public function switchTo(name:String, parentState:Dynamic = null):Void {
        if (currentShopkeeperName == name && activeShopkeeper != null) return;

        var oldShopkeeper:FunkinSprite = activeShopkeeper;

        if (oldShopkeeper != null && currentShopkeeperName != name) {
            FlxTween.cancelTweensOf(oldShopkeeper);
            FlxTween.tween(oldShopkeeper, {y: FlxG.height}, 0.2, {ease: FlxEase.expoIn, onComplete: function(t:FlxTween) {
                    oldShopkeeper.visible = false;
                }
            });
        }

        prevShopkeeperName = currentShopkeeperName;
        prevShopkeeper = oldShopkeeper;
        currentShopkeeperName = name;

        if (name == null || name == "") {
            activeShopkeeper = null;
            return;
        }

        if (!shopkeepers.exists(name))
            loadShopkeeper(name);

        activeShopkeeper = shopkeepers.get(name);

        if (activeShopkeeper != null) {
            FlxTween.cancelTweensOf(activeShopkeeper);

            var pos = targetPositions.get(name);
            var targetX:Float = pos != null ? pos.x : activeShopkeeper.x;
            var targetY:Float = pos != null ? pos.y : activeShopkeeper.y;

            activeShopkeeper.x = targetX;
            activeShopkeeper.y = FlxG.height;
            activeShopkeeper.visible = true;

            if (hasAnim("wave"))
                playAnim("wave", true);

            FlxTween.tween(activeShopkeeper, {y: targetY}, 0.4, {ease: FlxEase.expoOut, onComplete: function a(a){
                if (hasAnim("wave")){
                    var prev_y:Float = activeShopkeeper.y;
                    activeShopkeeper.y += 20;
                    FlxTween.tween(activeShopkeeper, {y: prev_y}, 0.4, {ease: FlxEase.quartOut});
                }
                playAnim("idle", true);  
            }});
        }
    }

    public function hasAnim(animName:String):Bool {
        return activeShopkeeper != null && activeShopkeeper.animation.getByName(animName) != null;
    }

    public function playAnim(animName:String, force:Bool = false):Void {
        if (activeShopkeeper != null) activeShopkeeper.playAnim(animName, force);
    }

    public function getTextColor(name:String):FlxColor {
        return name != null && textColors.exists(name) ? textColors.get(name) : FlxColor.WHITE;
    }

    public function getAnimType(name:String):String {
        return name != null && animTypes.exists(name) ? animTypes.get(name) : "slide";
    }

    public function getVoiceBleep(name:String):String {
        return name != null && voiceBleeps.exists(name) ? voiceBleeps.get(name) : "sp";
    }

    public function getActiveTextColor():Int {
        return getTextColor(currentShopkeeperName);
    }

    public function getActiveAnimType():String {
        return getAnimType(currentShopkeeperName);
    }
}

