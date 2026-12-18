extends RefCounted
## Story, characters, chapters, scenes and hidden-object catalogue for
## Hidden Ones: The Silver Reel. All text and characters are original fiction.

const LEVELS_PER_CHAPTER := 4
const TOTAL_LEVELS := 24
const OPEN_NEEDED := 4

const STORE_COPY := {
	"tagline": "A midnight screening. A missing star. One reel that was never meant to be shown.",
	"bio": "A story-rich hidden-object mystery inside a forgotten picture house.",
}

const CHARACTERS := {
	"evelyn": {
		"name": "Evelyn Marlow", "role": "Acting manager of the Marigold Picture House, back to switch off the lights",
		"coat": Color(0.46, 0.18, 0.20), "skin": Color(0.90, 0.76, 0.66), "hair": Color(0.43, 0.21, 0.12),
		"color": Color(0.96, 0.78, 0.48),
	},
	"victor": {
		"name": "Victor Lane", "role": "Veteran projectionist who has kept the booth running since the silent days",
		"coat": Color(0.12, 0.28, 0.30), "skin": Color(0.82, 0.68, 0.57), "hair": Color(0.72, 0.72, 0.68),
		"color": Color(0.62, 0.86, 0.84),
	},
	"vivienne": {
		"name": "Vivienne Arden", "role": "Star of The Silver Reel, who walked into the projection booth in 1921 and never came out",
		"coat": Color(0.24, 0.34, 0.50), "skin": Color(0.94, 0.82, 0.74), "hair": Color(0.88, 0.84, 0.70),
		"color": Color(0.78, 0.86, 0.98),
	},
	"preston": {
		"name": "Preston Hale", "role": "Imperial producer who holds the Marigold's mortgage — and its secrets",
		"coat": Color(0.16, 0.15, 0.17), "skin": Color(0.82, 0.66, 0.54), "hair": Color(0.10, 0.09, 0.09),
		"color": Color(0.90, 0.52, 0.42),
	},
}

const OBJECT_KINDS := [
	"key", "glove", "reel", "ticket", "glass", "hat", "mask", "comb",
	"watch", "rose", "envelope", "scissors", "feather", "ring", "bell", "bottle",
]

const OBJECT_LABELS := {
	"key": "KEY", "glove": "GLOVE", "reel": "REEL", "ticket": "TICKET",
	"glass": "GLASS", "hat": "HAT", "mask": "MASK", "comb": "COMB",
	"watch": "WATCH", "rose": "ROSE", "envelope": "LETTER", "scissors": "SCISSORS",
	"feather": "FEATHER", "ring": "RING", "bell": "BELL", "bottle": "BOTTLE",
}


static func speaker_name(sid: String) -> String:
	if sid == "narrator":
		return "THE SILVER REEL"
	if CHARACTERS.has(sid):
		return str(CHARACTERS[sid]["name"]).to_upper()
	return sid.to_upper()


static func speaker_color(sid: String) -> Color:
	if CHARACTERS.has(sid):
		return CHARACTERS[sid]["color"]
	return Color(0.96, 0.78, 0.48)


static func object_label(kind: String) -> String:
	return str(OBJECT_LABELS.get(kind, kind.to_upper()))


const ENDINGS := {
	"open": {
		"title": "SHOW THE REEL",
		"sub": "Evelyn splices the missing frame into the projector and opens the doors.",
		"body": "At midnight the Marigold Picture House fills with people who have not been inside for eight years. The final reel of The Silver Reel plays from beginning to end — and in the last scene Vivienne Arden walks out through the lit door behind the screen, laughing at the man in the shadow. Hale's letter reaches the district attorney at dawn. The Marigold becomes a landmark instead of a demolition notice; its projectionist stays at his post, and every October the last frame is shown again.",
	},
	"seal": {
		"title": "KEEP IT IN THE CAN",
		"sub": "Evelyn locks the reel in the cabinet beneath the stage and shakes Preston Hale's hand.",
		"body": "The Marigold reopens on Monday with its debts cleared. The reopening bill is Friday's picture, a cheerful one, and the crowd never asks what happened to the missing reel. But Evelyn keeps the can in her office and the letter in her desk. Occasionally, when the last show ends, the projector in the locked booth turns once by itself, as if someone has promised to come back when the time is right.",
	},
}


const CHAPTERS := [
	{
		"num": "I", "title": "The Grand Foyer", "room": "Bellwether Bay · 11:50 p.m.",
		"tint": Color(0.56, 0.38, 0.30), "accent": Color(0.96, 0.78, 0.48),
		"intro": [
			["narrator", "October 1929. The Marigold Picture House has been dark for eight years, and Evelyn Marlow has come back to close it for good."],
			["evelyn", "One last walk through the foyer, then the keys go back to the bank on Monday."],
			["victor", "Miss Marlow? I told the bank I'd lock up. I was the projectionist here. Victor Lane."],
			["evelyn", "The projector is running, Mr. Lane. I can hear the reel turning through the wall."],
		],
		"choice": {
			"prompt": "In the box office lies a ticket for Row H, seat 7, never torn — signed 'V.A.' Victor asks whether to climb up to the booth or telephone Preston Hale, who owns the mortgage.",
			"left": {"label": "FOLLOW THE OLD TICKET", "desc": "Climb to the projection booth and see who started the projector."},
			"right": {"label": "CALL MR HALE FIRST", "desc": "Tell the producer his theatre is not as empty as he said."},
		},
		"outro": {
			"open": [
				["victor", "Then we follow it. Booth first. The door's been sealed since the night she vanished."],
				["evelyn", "Someone opened it tonight. The warm reel is still turning."],
				["narrator", "Above the foyer, a thin strip of film curls from the balcony like a question mark."],
			],
			"seal": [
				["victor", "Mr. Hale said no one was to enter the booth until the roof fell in."],
				["evelyn", "The roof can wait. I want to know who paid for a seat that was never torn."],
				["narrator", "The telephone goes unanswered. In the foyer, the lights dim to the color of old silver."],
			],
		},
	},
	{
		"num": "II", "title": "The Projection Booth", "room": "Two projectors · One warm reel",
		"tint": Color(0.24, 0.42, 0.40), "accent": Color(0.62, 0.86, 0.84),
		"intro": [
			["narrator", "The booth smells of oil and burnt dust. One projector is cold. The other is running with no film in its gate."],
			["evelyn", "The reel turns, but the shutter is empty. Where is the picture coming from?"],
			["victor", "There were two reels of The Silver Reel. Reel one played for the gala. Reel two never left this room."],
			["evelyn", "Then find me the can it was kept in. The label says 'The Silver Reel — Final'."],
		],
		"choice": {
			"prompt": "The final reel is spliced to an extra opening: Vivienne in the booth at 11:52 p.m., smiling at someone off-camera. Behind her is Preston Hale's shadow. Victor says if the reel is shown, the Marigold is finished.",
			"left": {"label": "THREAD IT ON THE SPOOL", "desc": "Let the lost reel run and see what Vivienne wanted shown."},
			"right": {"label": "PUT IT BACK IN THE CAN", "desc": "Lock the reel away until you know who it protects."},
		},
		"outro": {
			"open": [
				["victor", "It's her. That's the final reel. I thought I'd dreamed the whole night."],
				["evelyn", "She's not afraid of the man in the shadow. She's laughing at him."],
				["victor", "Because she knew what he was going to do with this picture."],
			],
			"seal": [
				["evelyn", "The splice is broken. If I force it, the whole reel could burn."],
				["victor", "Then we do this her way. Frame by frame, from the room she left behind."],
				["narrator", "The projector clicks once, like a door closing softly."],
			],
		},
	},
	{
		"num": "III", "title": "Vivienne's Dressing Room", "room": "The star's room · A mirror turned to the wall",
		"tint": Color(0.42, 0.32, 0.46), "accent": Color(0.84, 0.72, 0.96),
		"intro": [
			["narrator", "The dressing room has been kept as if its owner might return before the curtain."],
			["evelyn", "Powder, cold cream, a silver shoe. Everything is in its place except her."],
			["victor", "Mr. Hale ordered us not to touch a pin. I used to dust in here once a month. I thought she'd come back."],
			["evelyn", "Look at the mirror. Somebody wrote on the glass from the other side."],
		],
		"choice": {
			"prompt": "Behind the mirror: a contract binding Vivienne to five pictures or every cent her sister earned in wardrobe — and a note, 'If the reel vanishes, so do I.' The crew will gather at the callboard before dawn.",
			"left": {"label": "PIN THE CONTRACT TO THE CALLBOARD", "desc": "Let the whole company read what Vivienne was bound to."},
			"right": {"label": "FOLD IT INTO YOUR POCKET", "desc": "Keep the contract safe until you know who is on Hale's payroll."},
		},
		"outro": {
			"open": [
				["victor", "Five pictures or her sister's wages. That's why she wanted the last reel shown before the contract ran out."],
				["evelyn", "She wasn't running from the picture. She was running from him."],
				["narrator", "A strip of light crosses the mirror and settles on a lipstick mark shaped like a question."],
			],
			"seal": [
				["evelyn", "This stays with me. If Hale knows I have it, he'll call in the mortgage tomorrow."],
				["victor", "And if he doesn't know, he'll wonder why you're asking."],
				["evelyn", "Good. Let him wonder."],
			],
		},
	},
	{
		"num": "IV", "title": "The Oriel Balcony", "room": "Row H · Seat 7",
		"tint": Color(0.48, 0.24, 0.26), "accent": Color(0.96, 0.66, 0.54),
		"intro": [
			["narrator", "On the balcony, eight years of dust are interrupted by a single clean path down Row H."],
			["evelyn", "Seat 7. The ticket in the box office was never torn. Somebody sat here and left by the aisle."],
			["victor", "She used to watch her own openings from Row H. Not with the guests. Alone."],
			["evelyn", "Then someone joined her — a programme with every line of dialogue marked in pencil."],
		],
		"choice": {
			"prompt": "Inside the programme: a second ticket for seat 8 stamped 'final reel — unscreened', and a note in Vivienne's hand: 'When the picture stops, the real show begins.' Across the balcony a curtain moves with no wind.",
			"left": {"label": "OPEN THE CURTAIN", "desc": "See who has been waiting on the balcony all these years."},
			"right": {"label": "TAKE THE SIDE AISLE", "desc": "Slip out quietly and follow the light behind the screen."},
		},
		"outro": {
			"open": [
				["evelyn", "Seat 8 was yours, Victor. You were sitting beside her that night."],
				["victor", "She asked me to keep the projector running until the last frame. I did. I never knew why."],
				["evelyn", "Because the last frame was a door. And she went through it."],
			],
			"seal": [
				["evelyn", "It's only an old programme and a cold seat. I've seen enough."],
				["victor", "You've seen enough, or you've seen him? Preston Hale is standing in the exit."],
				["evelyn", "Then we leave by the other aisle."],
			],
		},
	},
	{
		"num": "V", "title": "The Scene Dock", "room": "Flat props stacked to the ceiling",
		"tint": Color(0.26, 0.30, 0.22), "accent": Color(0.76, 0.84, 0.56),
		"intro": [
			["narrator", "The scene dock is a forest of painted flats: a ballroom, a railway station, a moonlit garden — every place the Marigold ever pretended to be."],
			["evelyn", "These are all sets from Vivienne's films. Somebody piled them against the stage door."],
			["victor", "I built those flats for eight years. That one on top isn't from any picture I know."],
			["evelyn", "Because it's a door built behind the screen. There's a passage cut straight through the brick."],
		],
		"choice": {
			"prompt": "In the hidden room: a chair, a lamp, a typewriter, and an open letter from Preston Hale to the district attorney admitting the contract was fraud. If published, the Marigold is saved and he is ruined; if kept, it can buy the theatre's debts quietly.",
			"left": {"label": "TAKE THE LETTER AND THE REEL", "desc": "Carry Hale's confession to the district attorney and put Vivienne's story on the record."},
			"right": {"label": "SEAL THE HIDDEN ROOM", "desc": "Leave the letter hanging over Hale's head without burning the Marigold down."},
		},
		"outro": {
			"open": [
				["evelyn", "A confession in his own hand, addressed to the district attorney. He offered her a way out if she stayed silent."],
				["victor", "He never knew whether she was alive. He only knew she was gone."],
				["evelyn", "And he built this room so nobody could prove it."],
			],
			"seal": [
				["evelyn", "Let him wonder whether I took it. A held letter is worth more than one filed."],
				["victor", "You sound like her."],
				["evelyn", "I learned it from her handwriting."],
			],
		},
	},
	{
		"num": "VI", "title": "The Silver Screen", "room": "Behind the screen · The final reel",
		"tint": Color(0.22, 0.26, 0.48), "accent": Color(0.82, 0.88, 1.0),
		"intro": [
			["narrator", "The stage is dark except for a single beam from the booth. On the back of the silver screen, someone has cut a hundred tiny doors of light."],
			["evelyn", "She was behind the screen the whole time? These aren't tears. They're windows."],
			["victor", "She promised she'd come back when the last reel got its premiere."],
			["preston", "A charming piece of theatre, Miss Marlow. The real question is who owns the reel — and who owns the mortgage."],
		],
		"choice": {
			"prompt": "Preston Hale holds out his hand for the final reel. Show it to Bellwether Bay and send the confession to the district attorney, or keep it in the can and settle the Marigold's debts quietly.",
			"left": {"label": "SHOW THE FINAL REEL", "desc": "Let the lost reel play for Bellwether Bay and hand the letter to the district attorney."},
			"right": {"label": "KEEP IT IN THE CAN", "desc": "Take Hale's terms, save the theatre, and let the reel stay hidden."},
		},
		"outro": {
			"open": [
				["evelyn", "The Marigold belongs to the people who were in its seats. That includes the one who never got to leave."],
				["preston", "You'll regret this before morning."],
				["victor", "Projector's waiting. Let's give them their last show."],
			],
			"seal": [
				["preston", "A sensible decision. The theatre keeps its lights."],
				["evelyn", "The theatre keeps its lights. The reel keeps its silence."],
				["narrator", "The cabinet locks. The audience applauds, and that is answer enough."],
			],
		},
	},
]


const SCENES := [
	{"seed": 1, "name": "The Unlit Marquee", "line": ["evelyn", "The bulbs over the entrance are dark. The door to the booth is open for the first time in eight years."]},
	{"seed": 2, "name": "The Box Office Window", "line": ["evelyn", "A torn ticket lies in a tray marked 'Opening Night'. Row H, seat 7, signed with two initials."]},
	{"seed": 3, "name": "The Candy Counter", "line": ["victor", "The old jars are sealed with dust. Look carefully: dust is the only thing that has moved in here."]},
	{"seed": 4, "name": "The Grand Staircase", "line": ["evelyn", "Every step up to the balcony has been swept clean. Somebody still climbs at night."]},
	{"seed": 5, "name": "The Rewind Bench", "line": ["narrator", "A thousand feet of film lies in curls, waiting for a hand that still remembers the way."]},
	{"seed": 6, "name": "The Carbon Arc Lamp", "line": ["victor", "Mind the lamp. It's hotter than it looks; everything in this booth is."]},
	{"seed": 7, "name": "The Film Cabinet", "line": ["evelyn", "Three shelves of cans. The second shelf has a gap the width of one final reel."]},
	{"seed": 8, "name": "The Booth Window", "line": ["narrator", "Through the small window the empty seats wait like an audience that never went home."]},
	{"seed": 9, "name": "The Vanity Mirror", "line": ["victor", "The bulbs around the mirror still work. Somebody kept paying the electric bill for this room."]},
	{"seed": 10, "name": "The Wardrobe Rail", "line": ["evelyn", "A row of silver gowns. One hanger is empty, and a cloak has been left in its place."]},
	{"seed": 11, "name": "The Writing Desk", "line": ["evelyn", "Her letters are tied in ribbon. The top one is dated the afternoon of the premiere."]},
	{"seed": 12, "name": "The Folding Screen", "line": ["narrator", "A dressing screen painted with silver roses. Its hinges are brighter than the rest."]},
	{"seed": 13, "name": "Row H", "line": ["evelyn", "Eight seats along the rail. Every one is empty, but only one has a clean cushion."]},
	{"seed": 14, "name": "The Balcony Rail", "line": ["victor", "You can see the whole auditorium from here. She used to stand here before the lights went down."]},
	{"seed": 15, "name": "The Curtained Box", "line": ["narrator", "A private box at the end of the row. The velvet is drawn shut, and the air behind it moves."]},
	{"seed": 16, "name": "The Programme Stand", "line": ["evelyn", "A stack of opening-night programmes, still crisp. One has been folded into a narrow square."]},
	{"seed": 17, "name": "The Painted Flats", "line": ["victor", "A palace, a station, a garden. All flat as paper and twice as stubborn."]},
	{"seed": 18, "name": "The Prop Table", "line": ["evelyn", "A brass key, a length of rope, a silver rose. Everything here is waiting for its scene."]},
	{"seed": 19, "name": "The Costume Trunk", "line": ["narrator", "A trunk stencilled 'The Silver Reel'. The lid has been opened and closed very many times."]},
	{"seed": 20, "name": "The False Door", "line": ["evelyn", "Behind the stage flat there is a seam of newer brick, hidden by a painted doorway."]},
	{"seed": 21, "name": "The Apron Stage", "line": ["victor", "The boards in front of the screen are warm. Someone has been standing here for a long time."]},
	{"seed": 22, "name": "Behind the Screen", "line": ["evelyn", "The silver screen is full of tiny cuts. Light falls through them like stars in a bottle."]},
	{"seed": 23, "name": "The Prompt Corner", "line": ["narrator", "A little chair, a lamp, and a stool where the stage manager once kept the cue book."]},
	{"seed": 24, "name": "The Last Frame", "line": ["evelyn", "The last frame is loaded. One room left to search, and then the Marigold decides what it will become."]},
]


static func chapter(i: int) -> Dictionary:
	return CHAPTERS[clampi(i, 0, CHAPTERS.size() - 1)]


static func scene(chapter_index: int, level_index: int) -> Dictionary:
	var idx := clampi(chapter_index, 0, 5) * LEVELS_PER_CHAPTER + clampi(level_index, 0, LEVELS_PER_CHAPTER - 1)
	return SCENES[clampi(idx, 0, SCENES.size() - 1)]


static func scene_global_index(chapter_index: int, level_index: int) -> int:
	return clampi(chapter_index, 0, 5) * LEVELS_PER_CHAPTER + clampi(level_index, 0, LEVELS_PER_CHAPTER - 1)