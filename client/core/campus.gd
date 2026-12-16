extends RefCounted
## Static campus directory. A street lists its doors in order from west to east.
## The first street faces the old district plaza. Longer shopping walks loop back.
const TRAM := ["tram_academy","tram_male_dorms","tram_battle","tram_medical",
	"tram_airport","tram_entertainment","tram_shopping","tram_female_dorms"]
const DOORS := [2,5,8,11,14]
const SOUTH := Vector2i(8,10)
const WEST := Vector2i(0,6)
const EAST := Vector2i(16,6)
const BEDROOM := Vector2i(12,4)
const STREET_FURNITURE := [Vector2i(1,8),Vector2i(4,8),Vector2i(6,8),Vector2i(12,8),Vector2i(15,8)]
const STREETS := {
	"academy":["scholars_walk","spire_walk","clubs_walk"],
	"park":["lotus_walk","orchard_walk"],
	"male_dorms":["west_halls","west_annex"],
	"female_dorms":["east_halls","east_annex"],
	"battle":["stadium_walk","arena_walk"],
	"medical":["centre_walk","care_walk"],
	"shopping":["market_walk","fashion_walk","craft_walk","training_walk","book_walk","food_walk"],
	"entertainment":["neon_walk","festival_walk","arts_walk"],
	"research":["astral_walk","museum_walk"],
	"administration":["civic_walk","staff_walk"],
	"airport":["terminal_walk","dock_walk"],
}
# Each row gives a stable ID, display name, interior, service, staff greeting and optional house.
const FRONTAGES := {
	"scholars_walk":["Scholars’ Walk","Find lessons by the library. Enrol at the middle door. The tram is on the right.",[
		["library","Meridian Library","library","study","Start with the field notes in the atlas by the window."],
		["lecture","North Lecture Hall","classroom","class","Bring each new gym badge here to review its lesson."],
		["registrar","Enrolment Office","office","identity","The registrar keeps a seat open for late arrivals."],
		["science","Habitat Classroom","classroom","study","Today’s specimens came from the two trails north of the labs."],
		["tram_academy","Grand Stair Tram","terminal","tram","The tram runs past both residence courts."],
	]],
	"spire_walk":["Spire Cloister","Look for the House Cup in the middle gallery. The dining hall is next door.",[
		["archives","Clocktower Archive","library","study","The oldest yearbooks record the building of the airship docks."],
		["exam","Exam Theatre","classroom","class","A fresh lesson sheet is waiting at each desk."],
		["cup_gallery","House Cup Gallery","office","identity","Four ribbons spiral around the silver cup."],
		["dining","Great Dining Hall","cafe","rest","The dining hall keeps a hot pot ready after evening practice."],
		["council","Student Council","office","identity","House delegates sign the roll at the long table."],
	]],
	"clubs_walk":["Founders’ Cloister","The debating chamber divides four shared clubhouses. Any student can spar here.",[
		["club_victini","Victini Clubhouse","clubhouse","spar","A trophy case records every friendly match since the first House Cup.","victini"],
		["club_darkrai","Darkrai Clubhouse","clubhouse","spar","The club studies its opponents in a panelled reading room.","darkrai"],
		["common_library","Debating Chamber","classroom","study","Two lecterns face the floor for an open debate on type matchups."],
		["club_celebi","Celebi Clubhouse","clubhouse","spar","Seedlings line the windows above the practice mats.","celebi"],
		["club_hoopa","Hoopa Clubhouse","clubhouse","spar","An arcade scoreboard doubles as a friendly challenge board.","hoopa"],
	]],
	"lotus_walk":["Lotus Promenade","Visit the hide for a field quiz. The bandstand hosts friendly battles.",[
		["lotus_cafe","Lotus Tea Pavilion","cafe","rest","The tea here smells of fresh mint from the lakeside beds."],
		["wildlife","Lake Hide","lab","study","A field journal shows which habitats to check after rain."],
		["gazebo","Festival Bandstand","leisure","spar","Students pair up to practise in time with the drums."],
		["treehouse","Canopy Classroom","classroom","study","Study tall grass before visiting the regional trails."],
		["picnic","Picnic Basket","shop","shop","Press a picnic flower for the wall of your room."],
	]],
	"orchard_walk":["Orchard Terrace","The theatre hosts practice matches. Rest at Cloud Cone before the next one.",[
		["glasshouse","Palm Conservatory","lab","study","A gardener logs how quickly Berries ripen under glass."],
		["icecream","Cloud Cone","cafe","rest","The house speciality is a twist of two Berry flavours."],
		["amphitheatre","Open Air Theatre","leisure","spar","Meet a practice partner under the four stage lanterns."],
		["bouquet","Petal Post","shop","shop","The florist dries small bouquets for student bedrooms."],
		["gardener","Ranger Lodge","office","study","Rangers compare tracks from both sides of the park."],
	]],
	"west_halls":["West Hall Gallery","The tram divides the west halls. Go east for the laundry and team terminal.",[
		["male_victini","West Victini Hall","hall","rest","A relay baton rests above the honours board.","victini"],
		["male_darkrai","West Darkrai Hall","hall","rest","A lamp burns over the chessboard in the window.","darkrai"],
		["tram_male_dorms","West Court Tram","terminal","tram","The nearest ride to morning classes leaves from this stop."],
		["male_celebi","West Celebi Hall","hall","rest","A row of herbs grows beside the communal kettle.","celebi"],
		["male_hoopa","West Hoopa Hall","hall","rest","Students have turned a battered sofa into a reading nook.","hoopa"],
	]],
	"west_annex":["West Service Wing","Find the laundry in the middle and the team terminal to its right.",[
		["west_bath","Cedar Bathhouse","dorm","rest","Leave muddy walking shoes by the cedar screen."],
		["west_kitchen","Sunset Kitchen","dorm","rest","A pan of rice is warming for returning trainers."],
		["west_laundry","West Laundry","dorm","wardrobe","Clean caps are stacked beside their matching uniforms."],
		["west_partners","Companion Loft","dorm","pc","Use the loft terminal to organise your partners."],
		["west_study","West Study Lounge","library","study","A tutor has pinned up notes on capture technique."],
	]],
	"east_halls":["East Hall Gallery","The tram divides the east halls. Go east for the laundry and team terminal.",[
		["female_victini","East Victini Hall","hall","rest","A crimson pennant hangs above a shelf of team photographs.","victini"],
		["female_darkrai","East Darkrai Hall","hall","rest","Riddle books fill the shelves around a low card table.","darkrai"],
		["tram_female_dorms","East Court Tram","terminal","tram","Catch the tram here for the lecture halls or the market."],
		["female_celebi","East Celebi Hall","hall","rest","White flowers grow around the reading chairs.","celebi"],
		["female_hoopa","East Hoopa Hall","hall","rest","A painted sign points to a cushion fort behind the sofa.","hoopa"],
	]],
	"east_annex":["East Service Wing","The team terminal is between the laundry and the study lounge.",[
		["east_bath","Iris Bathhouse","dorm","rest","The air carries a hint of iris oil from the baths."],
		["east_kitchen","Sunrise Kitchen","dorm","rest","There is enough breakfast for the early training group."],
		["east_laundry","East Laundry","dorm","wardrobe","The last load of travelling clothes has just dried."],
		["east_partners","Companion Nest","dorm","pc","The nest has a quiet corner for sorting your team."],
		["east_study","East Study Lounge","library","study","An open notebook covers type advantages."],
	]],
	"stadium_walk":["Stadium Approach","Dyanari trains in the central ring. The Battle Club next door offers rental matches.",[
		["tactics","Tactics Laboratory","lab","study","Rehearse your plan for a gym rematch."],
		["battle_club","Academy Battle Club","battle","spar","First-time challengers can take a practice match here."],
		["stadium","Celestial Main Ring","battle","battle","Dyanari’s practical takes place under the stadium lights."],
		["simulator","Rental Simulator","battle","spar","A practice opponent is ready beside the training console."],
		["tram_battle","Stadium Tram","terminal","tram","The tram can take you straight to the medical district."],
	]],
	"arena_walk":["Arena Row","Four house courts surround the dojo. Pick any court for a friendly match.",[
		["victini_arena","Flame Court","battle","spar","The crimson court rewards a bold opening.","victini"],
		["darkrai_arena","Midnight Arena","battle","spar","The lights dim as two challengers take their marks.","darkrai"],
		["tutor","Move Tutor Dojo","classroom","study","The tutor demonstrates how type and timing change a battle."],
		["celebi_arena","Grove Court","battle","spar","The tree-lined floor leaves room to train together.","celebi"],
		["hoopa_arena","Ring Arena","battle","spar","The training hoops are arranged in an unexpected order.","hoopa"],
	]],
	"centre_walk":["Recovery Square","The Centre is in the middle. Visit the terminal beside it to change your team.",[
		["rescue","Rescue Station","clinic","heal","A rescue team keeps spare medical supplies beside the door."],
		["storage","Partner Terminal","clinic","pc","Review your team and the partners waiting in storage."],
		["centre","Pokémon Centre","clinic","heal","A nurse is ready to restore your party’s HP and PP."],
		["nursery","Meadow Nursery","clinic","heal","The nursery has a warm bed for every tired partner."],
		["tram_medical","Hospital Tram","terminal","tram","The platform has level access to the Centre."],
	]],
	"care_walk":["Care Garden","Head for the hospital for treatment or try the quiz in the clinical lab.",[
		["shelter","Haven Shelter","clinic","rest","Rest with your partners in the shelter garden."],
		["rehab","Rehabilitation Ward","clinic","heal","Walking frames and a paddling pool fill the therapy room."],
		["hospital","Aetheris Hospital","clinic","heal","The duty team is ready to treat injured partners."],
		["spa","Warm Spring Spa","clinic","rest","Soothe tired feet in the mineral spring."],
		["medical_lab","Clinical Laboratory","lab","study","The lab assistant has set out notes on recovery after battle."],
	]],
	"market_walk":["Market Arcade","Get Poké Balls beside the department store. The middle shop sells the Storm coat.",[
		["department","Northstar Department Store","shop","shop","Look for campus keepsakes on the ground floor."],
		["ball_shop","Orbit Poké Balls","shop","balls","Keep spare Poké Balls for a walk in tall grass."],
		["outfitter","Storm Outfitters","shop","coat","The window display pairs a waterproof coat with a matching hood."],
		["uniforms","Academy Tailor","shop","wardrobe","Try on your uniform and its matching cap."],
		["tram_shopping","Market Tram","terminal","tram","The tram stop is beside the department store."],
	]],
	"fashion_walk":["Ribbon Lane","Try on a different outfit at the salon or find a souvenir at the exchange.",[
		["ribbons","Velvet Ribbon","shop","shop","Framed contest ribbons are arranged by colour."],
		["salon","Comet Salon","shop","wardrobe","Use the tall mirror to check your outfit."],
		["caps","Hat Trick","shop","wardrobe","Every hat here has a matching outfit."],
		["imports","Far Shores Imports","shop","shop","A selection of keepsakes has arrived from the docks."],
		["vintage","Second Spin","shop","shop","Students exchange old concert posters at this counter."],
	]],
	"craft_walk":["Artisans’ Row","Browse the five craft shops for a new bedroom theme.",[
		["furnishings","Nest Furnishings","shop","shop","A small wall hanging can make a bedroom feel like home."],
		["frames","Maple Frames","shop","shop","The framer mounts tiny prints on warm maple boards."],
		["pottery","Blue Kiln","shop","shop","Cloud patterns cover the latest batch of decorative tiles."],
		["papercraft","Folding Wing","shop","shop","A flock of paper birds circles the display rail."],
		["lamps","Lantern Loft","shop","shop","The lantern maker draws each festival design by hand."],
	]],
	"training_walk":["Trainer Exchange","The two left shops sell Poké Balls. Study moves at Technique Records on the right.",[
		["equipment","Trail Supply","shop","balls","Stock up before the next field trip."],
		["apricorns","Apricorn Workshop","shop","balls","A shelf of hand-painted shells sits above the Ball counter."],
		["evolution","Moonstone Exchange","shop","shop","A cabinet holds polished stone samples for collectors."],
		["training_shop","Victory Sports","shop","shop","The home team’s colours decorate the training pennants."],
		["tm_shop","Technique Records","shop","study","The clerk keeps notes on the moves recorded on each disc."],
	]],
	"book_walk":["Inkstone Arcade","Browse the bookshop for a field quiz or choose a print for your room.",[
		["bookshop","Paper Tower Books","shop","study","The field guide shelf is open for browsing."],
		["gear_shop","Pokégear Studio","shop","shop","The designer also prints her screen designs for bedroom walls."],
		["camera","Silver Lens","shop","shop","A photographer displays prints of the city at sunrise."],
		["maps","Compass Maps","shop","shop","The cartographer has drawn the whole island from above."],
		["pens","Quill & Ink","shop","shop","A student calligrapher signs each print."],
	]],
	"food_walk":["Berry Court","Take a break with your team. Each restaurant welcomes tired partners.",[
		["berry_shop","Oran Orchard","cafe","rest","Try the orchard’s fresh Berry juice."],
		["noodles","Gale Noodles","cafe","rest","A steaming bowl is waiting by the open kitchen."],
		["bakery","Morning Crust","cafe","rest","The baker is slicing a warm loaf."],
		["sushi","Tide Bento","cafe","rest","The lunch boxes come wrapped in blue cloth."],
		["patisserie","Four Stars Patisserie","cafe","rest","Each house has its own cake in the glass case."],
	]],
	"neon_walk":["Neon Parade","Try a rental match at the arcade or bowling alley. The tram is on the right.",[
		["arcade","Meteor Arcade","leisure","spar","Take a friendly challenge beside the high score board."],
		["cinema","Luna Cinema","leisure","rest","Settle into a seat for the student film programme."],
		["karaoke","Echo Karaoke","leisure","rest","The microphones are ready for a house singalong."],
		["bowling","Skylane Bowling","leisure","spar","The team on the next lane is keen to practise."],
		["tram_entertainment","Theatre Tram","terminal","tram","The platform is open after the last performance."],
	]],
	"festival_walk":["Festival Lane","Change your stage outfit at Encore. Copper Token hosts friendly matches.",[
		["corner","Copper Token Corner","leisure","spar","The club keeps a friendly scoreboard for practice battles."],
		["milk_bar","Crescent Milk Bar","cafe","rest","A pair of chilled glasses waits on the counter."],
		["dance","Aurora Dance Hall","leisure","rest","The dance floor glows beneath a curtain of lights."],
		["costumes","Encore Costumes","shop","wardrobe","Check your stage outfit under the footlights."],
		["music_shop","Vinyl Cloud","shop","shop","Album sleeve prints line the walls behind the counter."],
	]],
	"arts_walk":["Broadcast Square","Take a quiz at the radio station or face a practice opponent at the theatre.",[
		["radio","Student Radio","office","study","A student producer is recording a trainer advice segment."],
		["news","The Aetheris Post","office","study","Reporters are checking a story about the local gyms."],
		["contest","Contest Theatre","leisure","spar","Join a practice match on the contest stage."],
		["concert","Sky Concert Hall","leisure","rest","A string quartet is rehearsing an old island tune."],
		["art_studio","Starprint Studio","shop","shop","The latest class has printed a set of festival souvenirs."],
	]],
	"astral_walk":["Astral Heights","Visit the observatory in the middle or the weather station at the west end.",[
		["weather","Weather Station","lab","study","Check the forecaster’s field notes before leaving the island."],
		["planets","Dome Planetarium","lab","study","The star chart marks the island’s position at midnight."],
		["observatory","Zenith Observatory","lab","study","The telescope points towards a faint cluster of stars."],
		["workshop","Engineering Workshop","lab","study","A scale model shows how the tram climbs the hill."],
		["reserve","Habitat Reserve","lab","study","The field team has returned with two sets of trail notes."],
	]],
	"museum_walk":["Museum Crescent","Start with the museum on the left and explore the research galleries.",[
		["museum","Archaeology Museum","library","study","The gallery includes sketches of pillars from the Alph Outskirts."],
		["fossils","Fossil Gallery","lab","study","Study the footprints preserved in the limestone display."],
		["botany","Botanic Institute","lab","study","The collector has labelled every meadow grass by habitat."],
		["breeding","Breeding Institute","lab","study","A carer shows visitors the latest nursery observations."],
		["genetics","Heredity Laboratory","lab","study","A wall chart traces family traits across three generations."],
	]],
	"civic_walk":["Civic Steps","The City Registry is in the middle. The Post Office sells souvenirs.",[
		["security","Campus Watch","office","identity","The officer checks student records before issuing pass cards."],
		["discipline","Hearing Chamber","office","identity","The registrar has left the student roll on the bench."],
		["registry","City Registry","office","identity","Review your enrolment with the civic clerk."],
		["bank","Student Bank","office","identity","The clerk can check the details on your student card."],
		["post","Island Post Office","shop","shop","Commemorative postmarks show the first airship landing."],
	]],
	"staff_walk":["Faculty Gardens","Use the Transport Office for connections to the other districts.",[
		["staff","Faculty Lodge","office","rest","Visiting lecturers have left tea in the lounge."],
		["guidance","Careers Bureau","office","identity","A counsellor can help you review your course choices."],
		["transit","Transport Office","terminal","tram","Check the city directory for local connections."],
		["record_office","Public Records","library","study","City records include the earliest field surveys."],
		["alumni","Alumni Lounge","office","rest","A group of former captains is sharing stories from training."],
	]],
	"terminal_walk":["Terminal Concourse","Professor flights leave from Celestial Park. Visit the central desk for directions.",[
		["arrivals","Arrivals Lounge","terminal","rest","A rest area overlooks the baggage carousel."],
		["customs","Customs Office","terminal","identity","Keep your student card handy for inspection."],
		["departures","Departure Hall","terminal","tram","Use the city directory to reach Celestial Park for professor flights."],
		["baggage","Baggage Desk","terminal","pc","The desk has a partner terminal for travelling students."],
		["tram_airport","Airport Tram","terminal","tram","The island tram links the terminal with the academy."],
	]],
	"dock_walk":["Airship Quay","The cargo depot has a team terminal. Flight crews can heal partners at the roost.",[
		["hangar","Glider Hangar","terminal","study","An engineer explains how the wing responds to changes in weather."],
		["cargo","Cargo Depot","terminal","pc","A spare team terminal sits beside the cargo scales."],
		["tower","Control Tower","terminal","study","The duty officer keeps a record of wind and visibility."],
		["airship","Airship Dock","terminal","rest","Watch the mooring crews from a sheltered seat."],
		["roost","Flight Platform","terminal","heal","Flight crews treat tired partners beside the landing circle."],
	]],
}

static var _places := {}
static var _gates := {}

static func _static_init() -> void:
	for district in STREETS:
		var streets: Array = STREETS[district]
		# Keep existing north exits and the park's garden stair clear.
		var offset := 5 if district in ["battle","shopping","medical","entertainment","airport","park"] else 8
		_link(district,Vector2i(offset,0),"north",streets[0],SOUTH,"south")
		for i in streets.size():
			var street: String = streets[i]
			var frontage: Array = FRONTAGES[street]
			_record(district,[street,frontage[0],"street","",frontage[1]])
			if i+1 < streets.size() or streets.size() > 2:
				_link(street,EAST,"east",streets[(i+1)%streets.size()],WEST,"west")
			for j in DOORS.size():
				var row: Array = frontage[2][j]
				_record(district,row)
				_link(street,Vector2i(DOORS[j],4),"door",row[0],SOUTH,"south")
	_record("male_dorms",["male_room","West Dorm Room","bedroom","rest","Private bedroom for a resident of the west court."])
	_record("female_dorms",["female_room","East Dorm Room","bedroom","rest","Private bedroom for a resident of the east court."])
	_link("male_dorms",BEDROOM,"door","male_room",SOUTH,"south")
	_link("female_dorms",BEDROOM,"door","female_room",SOUTH,"south")

static func _record(district: String, row: Array) -> void:
	var gender := ""
	if district in ["male_dorms","female_dorms"]:
		gender = "Male" if district == "male_dorms" else "Female"
	var commercial: bool = row[2] == "shop" or (row[2] == "cafe" and district != "academy") or (
		row[2] == "leisure" and district == "entertainment")
	assert(not _places.has(row[0]))
	_places[row[0]] = {
		"name":row[1],"district":district,"kind":row[2],"service":row[3],"text":row[4],
		"house":row[5] if row.size() > 5 else "","gender":gender,"private":row[2] == "bedroom",
		"commercial":commercial
	}

static func _link(a: String, at_a: Vector2i, from_a: String, b: String, at_b: Vector2i, from_b: String) -> void:
	if not _gates.has(a):
		_gates[a] = {}
	if not _gates.has(b):
		_gates[b] = {}
	assert(not _gates[a].has(at_a) and not _gates[b].has(at_b))
	_gates[a][at_a] = {"name":b,"port":from_a,"arrival":at_b,"campus":true}
	_gates[b][at_b] = {"name":a,"port":from_b,"arrival":at_a,"campus":true}

static func names(base: Dictionary) -> Dictionary:
	var result := base.duplicate()
	for id in _places:
		assert(not result.has(id))
		result[id] = _places[id].name
	return result

static func info(place: String) -> Dictionary:
	return _places.get(place,{})

static func gates(place: String) -> Dictionary:
	return _gates.get(place,{})

static func street_walkable(place: String, p: Vector2i) -> bool:
	if p.x < 1 or p.x > 15 or p.y > 9:
		return gates(place).has(p)
	return p.y >= 4 and p not in STREET_FURNITURE
