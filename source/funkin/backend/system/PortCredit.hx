package funkin.backend.system;

import openfl.Lib;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.text.TextField;
import openfl.text.TextFieldAutoSize;
import openfl.text.TextFormat;
import openfl.text.TextFormatAlign;

/**
 * Teks credit di layar saat game dibuka.
 * Tampil beberapa detik lalu fade out dan menghapus dirinya sendiri.
 */
class PortCredit extends Sprite
{
	static inline var TEXT:String = "PORT OPTIMIZED BY BF.EXE_OPT";
	static inline var HOLD_MS:Int = 3000; // lama tampil penuh
	static inline var FADE_MS:Int = 1000; // lama fade out

	var tf:TextField;
	var startTime:Int;

	public function new()
	{
		super();
		mouseEnabled = false;
		mouseChildren = false;

		var size:Int = Std.int(Math.max(16, Lib.current.stage.stageHeight * 0.035));

		tf = new TextField();
		tf.selectable = false;
		tf.mouseEnabled = false;
		tf.autoSize = TextFieldAutoSize.CENTER;
		tf.defaultTextFormat = new TextFormat("_sans", size, 0xFFFFFFFF, true, null, null, null, null, TextFormatAlign.CENTER);
		tf.text = TEXT;
		tf.filters = [new openfl.filters.DropShadowFilter(2, 45, 0x000000, 1, 2, 2, 2)];
		addChild(tf);

		startTime = Lib.getTimer();
		addEventListener(Event.ENTER_FRAME, onFrame);
	}

	function onFrame(_:Event):Void
	{
		var st = Lib.current.stage;
		tf.x = (st.stageWidth - tf.width) / 2;
		tf.y = st.stageHeight - tf.height - st.stageHeight * 0.05;

		var elapsed = Lib.getTimer() - startTime;
		if (elapsed > HOLD_MS)
		{
			alpha = 1 - ((elapsed - HOLD_MS) / FADE_MS);
			if (alpha <= 0)
			{
				removeEventListener(Event.ENTER_FRAME, onFrame);
				if (parent != null) parent.removeChild(this);
			}
		}
	}
}
