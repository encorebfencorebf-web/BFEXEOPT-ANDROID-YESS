import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextBorderStyle;
import flixel.util.FlxColor;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import haxe.Json;
import openfl.utils.Assets;
import Reflect;
import funkin.backend.utils.DiscordUtil;

function newDialogueManager(jsonPath:String, figure:FlxSprite, hands:FlxSprite, config:Dynamic) {
    if (config == null) config = {};

    var animScripts:Map<String, Dynamic> = [];

    var manager:Dynamic = {
        fullJsonData: null,
        dialogueData: [],
        currentLine: 0,
        isTyping: false,
        finished: false,
        isTransitioning: false,
        targetFigure: figure,
        hands: hands,
        display: null,
        textBox: null,
        config: config,
        _textColor: FlxColor.WHITE,
        _yVisibleOffset: 0,
        _timer: 0,
        _delay: 0.03,
        _curLength: 0,
        _finalText: "",
        _boxYVisible: 0,
        _boxYHidden: 0,
        _animType: "none",
        _activeAnimType: null,
        _activeAnimScript: null,
        _animScripts: animScripts,
        _stopWhenFinish: true,
        _voiceBleep : "sp",
        _animParams: [],

        loadAnimScript: function(self:Dynamic, animType:String):Dynamic {
            if (animType == null || animType == "" || animType == "none") return null;
            if (self._animScripts.exists(animType)) return self._animScripts.get(animType);

            var script = importScript("data/scripts/dialogue_anims/" + animType);
            if (script != null) self._animScripts.set(animType, script);

            return script;
        },

        stopAnimation: function(self:Dynamic) {
            if (self._activeAnimScript != null) {
                var stopFunc = self._activeAnimScript.get("stop");
                if (stopFunc != null && Reflect.isFunction(stopFunc)) self._activeAnimScript.call("stop");
            }

            self._activeAnimScript = null;
            self._activeAnimType = null;
        },

        handleParams: function(self:Dynamic, params:Dynamic) {
            var targetScript = self._activeAnimScript;

            if (targetScript == null || params == null)
                return;

            var variables = targetScript.interp.variables;

            for (param in Reflect.fields(params)) {
                if (variables.exists(param)) {
                    variables.set(param, Reflect.field(params, param));
                }
            }
        },

        startAnimation: function(self:Dynamic, animType:String) {
            self.stopAnimation(self);

            if (animType == null || animType == "" || animType == "none") return;

            var script = self.loadAnimScript(self, animType);
            if (script == null) return;

            self._activeAnimType = animType;
            self._activeAnimScript = script;

            var data = self.dialogueData[self.currentLine];
            self.handleParams(self,Reflect.hasField(data, "params") ? Reflect.field(data, "params") : []);

            var startFunc = script.get("start");
            if (startFunc != null && Reflect.isFunction(startFunc)) script.call("start", [self.targetFigure]);
        },

        yap: function(self:Dynamic, section:String) {
            if (self.fullJsonData == null || !Reflect.hasField(self.fullJsonData, section)) return;

            self.stopAnimation(self);
            self.dialogueData = Reflect.field(self.fullJsonData, section);
            self.currentLine = 0;
            self.finished = false;
            self.isTransitioning = true;

            self.textBox.y = self._boxYHidden;
            self.display.y = self._boxYHidden + 70;
            self.textBox.visible = false;
            self.display.visible = false;

            self.isTyping = false;
            self._timer = 0;
            self._curLength = 0;
            self._finalText = "";
            self.display.text = "";

            var _self = self;

            FlxTween.tween(self.textBox, {y: self._boxYVisible}, 0.6, {
                ease: FlxEase.expoOut,
                onStart: function(twn:FlxTween) {
                    _self.textBox.visible = true;
                }
            });

            FlxTween.tween(self.display, {y: self._boxYVisible + 70 + self._yVisibleOffset}, 0.6, {
                ease: FlxEase.expoOut,
                onStart: function(twn:FlxTween) {
                    _self.display.visible = true;
                },
                onComplete: function(twn:FlxTween) {
                    _self.isTransitioning = false;
                    _self.startLine(_self);
                }
            });
        },

        startLine: function(self:Dynamic) {
            if (self.currentLine >= self.dialogueData.length) {
                self.endDialogue(self);
                return;
            }

            var data = self.dialogueData[self.currentLine];

            self._finalText = data.text;

            if (self._finalText == "PLAYER NAME HERE"){
                if (DiscordUtil.user && !FlxG.save.data.priv)
                    self._finalText = DiscordUtil.user.globalName;
                else
                    self._finalText = "SpongeWarrior.";
            }
            self._curLength = 0;
            self._timer = 0;
            self.display.text = "";
            self.isTyping = true;

            if (self.targetFigure != null) {
                if (data.anim != null) self.targetFigure.playAnim(data.anim);

                var lineAnimType:String = self._animType;
                var overrideType:Dynamic = Reflect.hasField(data, "anim-type") ? Reflect.field(data, "anim-type") : null;
                if (overrideType != null) lineAnimType = Std.string(overrideType);

                self.startAnimation(self, lineAnimType);
            }
            if (self.hands != null) {
                FlxTween.cancelTweensOf(self.hands);
                switch(data.special) {
                    case "hand":
                        self.hands.alpha = 1;
                        self.display.camera.shake(0.02, 0.12);

                    case "money":
                        FlxTween.tween(self.hands, {alpha:1, x:FlxG.width - self.hands.width}, 1, {ease:FlxEase.expoOut});

                    default:
                        self.hands.alpha = 0;
                }
            }
        },

        endDialogue: function(self:Dynamic) {
            self.stopAnimation(self);
            self.isTransitioning = true;

            var _self = self;

            FlxTween.tween(self.textBox, {y: self._boxYHidden}, 0.5, {
                ease: FlxEase.quadIn
            });

            FlxTween.tween(self.display, {y: self._boxYHidden + 70}, 0.5, {
                ease: FlxEase.quadIn,
                onComplete: function(twn:FlxTween) {
                    _self.finished = true;
                    _self.isTransitioning = false;
                    _self.textBox.visible = false;
                    _self.display.visible = false;
                }
            });
        },

        update: function(self:Dynamic, elapsed:Float) {
            if (self._activeAnimScript != null) {
                var updateFunc = self._activeAnimScript.get("update");
                if (updateFunc != null && Reflect.isFunction(updateFunc)) self._activeAnimScript.call("update", [elapsed]);
            }

            if (self.isTransitioning)
                return;

            if (self.isTyping) {
                self._timer += elapsed;

                if (self._timer > self._delay) {
                    if (self._curLength < self._finalText.length) {
                        var char = self._finalText.charAt(self._curLength);
                        self.display.text += char;
                        self._curLength++;
                        self._timer = 0;
                        FlxG.sound.play(Paths.sound("dialogues/" + self._voiceBleep + FlxG.random.int(0,3)), 0.6, false).pitch = FlxG.random.float(0.8, 1.2);
                        if (char == ".") {
                            self._timer = -0.25;
                        } else if (char == "," || char == "!" || char == "?") {
                            self._timer = -0.12;
                        }
                    }
                    else {
                        self.isTyping = false;
                        self._timer = 0;

                        if (self._stopWhenFinish && self.targetFigure != null) {
                            var curAnim = self.targetFigure.animation.curAnim;

                            if (curAnim != null && curAnim.name.indexOf("talk") != -1) {
                                self.targetFigure.playAnim("idle", true);
                            }
                        }
                    }
                }
            }

            if (controls.ACCEPT || FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.Z) {
                if (self.isTyping) {
                    self.display.text = self._finalText;
                    self._curLength = self._finalText.length;
                    self.isTyping = false;
                    return;
                }

                self.currentLine++;
                self.startLine(self);
            }
        }
    };

    var textColor = Reflect.hasField(config, "textColor") ? Reflect.field(config, "textColor") : FlxColor.WHITE;
    var yVisibleOffset:Float = Reflect.hasField(config, "yVisibleOffset") ? Reflect.field(config, "yVisibleOffset") : 0;
    var stopWhenFinish:Bool = Reflect.hasField(config, "stopWhenFinish") ? Reflect.field(config, "stopWhenFinish") : true;
    var animType:String = Reflect.hasField(config, "animType") ? config.animType : "none";
    var textboxGraphic:String = Reflect.hasField(config, "textboxGraphic") ? Reflect.field(config, "textboxGraphic") : "menus/prison/textbox";
    var boxX:Null<Float> = Reflect.hasField(config, "boxX") ? Reflect.field(config, "boxX") : null;
    var boxYVisible:Null<Float> = Reflect.hasField(config, "boxYVisible") ? Reflect.field(config, "boxYVisible") : null;
    var boxYHidden:Null<Float> = Reflect.hasField(config, "boxYHidden") ? Reflect.field(config, "boxYHidden") : null;
    var textPaddingX:Float = Reflect.hasField(config, "textPaddingX") ? Reflect.field(config, "textPaddingX") : 50;
    var textAlign:String = Reflect.hasField(config, "textAlign") ? Reflect.field(config, "textAlign") : "center";
    var voiceBleep:String = Reflect.hasField(config, "voiceBleep") ? Reflect.field(config, "voiceBleep") : "sp";
    
    manager.textBox = new FlxSprite(0, 0).loadGraphic(Paths.image(textboxGraphic));
    manager.textBox.scale.set(0.67, 0.67);
    manager.textBox.updateHitbox();

    if (boxX != null) {
        manager.textBox.x = boxX;
    } else {
        manager.textBox.screenCenter("x");
        manager.textBox.x += 10;
    }

    manager._textColor = textColor;
    manager._animType = animType;
    manager._stopWhenFinish = stopWhenFinish;
    manager._yVisibleOffset = yVisibleOffset;
    manager.textBox.antialiasing = true;

    manager._boxYVisible = boxYVisible != null ? boxYVisible : FlxG.height - manager.textBox.height - 20;
    manager._boxYHidden = boxYHidden != null ? boxYHidden : FlxG.height + 200;

    manager.textBox.y = manager._boxYHidden;
    manager.textBox.visible = false;

    manager._voiceBleep = voiceBleep;

    manager.display = new FlxText(manager.textBox.x + textPaddingX, manager.textBox.y + 70 - manager._yVisibleOffset, manager.textBox.width - textPaddingX * 2, "", 32);
    manager.display.setFormat(Paths.font("KrabbyPatty.otf"), 32, manager._textColor, textAlign);
    manager.display.setBorderStyle(FlxTextBorderStyle.SHADOW, FlxColor.BLACK, 3);
    manager.display.antialiasing = true;
    manager.display.visible = false;

    var path:String = Paths.json("dialogue/" + jsonPath);
    if (Assets.exists(path)) manager.fullJsonData = Json.parse(Assets.getText(path));

    return manager;
}

