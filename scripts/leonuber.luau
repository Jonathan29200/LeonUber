-- LeonUber : une appli de chauffeur sur le telephone de GTA VI (VISE 1.2.2 ou plus recent)
--
-- Monte en voiture, ouvre le telephone, choisis LeonUber et passe en ligne. Des clients t'appellent :
-- va les chercher, depose-les, gagne de l'argent, des etoiles et des niveaux.
-- Telephone range : fleche haut (ou Y) accepte une course, fleche bas (ou N) la refuse.
--
-- A MODIFIER SI TU VEUX : enregistre le fichier, VISE le recharge tout seul.
local COURSE_MAX_KM = 2.0 -- longueur maximum d'une course
local COURSE_MIN_KM = 0.6
local CLIENT_MAX_M = 850 -- a quelle distance maximum un client peut t'attendre
local ATTENTE_MIN, ATTENTE_MAX = 8, 22 -- secondes entre deux demandes
local CHANCE_PROBLEME = 18 -- sur 100 : part des clients a problemes
local PRIX_BASE, PRIX_KM = 8, 14 -- en dollars
local ETOILES_POLICE = 2 -- niveau de recherche quand le client est poursuivi
local DUREE_DEMANDE = 15 -- secondes pour accepter une course
--
-- Logo : l'auteur de LeonUber. L'affichage sur l'ecran du telephone (render target) et la liste des commandes a bloquer
-- viennent de Nosee Ink, de NoseeMods : https://github.com/NoseeMods/nosee-ink
-- Ce fichier est donc sous la meme licence, la GNU GPL version 3.
-- Noms et positions des lieux : "GTA VI Landmarks Data", gtadb.org et ses contributeurs, licence CC BY 4.0,
-- https://map.gtadb.org (tries, abreges et arrondis au metre).

local Draw = require("ui_kit_draw")
local Nav = require("world_nav")
local Npc = require("npc_director")

local LIEUX_TEXTE = [==[
#Kelly County
-5800,5291,Farmer Scrumpy's Petting Zoo
-6762,835,Fort Acid
-3869,5317,Hillside Winery
-5404,1158,Hog House
-7555,1948,National Coast Guard
-3378,5357,Paradise Wines Vineyards
-5251,3522,Taco Bomb
-4007,4756,Thrillbilly Mud Club
-3760,2952,Tucker's Farmshop
#Leonard County
-425,3055,Crys
#Leonida (unspecified)
-2636,-4169,Abandoned Radar Station
-991,-1023,Gino's Nitrogen Ice Cream
1766,863,Greedy Gary's
-6715,-112,Jackson's Barber Shop
-1843,5650,One Eyed Willie
1738,537,Perfect Bling
-1812,-2463,Phil's Ammu-Nation
-316,2226,Santo Capra
-2023,7286,Tallaloko Lakeside Resort
#Lummox County
-2817,6156,Boulder Cabin
-3706,6917,Elm Cabin
-3775,7089,Fig Cabin
-2773,6163,Flathead Cabin
-3611,8027,Grady's Store
-4257,7352,Grayson Motel
-2776,6130,High Point Cabin
-3054,7101,Kalaga Watch Tower
-2788,7370,Killtelligence Provisions
-3988,8616,Lighthouse
-3720,7118,Mangrove Cabin
-199,6840,Millport Basin
-3775,7062,Oak Cabin
-3688,7045,Pine Cabin
-2800,6233,Public Restrooms
-4023,5940,Purkiss Pool
-3162,6973,Redshaw's Gas & General Store
-3144,6980,Redshaw's Gas Station
-2806,6181,Side Hill Cabin
-4251,6544,Stone Hills Watch Tower
-3661,7026,Sumac Cabin
-2555,6287,Switchback Watch Tower
-1876,7994,The Steel Drop
-2826,6103,Trailhead Cabin
-3713,6971,Woodlands Store
#Mariana County
-5333,-1700,Big Pine
-4116,-2472,Cone Castle
-6982,-6594,Control Tower
-4455,-3748,Fracking Site
-4832,-1396,Leonida Industrial Services
-6054,-4910,Lighthouse
-3584,-2790,Marshland Animal Park
-3983,-3062,Paradise Motel
-6630,-6612,Radar Tower
-4078,-2516,The Cherry Popper
-3710,-3155,Thorpe Adventures
-1999,-6666,Underwater Research Station
-6711,-6292,Weather Radar
#Vice-Dale County
-279,2809,Billie Bob's
-2321,-3956,Bright Maw Pass
578,2487,Leaf Links Golf Club
1095,-24,National Coast Guard
-1250,-3516,Peregrine Pass
2559,2095,Submerged Tank
445,198,The Savannah
-173,3109,Vice City Casino
#Catalan Key
-309,-1866,Courtland Park Tennis Complex
0,-1754,Vice City Oceanarium
#Gloriana Key
409,-1962,Mojito Mae's
630,-2079,Public Restrooms
#Goose Key
-6956,-6403,Mile Zero Air Station
#Maroon Key
-4427,-6810,Thicc Herbie
#Starfish Island
906,661,Vercetti Estate
#Ambrosia
-2958,4498,Adams-Olsen Medical Center
-2735,4694,Allied Crystal Stadium
-2839,4266,Ambrosia Police Department
-3156,4368,Ambrosia Rodeo
-2782,4526,Big Day Motel
-2670,3985,Eden Hospice
-2025,3904,The Thirsty Wolf
-2698,4179,Xero Gas Station
#Belville
-1236,2895,A Better You
-1107,2742,Belville Baseball Field
-1452,2860,Belville Police
-1531,2777,Between the Lines Bookstore
-1248,2895,Breathing Room
-1226,2895,Brilliant Cuts
-1214,2894,Business or Pleasure
-1422,3366,Cecilia Richardson's Mansion
-1272,2776,Cellerica Conference Hall
-1274,2682,Cellerica Empowerment Center
-1281,2588,Chariot Grand Forum Hotel
-1153,2804,CORA Technology
-1418,2873,Donald West Medical Center
-1393,2792,Druthers State Bank
-1308,2894,Empowered
-1274,2882,Executive Threads
-1259,2894,First Flush
-1571,2836,Genesis Motel
-1331,2894,Gilded Lilies
-1391,2727,Goode & Wilde Wine Warehouse
-1319,2894,Health, Self & Happiness
-1263,2881,Long Stretch
-1542,2774,Melinda Goode Divorce Lawyer
-1104,2888,Palm Deluxe Motel
-1066,2892,Paper Boys Paper Company
-1385,2880,Peewees
-917,2840,Richard Reynolds DDS
-1288,2894,Sit Tight
-1469,2788,The Grain of Truth
-1390,2616,The Outen Inn
-1297,2894,Trash & Burn
-1533,2843,U.S. National Mail Service
#Buck Creek
-3315,8000,Derelict Gas Station
#Buckskin
-3830,722,King Gator Adventure Golf
-4062,683,Kowaachobee Hotel & Casino
-3634,746,Xero Gas Station
#Capri
-6995,124,Amalgam Thermoplastic
-6910,8,Anna Eckles
-6869,28,Aurelie Harden Chocolatier
-6912,224,Beacon Circle Park
-6865,14,Capri Brasserie
-6409,-211,Capri City Jackals Stadium
-6953,276,Capri Concert Hall
-7226,151,Capri Country Club
-6476,112,Capri Fire Rescue Station 20
-6695,349,Capri Insurance Agency
-6992,290,Capri Lodge
-7042,193,Capri Police Station
-6876,-123,Capri Regional Medical Center
-6864,3,Capri's Corked Wines
-6847,220,Charlie's Kitchen
-7142,304,Church
-6739,404,Cosmetic Surgeon of Capri
-6878,272,Daydream Designs
-6702,-116,Florist-Chang Thai & Sushi
-6320,276,Fontana Motorsports
-6839,-64,Gazebo
-6935,282,Gibson Brothers Bank
-6905,284,Hardin Building
-6655,281,King's Crown Hotel
-7143,56,La Costa
-6417,278,La Grenouille
-6405,484,Leonida Brewing Company
-6883,461,Leonida Credit Union
-6871,50,Mary's Books
-6977,215,Montoya Jewelers
-6889,281,NOLA
-6891,602,Rusty Town
-6919,142,Sacred Cow Ice Cream
-7192,609,Splattered House
-6617,245,Still Waters
-6619,502,Temner Technologies
-6676,-125,Top Score Sports Bar & Grill
-6856,248,Whitehart
-6870,40,Wild Goat Tavern
-6454,215,Wilma White Center
-6760,-94,Woodhatch Gunsmith
-6234,-763,Xero Gas Station
#Emerald Springs
-3998,2124,Emerald Springs Country Store
#Grayson
-5756,6618,Huck's Pump & Go
-5773,6705,Jojo's Bait Shop
-5758,6728,Seance
-5706,6789,Stone Hill Cafe Shop
-5649,6788,U.S. National Mail Service
-5604,6865,Williams Guest House
#Hamlet
-3275,-2936,Abandoned Gas Station
-2594,-3152,Al's Food Store
-2613,-3460,Beacon
-2224,-3244,Bite
-3097,-3362,Boone Speedway
-2551,-3380,Burger Shot
-2596,-3174,Caminos Associates
-2856,-3208,Church
-2584,-3186,Deandra's Beauty Salon & Spa
-2669,-2817,Gate Building
-2646,-3531,Hamlet Police Department
-2248,-3241,Hamlet Shopping Plaza
-2591,-3186,Hangout Dry Cleaners
-2595,-3160,Joyeria Empeños
-2573,-3556,Kurt's Barber Shop
-2568,-3617,LTD Gas Station
-2596,-3180,Mariana's Cafeteria
-2558,-3460,Mexican Restaurant
-2546,-3326,Rattlers
-2554,-3414,Sara's Unisex Salon
-2592,-3880,Skeeter's
-2570,-3532,Te Invito
-2550,-3365,Vinylism
-2224,-3286,Whiz
-3280,-2994,Xero Gas Station
-2595,-3167,Zekes Gadgets
#Key Lento
-2321,-5529,House B
-2201,-5443,White House
-1993,-5345,24/7 Supermarket
-2152,-5219,Arrow Gas Station
-2215,-5467,Bert's House
-2379,-5862,Billie's Key Lento Gift Shop
-3257,-6557,Brian's Lockup
-2975,-6655,Cal's House
-2976,-6462,Chip's Body Shop
-2694,-6148,Fleeca Bank
-2415,-5897,Flip Flop House
-2004,-5190,Hamilton Private Health Clinic
-1906,-5390,Heder's Residence
-2352,-5530,Jason's House
-1968,-5221,Key Lento Fire Dept
-2582,-5782,Key Lento Marina Club
-2207,-5454,Mandy's House
-2016,-5349,Marbles
-2476,-5653,Nudist Bar
-2640,-6252,Pawn
-2318,-5489,Peggy's House
-2299,-5527,Shirley's House
-3106,-6520,Strip Mall
-2854,-6448,Sunshine Sports Bait & Tackle
-2154,-5267,The Captain's Cabins
-2272,-5257,The Rusty Anchor
-2936,-6420,Wonder Whale
#Millport
-1065,6440,Church
-1122,6446,Groceries Lotto Beer
-1103,6481,Jacob's Tavern Bar
-1094,6484,Reynold's Pharmacy
-1133,6472,The Old Mill Barber Shop
-1124,6475,Trotman's Super Market
#Moreau
-3792,7782,Moreau Watch Tower
#Port Gellhorn
-6214,4373,Car Wash
-6348,3785,Complete Tools
-6769,2105,Covered Grandstands
-6443,3712,Dunk's Trailer
-6114,4346,Easy Inn Motel
-6390,3633,Freedom Tattoo
-6562,3977,Gellhorn Drive-In Theatre
-6733,2325,Gellhorn International Raceway
-6748,4031,Gellhorn Outfitters
-6263,3892,Gellhorn Roadhouse
-6292,4225,Gellhorn Taxi
-6683,2465,Golf Carts
-6972,1961,Grandstands
-6381,2588,Guardhouse
-6188,4527,Hank's Waffles
-6562,3613,Juice Fruit Sign
-6866,3958,La Cascara Motel
-6345,3366,Pawn & Gun
-6280,4256,Qwick-Fix Autocare
-6477,3139,Red Raccoon Diner
-6714,3707,Repair & Salvage
-6319,4170,Rodgers & Evans
-6203,4452,Schlott Construction
-6524,4210,Seal Solutions Co.
-6331,3059,The Copperhead
-6313,4521,Traders Union
-6800,3947,Trailer Park
-7514,3241,Wild Hog Point Radar Base
#Southwind
-6411,-6346,Ammu Nation
-6360,-6458,Fanny's Liquor Barn
-6297,-6583,Marque Hopper Hobby Store
-6390,-6237,Shoreman Ships
-6364,-6314,Shoreman's Ship Co.
-6426,-6308,Strip Mall
-6455,-6397,The Chow Mart
-6323,-6544,Tiki Bar
-6378,-6400,Xero Gas Station
#Waning Sands
-304,4202,Arrow Gas Station
131,4160,Billie Bob's
-502,4868,Chariot Hotel and Resort
449,4195,Dwindle Wood
-334,4052,Evergreen Mall
-462,4790,Galaxy Mall
-129,4242,Thundergolf
144,4109,Waning Sands Police Department
171,4021,Xero Gas Station
#Watson Bay
-4960,-3396,Antiques
-4898,-3398,Antiqui-Tease
-4951,-3342,Arts & Antiques
-5186,-3223,Back Paddlers Raw Bar
-5213,-3125,Bassrivers Seafood Market
-4921,-3382,Bayside Fashion
-4999,-3295,Beachie's Bar
-5255,-3390,Bitehouse
-4989,-3376,City Hall & Police Dept
-4954,-3460,Donnie's Auto Repair
-5254,-2951,Eberstark Inn & Eatery
-4951,-3417,Go Postal
-5070,-3344,Hardware Store
-4941,-3347,Lori Scott Hair & Beauty
-5154,-3198,Mini Mart
-4990,-3436,Ol' Smokey's Seafood Market
-5169,-3169,Paul Fisher & Sons Seafood
-5026,-3255,Pearl Hotel & Restaurant
-4930,-3430,Poppers Convenience Store
-4836,-3389,Randy's Big Gas Mart
-5058,-3281,Shorefront
-5271,-2959,Sloppy Molly's
-4518,-3303,Stiff Tips Pizzeria
-5050,-3364,The Beat
-4717,-3380,The Flying Fish Cafe
-4754,-3402,Tiptop Seafood
-4996,-3361,Watson Bay Antiques
-5006,-3285,Watson Bay Emporium
-5033,-3321,Watson Bay Motel
#Catalan Island
23,1198,Redwood Suites
#Ocean Beach
1769,906,AC PC Computer Repair
1966,-292,Acai Dreams
1764,-156,Adelphila? Jewelry
1646,195,Al Dente's Cucina italiana
1714,-149,Alpha
1814,1306,Alpha Sports
1721,1181,Alpha Sports
1681,486,Amber's Beauty Salon
1845,-245,Annabelle Hotel
1752,-200,Annabelle Tower
1910,396,Atlantis Hotel
1564,512,Aural Expert
1658,1345,Ayoka Jewelers
1641,943,Barilotti Cucina Italiana
2053,1043,Bayfront Heights
1752,1265,Beach Fashion
1572,1305,Beach Please
1764,842,Beach Style
2024,338,Beach Volleyball
1633,470,Bean Machine
1789,1306,Beta Audio and Electronics
1686,1216,Big Smoke Cigar Co.
1935,565,Boardwalk
1927,421,Bobby Hurricane's
1836,1179,Borrachas
1937,959,Bull & Buck
1775,1007,Bunditos
1827,1396,Cafe Doppio
1704,1129,Cafe Orquidea Cuban Restaurant
1775,1016,Casa de Empeño
1600,1368,Cassava Cuban Cuisine
1760,754,Cazzotto
1643,909,Che Cavolo
1647,1343,Chido!
1724,846,Chihuahua Hotdogs
1703,-31,Chou Chou
1976,806,Cirque de Cuisine
1753,1257,City Digital
1685,604,City Hall
1761,1217,City Picnic Market
1720,1201,Cluckin' Bell
1735,412,Colette French Bakery
1614,-181,Condatis
1690,457,Copy Shop
1915,353,Cordelia
1729,1013,Corked Wine Bank
1683,387,Coronet Beauty Salon
1601,636,Cortado Cuban Cuisine
1915,435,Cortez Hotel
1635,1352,Crikey Steakhouse
1776,991,Culture Skateboarding
1689,441,Currency Exchange
1775,1060,Daily Grind Coffee House
1765,858,Deliziosa
1718,1259,Dentist
1895,1160,Diangelo Italian Bakery
1725,1154,Digital Den
1964,-194,Dimension on Ocean Beach
1734,385,DIV Hicksonian
1600,1244,Dix
2001,908,Dominion Hotel
1724,1171,Doodads
1641,968,Dream Shoes
1718,1250,Dream Shoes
1729,1036,Dribble
1814,1395,Dystopia Gallery
1837,1200,Easy Electronics
1798,1353,Ed's Pizza
1984,1092,Eden Grove
1758,1386,El Cubano Café
1724,880,El Poblano Mexican Street Food
1679,733,Electrical
1755,1248,Electrotoke
1685,402,Elements Bar & Lounge
2010,605,Elliott Design Museum
1735,429,Endzone
1690,197,Escalera Rent-a-Car
1765,853,EVR Pharmacy
1756,1372,Faba Falafel
1719,1133,Fahringer Building
1729,1023,Fancy That
1756,1242,Fashion Flare
1724,-149,Fate's Brew Coffee House
1585,1306,Ferruccio Tucci
1726,868,Flamingo's Ice Cream
1704,58,Fleeca
1612,114,Food Mart
1687,184,Forno Italiano Italian Bakery
1636,1308,Friars Cafe
1593,548,Frills & Fancy Costume Shop
1725,864,Fro Yo & Mo'
1932,455,Fruitshots
1841,1137,Fuji Kitchen
1775,1022,Fuki Japanese Buffet
1958,716,Glamis
1612,1454,Glasshouse
1580,606,Global Travel Agency
1432,1208,Go Postal Office
1729,1042,Green Bowl
1745,-148,Grubbies
1770,919,Happy Juice Juice Bar
1728,998,Happy Patties
1952,697,Harlequin
1971,110,Hathaway Apartments
1644,982,Heavenly Holes
1639,869,Heavenly Holes Coffee & Donuts
1982,-329,High Life Hotel
1598,605,Holden Food Store
1729,1047,Home Slice
1419,1267,Homeslice
1651,-46,Honfleur Restaurant Français
1960,742,Hotel Dixon
1755,560,Hotel Lewinsky
1876,218,Imperial
1687,420,Ink Again Tattoo Studio
1930,-270,Janus
1837,1170,JiffiRent
1748,661,Jollies
1641,958,Josefina
1775,998,Josefina
1556,1280,Juxta Gallery
1708,1219,Kaimana Surf & Skate Shop
1954,972,Kimberley
1900,656,Kington Hotel
1776,975,Knockout
1729,1006,Korma Koma
1776,983,Lantau Chinese Restaurant
1841,1304,Larry's Lagoon
1627,1368,Laurie's Cocktail Lounge
1707,1361,Leonida National Bank
1558,1266,Lickety Split
1688,428,Life's a Beach Gift Store
1751,1309,Lombank
1745,478,Lou's Diner
1628,130,LTD Gas Station
1566,1245,Luna
1728,910,Malecon
1808,-105,Malibu
1678,1346,Mamma Cita's Cafe
1774,1028,Mantra Tattoo
1707,1094,Marian's Fashion
1790,1074,Mart Nouveau
1676,1317,Marzoli Italian Cafe
1728,919,Massimo's Fine Italian
1764,-147,Master Jeweler
1603,1356,McNeil's Cafe & Deli
1597,1310,Mezzasega Espresso
1737,529,Miasma Vape & Smoke Shop
1822,1353,Milk King
1667,490,Misty's Boutique
1768,799,Mrs B's
2022,388,Muscle Sands
1562,608,Nail Bar
1639,859,Nery's Taqueria Mexican Food
1755,-148,Nola
1561,626,OB Cleaners
1867,-114,Ocala Court Apartments
2038,974,Ocean Bay Apartments
1584,522,Ocean Beach Apartments
1730,956,Ocean Beach Convenience Store
1684,393,Ocean Beach Liquor
1650,1280,Ocean Beach Offices
1750,1292,Ocean Beach Pharmacy
1774,1053,Ocean Beach Souvenirs & Gifts
1946,649,Ocean View Hotel
1751,679,OG Sports
1781,1392,One Stop Liquor
1727,1128,Out of Towners
1802,1308,Overboard Board Game Cafe
1690,465,Pablo's Tacos
1776,1308,Pagonis
1762,772,Palm Leaf Cafe
1652,47,Palometa Seafood Restaurant
1761,762,Pan Nuestro
1604,1344,Papa Pretzels
1740,614,Paper Trail
1724,1165,Paragon Tattoo
1948,680,Paramour Hotel
1775,1035,Pawn Shop
1643,883,Paño Rojo Tapas
1765,1355,Pharaoh
1450,489,Pharmacy
1642,924,Phuket Palace
1730,942,Pizza
1737,519,Pizza Stop
1752,689,Pizza This
1806,1353,Play
1766,874,Pleasure Parlor
1603,1351,Plex Studios
1744,544,Promenade Bistro
1730,952,Psychic Readings
1588,606,Quick Pawn
1690,473,Quick Stop Convenience Store
1724,841,Ramen Sushi Bar & Hot Meals
1924,526,Rice City
1604,1338,Rimmers
1792,1393,Rinkydink
1768,660,Rococo Rich
1999,-64,Romeo Cole
1943,-8,Rosa Luna
1571,607,Royal Hair
1557,1297,Royals
1602,1362,Rusty Brown's Ring Donuts
1599,1254,Sage Mango
1737,524,Saint Ink Tattoo Studio
1702,1093,Salon Celosa Hair & Nail
1771,1370,Sandeep Plaza
1711,-32,Savoy Faire
1910,373,Seahorse
1917,452,Seashell Hotel
1771,931,Seaway Café
1947,598,Seven Seas Seafood
1836,1189,ShadeShack
1718,1282,Shameless Plugs
1932,594,Sherman
1573,516,Shoe Box Outlet
1752,695,Shoe Box Outlet
1770,1148,ShoreFront
1624,258,Sixth & Harper
1766,879,Skin Sin Tattoo
1757,732,Slice City
1667,1346,Slinger
1688,434,Smoker's Paradise
1837,1209,Sneaker Vault
1834,1224,Steal the Style
1736,444,Steal the Style
1926,414,Sunlite Motel
1804,1393,Sunsetters
1555,507,Sunshine Coffee
1729,1053,Taco Jonudo Mexican Cafe
2162,-30,Tamarro
1985,856,The Alvaro
1998,1017,The Amalfi
1707,13,The Anderson
1957,1137,The Atoll
2093,1154,The Atoll Bar & Grill
1924,492,The Banana Hole
1866,180,The Buckingham
1930,814,The Calique
1729,1059,The Emerald
1694,212,The Garnet Hotel
1775,1046,The Happy Hippy
1930,539,The Neptune
1726,1096,The Prawn Shop
1770,925,The Sandbox Souvenir Shop
1991,879,The Shores
1982,838,The Snowbird
1970,8,The Sumerian Hotel
1726,1140,Thigh Pit
1428,1233,Third Eye
1749,578,This / That
1738,464,Tingle Ocean Beach
1602,1234,Tootsie Katz Gift Shop
1417,1275,Torreri Bread
1730,962,Tortelli's Italian
1686,412,Touch Wood Skate Store
1603,1288,Trinity Theater
1737,455,Tropical Detours
1561,616,Tropical Tan
1666,542,U.S. National Mail Service
1725,854,Vapeamin
1561,634,VC Bartending School
1766,869,VC Gifts
1728,1068,Vespers
1495,400,Vice Beach Police Department
1730,947,Vice City Travel & Tours
1718,1272,Vice Fried Chicken
1774,1041,Vice Gifts
1591,539,Vice Ices
1588,528,Vice Ink Tattoos
1776,-148,Vineology Wine Merchants
1737,532,Visionary Slacks
1639,864,Viva Spanish Cuisine
1567,1232,Void
1748,620,Wendy Hart Liberty City
1666,369,William's Sportswear
1687,482,Wipeout Surf Store
1772,942,WOFL
1750,595,X
1795,1099,Yoyo
1759,746,Yuma Taco
1723,836,Zoom Burger
1878,163,Zun Zun
1689,-149,Uder Milkén
#Oldby Island
1439,1662,Grand View
1660,1833,Hotel Sapphire
#Vice Beach
1420,1766,Ajax Gym
1446,1766,Catalyst Realty
1511,1759,Diamond Dawgs
1930,1147,Doigt d'Or
1477,2100,Expanse Building
1495,1762,Eye & Dry
1699,1673,Firefly Plaza
1506,1812,Fleeca
1473,1808,Glazin' Glory
1463,1764,Hobbs Milford
1796,1613,Hotel Valetta
1648,1714,Injury Attorney
1630,37,Lombank
1432,1766,Lulu
1495,1744,Papasco's
1817,1562,Paradiso
1653,1705,Piesces Fish Restaurant
1037,2106,St. Vitus Medical Center
1408,1765,Washington Beach Welcome Mural
#Washington Beach
1821,1746,101 Atlantic Ave
1842,1764,201 Atlantic Ave
1492,2633,Aichi
1965,1815,Albany Hotel
1882,1753,Amphitrite Apartments
1885,1352,Bean Machine
1542,2563,Brandy Carmine
1828,1477,Crayshaw Park
1622,2511,Crimson Palms Condominiums
1985,1361,Crystal Beach Club
1888,1300,Dollar Pills
1883,1372,Endzone
1965,1865,High Tide Hotel
1888,1282,In Bread
1764,2161,Jia
1879,1936,La Vilette
1980,1926,Lampedusa
1674,2403,Maison Estaque
1529,2361,Palus Apartments
2034,1436,Public Restrooms
1954,1283,Sachem
1867,1679,Seville Tower
1888,1266,Shoreside Chic
1801,2121,The Azure
1956,1224,The Edwardian
1871,1804,The Egret Hotel
1722,2186,The Wash Haus
1851,2054,The Zaffre
1383,2579,Vice Beach Police
1792,1474,Vice Museum of Art
1409,2803,Vice Regal Hotel
1958,1591,Y Vice City
#Washington Island
1536,2086,Caliber Watches & Jewelry
1531,2083,Void Gallery
#Airport
-2682,-84,Autograph
-1896,-1555,Service Gate
-2882,-19,VCAR
#Balsero
-2526,610,Buddy's Auto Scrap
-2244,288,Lowballers Customs
-2447,386,Merlin's Palace Casino
#Bayside
-449,869,Aida Towers
-467,1145,Archipelago Apartments
-436,1118,Archipelago Apartments
-517,812,Cospace
-397,1267,Crescent Apartments
-399,1304,Filo Kitchen
-514,724,Galina Ballet Opera House
-308,951,Gemini Tower
-382,717,Genesis Harlan Concert Hall
-417,1334,Ortega Architects
-242,687,Panos Plaza
-390,1067,The Shore Club
-290,834,The Sumerian
-400,1255,Uncle Jack's Liquor
#Crosstown
-428,1636,247 Supermarket
-391,1622,Al Dentes
-447,1604,Allure Resort Services
-411,1640,Bean Machine
-624,718,Big House
-358,1571,Bruiser? Skate Shop
-634,1295,Cappo Appliances
-828,933,Carnicero
-639,1490,Going Spare
-364,1561,Josefina
-659,1210,Liquor Store
-648,665,Marbelle Hotel
-700,718,Melody Theater
-612,1034,Neveah's Bakery & Cafe
-495,1542,Nirvana Spa
-498,1520,Ozius Hotel
-370,1549,Perkins Deli
-870,972,Rideout Customs
-662,1431,Shunters
-562,1467,Status Auto Imports
-830,963,The Flamingrill
-660,1162,Vice City Pawn
-424,1593,Vice City Shopping Plaza
-660,1274,What's Cooking
#Decor District
-223,2212,Aiongold
-246,2318,Andrius
-184,2269,Anna Ackles
-341,2111,Bargueño
-194,2121,Blaguers
-284,2230,Blanc & Giroud
-261,2171,Brandwagon
-236,2066,Broker
-325,2225,Bull
-276,2303,Ca Ca
-210,2235,Callus Footwear
-284,2184,Cazzotto Espresso Bar
-217,2322,Cimicino
-170,2118,Coil
-323,2310,Coiro
-320,2169,Creative Market
-174,2160,Crespi Italia
-213,2201,Crowex
-322,2253,de Koch
-178,2068,Del Perro
-188,2236,Didiersachs
-132,2130,Dimlit Designer Lighting
-386,2175,Effete
-425,2175,Etna Gallery
-189,2319,Eve Tanner
-355,2062,Fake Tunnel Mural
-245,2212,Ferruccio Tucci
-329,2116,Floozi
-226,2234,Flying Bravo
-336,2224,Fufu
-234,2210,Gaulle
-301,2228,Guido Zenitalia
-200,2322,Gussét
-154,2310,Hello Vice City
-264,2032,Hivemind Behavioral Center
-148,2275,Imogen's Whisper
-235,2034,In House
-388,2202,Infinity Tower
-126,2182,Irradiate
-210,2265,Judith Mantovani
-136,2202,Kanu Kanu Furniture
-297,2257,Kronos
-270,2230,Le Chien
-157,2326,Mangia Italian Dining
-338,2083,Mezzasega
-377,2104,Moretti Homes
-353,2304,Naxos
-240,2172,Nola
-137,2214,Novella
-119,2076,Palazzo
-332,2252,Pendulus
-310,2256,Perseus
-115,2104,Porcelain Boutique Bathrooms
-286,2260,Quincy Biro
-295,2308,Rimmers
-246,2066,Ripley
-226,2272,Rossi
-342,2252,Roval
-257,2066,Sand Castle
-349,2213,Sebastian Dix
-180,2236,Sessanta Nove
-332,2309,Sipster
-264,2074,Slab
-339,2094,Slinger
-40,2020,State Gallery
-156,2347,Süperfluous Store
-236,2320,This / That
-198,2236,Tim Vapid
-208,2323,TSLC
-236,2118,U.S. National Mail Service
-352,2255,Val-de-Grace
-276,2260,Vangelico
-285,2307,Vice Fine Art
-194,2030,Vice Noveltease
-294,2102,Vontasha Cherie
-312,2307,Wags to Riches
-338,2088,Wendy Hart Liberty City
-381,2092,Williams + Whittaker
-249,2172,Winfrey Castiglione
-257,2318,WYWH Craft and Bakery
-157,2081,Yeti
-220,2192,Ile de Stylo
#Downtown
-561,123,Arcadia Towers
-621,79,Arcadia Towers
-660,-602,bam1 Condominiums
-569,-175,Bartons Department Store
-476,316,Break Inn
-851,-116,CBA Independent
-489,-84,Chariot Empire Suites
-896,57,Charles J. Trowell Center
-272,-501,Clarissa Hotel
-458,-340,Copyshop
-525,-339,Diangelo
-696,-164,Driscoll Tower
-419,-619,Eclipse House
-653,-614,Guilty
-823,-665,Hamlet Renaissance
-886,313,Harrelson Building
-801,-434,Heath Tower
-744,264,Kensinger Tower
-526,-293,Leonida National Bank
-871,-630,Lexicon Center
-887,-138,Limit HQ
-538,198,Lucretia Law Group
-515,-470,Mammacita's
-470,-303,Megamundo
-851,-538,Moon
-475,-168,New Quay Plaza
-680,483,NINE1NINE
-491,-475,Piker Financial Center
-640,-458,PJ Putlin Baron
-573,-560,Rico Huxley Hotels
-507,-489,Roasters Coffee Cafe
-399,-514,ShoreFront
-459,-218,Spicy Mermaid
-547,-25,Suburban
-649,-112,Sun International Mall
-911,138,The Edgy Veggie
-469,-339,The Grain of Truth
-774,467,The Vault
#La Perle
-1012,1422,Aline's Thrift Store
-989,1405,Auntie's Place
-1130,1199,Auto Shop
-1011,1363,Barbers Cut & Shave
-1098,1203,Blessed Food Market
-1047,1603,Calypso's Crab House
-952,1554,Conch King
-1304,1184,Defeeted-Fashion Boutik
-1126,1266,Emmanuel's Auto Body Shop
-783,1740,Fire Station
-843,1713,Fwo A Botanica
-942,1545,Jeudy's Food Depot
-879,1679,Junior's Storage & Shipping
-1060,1383,Keekah's Furniture Store
-1061,1421,Lokal Market
-1213,1178,Marie Jewelry Shop
-1077,1240,Meli Melo Mini Market
-1079,1264,Palmis Liquor
-1011,1374,Patrice Legal Service
-1078,1137,Peterson's Autoshop
-1011,1356,Prince Mini Market
-959,1217,RES TRADE PAINT
-1066,1354,Restaurant Anel & Farah Market
-999,1312,Ricardo's Tires
-1032,1225,Saul's Transmission Specialist
-1054,1166,Simon's Tires
-1067,1337,Ti Bibliyotek Bookstore
-1009,1348,Tropical Thrift
-1007,1497,Vetiver Minimarket
-1112,1177,Vice City 99c Store
-1042,1190,Victor's Autocare
-940,1268,Vivaneau Seafood
-1079,1226,Woz Kayen Botanica
-1119,1320,Zenon's Pawn Shop
-1021,1273,Ziggy's Auto Body Shop
#Little Cuba
-1234,216,Ajeja's Cafe
-1216,89,Backyard Barbers
-1220,-4,Café Coyote
-1164,111,Calle Creativa
-1132,-39,El Gabeto Center
-1182,118,El Gato
-1144,214,El Lado Soleado Condominiums
-1183,103,El Lienzo Art Supplies
-1167,17,El Rincon Notorio
-1164,-119,Euroform Automotive
-1208,-42,Farmacia
-1216,24,La Vaca Sabrush
-1017,149,Las Palomas Restaurant
-1219,15,Little Cuba Souvenir Shop
-1216,148,Little Cuba Visitors Center
-1215,36,Matador Park
-1210,-128,Riverbank
-1217,97,Sliders & Sneakers
-1182,107,Solana Beauty Salon
-1226,66,Spire Theatre
-1182,64,The Bandana
-1216,106,Yuma's Restaurant
#Vice City
-1705,-817,Banner Hotel & Spa
-1325,713,Parlor Apartments Rockridge
-284,159,Shoreline Market
-1216,82,Vape & Smoke Shop
-1754,-506,X Hotel
-1737,-461,X Hotel Parking Lot
#Peacock Bay
-1194,-1742,Au Courant Unisex Hair Salon
-1102,-1600,Bayview Apartments
-844,-2070,Bull & Buck Steakhouse
-1188,-1753,Convincing Korean BBQ
-1199,-1692,Dark & Stormy
-1204,-1724,Donovan Banks & Co.
-1318,-1910,Pompano Bistro
-958,-2188,Vice City Hall
#Peacock Estates
-1026,-2676,Gil Reynold's Residence
#Rockridge
-1203,1120,Andre's Auto Repairs
-1260,1118,Aniela Fashions
-1084,797,Bailey's Bail Bonds
-1377,782,Bite
-1379,796,Bump & Grind
-1357,784,Cipher Mall
-1360,802,Core Software
-1249,1004,Cornerback Sports Bar & Grill
-1217,1053,Discount Pharmacy
-1257,627,Drift Auto Parts
-1126,1116,Duke's Iron Boxing Gym
-1101,724,Emilio's Auto Center
-1220,1118,Fabiola's
-1606,1038,Fleeca Field
-1242,631,Fuentes Travel
-1291,603,Go Postal
-1216,678,Grasshook Tattoo
-1371,802,Harmon & Fenix
-1505,891,Harper Simmons Legal Services
-1155,1015,Joyeria Empenos
-1208,686,La Madre Cafeteria
-1312,919,Lou's Restaurant
-1166,1124,Paraiso de los Jugos
-1165,1108,Pawn Shop White Sand Jewelry
-1339,522,Peewees
-1198,1065,quokka
-1409,834,Rewind Video
-1386,740,Rockridge Blood Center
-1110,1122,Shoot-Out Recording Studio
-1347,801,ShoreFront
-1277,1120,Sunrise
-1134,737,Superior Auto Parts
-1190,990,Synergy Plaza
-1261,1058,The Juice Jam-El Chavalo
-1247,971,Ticket Time
-1238,602,VCA Motorsports
-1323,637,Venture Apartments
-1246,1117,Vice Business Solutions
-1252,642,Vice City Gun & Pawn
-1176,1070,Wellbeing Medical Center
-1305,994,Xero Gas Station
#Salton
-1260,-747,Betsy's Laundry Service
-1922,30,Break Inn
-1383,-990,Church
-1490,-1325,Coconut Thrift Store
-2108,4,Congress Inn
-1565,-91,Food Mart
-1610,-994,G. Hanson
-1284,-883,Lucky Plucker
-1358,-686,Partytown USA
-1448,-606,Pawn Shop
-1762,101,Ride & Glide
-1713,-105,Superior Rent-A-Car
-1275,-713,Vice City Megamart
-1558,-65,Xero Gas Station
#Shoreline
24,128,Dock Ring
-307,451,Sahara Arena
-106,-10,V-Rock Café
#Southside
-1680,-2092,A1 Fashions
-1716,-2289,Brooks Health Care
-1968,-1929,Cash For Scrap Scrapyard
-1763,-2514,Chacey's
-1922,-1983,Church
-1829,-2443,Gator Plaza
-1953,-2582,Gator Plaza Sign
-1964,-2256,Juicy Joes
-1685,-2100,Mami's Grocery Market
-1632,-1751,Marlin Motors
-2037,-2208,Mattress Madness
-1652,-2373,Peewees
-1944,-2483,Spender's
-1662,-2086,Strip Mall
-1606,-1874,Ubermacht Dealership
-1988,-2339,Vapid Dealership
-1558,-1631,Wholesale Furniture Outlet
-2099,-2004,WLC Community Centre
#Stockyard
-480,1717,Archez
-344,1895,Arrest Records
-350,1777,Bao Hound
-338,1907,Behind Bars
-356,1839,Block Books
-370,1743,Bohemia
-288,1967,Creps Inc.
-419,1723,Deadzombie
-379,1840,Electric Fang Tattoo
-426,1710,Evoke
-349,1716,Fresco
-437,1696,Glamour Clothing
-339,1901,Hurricane
-270,1832,Iron & Oak
-356,1882,Larss & Elbö
-469,1710,Marco Wholesale Footwear
-359,1658,Meltdown Grilled Cheese
-334,1924,Palate Events Catering
-368,1840,Redford Gallery
-338,1914,Rosa's Cocktail Bar
-387,1722,Rulo
-310,1838,Spiral Cafe
-343,1771,Stock 305
-242,1954,Stockyard Speedshop
-295,1758,Stockyard Walls
-386,1840,The Hub Gallery
-284,1743,The Stockyard Collective
-381,1669,Vice Vinyl
-349,1655,Wonderland
#Tequesta
-650,-804,Aurum Condominiums
-1039,-963,Basix
-813,-900,Bed Head
-902,-1060,Cafe Carraway
-934,-1169,Cafe Sorrento
-674,-792,Café Figaroa
-1194,-1410,Eternity Apartments
-982,-1322,Extremadura
-629,-930,Fenestra Plaza
-946,-1088,Fleeca
-1074,-1358,Full Plate Brasserie
-1060,-1312,Grand Majestic Aparthotel
-1013,-887,Hobbs Milford
-1001,-1384,International Online Unlimited
-1112,-1462,Lombank
-862,-511,Mending Touch
-902,-1089,Mezzasega Espresso
-1176,-1442,Mugaku
-867,-812,Neo Paloma Apartments
-842,-984,Neptune Garden Restaurant
-838,-1298,One Stracathro Tower
-881,-1306,Opium Nights Hotel
-758,-1258,Penny Haus
-919,-1040,Plush
-912,-1017,Podium Sports
-798,-1126,Sahara
-849,-892,Saul's Dry Cleaning
-559,-866,Shaw Community Hall
-887,-1034,Slinger
-640,-776,Slippery Tipple
-918,-1068,Tasty Temaki
-682,-840,Tech Point
-833,-1465,Tequesta East
-466,-824,Tequesta Tides Hotel & Spa
-842,-1546,The Borough Condominiums
-851,-513,The Moorhouse Gallery
-568,-729,The Place
-1153,-928,Velvet Palm Executive Motel
-1253,-1412,Vice City Police Department
-859,-935,Vice Framers
-1040,-1009,Vice Seven Condominiums
-1016,-1000,Vice Seven Condominiums Gym
#Tequesta Retreat
-352,-1302,Tequesta Retreat Park
]==]

local MODELES = {
    normal = {
        "a_f_y_aa_genpop_casual_mixed_mid_00", "a_m_y_aa_genpop_casual_mixed_mid_00", "a_m_y_aa_genpopcuban_casual_mixed_mid_00",
        "a_f_o_aa_genpopretireecasual_mixed_mixed_mid_00", "a_m_o_aa_genpopretireecasual_mixed_mixed_mid_00",
        "a_f_o_aa_genpopcuban_mixed_mixed_mid_00", "a_m_o_aa_genpopcuban_mixed_mixed_mid_00", "a_f_y_aa_hipsterarty_casual_mixed_mid_00",
        "a_m_y_aa_hipsterarty_casual_mixed_mid_00", "a_f_y_aa_streetwear_casual_mixed_mid_00", "a_m_y_aa_streetwear_casual_mixed_mid_00",
        "a_f_y_aa_touristgeneral_mixed_mixed_mid_00", "a_m_y_aa_touristgeneral_mixed_mixed_mid_00", "a_f_o_aa_tourist_mixed_mixed_high_00",
        "a_m_o_aa_tourist_mixed_mixed_high_00", "a_m_y_aa_tourist_casual_mixed_mid_00", "a_f_y_aa_skatewear_casual_mixed_mid_00",
        "a_m_y_aa_skatewear_casual_mixed_mid_00", "a_f_y_aa_localnightlife_casual_mixed_mid_00", "a_m_y_aa_localnightlife_casual_mixed_mid_00",
    },
    chic = {
        "a_f_m_aa_corporate_formal_mixed_high_00", "a_m_m_aa_corporate_formal_mixed_high_00", "a_f_m_aa_touristhigh_mixed_mixed_high_00",
        "a_m_m_aa_touristhigh_mixed_mixed_high_00", "a_m_m_aa_bigshot_nightlife_mixed_high_00", "a_f_y_aa_hypebeast_casual_mixed_high_00",
    },
    louche = {
        "a_m_y_aa_criminalscammer_casual_mixed_low_00", "a_m_y_aa_criminalinnercity_casual_mixed_low_00", "a_m_y_aa_hypebeast_casual_mixed_high_00",
        "a_m_y_aa_nightlife_casual_mixed_mid_00", "a_f_y_aa_nightlife_casual_mixed_mid_00", "a_m_y_aa_streetwear_casual_mixed_mid_00",
    },
    secours_m = { "a_m_y_skater_01", "a_m_y_beach_01" },
    secours_f = { "a_f_y_beach_01" },
}
local PRENOMS = {
    f = { "Maria", "Ashley", "Camila", "Brenda", "Tiffany", "Luz", "Denise", "Kayla", "Rosa", "Megan", "Yolanda", "Chloe", "Nadia", "Sheryl", "Isabel" },
    m = { "Carlos", "Tyler", "Hector", "Duane", "Marcus", "Ricky", "Luis", "Brandon", "Earl", "Andre", "Miguel", "Kevin", "Travis", "Omar", "Felix" },
}
local MOTS = {
    bonjour = { "Bonjour ! %s, s'il te plaît.", "Salut ! On va à %s.", "Ah, enfin ! Direction %s.", "Merci d'être venu. %s, c'est bon ?" },
    route = {
        "Il fait une de ces chaleurs, aujourd'hui...", "Tu fais ça depuis longtemps ?", "J'ai vu un alligator dans ma piscine, ce matin. Normal.",
        "Mets de la musique si tu veux.", "Ma voiture est à la fourrière. Encore.", "Il y a toujours autant de monde sur cette route ?",
        "Mon dernier chauffeur parlait tout seul. Toi, ça va.", "On m'a dit que tu étais bien noté.",
    },
    choc = { "Hé ! Doucement !", "Mais regarde la route !", "Aïe ! Ma tête !", "Je vais te mettre une étoile, moi !", "Tu as eu ton permis où ?!" },
    vite = { "Euh... on n'est pas pressés à ce point !", "Ralentis, je vais vomir !", "On n'est pas sur un circuit, là !" },
    police = { "C'est pour toi, les sirènes ?!", "Euh... pourquoi la police nous suit ?" },
    bien = { "Parfait, merci !", "Super trajet, bonne journée !", "Tu conduis bien, toi. Merci !" },
    moyen = { "Bon... merci quand même.", "On est arrivés, c'est l'essentiel.", "Merci. Fais gaffe à la route, la prochaine fois." },
    nul = { "Plus jamais je monte avec toi !", "Je suis vivant... Une étoile, pas plus !", "Je vais vomir. Adieu." },
    fraude = { "Oh, regarde là-bas !... Salut !", "Je paie la prochaine fois, promis !", "Désolé, j'ai oublié mon portefeuille !" },
    rattrape = { "Ok, ok ! Voilà ton argent !", "C'est bon, tu m'as eu ! Tiens !" },
    traque = { "Merde, les flics ! C'est moi qu'ils cherchent. Sème-les !", "Ne t'arrête surtout pas ! Sème-les, je te paie le double !" },
    libre = { "Ouf... Tu es un as. Continue, je te dois un gros pourboire." },
    change = { "Attends, j'ai changé d'avis ! On va plutôt à %s.", "Ah non, en fait dépose-moi à %s. Je paie le détour !" },
}
local NIVEAUX = {
    { 0, "Debutant" }, { 150, "Régulier" }, { 400, "Confirmé" }, { 800, "Pro" }, { 1400, "Expert" }, { 2200, "Légende" },
}
NIVEAUX[1][2] = "Débutant"

-- Ce qui est garde d'une partie a l'autre ------------------------------------------------
local function garde(cle: string, defaut: any): any
    local v = vise.storage.get(cle)
    return if type(v) == type(defaut) then v else defaut
end
local moi = {
    courses = garde("courses", 0) :: number,
    gains = garde("gains", 0) :: number,
    xp = garde("xp", 0) :: number,
    notes = garde("notes", {}) :: { number },
    histo = garde("histo", {}) :: { any },
}
local function sauver()
    for cle, v in moi do
        vise.storage.set(cle, v)
    end
end
local function ma_note(): number
    if #moi.notes == 0 then
        return 5
    end
    local s = 0
    for _, n in moi.notes do
        s += n
    end
    return s / #moi.notes
end
local function niveau(): number
    local n = 1
    for i, v in NIVEAUX do
        if moi.xp >= v[1] then
            n = i
        end
    end
    return n
end
local function noter(n: number)
    table.insert(moi.notes, n)
    if #moi.notes > 20 then
        table.remove(moi.notes, 1)
    end
end

-- Petits outils --------------------------------------------------------------------------
type Point = { x: number, y: number, z: number, cap: number, nom: string, quartier: string, cale: boolean, axe: any?, bords: any?, sens: number?, pose: number?, contre: number? }
local LIEUX: { { any } } = {}
do
    local quartier = ""
    for ligne in string.gmatch(LIEUX_TEXTE, "[^\n]+") do
        if string.sub(ligne, 1, 1) == "#" then
            quartier = string.sub(ligne, 2)
        else
            local x, y, nom = string.match(ligne, "^(%-?%d+),(%-?%d+),(.+)$")
            if x ~= nil then
                table.insert(LIEUX, { tonumber(x), tonumber(y), nom, quartier })
            end
        end
    end
    LIEUX_TEXTE = ""
end

local function log(t: string)
    vise.log("[leonuber] " .. t)
end
local lents = 0
local function mesurer(quoi: string, debut: number)
    local ms = vise.perf.now_ms() - debut
    if ms > 6 and lents < 25 and quoi ~= "PLAYER::PLAYER_PED_ID" then -- le premier appel attend parfois le jeu
        lents += 1
        log(string.format("lent : %s, %.0f ms", quoi, ms))
    end
end
local function rendre_et_mesurer(nom: any, debut: number, ...: any): ...any
    mesurer(tostring(nom), debut)
    return ...
end
local function jeu(nom: any, sig: string, ...: any): ...any
    return rendre_et_mesurer(nom, vise.perf.now_ms(), pcall(vise.native.call, nom, sig, ...))
end
local function valide(h: any): boolean
    return h ~= nil and vise.native.handle_valid(h) == true
end
local function hasard(t: { any }): any
    return t[math.random(1, #t)]
end
local function entre(a: number, b: number): number
    return a + (b - a) * math.random()
end
local function dist(ax: number, ay: number, bx: number, by: number): number
    return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2)
end
local function virgule(v: number): string
    return (string.gsub(string.format("%.1f", v), "%.", ","))
end
local function metres(m: number): string
    if m >= 950 then
        return virgule(m / 1000) .. " km"
    end
    return tostring(math.floor(m / 10 + 0.5) * 10) .. " m"
end

local function joueur(): any
    local ok, ped = jeu("PLAYER::PLAYER_PED_ID", "->h")
    return if ok and valide(ped) then ped else nil
end
local function existe(e: any): boolean
    if not valide(e) then
        return false
    end
    local ok, v = jeu("ENTITY::DOES_ENTITY_EXIST", "h->b", e)
    return ok and v == true
end
local function mort(e: any): boolean
    local ok, v = jeu("ENTITY::IS_ENTITY_DEAD", "h->b", e)
    return ok and v == true
end
local function position(e: any): (number?, number?, number?)
    local ok, x, y, z = jeu("ENTITY::GET_ENTITY_COORDS", "h,b->v3", e, true)
    if ok and type(x) == "number" and type(y) == "number" and type(z) == "number" then
        return x, y, z
    end
    return nil, nil, nil
end
local function vitesse(e: any): number
    local ok, v = jeu("ENTITY::GET_ENTITY_SPEED", "h->f32", e)
    return if ok and type(v) == "number" then v else 0
end
local function carrosserie(veh: any): number
    local ok, v = jeu("VEHICLE::GET_VEHICLE_BODY_HEALTH", "h->f32", veh)
    return if ok and type(v) == "number" then v else 1
end
local function recherche(ped: any): number
    local ok, n = jeu("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", ped)
    return if ok and type(n) == "number" then n else 0
end
local function dans(ped: any, veh: any): boolean
    local ok, v = jeu("PED::IS_PED_IN_VEHICLE", "h,h,b,b,b->b", ped, veh, false, false, false)
    return ok and v == true
end
-- la voiture que le joueur conduit, et une place passager libre (a l'avant, sinon a l'arriere)
local function ma_voiture(ped: any): (any, number?)
    local ok, veh = jeu("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if not ok or not existe(veh) then
        return nil, nil
    end
    local ok_c, au_volant = jeu("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", veh, -1)
    if not ok_c or au_volant ~= ped then
        return nil, nil
    end
    local ok_n, n = jeu("VEHICLE::GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS", "h->i32", veh)
    if ok_n and type(n) == "number" then
        for _, s in { 0, 2, 1 } do
            if s < n then
                local ok_l, libre = jeu("VEHICLE::IS_VEHICLE_SEAT_FREE", "h,i32->b", veh, s)
                if ok_l and libre == true then
                    return veh, s
                end
            end
        end
    end
    return veh, nil
end
local function en_mission(): boolean
    local g = (vise :: any).gameui
    if type(g) ~= "table" or type(g.mission_flag) ~= "function" then
        return false
    end
    local ok, v = pcall(g.mission_flag)
    return ok and v == true
end
local function telephone(): any
    local g = (vise :: any).gameui
    if type(g) ~= "table" or type(g.phone) ~= "table" or not g.available() then
        return nil
    end
    return g.phone
end

-- Messages -------------------------------------------------------------------------------
local icone: string? = nil
local function texte_buf(t: string): buffer
    local b = buffer.create(#t + 1)
    buffer.writestring(b, 0, t)
    return b
end
local function notif(titre: string, corps: string, secondes: number)
    local ok, id = jeu("VISE::_PHONE_NOTIFY", "u32,buf,buf,buf,u32,u64,u32->u32", vise.joaat("leonuber"), texte_buf("LeonUber"),
        texte_buf(titre), texte_buf(corps), 0, icone or 0, math.floor(secondes * 1000))
    if not (ok and type(id) == "number" and id > 0) then
        pcall(function()
            vise.gameui.notice("toast", titre, corps, nil, secondes)
        end)
    end
end
local function sonner()
    jeu("VISE::_PHONE_PLAY_SOUND", "u32->b", 0x175D347A) -- le son de notification du telephone
end

-- Le monde : routes, reperes, clients -------------------------------------------------------
local function noeud(x: number, y: number, z: number, max: number): (number?, number?, number?, number?)
    local ou, cap = buffer.create(16), buffer.create(16)
    local ok, trouve = jeu("PATH::GET_CLOSEST_VEHICLE_NODE_WITH_HEADING", "v3,buf,buf,i32->b", x, y, z, ou, cap, 1)
    if not ok or trouve ~= true then
        return nil, nil, nil, nil
    end
    local nx, ny, nz, h = buffer.readf32(ou, 0), buffer.readf32(ou, 4), buffer.readf32(ou, 8), buffer.readf32(cap, 0)
    if nx ~= nx or ny ~= ny or nz ~= nz or nz < -100 or dist(nx, ny, x, y) > max then
        return nil, nil, nil, nil
    end
    if h ~= h then
        h = 0
    elseif math.abs(h) > 6.4 then -- des degres au lieu des radians
        h = math.rad(h)
    end
    return nx, ny, nz, h
end
local function lieu_proche(x: number, y: number, max: number): any
    local mieux, d = nil, max
    for _, l in LIEUX do
        local e = dist(l[1], l[2], x, y)
        if e < d then
            mieux, d = l, e
        end
    end
    return mieux
end
-- Cherche un endroit au hasard entre dmin et dmax metres de (x, y). Une seule question au jeu par image, pour ne pas
-- creer d'a-coup ; "fini" recoit l'endroit, ou nil.
local tache: any = nil
local function chercher(x: number, y: number, z: number, dmin: number, dmax: number, sur_route: boolean, evite: string?, fini: (Point?) -> ())
    local liste = {}
    for _, l in LIEUX do
        local d = dist(l[1], l[2], x, y)
        if d >= dmin and d <= dmax and l[3] ~= evite then
            table.insert(liste, l)
        end
    end
    tache = { x = x, y = y, z = z, dmin = dmin, dmax = dmax, sur_route = sur_route, liste = liste, dernier = nil, adresses = 6, points = 10, fini = fini }
end
local function avancer_recherche()
    local t = tache
    if t == nil then
        return
    end
    local trouve: Point? = nil
    if t.adresses > 0 and #t.liste > 0 then
        t.adresses -= 1
        local l = table.remove(t.liste, math.random(1, #t.liste))
        t.dernier = l
        local nx, ny, nz, h = noeud(l[1], l[2], t.z, 90)
        if nx ~= nil then
            local d = dist(nx, ny :: number, t.x, t.y)
            if d >= t.dmin * 0.8 and d <= t.dmax * 1.05 then
                trouve = { x = nx, y = ny :: number, z = nz :: number, cap = h :: number, nom = l[3], quartier = l[4], cale = true }
            end
        end
    elseif t.dernier ~= nil and not t.sur_route then -- trop loin pour connaitre la route : elle sera cherchee en approchant
        local l = t.dernier
        trouve = { x = l[1], y = l[2], z = t.z, cap = 0, nom = l[3], quartier = l[4], cale = false }
    elseif t.points > 0 then -- pas d'adresse connue ici : un point de route au hasard
        t.points -= 1
        local angle, d = entre(0, math.pi * 2), entre(t.dmin, t.dmax)
        local nx, ny, nz, h = noeud(t.x + math.cos(angle) * d, t.y + math.sin(angle) * d, t.z, 140)
        if nx ~= nil then
            local vrai = dist(nx, ny :: number, t.x, t.y)
            if vrai >= t.dmin * 0.7 and vrai <= t.dmax * 1.05 then
                local l = lieu_proche(nx, ny :: number, 260)
                trouve = { x = nx, y = ny :: number, z = nz :: number, cap = h :: number, cale = true,
                    nom = if l ~= nil then "Près de " .. l[3] else "Point sur la carte", quartier = if l ~= nil then l[4] else "Leonida" }
            end
        end
    else
        tache = nil
        return t.fini(nil)
    end
    if trouve ~= nil then
        tache = nil
        t.fini(trouve)
    end
end

local ROSE, STYLE, GARDE_DIST = 0x0490DEB3, 0x1857A152, 0x11FE3AE6
local repere: number? = nil
local route: number? = nil
local a_tracer: Point? = nil -- la route se trace a l'image suivante
local function enlever_repere()
    a_tracer = nil
    if route ~= nil then
        jeu("PATH::_STOP_ROUTE_IN_GPS_SLOT", "i32->", route)
        route = nil
    end
    if repere ~= nil then
        Nav.remove_blip(repere)
        repere = nil
    end
end
local function poser_repere(p: Point)
    enlever_repere()
    repere = Nav.add_coord_blip(p.x, p.y, p.z, { style = STYLE })
    a_tracer = p
end
local function tracer_route()
    local p = a_tracer
    if p == nil then
        return
    end
    a_tracer = nil
    if repere ~= nil then
        jeu("MAP::BLIP_ADD_MODIFIER", "i32,u32->b", repere, GARDE_DIST)
        local ok, v = jeu("VISE::_START_GPS_ROUTE_TO_BLIP", "i32,u32,u32,i32->i32", 1, ROSE, 0, repere)
        if ok and v == 1 then
            route = 1
            return
        end
    end
    if Nav.start_gps_route(3, p.x, p.y, p.z, { color = ROSE }) then
        route = 3
    end
end
local function deplacer_repere(x: number, y: number, z: number)
    if repere ~= nil then
        jeu("MAP::SET_BLIP_COORDS", "i32,v3->b", repere, x, y, z)
    end
end
-- en approchant, l'adresse approximative devient un vrai point sur la route
local recal = 0
local function recaler(p: Point, x: number, y: number, z: number, dt: number)
    recal -= dt
    if p.cale or recal > 0 or dist(p.x, p.y, x, y) > 320 then
        return
    end
    recal = 0.7
    local nx, ny, nz, h = noeud(p.x, p.y, z, 130)
    if nx ~= nil then
        p.x, p.y, p.z, p.cap, p.cale = nx, ny :: number, nz :: number, h :: number, true
        poser_repere(p)
    end
end

local troupe = Npc.Director.new({ default_cleanup_mode = "delete" })

-- La course --------------------------------------------------------------------------------
local phase = "hors" -- hors, attente, demande, approche, montee, course, descente, poursuite
local minuteur = 0 -- secondes passees dans la phase
local prochain = 5 -- secondes avant la prochaine demande
local raison = "" -- pourquoi aucune demande n'arrive
local c: any = nil -- la course en cours
local bilan: any = nil -- le resume de la derniere
local bilan_vu = true
local DETOUR = 1.3 -- la route est plus longue que la ligne droite
local info = { dist = 0, prog = 0, msg = "" } -- pour l'affichage
local app_ouverte = false

-- Le point d'arrivee va au bord du trottoir, a droite dans le sens ou on roule ------------------------
local ROULE = { x = nil :: number?, y = 0, dx = 0, dy = 0 } -- direction prise par la voiture
local function chercher_bord(p: Point, s: number): any -- une seule question au jeu par image
    local a, b = p.axe, p.bords[s]
    if b == nil then
        b = { rx = math.cos(p.cap) * s, ry = math.sin(p.cap) * s, pas = 2.5, essai = 0 }
        p.bords[s] = b
    end
    if b.pt ~= nil then
        return b.pt
    end
    if b.limite == nil then -- 1. ou finit la chaussee
        local ok, route = jeu("PATH::IS_POINT_ON_ROAD", "v3->b", a.x + b.rx * b.pas, a.y + b.ry * b.pas, a.z)
        if ok and route == false then
            b.limite = b.pas
        elseif not ok or b.pas >= 14 then
            b.limite, b.vague = 6, true
        else
            b.pas += 1
        end
        return nil
    end
    b.essai += 1
    local loin = ({ 1.5, 4, 8 })[b.essai]
    if loin == nil then -- 3. trottoir inconnu : juste apres la chaussee
        b.pt = { a.x + b.rx * (b.limite + 1), a.y + b.ry * (b.limite + 1), a.z, "bord de la route" }
        return b.pt
    end
    loin += b.limite -- 2. le trottoir, a condition qu'il soit du bon cote
    local ou = buffer.create(16)
    local ok, trouve = jeu("PATH::GET_SAFE_COORD_FOR_PED", "v3,b,buf,i32->b", a.x + b.rx * loin, a.y + b.ry * loin, a.z, true, ou, 16)
    if ok and trouve == true then
        local sx, sy, sz = buffer.readf32(ou, 0) - a.x, buffer.readf32(ou, 4) - a.y, buffer.readf32(ou, 8)
        local cote, long = sx * b.rx + sy * b.ry, sy * b.rx - sx * b.ry
        if cote == cote and cote > math.max(2, b.limite * 0.6) and cote < b.limite + 14 and math.abs(long) < 12 and math.abs(sz - a.z) < 5 then
            if not b.vague then
                cote = math.min(cote, b.limite + 2.5) -- pas trop loin de la voiture
            end
            b.pt = { a.x + b.rx * cote - b.ry * long, a.y + b.ry * cote + b.rx * long, sz, "trottoir" }
        end
    end
    return b.pt
end
local function ranger_a_droite(p: Point, x: number, y: number, dt: number)
    if ROULE.x == nil then
        ROULE.x, ROULE.y = x, y
    end
    local bouge = dist(x, y, ROULE.x :: number, ROULE.y)
    if bouge > 1.5 then
        local saut = bouge > 60
        ROULE.dx, ROULE.dy = if saut then 0 else (x - ROULE.x :: number) / bouge, if saut then 0 else (y - ROULE.y) / bouge
        ROULE.x, ROULE.y = x, y
    end
    local a = p.axe or p
    local d = dist(a.x, a.y, x, y)
    if not p.cale or d > 130 then
        return
    end
    if p.axe == nil then
        a = { x = p.x, y = p.y, z = p.z }
        p.axe, p.bords, p.contre = a, {}, 0
    end
    local ux, uy = -math.sin(p.cap), math.cos(p.cap) -- le sens de la route
    local ex, ey = a.x - x, a.y - y
    local route = ROULE.dx * ux + ROULE.dy * uy
    local voulu: number? = nil
    if math.abs(route) > 0.8 and math.abs(ex * uy - ey * ux) < 14 and ex * ROULE.dx + ey * ROULE.dy > 8 then
        voulu = if route > 0 then 1 else -1 -- on roule sur cette route, vers l'arrivee
    end
    if p.sens == nil then
        local vers = (ex * ux + ey * uy) / math.max(d, 1)
        local avis = if math.abs(vers) > 0.35 then vers else route
        p.sens = voulu or (if avis < -0.35 then -1 else 1)
    elseif voulu ~= nil and voulu ~= p.sens then
        p.contre += dt
        if p.contre > 0.6 then
            p.sens, p.contre = voulu, 0
        end
    else
        p.contre = 0
    end
    if p.pose ~= p.sens then
        local pt = chercher_bord(p, p.sens :: number)
        if pt ~= nil then
            p.x, p.y, p.z, p.pose = pt[1], pt[2], pt[3], p.sens
            deplacer_repere(p.x, p.y, p.z)
            log(string.format("arrivee a droite : %s, a %.1f m du milieu de la route", pt[4], dist(p.x, p.y, a.x, a.y)))
        end
    end
end

local function aller(p: string)
    phase, minuteur = p, 0
end
local dernier_mot = ""
local function parler(cle: string, ...: any)
    if c == nil then
        return
    end
    local t = hasard((MOTS :: any)[cle])
    if t == dernier_mot then -- pas deux fois de suite la meme phrase
        t = hasard((MOTS :: any)[cle])
    end
    dernier_mot = t
    if select("#", ...) > 0 then
        t = string.format(t, ...)
    end
    c.silence = 0
    pcall(function()
        vise.subtitle.show(c.nom .. " : " .. t, 4500)
    end)
end
local function pastille(on: boolean) end
local function duree_attente(): number
    return entre(ATTENTE_MIN, ATTENTE_MAX) * (1 - 0.06 * (niveau() - 1))
end
local function prix_de(km: number): number
    local p = (PRIX_BASE + PRIX_KM * km) * (1 + 0.08 * (niveau() - 1)) * entre(0.92, 1.12)
    local ok, h = jeu("CLOCK::GET_CLOCK_HOURS", "->i32")
    if ok and type(h) == "number" and (h >= 22 or h < 5) then
        p *= 1.25
    end
    return math.floor(p + 0.5)
end

local function creer_demande(x: number, y: number, depart: Point, arrivee: Point)
    local genre = "normal"
    if moi.courses >= 2 and math.random(1, 100) <= CHANCE_PROBLEME then
        genre = hasard({ "fraudeur", "traque", "indecis" })
    end
    local liste = MODELES.normal
    if genre == "fraudeur" or genre == "traque" then
        liste = MODELES.louche
    elseif niveau() >= 4 and math.random() < 0.45 then
        liste = MODELES.chic
    end
    local modele = hasard(liste)
    local femme = string.sub(modele, 3, 3) == "f"
    local km = math.clamp(dist(depart.x, depart.y, arrivee.x, arrivee.y) * DETOUR / 1000, 0.3, COURSE_MAX_KM)
    c = {
        nom = hasard(if femme then PRENOMS.f else PRENOMS.m), modele = modele, genre = genre, chic = liste == MODELES.chic,
        note = if genre == "normal" then entre(4.2, 5) else entre(3.1, 4.4), avatar = math.random(0, 3),
        depart = depart, arrivee = arrivee, km = km, prix = prix_de(km), bonus = 0, confort = 5, silence = 0, chocs = 0, exces = 0,
        essais = 0, ped = nil, veh = nil, dehors = 0, repos = 0,
    }
    bilan, bilan_vu = nil, true
    aller("demande")
    info.dist = dist(x, y, depart.x, depart.y)
    notif("Nouvelle course : " .. c.prix .. " $", c.nom .. ", " .. virgule(c.km) .. " km, à " .. metres(info.dist) .. " de toi", DUREE_DEMANDE)
    sonner()
    pastille(true)
    log(string.format("demande : %s (%s), %.1f km, %d $, %s -> %s%s", c.nom, genre, km, c.prix, depart.nom, arrivee.nom,
        if arrivee.cale then "" else " (route a trouver)"))
end
local function nouvelle_demande(ped: any)
    local x, y, z = position(ped)
    if x == nil then
        return
    end
    local function rien()
        prochain, raison = 6, "Aucun client dans le coin"
    end
    chercher(x, y :: number, z :: number, 130, CLIENT_MAX_M, true, nil, function(depart: Point?)
        if depart == nil then
            return rien()
        end
        chercher(depart.x, depart.y, depart.z, COURSE_MIN_KM * 1000 / DETOUR, COURSE_MAX_KM * 1000 / DETOUR, false, depart.nom, function(arrivee: Point?)
            if arrivee == nil then
                return rien()
            end
            creer_demande(x, y :: number, depart, arrivee)
        end)
    end)
end

local function lacher_client(marche: boolean)
    if c ~= nil and existe(c.ped) then
        jeu("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", c.ped, false)
        if marche then
            jeu("TASK::TASK_WANDER_STANDARD", "h,f32,i32->", c.ped, 0, 0)
        end
        troupe:release(c.ped)
    end
end
local function fin_de_course()
    tache = nil
    enlever_repere()
    pastille(false)
    c = nil
    prochain = duree_attente()
    aller("attente")
end
local function refuser()
    if phase == "demande" then
        fin_de_course()
    end
end
local function accepter()
    if phase ~= "demande" or c == nil then
        return
    end
    pastille(false)
    c.limite = 75 + info.dist * 1.3 / 7
    c.loin, info.prog = math.max(info.dist, 60), 0
    aller("approche")
    poser_repere(c.depart)
    notif("Course acceptée", c.nom .. " t'attend : " .. c.depart.nom, 5)
end
local function rater(texte: string, ma_faute: boolean)
    if c == nil then
        return
    end
    log("course perdue : " .. texte)
    if ma_faute then
        noter(1)
        sauver()
    end
    if existe(c.ped) then
        if c.veh ~= nil and existe(c.veh) and dans(c.ped, c.veh) then
            jeu("TASK::TASK_LEAVE_ANY_VEHICLE", "h,i32,i32->", c.ped, 0, 0)
            lacher_client(false)
        else
            lacher_client(true)
        end
    end
    notif("Course annulée", texte, 6)
    fin_de_course()
end

local function encaisser(ratio: number)
    local etoiles = math.clamp(math.floor(c.confort + 0.5), 1, 5)
    local prix = math.floor(c.prix * ratio + 0.5)
    local pourboire = 0
    if etoiles >= 4 and c.genre ~= "fraudeur" then
        pourboire = math.floor(c.prix * entre(0.05, if c.chic then 0.45 else 0.25) * (etoiles - 3) / 2 + 0.5)
    end
    local total = prix + pourboire + c.bonus
    if total > 0 then
        local ok, solde = jeu("VISE::_ADD_CASH", "u32,i64->i64", 0x96F2DE61, total) -- le portefeuille
        if not ok or type(solde) ~= "number" or solde < 0 then
            ok, solde = jeu("VISE::_BANK_CREDIT", "i64->i64", total)
            log("portefeuille indisponible, versement en banque : " .. tostring(solde))
        end
    end
    local avant = niveau()
    local xp = math.floor(10 + c.km * 12 + (etoiles - 1) * 4 + (if c.genre ~= "normal" then 15 else 0))
    if total == 0 then
        xp = 8
    end
    moi.courses += 1
    moi.gains += total
    moi.xp += xp
    if total > 0 then
        noter(etoiles)
    end
    table.insert(moi.histo, 1, { n = c.nom, l = c.arrivee.nom, g = total, e = if total > 0 then etoiles else 0 })
    while #moi.histo > 6 do
        table.remove(moi.histo)
    end
    sauver()
    bilan = { nom = c.nom, prix = prix, pourboire = pourboire, bonus = c.bonus, total = total, etoiles = etoiles, xp = xp, monte = niveau() > avant, age = 0 }
    bilan_vu = false
    log(string.format("course finie : %d $ (dont %d de pourboire), %d etoiles, +%d XP", total, pourboire, etoiles, xp))
    if total > 0 then
        notif("+" .. total .. " $", c.nom .. " t'a mis " .. etoiles .. (if etoiles > 1 then " étoiles" else " étoile"), 6)
    else
        notif("Client parti sans payer", c.nom .. " a filé. Il sera banni de LeonUber.", 6)
    end
    if bilan.monte then
        notif("Niveau " .. niveau() .. " : " .. NIVEAUX[niveau()][2], "Tes courses rapportent plus.", 7)
    end
end

-- Faire apparaitre le client au bord de la route ---------------------------------------------
local function remplacant(): string -- un autre passant du meme genre, puis un modele sur
    local sexe = string.sub(c.modele, 3, 3)
    if c.essais < 3 then
        for _ = 1, 12 do
            local m = hasard(MODELES.normal)
            if string.sub(m, 3, 3) == sexe and m ~= c.modele then
                return m
            end
        end
    end
    return hasard(if sexe == "f" then MODELES.secours_f else MODELES.secours_m)
end
local function appeler_client(x: number, y: number, z: number)
    if c.demande_ped ~= nil then
        c.age_ped += c.dt
        local ok, etat, ped = jeu("VISE::_CREATE_RESULT", "u32->i32,h", c.demande_ped)
        if ok and etat == 2 and valide(ped) then
            jeu("VISE::_CREATE_RELEASE", "u32->b", c.demande_ped)
            c.demande_ped, c.ped = nil, ped
            troupe:track(ped, "client")
            jeu("ENTITY::SET_ENTITY_VISIBLE", "h,b->", ped, true)
            jeu("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", ped, 255, false)
            jeu("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", ped, true, true)
            jeu("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY", "h,b->b", ped, false)
            jeu("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, true)
            deplacer_repere(c.trottoir[1], c.trottoir[2], c.trottoir[3])
            log("client en place (" .. c.modele .. ")")
        elseif not ok or etat ~= 1 or c.age_ped > 9 then
            jeu("VISE::_CREATE_RELEASE", "u32->b", c.demande_ped)
            log("client pas apparu (" .. c.modele .. ", etat " .. tostring(etat) .. ")")
            c.demande_ped = nil
            c.essais += 1
            c.modele = remplacant()
        end
        return
    end
    if c.essais > 5 then
        return rater("Le client a annulé.", false)
    end
    local p = c.depart
    if c.trottoir == nil then
        -- a droite de la chaussee, puis le trottoir le plus proche si le jeu le connait
        local px, py = p.x + math.cos(p.cap) * 7, p.y + math.sin(p.cap) * 7
        if c.sol == nil then
            local debut = vise.perf.now_ms()
            c.sol = Nav.resolve_ground_z(px, py, p.z, p.z)
            mesurer("hauteur du sol", debut)
            return
        end
        local pz = c.sol
        local ou = buffer.create(16)
        local ok, trouve = jeu("PATH::GET_SAFE_COORD_FOR_PED", "v3,b,buf,i32->b", px, py, pz, true, ou, 16)
        if ok and trouve == true then
            local sx, sy, sz = buffer.readf32(ou, 0), buffer.readf32(ou, 4), buffer.readf32(ou, 8)
            if sx == sx and dist(sx, sy, p.x, p.y) < 24 and math.abs(sz - p.z) < 6 then
                px, py, pz = sx, sy, sz
            end
        end
        c.trottoir = { px, py, pz }
        return
    end
    local t = c.trottoir
    local ok, id = jeu("VISE::_CREATE_PED_TRACKED", "u64,v3,f32->u32", vise.mm3_64(c.modele), t[1], t[2], t[3] + 0.3, Nav.heading_between(t[1], t[2], p.x, p.y))
    if ok and type(id) == "number" and id ~= 0 then
        c.demande_ped, c.age_ped = id, 0
    else
        c.essais += 1
        c.modele = remplacant()
    end
end

-- La conduite est notee ----------------------------------------------------------------------
local function juger(ped: any, veh: any, dt: number)
    c.repos = math.max(0, c.repos - dt)
    c.silence += dt
    local v, sante = vitesse(veh), carrosserie(veh)
    local chute = (c.sante or sante) - sante
    local coup = (c.v or v) - v
    c.v, c.sante = v, sante
    if c.repos <= 0 and (chute > 0.004 or coup > 5) then
        c.chocs += 1
        c.confort -= if chute > 0.03 or coup > 11 then 1 else 0.5
        c.repos = 2.5
        parler("choc")
    end
    c.exces = if v > 38 then c.exces + dt else math.max(0, c.exces - dt) -- 137 km/h
    if c.exces > 4 then
        c.exces = -8
        c.confort -= 0.4
        parler("vite")
    end
    if c.genre ~= "traque" and not c.police and recherche(ped) > 0 then
        c.police = true
        c.confort -= 1
        parler("police")
    end
    c.confort = math.clamp(c.confort, 1, 5)
    if c.silence > 28 and c.bavard ~= 2 then
        c.bavard = (c.bavard or 0) + 1
        parler("route")
    end
end

local function imprevus(ped: any, x: number, y: number, z: number)
    if c.genre == "traque" then
        if c.traque == nil and info.prog > 0.25 then
            c.traque = "oui"
            c.bonus = c.prix
            jeu("PLAYER::SET_PLAYER_WANTED_LEVEL", "h,i32->", ped, ETOILES_POLICE)
            parler("traque")
            notif("Client recherché", "Sème la police avant de le déposer.", 6)
            c.t_traque = 0
        elseif c.traque == "oui" then
            c.t_traque += c.dt
            if c.t_traque > 4 and recherche(ped) == 0 then
                c.traque = "semee"
                parler("libre")
            end
        end
    elseif c.genre == "indecis" and not c.change and info.prog > 0.45 then
        c.change = true
        local moi_c = c
        chercher(x, y, z, 350, 1000, false, c.arrivee.nom, function(autre: Point?)
            if autre == nil or c ~= moi_c or phase ~= "course" then
                return
            end
            local plus = dist(x, y, autre.x, autre.y) * DETOUR / 1000
            c.arrivee = autre
            c.bonus += math.floor(6 + PRIX_KM * plus * 0.8)
            c.longueur, c.prevu = nil, c.prevu + plus * 1000 / 9 + 15
            poser_repere(autre)
            parler("change", (string.gsub(autre.nom, "^Près de ", "")))
        end)
    end
end

-- -1 : sans limite de temps. Avec une limite, le jeu finit par teleporter le client dans la voiture.
local function faire_monter()
    jeu("TASK::TASK_ENTER_VEHICLE", "h,h,i32,i32,f32,i32->", c.ped, c.veh, -1, c.siege, 1.0, 0)
end

local function jouer(ped: any, dt: number)
    minuteur += dt
    c.dt = dt
    local x, y, z = position(ped)
    if x == nil then
        return
    end
    y, z = y :: number, z :: number
    if mort(ped) then
        return rater("Tu es à terre.", false)
    end
    if c.ped ~= nil and phase ~= "poursuite" then
        if not existe(c.ped) then
            c.ped = nil
            return rater("Le client a disparu.", false)
        elseif mort(c.ped) then
            return rater("Ton client est mort. Sérieusement ?", true)
        end
    end
    local veh, siege = ma_voiture(ped)

    if phase == "approche" then
        local p = c.depart
        recaler(p, x, y, z, dt)
        info.dist = dist(x, y, p.x, p.y)
        info.prog = math.clamp(1 - info.dist / c.loin, 0, 1)
        if c.ped == nil and info.dist < 115 then
            appeler_client(x, y, z)
            if phase ~= "approche" then
                return
            end
        end
        if minuteur > c.limite then
            return rater(c.nom .. " en a eu marre d'attendre.", false)
        end
        info.msg = if veh == nil then "Remonte en voiture" elseif siege == nil then "Pas de place pour le client" elseif info.dist < 30 then "Gare-toi près du client" else ""
        if c.ped ~= nil and veh ~= nil and siege ~= nil then
            local cx, cy = position(c.ped)
            if cx ~= nil and dist(x, y, cx, cy :: number) < 16 and vitesse(veh) < 0.8 then
                c.veh, c.siege, c.relance, c.assis = veh, siege, 0, 0
                jeu("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", veh, 1) -- portieres ouvertes
                faire_monter()
                aller("montee")
            end
        end
    elseif phase == "montee" then
        info.msg = "Le client monte, ne bouge pas"
        if not existe(c.veh) then
            return rater("Ta voiture a disparu.", false)
        end
        local ok_e, entre_dedans = jeu("PED::IS_PED_GETTING_INTO_A_VEHICLE", "h->b", c.ped)
        c.assis = if dans(c.ped, c.veh) and not (ok_e and entre_dedans == true) then c.assis + dt else 0
        if c.assis > 0.6 or (c.assis > 0 and minuteur > 30) then
            poser_repere(c.arrivee)
            c.longueur = nil
            c.prevu = c.km * 1000 / 9 + 35
            c.v, c.sante = nil, nil
            aller("course")
            parler("bonjour", (string.gsub(c.arrivee.nom, "^Près de ", "")))
            return
        end
        local cx, cy = position(c.ped)
        if cx ~= nil and dist(x, y, cx, cy :: number) > 26 then -- parti sans lui
            jeu("TASK::CLEAR_PED_TASKS", "h,b,b->", c.ped, false, false)
            c.limite = 60
            return aller("approche")
        end
        if c.assis == 0 and not (ok_e and entre_dedans == true) then
            c.relance += dt
            if c.relance > 14 then -- bloque : il repart vers la portiere
                c.relance = 0
                log("le client n'arrive pas a monter, il reessaie")
                faire_monter()
            end
        end
        if minuteur > 48 then
            return rater(c.nom .. " n'a pas réussi à monter.", false)
        end
    elseif phase == "course" then
        local p = c.arrivee
        recaler(p, x, y, z, dt)
        ranger_a_droite(p, x, y, dt)
        info.dist = dist(x, y, p.x, p.y)
        c.longueur = c.longueur or math.max(info.dist, 60)
        info.prog = math.clamp(1 - info.dist / c.longueur, 0, 1)
        if not dans(c.ped, c.veh) then
            return rater(c.nom .. " est descendu en route.", true)
        end
        if veh == nil or veh ~= c.veh then
            c.dehors += dt
            info.msg = "Remonte en voiture"
            if c.dehors > 25 then
                return rater("Tu as abandonné ton client.", true)
            end
            return
        end
        c.dehors = 0
        juger(ped, veh, dt)
        imprevus(ped, x, y, z)
        local chaud = c.traque == "oui"
        info.msg = if chaud then "Sème la police !" elseif info.dist < 40 then "Gare-toi à droite" else ""
        if info.dist < 20 and vitesse(veh) < 0.8 and not chaud then
            if minuteur > c.prevu * 1.7 then
                c.confort = math.max(1, c.confort - 1)
            end
            enlever_repere()
            jeu("TASK::TASK_LEAVE_ANY_VEHICLE", "h,i32,i32->", c.ped, 0, 0)
            if c.genre == "fraudeur" then
                parler("fraude")
            else
                parler(if c.confort >= 3.8 then "bien" elseif c.confort >= 2.3 then "moyen" else "nul")
            end
            aller("descente")
        end
    elseif phase == "descente" then
        info.msg = "Le client descend"
        local dehors = not existe(c.veh) or not dans(c.ped, c.veh)
        c.sorti = if dehors then (c.sorti or 0) + dt else 0
        if dehors and c.sorti < 1.4 then
            return -- on le laisse finir de sortir
        elseif dehors then
            if c.genre == "fraudeur" then
                jeu("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", c.ped, false)
                Npc.set_flee_from_player(c.ped)
                notif("Il part sans payer !", "Descends et rattrape-le.", 6)
                local fx, fy, fz = position(c.ped)
                if fx ~= nil then
                    repere = Nav.add_coord_blip(fx, fy :: number, fz :: number, { style = STYLE })
                end
                c.suivi = 0
                return aller("poursuite")
            end
            encaisser(1)
            lacher_client(true)
            return fin_de_course()
        elseif minuteur > 22 then -- vraiment coince
            jeu("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", c.ped, false, false)
        elseif minuteur > 8 and not c.redescend then
            c.redescend = true
            log("le client n'arrive pas a descendre, il reessaie")
            jeu("TASK::TASK_LEAVE_ANY_VEHICLE", "h,i32,i32->", c.ped, 0, 0)
        end
    elseif phase == "poursuite" then
        local cx, cy, cz = nil, nil, nil
        if existe(c.ped) and not mort(c.ped) then
            cx, cy, cz = position(c.ped)
        end
        if cx == nil then
            c.prix = 0
            encaisser(0)
            lacher_client(false)
            return fin_de_course()
        end
        info.dist = dist(x, y, cx, cy :: number)
        info.msg = "Rattrape-le à pied !"
        c.suivi += dt
        if c.suivi > 0.25 then
            c.suivi = 0
            deplacer_repere(cx, cy :: number, cz :: number)
        end
        if info.dist < 2.6 and veh == nil and minuteur > 1.5 then
            jeu("TASK::CLEAR_PED_TASKS", "h,b,b->", c.ped, false, false)
            parler("rattrape")
            c.bonus += math.floor(c.prix * 0.3)
            encaisser(1)
            lacher_client(true)
            return fin_de_course()
        elseif minuteur > 60 or info.dist > 130 then
            encaisser(0)
            lacher_client(false)
            return fin_de_course()
        end
    end
end

-- Telephone range : fleche haut ou Y accepte, fleche bas ou N refuse ------------------------------
local PHONE, HAUT, BAS, KLAXON = 0x4CF871D0, 0x0DC15ADD, 0xB1DA5574, 0x63A0D258
local haut_tenu = false
local function commande(cmd: number): boolean
    local ok, v = jeu("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, cmd)
    return ok and v == true
end
local function haut_enfonce(): boolean
    return vise.input.is_down("Y") or vise.input.pad_is_down("DPAD_UP") or commande(PHONE) or commande(HAUT)
end
local function reponse_rapide(): string?
    local tel = telephone()
    if app_ouverte or tel == nil or tel.is_open() then
        c.rh, c.rb = nil, nil
        return nil
    end
    local n = vise.input.is_down("N")
    local haut, bas = haut_enfonce(), n or vise.input.pad_is_down("DPAD_DOWN") or commande(BAS)
    jeu("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, PHONE, true) -- haut sort aussi le telephone : pas cette fois
    if n then
        jeu("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, KLAXON, true)
    end
    local oui, non = haut and c.rh == false, bas and c.rb == false -- une touche deja enfoncee ne compte pas
    c.rh, c.rb = haut, bas
    if oui then
        haut_tenu = true
        return "oui"
    end
    return if non then "non" else nil
end

local function service(dt: number)
    if phase == "hors" then
        return
    end
    local ped = joueur()
    if ped == nil then
        return
    end
    tracer_route()
    if tache ~= nil then
        avancer_recherche()
    end
    if bilan ~= nil then
        bilan.age += dt
        if bilan.age > 25 then
            bilan_vu = true
        end
    end
    if phase == "attente" then
        minuteur += dt
        if minuteur < 0.5 then
            return
        end
        minuteur = 0
        local veh, siege = ma_voiture(ped)
        raison = if en_mission() then "En pause : mission en cours" elseif recherche(ped) > 0 then "Sème d'abord la police"
            elseif veh == nil then "Monte dans une voiture" elseif siege == nil then "Aucune place passager libre" else ""
        if raison ~= "" then
            return
        end
        prochain -= 0.5
        if prochain <= 0 and tache == nil then
            nouvelle_demande(ped)
        end
    elseif phase == "demande" then
        minuteur += dt
        local rep = reponse_rapide()
        if rep == "oui" then
            accepter()
        elseif rep == "non" then
            refuser()
        elseif minuteur > DUREE_DEMANDE then
            fin_de_course()
        end
    else
        if haut_tenu then
            haut_tenu = haut_enfonce()
            jeu("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, PHONE, true)
        end
        jouer(ped, dt)
    end
end

-- Le telephone : boutons ---------------------------------------------------------------------
local COMMANDES_TEL = {
    0x911CB09E, 0x0DC15ADD, 0x6319DB71, 0x4403F97F, 0xB1DA5574, 0x05CA7C52, 0xAD7FCC5B, 0x1AF81D9E, 0xA65EBAB4, 0x65F9EC5B, 0x82A9B758,
    0xDEB34313, 0x43DBF61F, 0x37933367, 0xC7B5340A, 0x308588E6, 0x22A3B800, 0x156F7119, 0xD596CFB0, 0x771D6E13, 0x7C0162C0, 0x4CF871D0,
    0xD2EE3B1E, 0x82196002, 0x3ABBE990, 0xD25EFDCD, 0xDC264018, 0xDD833287, 0xD2C28BB4, 0xBE354011, 0xCB4E1798, 0x47CD0F3B,
}
local BOUTONS = {
    ok = { touches = { "ENTER" }, manette = "A", jeu = { 0x37933367, 0x43DBF61F, 0xC7B5340A } },
    retour = { touches = { "BACKSPACE", "R" }, manette = "B", jeu = { 0x22A3B800, 0x308588E6, 0x156F7119 } },
    gauche = { touches = { "LEFT" }, manette = "DPAD_LEFT", jeu = { 0x1AF81D9E, 0xAD7FCC5B, 0xA65EBAB4 } },
    droite = { touches = { "RIGHT" }, manette = "DPAD_RIGHT", jeu = { 0x82A9B758, 0x65F9EC5B, 0xDEB34313 } },
    haut = { touches = { "UP" }, manette = "DPAD_UP", jeu = {} },
    bas = { touches = { "DOWN" }, manette = "DPAD_DOWN", jeu = {} },
}
local avant: { [string]: boolean } = {}
local manette = false
local function enfonce(nom: string): boolean
    local b = BOUTONS[nom]
    for _, t in b.touches do
        if vise.input.is_down(t) then
            manette = false
            return true
        end
    end
    if vise.input.pad_is_down(b.manette) then
        manette = true
        return true
    end
    for _, cmd in b.jeu do -- une manette que VISE ne voit pas, le jeu la voit
        local ok, v = jeu("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, cmd)
        if ok and v == true then
            return true
        end
    end
    return false
end
local function appui(nom: string): boolean
    local la, deja = enfonce(nom), avant[nom]
    avant[nom] = la
    return la and deja == false -- deja enfonce a l'ouverture : ne compte pas
end
local function bloquer_tel()
    for _, cmd in COMMANDES_TEL do
        jeu("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, cmd, false)
    end
end

-- Le telephone : l'ecran ----------------------------------------------------------------------
local W, H = 690, 1206
local K = 1080 / H
local age, calme, tenu, temps = 0, 0, false, 0
local ecran = { id = nil :: number?, tel = nil :: any, origine = nil :: number?, actif = false, images = 0, liberer = nil :: number? }
local onglet, choix, confirme = "accueil", 1, 0
local vue_avant, vue_age = "", 0

local function tel_en_main(): any
    local ped = joueur()
    if ped == nil then
        return nil
    end
    local ok_m, modele = jeu("MOBILE::_GET_MOBILE_PHONE_MODEL_FOR_PED", "h->u64", ped)
    for _, main in { "RIGHT", "LEFT" } do
        local ok_o, objet = jeu("ENTITY::_GET_ENTITY_ATTACHED_TO_PED_" .. main .. "_HAND", "h->h", ped)
        if ok_m and ok_o and valide(objet) then
            local ok_e, m = jeu("ENTITY::GET_ENTITY_MODEL", "h->u64", objet)
            if ok_e and m == modele then
                return objet
            end
        end
    end
    return nil
end
local function montrer(id: number?)
    jeu("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", ecran.tel, 0, id)
end
local function liberer()
    if ecran.id ~= nil then
        jeu("GRAPHICS::_DEALLOCATE_RENDER_TARGET", "i32->", ecran.id)
    end
    ecran = { id = nil, tel = nil, origine = nil, actif = false, images = 0, liberer = nil }
end
local function rendre()
    if ecran.actif and valide(ecran.tel) then
        montrer(ecran.origine)
    end
    ecran.actif = false
    ecran.liberer = 0.5 -- le jeu s'en sert encore une image ou deux
end
local function fermer(pourquoi: string)
    if app_ouverte then
        app_ouverte, calme, tenu = false, 0.3, pourquoi == "retour"
        rendre()
        log("appli fermee : " .. pourquoi)
    end
end
local function ouvrir()
    if ecran.id ~= nil then
        liberer()
    end
    app_ouverte, age, avant, onglet, choix, confirme = true, 0, {}, "accueil", 1, 0
    log("appli ouverte")
end
local function brancher()
    if ecran.id == nil then
        local tel = tel_en_main()
        if tel == nil then
            if age > 1.5 then
                fermer("telephone introuvable")
            end
            return
        end
        local ok, id = jeu("GRAPHICS::_ALLOCATE_RENDER_TARGET", "i32,i32,i32,b->i32", W, H, 28, false)
        if not ok or type(id) ~= "number" or id <= 0 then
            return fermer("pas d'ecran de dessin (" .. tostring(id) .. ")")
        end
        ecran.id, ecran.tel = id, tel
    elseif ecran.images >= 3 then
        local ok, id = jeu("HUD::_GET_ENTITY_RENDER_TARGET_ID", "h,i32->i32", ecran.tel, 0)
        if ok and type(id) == "number" and id > 0 and id ~= ecran.id then
            ecran.origine, ecran.actif = id, true
            montrer(ecran.id)
        elseif age > 3 then
            fermer("ecran du telephone introuvable (" .. tostring(id) .. ")")
        end
    elseif age > 4 then
        fermer("dessin impossible (" .. tostring(Draw.backend()) .. ")")
    end
end

-- Le telephone : le dessin ----------------------------------------------------------------------
local FP_W, FP_H = 2048, 804
local P = {
    large = { 2, 2, 634, 112 },
    large_on = { 640, 2, 666, 144 },
    gris = { 1310, 2, 634, 88 },
    gris_on = { 2, 150, 666, 120 },
    demi = { 672, 150, 307, 120 },
    demi_gris = { 983, 150, 307, 120 },
    demi_on = { 1294, 150, 339, 152 },
    hors = { 1637, 150, 270, 50 },
    ligne = { 2, 306, 270, 50 },
    etoile = { 276, 306, 56, 56 },
    etoile0 = { 336, 306, 56, 56 },
    avatar0 = { 396, 306, 132, 132 },
    avatar1 = { 532, 306, 132, 132 },
    avatar2 = { 668, 306, 132, 132 },
    avatar3 = { 804, 306, 132, 132 },
    onde = { 940, 306, 300, 300 },
    barre = { 1244, 306, 560, 18 },
    auto = { 1808, 306, 104, 56 },
    t_entree = { 1916, 306, 104, 46 },
    t_r = { 2, 610, 46, 46 },
    t_v = { 52, 610, 46, 46 },
    t_h = { 102, 610, 46, 46 },
    p_v = { 152, 610, 46, 46 },
    p_h = { 202, 610, 46, 46 },
    p_x = { 252, 610, 46, 46 },
    p_o = { 302, 610, 46, 46 },
    pin = { 352, 610, 240, 190 },
}
local feuilles: { [string]: any } = {}
local BLANC, GRIS, ROSE_T, BLEU_T, VERT_T, OR_T = { 255, 255, 255 }, { 176, 166, 205 }, { 255, 90, 205 }, { 96, 200, 255 }, { 90, 255, 180 }, { 255, 206, 70 }

local function fond(n: number)
    local f = feuilles[if n <= 3 then "ecran1" else "ecran2"]
    local u = ((n - 1) % 3) * 682 + 1
    Draw.image(f, 0, 0, W * K, H * K, { 255, 255, 255, 1 }, { u / 2048, 0, (u + 680) / 2048, 1 })
end
local function im(nom: string, x: number, y: number, a: number?, lw: number?, lh: number?, part: number?)
    local p = P[nom]
    local q = part or 1
    Draw.image(feuilles.pieces, x * K, y * K, (lw or p[3]) * q * K, (lh or p[4]) * K, { 255, 255, 255, a or 1 },
        { p[1] / FP_W, p[2] / FP_H, (p[1] + p[3] * q) / FP_W, (p[2] + p[4]) / FP_H })
end
-- cap : hauteur des majuscules en pixels ; y : leur haut
local function txt(t: string, x: number, y: number, cap: number, coul: { number }?, cote: string?, max: number?, face: string?, a: number?)
    local f = face or "bold"
    local taille = Draw.cap_size(cap * K, f)
    local m = coul or BLANC
    if max ~= nil then
        local l = Draw.measure(t, taille, f) / K
        if l > max and l < max * 1.35 then -- un peu trop long : plus petit, sinon coupe
            taille *= max / l
        end
    end
    Draw.text(t, x * K, y * K, { size = taille, face = f, color = { m[1], m[2], m[3], a or 1 }, capline = true, align = cote, max_width = if max ~= nil then max * K else nil })
end
local function etoiles(n: number, x: number, y: number, t: number, pas: number)
    for i = 1, 5 do
        im(if i <= n then "etoile" else "etoile0", x + (i - 1) * pas, y, 1, t, t)
    end
end
local function bouton(sorte: string, t: string, x: number, y: number, actif: boolean)
    local p = P[sorte]
    im(sorte, x, y)
    if actif then
        im((string.gsub(sorte, "_gris", "")) .. "_on", x - 16, y - 16, 0.75 + 0.25 * math.sin(temps * 4))
    end
    txt(t, x + p[3] / 2, y + p[4] / 2 - 11, 23, BLANC, "center", p[3] - 40)
end
local function entete(titre: string)
    txt(titre, 140, 64, 24, BLANC, nil, 380)
    local ok_h, h = jeu("CLOCK::GET_CLOCK_HOURS", "->i32")
    local ok_m, m = jeu("CLOCK::GET_CLOCK_MINUTES", "->i32")
    if ok_h and ok_m and type(h) == "number" and type(m) == "number" then
        txt(string.format("%02d:%02d", h, m), 660, 66, 20, GRIS, "right")
    end
end
local function aide(ok: string?, nav: string?, retour: string)
    local x, y = 40, 1132
    local function une(nom: string, t: string)
        im(nom, x, y)
        x += P[nom][3] + 12
        txt(t, x, y + 15, 16, BLANC)
        x += Draw.measure(t, Draw.cap_size(16 * K, "bold"), "bold") / K + 28
    end
    if ok ~= nil then
        une(if manette then "p_x" else "t_entree", ok)
    end
    if nav ~= nil then
        une((if manette then "p_" else "t_") .. nav, "Choisir")
    end
    une(if manette then "p_o" else "t_r", retour)
end
local function client(y: number, r: number, cx: number)
    local cy = y
    im("avatar" .. c.avatar, cx - r, cy - r, 1, r * 2, r * 2)
    txt(string.sub(c.nom, 1, 1), cx, cy - r * 0.33, r * 0.66, BLANC, "center")
    txt(c.nom, cx + r + 28, cy - 44, 30, BLANC, nil, 300)
    im("etoile", cx + r + 24, cy + 8, 1, 38, 38)
    txt(virgule(c.note), cx + r + 70, cy + 17, 20, OR_T)
end

local function vue(): string
    if not bilan_vu and bilan ~= nil then
        return "resume"
    elseif phase == "demande" then
        return "demande"
    elseif phase == "attente" then
        return "recherche"
    elseif phase ~= "hors" then
        return "course"
    end
    return onglet
end

local VUES: { [string]: () -> () } = {}
function VUES.accueil()
    fond(1)
    entete("Chauffeur")
    im("hors", 210, 478)
    txt("Hors ligne", 262, 494, 17, GRIS)
    for i, t in { { virgule(ma_note()), "Note" }, { tostring(moi.courses), "Courses" }, { tostring(moi.gains) .. " $", "Gains" } } do
        local x = 125 + (i - 1) * 220
        txt(t[1], x, 592, 34, if i == 1 then OR_T else BLANC, "center", 164)
        txt(t[2], x, 658, 17, GRIS, "center")
    end
    local n = niveau()
    local suite = NIVEAUX[n + 1]
    txt("Niveau " .. n .. " : " .. NIVEAUX[n][2], 56, 762, 21, BLANC, nil, 380)
    txt(if suite then moi.xp .. " / " .. suite[1] .. " XP" else moi.xp .. " XP", 634, 764, 17, GRIS, "right")
    local part = if suite then (moi.xp - NIVEAUX[n][1]) / (suite[1] - NIVEAUX[n][1]) else 1
    if part > 0.02 then
        im("barre", 56, 818, 1, 578, 18, part)
    end
    bouton("large", "Passer en ligne", 28, 892, choix == 1)
    bouton("gris", "Mes courses", 28, 1024, choix == 2)
    aide("Valider", "v", "Quitter")
end
function VUES.historique()
    fond(6)
    entete("Mes courses")
    txt(moi.courses .. " courses, " .. moi.gains .. " $ gagnés", 345, 156, 19, GRIS, "center", 620)
    if #moi.histo == 0 then
        txt("Aucune course pour l'instant", 345, 262, 19, GRIS, "center")
    end
    for i, l in moi.histo do
        local y = 206 + (i - 1) * 150
        txt(tostring(l.n), 56, y + 32, 23, BLANC, nil, 300)
        txt(tostring(l.l), 56, y + 80, 16, GRIS, nil, 380)
        txt((if l.g > 0 then "+" else "") .. tostring(l.g) .. " $", 634, y + 32, 25, if l.g > 0 then VERT_T else ROSE_T, "right")
        if l.e > 0 then
            etoiles(l.e, 494, y + 74, 28, 28)
        end
    end
    aide(nil, nil, "Retour")
end
function VUES.recherche()
    fond(2)
    entete("En ligne")
    for i = 0, 2 do
        local t = (temps * 0.4 + i / 3) % 1
        local r = 90 + 230 * t
        im("onde", 345 - r, 470 - r, (1 - t) * 0.9, r * 2, r * 2)
    end
    im("ligne", 210, 146)
    txt("En service", 262, 162, 17, VERT_T)
    txt("Recherche de clients" .. string.rep(".", 1 + math.floor(temps * 2) % 3), 176, 800, 24, BLANC)
    txt(if raison ~= "" then raison else "Continue à rouler, on te prévient", 345, 844, 17, if raison ~= "" then ROSE_T else GRIS, "center", 600)
    txt("Note " .. virgule(ma_note()), 60, 924, 21, OR_T)
    txt(moi.courses .. " courses", 345, 924, 21, BLANC, "center")
    txt(moi.gains .. " $", 630, 924, 21, VERT_T, "right")
    bouton("gris", "Passer hors ligne", 28, 1018, true)
    aide("Valider", nil, "Quitter")
end
function VUES.demande()
    fond(3)
    entete("Nouvelle course !")
    local reste = math.clamp(1 - minuteur / DUREE_DEMANDE, 0, 1)
    if reste > 0.02 then
        im("barre", 28, 140, 1, 634, 12, reste)
    end
    client(272, 66, 128)
    txt("à " .. metres(info.dist), 636, 262, 20, BLEU_T, "right")
    txt("Prise en charge", 126, 424, 15, GRIS)
    txt(c.depart.nom, 126, 456, 22, BLANC, nil, 510)
    txt(c.depart.quartier, 126, 496, 16, GRIS, nil, 510)
    txt("Destination", 126, 560, 15, GRIS)
    txt(c.arrivee.nom, 126, 592, 22, BLANC, nil, 510)
    txt(c.arrivee.quartier, 126, 632, 16, GRIS, nil, 510)
    txt(c.prix .. " $", 64, 748, 50, BLANC)
    txt(virgule(c.km) .. " km", 630, 742, 26, BLEU_T, "right")
    txt("environ " .. math.max(1, math.floor(c.km * 1000 / 11 / 60 + 0.7)) .. " min", 630, 792, 18, GRIS, "right")
    bouton("demi", "Accepter", 28, 890, choix == 1)
    bouton("demi_gris", "Refuser", 355, 890, choix == 2)
    aide("Valider", "h", "Quitter")
end
function VUES.course()
    fond(4)
    entete(if phase == "course" then "En route" elseif phase == "poursuite" then "Client en fuite !" elseif phase == "descente" then "Arrivée" else "Prise en charge")
    client(232, 56, 112)
    txt("+" .. (c.prix + c.bonus) .. " $", 634, 220, 28, VERT_T, "right")
    txt(metres(info.dist), 345, 392, 62, BLANC, "center", 560)
    txt(if info.msg ~= "" then info.msg else "avant " .. (if phase == "course" then "la destination" else "le client"), 345, 476, 18, if info.msg ~= "" then ROSE_T else GRIS, "center", 560)
    local part = if phase == "course" or phase == "approche" then info.prog else 1
    if part > 0.02 then
        im("barre", 64, 520, 1, 562, 16, part)
    end
    im("auto", 64 + part * 500 - 20, 486 + 14, 1, 82, 44)
    local p = if phase == "course" or phase == "descente" or phase == "poursuite" then c.arrivee else c.depart
    txt(p.nom, 126, 632, 23, BLANC, nil, 510)
    txt(p.quartier, 126, 676, 16, GRIS, nil, 510)
    txt("Course", 60, 772, 16, GRIS)
    txt(virgule(c.km) .. " km", 60, 818, 30, BLANC)
    txt("Satisfaction", 387, 772, 16, GRIS)
    etoiles(math.floor(c.confort + 0.5), 382, 808, 46, 50)
    if phase == "approche" then
        local r = math.max(0, math.floor(c.limite - minuteur))
        txt("Le client attend encore " .. string.format("%d:%02d", r // 60, r % 60), 345, 936, 18, if r < 30 then ROSE_T else GRIS, "center")
    elseif c.bonus > 0 then
        txt("Bonus : +" .. c.bonus .. " $", 345, 936, 20, VERT_T, "center")
    end
    if phase == "approche" or phase == "course" then
        bouton("gris", if confirme > 0 then "Appuie encore pour annuler" else "Annuler la course", 28, 1018, true)
        aide("Valider", nil, "Quitter")
    else
        aide(nil, nil, "Quitter")
    end
end
function VUES.resume()
    fond(5)
    local b = bilan
    entete("Course terminée")
    local t = math.min(1, b.age / 0.9)
    txt((if b.total > 0 then "+" else "") .. math.floor(b.total * t + 0.5) .. " $", 345, 208, 84, if b.total > 0 then BLANC else ROSE_T, "center", 600)
    if b.total > 0 then
        etoiles(b.etoiles, 175, 338, 60, 70)
    else
        txt("Parti sans payer", 345, 350, 24, GRIS, "center")
    end
    for i, l in { { "Course", b.prix }, { "Pourboire", b.pourboire }, { "Bonus", b.bonus } } do
        local y = 468 + (i - 1) * 86
        txt(l[1], 60, y, 21, GRIS)
        txt(l[2] .. " $", 630, y, 23, BLANC, "right")
    end
    local n = niveau()
    local suite = NIVEAUX[n + 1]
    txt(if b.monte then "Niveau supérieur : " .. NIVEAUX[n][2] else "Niveau " .. n, 56, 750, 21, if b.monte then OR_T else BLANC, nil, 420)
    txt("+" .. b.xp .. " XP", 634, 752, 19, BLEU_T, "right")
    local part = if suite then (moi.xp - NIVEAUX[n][1]) / (suite[1] - NIVEAUX[n][1]) else 1
    if part > 0.02 then
        im("barre", 56, 806, 1, 578, 18, part)
    end
    bouton("large", "Continuer", 28, 900, true)
    aide("Valider", nil, "Retour")
end

local function valider(v: string)
    if v == "accueil" then
        if choix == 1 then
            prochain = 5
            aller("attente")
            log("en ligne")
        else
            onglet = "historique"
        end
    elseif v == "recherche" then
        aller("hors")
        onglet, choix = "accueil", 1
        log("hors ligne")
    elseif v == "demande" then
        if choix == 1 then
            accepter()
        else
            refuser()
        end
    elseif v == "course" and (phase == "approche" or phase == "course") then
        if confirme > 0 then
            confirme = 0
            rater("Tu as annulé la course.", true)
        else
            confirme = 4
        end
    elseif v == "resume" then
        bilan_vu = true
    end
end

local function peindre(dt: number, v: string)
    Draw.begin_frame(dt)
    local pret = Draw.backend() == "game"
    for _, nom in { "ecran1", "ecran2", "pieces" } do
        if pret and feuilles[nom] == nil then
            feuilles[nom] = Draw.picture("leonuber/" .. nom .. ".png", "leonuber_" .. nom)
            pret = feuilles[nom] ~= nil
        end
    end
    if not pret then
        Draw.end_frame()
        return
    end
    Draw.set_screen(W, H)
    jeu("HUD::SET_TEXT_RENDER_ID", "i32->", ecran.id)
    local ok, err = pcall(VUES[v])
    jeu("HUD::SET_TEXT_RENDER_ID", "i32->", 0) -- toujours rendre l'image du jeu
    Draw.end_frame()
    if ok then
        ecran.images += 1
    else
        fermer("erreur de dessin (" .. v .. ") " .. tostring(err))
    end
end

-- La tuile sur l'accueil du telephone ---------------------------------------------------------------
local tuile: number?, essai, dit = nil, 1, nil :: string?
pastille = function(on: boolean)
    local tel = telephone()
    if tuile ~= nil and tel ~= nil and type(tel.app_dot) == "function" then
        pcall(tel.app_dot, tuile, on)
    end
end
local function poser_tuile()
    local tel = telephone()
    if tel == nil then
        return
    end
    local cle, pourquoi = vise.gameui.picture_load("leonuber/icone.png", "leonuber_icone")
    local id: any = nil
    if type(cle) == "string" then
        icone = cle
        id, pourquoi = tel.app_add("leonuber", "LeonUber", cle)
    end
    if type(id) == "number" then
        tuile = id
        log("appli ajoutee au telephone")
    elseif dit ~= tostring(pourquoi) then
        dit = tostring(pourquoi)
        log("tuile en attente : " .. dit)
    end
end

-- Chaque image -----------------------------------------------------------------------------------------
local panne, charge = 0, 6
vise.on_tick(function(dt: number)
    dt = math.clamp(dt, 0, 0.1)
    temps += dt
    if not vise.native.available() then
        return
    end
    Nav.tick()

    if panne < 3 then
        local ok, err = pcall(service, dt)
        if not ok then
            panne += 1
            log("erreur (" .. phase .. ") : " .. tostring(err))
            if c ~= nil then
                pcall(lacher_client, true)
            end
            pcall(fin_de_course)
            if panne >= 3 then
                aller("hors")
                notif("LeonUber est en panne", "Regarde vise.log et relance le jeu.", 8)
            end
        end
    end
    if ecran.liberer ~= nil then
        ecran.liberer -= dt
        if ecran.liberer <= 0 then
            liberer()
        end
    end
    local tel = telephone()
    if tuile == nil then
        essai -= dt
        if essai <= 0 then
            essai = 3
            poser_tuile()
        end
    elseif tel ~= nil then
        local id, err = tel.app_poll(tuile)
        if id == tuile and not app_ouverte then
            ouvrir()
        elseif err == "not_found" then
            tuile = nil
        end
    end

    if not app_ouverte and tuile ~= nil and charge > 0 then -- les images se chargent une par une, avant l'ouverture
        charge -= dt
        if charge <= 0 then
            for _, nom in { "ecran1", "ecran2", "pieces" } do
                if feuilles[nom] == nil then
                    feuilles[nom] = Draw.picture("leonuber/" .. nom .. ".png", "leonuber_" .. nom)
                    charge = 1.5
                    break
                end
            end
        end
    end
    if not app_ouverte then
        calme = math.max(0, calme - dt)
        tenu = tenu and enfonce("retour")
        if calme > 0 or tenu then
            bloquer_tel() -- l'appui qui a ferme l'appli ne doit pas ranger le telephone
        end
        return
    end

    age += dt
    confirme = math.max(0, confirme - dt)
    if tel == nil or not tel.is_open() then
        return fermer("telephone range")
    elseif ecran.tel ~= nil and not valide(ecran.tel) then
        return fermer("telephone change")
    end
    local ok, retour = appui("ok"), appui("retour") -- a lire avant de bloquer les commandes
    local plus, moins = appui("droite") or appui("bas"), appui("gauche") or appui("haut")
    bloquer_tel()
    if not ecran.actif then
        brancher()
        if not app_ouverte then
            return
        end
    end
    local v = vue()
    vue_age += dt
    if v ~= vue_avant then
        vue_avant, vue_age, choix, confirme = v, 0, 1, 0
    end
    if v == "accueil" or v == "demande" then
        if plus then
            choix = 2
        elseif moins then
            choix = 1
        end
    else
        choix = 1
    end
    if retour then
        if v == "historique" then
            onglet = "accueil"
        elseif v == "resume" then
            bilan_vu = true
        else
            return fermer("retour")
        end
    elseif ok and ecran.actif and vue_age > 0.5 then -- un ecran qui vient de changer n'avale pas l'appui
        valider(v)
    end
    if ecran.id ~= nil then
        peindre(dt, vue())
    end
end)

vise.on_unload(function()
    app_ouverte = false
    rendre()
    liberer()
    pcall(enlever_repere)
    if c ~= nil and c.demande_ped ~= nil then
        jeu("VISE::_CREATE_RELEASE", "u32->b", c.demande_ped)
    end
    local tel = telephone()
    if tuile ~= nil and tel ~= nil then
        tel.app_remove(tuile)
    end
end)
log("version 3 prete, " .. #LIEUX .. " adresses")
