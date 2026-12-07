class_name Enums
## Enums shared by more than one script.


enum Mood {
	NEUTRAL,
	TALKING,
	GRIN,
	WINCE,
	SHOUT,
	ANGRY,
	DEFEATED,
}


## Oscillator shapes for the synth.
enum Wave {
	PULSE,
	SAW,
	TRIANGLE,
	SINE,
	DRUMS,
}


## Pickups that enemies drop.
enum Pickup {
	HOT_DOG_CANNON,
	SPREAD_SHOT,
	RAPID_FIRE,
	PUP_WINGMAN,
	SHIELD,
	BONE,
	BARK_BOMB,
}


## How a wave flies onto the screen.
enum Entry {
	SWOOP_LEFT,
	SWOOP_RIGHT,
	SIDES,
	TOP_LOOP,
}


## Enemy projectile types.
enum Shot {
	BULLET,
	YARN_BALL,
	HAIRBALL,
}


## Top-level screens the boot scene switches between.
enum Screen {
	SPLASH,
	MENU,
	GAME,
	HIGH_SCORES,
	GAME_OVER,
	VICTORY,
	QUIT,
}


## Who is talking on the comms.
enum Speaker {
	ACE,
	BOSS,
}
