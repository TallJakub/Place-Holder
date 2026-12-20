class_name OverworldData
# GENERATED from assets/fullmap.png (colour masks -> simplified outlines, map pixels).
# Plain Arrays of Vector2 (PackedVector2Array is not a valid const in GDScript);
# convert with PackedVector2Array(...) where a polygon is needed.

# Pond: swimmable (oxygen / gills / deep spot).
const POND := [Vector2(694, 403), Vector2(672, 417), Vector2(662, 433), Vector2(662, 443), Vector2(672, 458), Vector2(707, 462), Vector2(718, 453), Vector2(721, 439), Vector2(736, 433), Vector2(739, 425), Vector2(726, 411)]

# River: solid. Gaps = the bridge and the ford (y 545-612) - the only places to cross.
const RIVER := [
	[Vector2(615, 612), Vector2(592, 612), Vector2(569, 693), Vector2(542, 749), Vector2(592, 749), Vector2(590, 740), Vector2(611, 676)],
	[Vector2(999, 367), Vector2(927, 407), Vector2(863, 415), Vector2(842, 413), Vector2(823, 405), Vector2(821, 412), Vector2(853, 426), Vector2(887, 431), Vector2(962, 421), Vector2(999, 411)],
	[Vector2(679, 0), Vector2(589, 0), Vector2(612, 16), Vector2(622, 41), Vector2(622, 59), Vector2(603, 87), Vector2(599, 107), Vector2(606, 151), Vector2(620, 193), Vector2(619, 211), Vector2(610, 226), Vector2(601, 262), Vector2(611, 319), Vector2(606, 363), Vector2(596, 389), Vector2(571, 425), Vector2(558, 456), Vector2(561, 479), Vector2(583, 520), Vector2(589, 544), Vector2(603, 544), Vector2(584, 506), Vector2(590, 465), Vector2(620, 402), Vector2(638, 382), Vector2(647, 356), Vector2(660, 354), Vector2(708, 366), Vector2(746, 370), Vector2(769, 379), Vector2(797, 398), Vector2(802, 393), Vector2(757, 362), Vector2(681, 343), Vector2(647, 308), Vector2(633, 277), Vector2(635, 243), Vector2(646, 200), Vector2(641, 176), Vector2(644, 122), Vector2(682, 40)],
]

# Apple-tree trunk and roots (top-right) - solid.
const TRUNK := [Vector2(871, 0), Vector2(873, 25), Vector2(867, 39), Vector2(849, 56), Vector2(823, 60), Vector2(808, 74), Vector2(826, 82), Vector2(818, 108), Vector2(819, 122), Vector2(838, 105), Vector2(848, 103), Vector2(850, 137), Vector2(861, 152), Vector2(871, 106), Vector2(886, 99), Vector2(900, 141), Vector2(920, 161), Vector2(930, 164), Vector2(923, 126), Vector2(935, 114), Vector2(934, 101), Vector2(939, 96), Vector2(953, 96), Vector2(980, 108), Vector2(975, 85), Vector2(991, 72), Vector2(967, 54), Vector2(949, 51), Vector2(945, 23), Vector2(950, 0)]
