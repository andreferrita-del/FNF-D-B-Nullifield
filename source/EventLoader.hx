
package;

import flixel.FlxG;
import flixel.FlxCamera;
import flixel.util.FlxColor;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;

class EventLoader
{
    public var events:Array<SaxeEvent> = [];
    public var eventIndex:Int = 0;
    public var active:Bool = false;

    public var playState:PlayState;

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
        if (!active || events == null)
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

    private function executeEvent(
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

    private function setCamZoom(value:String):Void
    {
        var zoom = Std.parseFloat(value);

        if (Math.isNaN(zoom))
            return;

        // Camera zoom implementation goes here.
    }

    private function changeCharacter(
        value1:String,
        value2:String
    ):Void
    {
        var characterType = Std.parseInt(value1);
        var characterName = value2;

        // Character replacement implementation goes here.
    }

    private function flashCamera(value:String):Void
    {
        var duration = Std.parseFloat(value);

        if (Math.isNaN(duration))
            duration = 0.5;

        // Camera flash implementation goes here.
    }

    private function toggleTrail(
        value1:String,
        value2:String
    ):Void
    {
        var enabled = value1 == "1";

        // Character trail implementation goes here.
    }

    private function cinematics(
        value1:String,
        value2:String
    ):Void
    {
        // Cinematics implementation goes here.
    }

    private function cinematics2(
        value1:String,
        value2:String
    ):Void
    {
        // Second cinematics implementation goes here.
    }

    private function goodbyeHud(
        value1:String,
        value2:String
    ):Void
    {
        // HUD implementation goes here.
    }

    private function fadeScreen(
        value1:String,
        value2:String
    ):Void
    {
        // Screen fade implementation goes here.
    }

    public function destroy():Void
    {
        active = false;
        events = [];
        eventIndex = 0;
        playState = null;
    }
}
