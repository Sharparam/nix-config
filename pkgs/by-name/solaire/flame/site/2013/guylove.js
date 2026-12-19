var guyloveLyrics = [
	{p: "jd",   l: "Let's face the facts about me and you,",              t:   2500},
	{p: "jd",   l: "A love unspecified.",                                 t:   5950},
	{p: "jd",   l: "Though I'm proud to call you \"Chocolate Bear\",",    t:   9000},
	{p: "jd",   l: "The crowd will always talk and stare.",               t:  12650},
	{p: "turk", l: "I feel exactly those feelings, too",                  t:  16150},
	{p: "turk", l: "And that's why I keep them inside.",                  t:  19600},
	{p: "turk", l: "'Cause this bear can't bear the world's disdain,",    t:  22400},
	{p: "turk", l: "And sometimes it's easier to hide,",                  t:  26500},
	{p: "both", l: "Than explain our",                                    t:  28800},
	{p: "both", l: "Guy love,",                                           t:  30100},
	{p: "both", l: "That's all it is,",                                   t:  31400},
	{p: "both", l: "Guy love,",                                           t:  33500},
	{p: "both", l: "He's mine, I'm his,",                                 t:  34800},
	{p: "both", l: "There's nothing gay about it in our eyes",            t:  36700},
	{p: "turk", l: "You ask me 'bout this thing we share,",               t:  43600},
	{p: "jd",   l: "And he tenderly replies,",                            t:  46800},
	{p: "turk", l: "It's guy love",                                       t:  51950},
	{p: "both", l: "Between two guys.",                                   t:  53650},
	{p: "turk", l: "We're closer than the average man and wife,",         t:  59100},
	{p: "jd",   l: "That's why our matching bracelets say Turk and J.D.", t:  62420},
	{p: "turk", l: "You know I'll stick by you for the rest of my life,", t:  65500},
	{p: "jd",   l: "You're the only man who's ever been inside of me.",   t:  69170},
	{p: "turk", l: "Whoa, I just took out his appendix.",                 t:  73490},
	{p: "jd",   l: "There's no need to clarify,",                         t:  75780},
	{p: "turk", l: "Oh no?",                                              t:  78530},
	{p: "jd",   l: "Just let it grow more and more each day.",            t:  79250},
	{p: "jd",   l: "It's like I married my best friend,",                 t:  83030},
	{p: "turk", l: "But in a totally manly way.",                         t:  86030},
	{p: "both", l: "Let's go!",                                           t:  88750},
	{p: "both", l: "It's guy love,",                                      t:  89670},
	{p: "both", l: "Don't compromise,",                                   t:  91400},
	{p: "both", l: "The *feeling* of some other guy,",                    t:  93315},
	{p: "both", l: "Holding up your heart,",                              t:  96940},
	{p: "both", l: "Into the sky.",                                       t:  99000},
	{p: "jd",   l: "I'll be there to care through all the lows.",         t: 103385},
	{p: "turk", l: "I'll be there to share the highs.",                   t: 106850},
	{p: "both", l: "It's guy love,",                                      t: 111910},
	{p: "both", l: "Between two guys.",                                   t: 113650},
	{p: "jd",   l: "And when I say, \"I love you, Turk\",",               t: 119000},
	{p: "jd",   l: "It's not what it implies.",                           t: 122460},
	{p: "both", l: "It's guy love",                                       t: 129050},
	{p: "both", l: "Between",                                             t: 131600},
	{p: "both", l: "Two",                                                 t: 133650},
	{p: "both", l: "Guys",                                                t: 137200}
];

var guyloveIndex = 0;
var guyloveTimer = 0;
var guyloveCallback = null;

function doLine(index) {
	var line = guyloveLyrics[index];
	var target = line.t;
	if (target > guyloveTimer) {
		setTimeout(function() {
			guyloveTimer = target;
			doLine(index);
		}, target - guyloveTimer);
	} else {
		if (guyloveCallback == null)
			return;
		guyloveCallback(line);
		guyloveIndex++;
		if (guyloveIndex < guyloveLyrics.length)
			doLine(guyloveIndex);
		else
			guyloveCallback(null);
	}
}

function startGuyLove(callback) {
	guyloveCallback = callback;
	$('#turknjdsong')[0].play();
	doLine(guyloveIndex);
}

function stopGuyLove() {
	var audio = $('#turknjdsong')[0];
	function fadeVolume(volume, callback)
	{
	    var factor  = 0.01,
	        speed   = 10;
	    if (volume >= factor)
	    {
	        setTimeout(function(){
	            fadeVolume((audio.volume -= factor), callback);         
	        }, speed);
	    } else {
	        (typeof(callback) !== 'function') || callback();
	    }
	}
	fadeVolume(audio.volume, function(){
	    audio.pause();
	});
	guyloveCallback = null;
	guyloveIndex = 0;
}
