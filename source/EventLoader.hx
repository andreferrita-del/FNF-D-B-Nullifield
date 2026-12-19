package states;

import PlayState;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxColor;

class EventLoader
{
    public var playState:PlayState;

    public var events:Array<SaxeEvent> = [];
    public var eventIndex:Int = 0;
    public var active:Bool = false;

    public function new(playState:PlayState)
    {
        this.playState = playState;
    }

    public function load(songName:String):Void
    {
        events = EventParser.load(songName);

        eventIndex = 0;
        active = true;

        trace("EventLoader: " + events.length + " events loaded.");
    }

    public function update(songPosition:Float):Void
    {
        if (!active || playState == null || events == null)
            return;

        while (eventIndex < events.length)
        {
            var event = events[eventIndex];

            if (songPosition < event.time)
                break;

            for (subEvent in event.events)
            {
                executeEvent(
                    subEvent.name,
                    subEvent.value1,
                    subEvent.value2
                );
            }

            eventIndex++;
        }
    }

    function executeEvent(
        name:String,
        value1:String,
        value2:String
    ):Void
    {
        switch (name)
        {
            case "Set Cam Zoom":
                setCamZoom(value1);

            case "Change Character":
                changeCharacter(value1, value2);

            case "Flash Camera":
                flashCamera(value1);

            case "Toggle Trail":
                toggleTrail(value1, value2);

            case "Cinematics":
                cinematics(value1, value2);

            case "Cinematics2":
                cinematics2(value1, value2);

            case "Goodbye Hud":
                goodbyeHud(value1, value2);

            case "FadeScreen":
                fadeScreen(value1, value2);

            default:
                trace("EventLoader: Unknown event: " + name);
        }
    }

    // Event implementations will use playState directly.

    function setCamZoom(value:String):Void
    {
    }

    function changeCharacter(value1:String, value2:String):Void
    {
    }

    function flashCamera(value:String):Void
    {
    }

    function toggleTrail(value1:String, value2:String):Void
    {
    }

    function cinematics(value1:String, value2:String):Void
    {
    }

    function cinematics2(value1:String, value2:String):Void
    {
    }

    function goodbyeHud(value1:String, value2:String):Void
    {
    }

    function fadeScreen(value1:String, value2:String):Void
    {
    }

    public function destroy():Void
    {
        active = false;
        events = [];
        eventIndex = 0;
        playState = null;
    }
}
