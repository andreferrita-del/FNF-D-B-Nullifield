
package;

import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;

using StringTools;

class Note extends FlxSprite
{
    public static var swagWidth:Float = 160 * 0.7;

    static var atlasCache:Map<String, FlxAtlasFrames> = new Map();

    public var strumTime:Float = 0;
    public var mustPress:Bool = true;
    public var noteData:Int = 0;

    public var canBeHit:Bool = false;
    public var tooLate:Bool = false;
    public var wasGoodHit:Bool = false;
    public var ignoreNote:Bool = false;
    public var hitByOpponent:Bool = false;
    public var spawned:Bool = false;

    public var prevNote:Note;
    public var nextNote:Note;
    public var parent:Note;

    public var tail:Array<Note> = [];

    public var sustainLength:Float = 0;
    public var isSustainNote:Bool = false;

    public var noteType:String = "normal";
    public var animSuffix:String = "";

    public var earlyHitMult:Float = 0.5;
    public var lateHitMult:Float = 1;

    public var hitHealth:Float = 0.023;
    public var missHealth:Float = 0.0475;

    public var rating:String = "unknown";
    public var ratingMod:Float = 0;

    public var noAnimation:Bool = false;
    public var noMissAnimation:Bool = false;
    public var hitCausesMiss:Bool = false;

    public var offsetX:Float = 0;
    public var offsetY:Float = 0;
    public var multAlpha:Float = 1;
    public var multSpeed:Float = 1;

    public var noteSplashDisabled:Bool = false;
    public var hitsoundDisabled:Bool = false;

    public var copyX:Bool = true;
    public var copyY:Bool = true;
    public var copyAngle:Bool = true;
    public var copyAlpha:Bool = true;

    public var inEditor:Bool = false;
    public var gfNote:Bool = false;
    public var blockHit:Bool = false;

    private var baseScaleX:Float = 1;
    private var baseScaleY:Float = 1;

    public var distance:Float = 2000;

    public var texture:String = "NOTE_assets";
    private var loadedTexture:String = "";

    public var colors:Array<Int> = [
        0xFFC24B99,
        0xFF00FFFF,
        0xFF12FA05,
        0xFFFF0000
    ];

    public function new(
        strumTime:Float,
        noteData:Int,
        ?prevNote:Note,
        ?sustainNote:Bool = false,
        ?mustPress:Bool = true,
        ?laneX:Float = 0
    )
    {
        super();

        this.strumTime = strumTime;
        this.noteData = noteData;
        this.mustPress = mustPress;
        this.isSustainNote = sustainNote;

        if (prevNote == null)
            prevNote = this;

        this.prevNote = prevNote;

        x = laneX;
        y = -2000;

        scrollFactor.set();

        if (this.noteData < 0 || this.noteData > 3)
            this.noteData = 0;

        reloadNote();

        initializeNote();
    }

    private function initializeNote():Void
    {
        if (isSustainNote)
        {
            alpha = 0.6;
            multAlpha = 0.6;
            hitsoundDisabled = true;

            animation.play(getDirection() + "holdend");

            if (prevNote != null && prevNote != this)
            {
                prevNote.nextNote = this;

                if (prevNote.isSustainNote)
                {
                    prevNote.animation.play(getDirection() + "hold");

                    prevNote.scale.y *=
                        Conductor.stepCrochet / 100 * 1.05;

                    prevNote.updateHitbox();
                }
            }
        }
        else
        {
            earlyHitMult = 1;
            animation.play(getDirection() + "Scroll");
        }

        x += offsetX;
        y += offsetY;
    }

    public function getDirection():String
    {
        return [
            "purple",
            "blue",
            "green",
            "red"
        ][noteData];
    }

    public public function reloadNote():Void
    {
        var atlas = getCachedAtlas(texture);

        if (atlas != null)
        {
            frames = atlas;
            loadAnimations();
        }
        else
        {
            makeGraphic(112, 112, colors[noteData]);

            var directions = ["purple", "blue", "green", "red"];

            for (direction in directions)
            {
                animation.add(direction + "Scroll", [0]);
                animation.add(direction + "hold", [0]);
                animation.add(direction + "holdend", [0]);
            }
        }

        setGraphicSize(Std.int(width * 0.7));
        updateHitbox();

        baseScaleX = scale.x;
        baseScaleY = scale.y;

        if (isSustainNote)
            scale.y = 1;

        loadedTexture = texture;
    }

    public function resetForReuse(
        time:Float,
        lane:Int,
        previous:Note,
        sustain:Bool,
        player:Bool
    ):Void
    {
        revive();

        if (loadedTexture != texture)
            reloadNote();

        strumTime = time;
        noteData = (lane < 0 || lane > 3) ? 0 : lane;

        mustPress = player;
        isSustainNote = sustain;

        if (previous == null)
            previous = this;

        prevNote = previous;
        nextNote = null;
        parent = null;
        tail = [];

        canBeHit = false;
        tooLate = false;
        wasGoodHit = false;
        ignoreNote = false;
        hitByOpponent = false;
        spawned = true;

        sustainLength = 0;

        noteType = "normal";
        animSuffix = "";

        earlyHitMult = sustain ? 0.5 : 1;
        lateHitMult = 1;

        hitHealth = 0.023;
        missHealth = 0.0475;

        noAnimation = false;
        noMissAnimation = false;
        hitCausesMiss = false;

        gfNote = false;
        blockHit = false;

        multAlpha = sustain ? 0.6 : 1;
        multSpeed = 1;

        noteSplashDisabled = false;
        hitsoundDisabled = sustain;

        copyX = true;
        copyY = true;
        copyAngle = true;
        copyAlpha = true;

        rating = "unknown";
        ratingMod = 0;

        offsetX = 0;
        offsetY = 0;

        alpha = sustain ? 0.6 : 1;

        visible = true;
        active = true;

        angle = 0;
        flipX = false;
        flipY = false;

        scale.set(
            baseScaleX,
            sustain ? 1 : baseScaleY
        );
        updateHitbox();

        x = 0;
        y = -2000;

        animation.play(
            sustain
                ? getDirection() + "holdend"
                : getDirection() + "Scroll",
            true
        );

        if (sustain && previous != this)
        {
            previous.nextNote = this;

            if (previous.isSustainNote)
            {
                previous.animation.play(
                    getDirection() + "hold"
                );

                previous.scale.y =
                    previous.baseScaleY *
                    (Conductor.stepCrochet / 100 * 1.05);

                previous.updateHitbox();
            }
        }

        x += offsetX;
        y += offsetY;
    }

    static function getCachedAtlas(
        textureName:String
    ):FlxAtlasFrames
    {
        if (atlasCache.exists(textureName))
            return atlasCache.get(textureName);

        var atlas:FlxAtlasFrames = null;

        try
        {
            atlas = FlxAtlasFrames.fromSparrow(
                "assets/images/" + textureName + ".png",
                "assets/images/" + textureName + ".xml"
            );
        }
        catch (e:Dynamic)
        {
            atlas = null;
        }

        if (atlas != null)
            atlasCache.set(textureName, atlas);

        return atlas;
    }

    static function loadAnimationsFor(
        sprite:Note,
        direction:String
    ):Void
    {
        sprite.animation.addByPrefix(
            direction + "Scroll",
            direction + "0"
        );

        sprite.animation.addByPrefix(
            direction + "holdend",
            direction + " hold end"
        );

        sprite.animation.addByPrefix(
            direction + "hold",
            direction + " hold piece"
        );
    }

    function loadAnimations():Void
    {
        var directions = ["purple", "blue", "green", "red"];

        for (direction in directions)
            loadAnimationsFor(this, direction);
    }

    public function setMultSpeed(value:Float):Void
    {
        if (value <= 0)
            return;

        var ratio = value / multSpeed;

        if (isSustainNote)
        {
            scale.y *= ratio;
            updateHitbox();
        }

        multSpeed = value;
    }

    public function setNoteType(value:String):Void
    {
        noteType = value;

        ignoreNote = false;
        hitCausesMiss = false;
        noAnimation = false;
        noMissAnimation = false;
        gfNote = false;
        animSuffix = "";

        switch (value)
        {
            case "Hurt Note":
                ignoreNote = mustPress;
                hitCausesMiss = true;
                missHealth = isSustainNote ? 0.1 : 0.3;

            case "Alt Animation":
                animSuffix = "-alt";

            case "No Animation":
                noAnimation = true;
                noMissAnimation = true;

            case "GF Sing":
                gfNote = true;
        }
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (mustPress)
        {
            canBeHit =
                strumTime > Conductor.songPosition -
                    (Conductor.safeZoneOffset * lateHitMult)
                &&
                strumTime < Conductor.songPosition +
                    (Conductor.safeZoneOffset * earlyHitMult);

            if (
                strumTime < Conductor.songPosition -
                    Conductor.safeZoneOffset
                && !wasGoodHit
            )
            {
                tooLate = true;
            }
        }
        else
        {
            canBeHit = false;

            if (
                strumTime < Conductor.songPosition +
                    (Conductor.safeZoneOffset * earlyHitMult)
            )
            {
                if (
                    (isSustainNote && prevNote != null && prevNote.wasGoodHit)
                    || strumTime <= Conductor.songPosition
                )
                {
                    wasGoodHit = true;
                }
            }
        }

        if (tooLate && !inEditor && alpha > 0.3)
            alpha = 0.3;
    }

    public static function clearAtlasCache():Void
    {
        atlasCache.clear();
    }
}
