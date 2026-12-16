extends RefCounted
## Top-left cell, footprint, drawing key and optional interaction.
## Characters and furniture share one map for rendering and collision.
const Campus = preload("res://core/campus.gd")
const DOOR := Vector2i(8,10)
const ROOM := [
	[2,2,2,3,"bed","bed"], [5,2,3,1,"desk","desk"], [6,3,1,1,"chair","desk"],
	[10,2,1,1,"plant"], [12,2,2,1,"wardrobe","wardrobe"], [14,2,1,1,"books"],
	[12,6,1,1,"friend","dorm_mate"], [2,8,1,1,"plant"], [3,8,3,1,"sofa"], [13,8,2,1,"trunk"]]
const LOUNGE := [
	[2,2,2,1,"books"], [4,2,1,1,"plant"], [12,2,2,1,"books"], [14,2,1,1,"plant"],
	[3,5,3,1,"sofa"], [3,7,2,1,"table"], [11,6,3,1,"sofa"], [11,8,2,1,"table"],
	[5,7,1,1,"friend","visitor"]]
const LESSON := [
	[2,2,1,1,"plant"], [13,2,2,1,"books"],
	[3,5,3,1,"desk"], [11,5,3,1,"desk"], [3,8,3,1,"desk"], [11,8,3,1,"desk"],
	[4,6,1,1,"chair"], [12,6,1,1,"friend","visitor"], [4,9,1,1,"chair"], [12,9,1,1,"chair"]]
const WARD := [
	[2,2,2,3,"bed"], [13,2,2,3,"bed"], [4,2,1,1,"plant"], [12,2,1,1,"pc"],
	[2,8,3,1,"sofa"], [12,8,3,1,"sofa"], [13,7,1,1,"friend","visitor"]]
const RING := [
	[2,2,2,1,"score"], [13,2,2,1,"score"],
	[2,5,1,1,"post"], [14,5,1,1,"post"], [2,8,1,1,"post"], [14,8,1,1,"post"],
	[3,6,1,1,"friend","visitor"]]
const STUDY := [
	[2,2,3,1,"books"], [12,2,3,1,"books"], [2,5,3,1,"books"], [12,5,3,1,"books"],
	[3,8,3,1,"desk"], [11,8,3,1,"desk"], [12,9,1,1,"friend","visitor"]]
const MARKET := [
	[2,2,3,1,"goods"], [12,2,3,1,"goods"], [2,5,3,1,"goods"], [12,5,3,1,"goods"],
	[2,8,1,1,"plant"], [14,8,1,1,"plant"], [4,7,1,1,"friend","visitor"]]
const BISTRO := [
	[2,2,3,1,"goods"], [12,2,3,1,"goods"],
	[3,5,2,1,"table"], [3,8,2,1,"table"], [12,5,2,1,"table"], [12,8,2,1,"table"],
	[2,5,1,1,"chair"], [5,8,1,1,"chair"], [11,5,1,1,"friend","visitor"], [14,8,1,1,"chair"]]
const STUDIO := [
	[2,2,1,1,"pc"], [3,2,2,1,"books"], [12,2,2,1,"books"], [14,2,1,1,"pc"],
	[3,6,3,1,"desk"], [11,6,3,1,"desk"], [4,7,1,1,"friend","visitor"], [12,7,1,1,"chair"],
	[2,9,1,1,"plant"], [14,9,1,1,"plant"]]
const ARCADE := [
	[2,2,1,1,"pc"], [3,2,1,1,"pc"], [4,2,1,1,"pc"], [12,2,1,1,"pc"], [13,2,1,1,"pc"], [14,2,1,1,"pc"],
	[3,6,2,1,"table"], [5,6,1,1,"friend","visitor"], [12,6,3,1,"sofa"]]
const BATH := [
	[2,2,3,3,"pool"], [12,2,3,3,"pool"], [3,8,2,1,"wardrobe"], [12,8,2,1,"wardrobe"],
	[5,7,1,1,"friend","visitor"]]
const LAUNDRY := [
	[1,2,2,1,"washer"], [3,2,2,1,"washer"], [12,2,2,1,"washer"], [14,2,2,1,"washer"],
	[2,6,2,1,"wardrobe"], [13,6,2,1,"wardrobe"], [5,6,1,1,"friend","visitor"]]
const WAITING := [
	[2,2,2,1,"score"], [13,2,2,1,"score"], [3,5,3,1,"sofa"], [11,5,3,1,"sofa"],
	[3,8,3,1,"sofa"], [11,8,3,1,"sofa"], [5,7,1,1,"friend","visitor"]]

static func is_interior(place: String) -> bool:
	return Campus.info(place).get("kind","street") != "street"

static func layout(place: String) -> Array:
	var kind: String = Campus.info(place).get("kind","")
	if kind == "bedroom":
		return ROOM
	var pieces: Array
	match kind:
		"classroom": pieces = LESSON
		"clinic": pieces = WARD
		"shop": pieces = MARKET
		"cafe": pieces = BISTRO
		"lab","office": pieces = STUDIO
		"library": pieces = STUDY
		"battle": pieces = RING
		"terminal": pieces = WAITING
		"leisure": pieces = ARCADE
		"dorm":
			if place.ends_with("_laundry"):
				pieces = LAUNDRY
			elif place.ends_with("_bath"):
				pieces = BATH
			elif place.ends_with("_kitchen"):
				pieces = BISTRO
			else:
				pieces = ARCADE
		"hall","clubhouse": pieces = LOUNGE
		_: return []
	if kind in ["battle","clubhouse","hall"]:
		return pieces + [[8,3,1,1,"staff","staff"]]
	return pieces + [[8,2,1,1,"staff","staff"],[6,3,5,1,"counter","staff"]]

static func walkable(place: String, spot: Vector2i) -> bool:
	if spot == DOOR:
		return true
	if not Rect2i(1,2,15,8).has_point(spot):
		return false
	for f in layout(place):
		if Rect2i(f[0],f[1],f[2],f[3]).has_point(spot):
			return false
	return true

static func fixture(place: String, spot: Vector2i) -> String:
	for f in layout(place):
		if f.size() == 6 and Rect2i(f[0],f[1],f[2],f[3]).has_point(spot):
			return f[5]
	return ""

static func nearby(place: String, player: Vector2i) -> String:
	var nearest := ""
	var best := 3
	for f in layout(place):
		if f.size() != 6:
			continue
		var x := clampi(player.x,f[0],f[0]+f[2]-1)
		var y := clampi(player.y,f[1],f[1]+f[3]-1)
		var distance := player.distance_squared_to(Vector2i(x,y))
		if distance < best:
			nearest = f[5]
			best = distance
	return nearest
