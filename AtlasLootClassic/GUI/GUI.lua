local ALName, ALPrivate = ...
local _G = getfenv(0)
local AtlasLoot = _G.AtlasLoot
local GUI = {}
local AL = AtlasLoot.Locales
local ContentPhase = AtlasLoot.Data.ContentPhase
local ALIL = AtlasLoot.IngameLocales
local Favourites

local LibSharedMedia = LibStub("LibSharedMedia-3.0")

AtlasLoot.GUI = GUI
local SoundData = AtlasLoot.ItemDB.SoundData

-- lua
local type, tonumber, tostring = type, tonumber, tostring
local tab_insert = table.insert
local str_format = string.format

local CLASS_ICON_PATH = ALPrivate.CLASS_ICON_PATH
local CLASS_SORT = ALPrivate.CLASS_SORT

-- AL functions
local GetAlTooltip = AtlasLoot.Tooltip.GetTooltip

local GUI_CREATED = false
local FIRST_SHOW = true
local PLAYER_CLASS, PLAYER_CLASS_FN
local TT_ENTRY = "|cFFCFCFCF%s:|r %s"

local LOADER_STRING = "GUI_LOADING"
local TT_INFO_ENTRY = "|cFFCFCFCF%s:|r %s"

local RIGHT_SELECTION_ENTRYS = {
    DIFF_MAX = 4,
    DIFF_MIN = 2,
    DIFF_DEFAULT = 2,
    BOSS_MAX = 24,
}

local db
local LoadAtlasLootModule

local function OnFavouritesAddonLoad(addon, enabled)
    Favourites = enabled and addon or nil
end

local function UpdateFrames(noPageUpdate, forceContentUpdate)
    local moduleData = AtlasLoot.ItemDB:Get(db.selected[1])
    if not moduleData then return end
    local dataID = db.selected[2]
    local bossID = db.selected[3]
    if not GUI.frame.contentFrame.shownFrame then
        GUI.ItemFrame:Show()
    end
    local frame, contentFrame = GUI.frame, GUI.frame.contentFrame
    local contentName, contentIndex, contentColor = moduleData[dataID]:GetContentType()
    contentColor = contentColor or ATLASLOOT_UNKNOWN_COLOR

    -- Set Boss name
    contentFrame.title.txt = moduleData[dataID]:GetNameForItemTable(bossID)
    contentFrame.title:SetText(contentFrame.title.txt)

    -- refresh background info
    GUI.lastBgInfo = GUI.curBgInfo
    GUI.curBgInfo = {
        contentColor, 	-- color of topBg
        moduleData[dataID].items[bossID].BgImage and moduleData[dataID].items[bossID].BgImage or (moduleData[dataID].BgImage and moduleData[dataID].BgImage or nil),	-- background image
    }

    GUI.RefreshContentBackGround()

    -- MODEL: Prefer the encounter's actual NPC entry IDs from the Wrath data.
    -- This lets multi-creature encounters expose every boss/variant in the model selector.
    local modelEntry = moduleData[dataID].items[bossID]
    local bossName = moduleData[dataID]:GetNameForItemTable(bossID)
    local modelIDs = modelEntry.DisplayIDs
    local modelCreatureID = modelEntry.npcID or modelEntry.ObjectID

    -- Explicit paths derived from the supplied creature_template + DBC chain.
    local knownModelPaths = {
        [15928] = "Creature/FleshTitan/FleshTitan.mdx",
        [15931] = "Creature/FleshGiant/FleshGiant.mdx",
        [15932] = "Creature/UndeadBeast/UndeadBeast.mdx",
        [15936] = "Creature/Necromancer/Necromancer.mdx",
        [15952] = "Creature/GiantSpider/GiantSpider.mdx",
        [15956] = "Creature/CryptLord/CryptLord.mdx",
        [15989] = "Creature/FrostWurm/FrostWurm.mdx",
        [15990] = "Creature/KelThuzad/KelThuzad.mdx",
        [16011] = "Creature/FungalMonster/FungalMonster.mdx",
        [16028] = "Creature/FleshGolem/FleshGolem.mdx",
        [16060] = "Creature/Necromancer/Necromancer.mdx",
        [16062] = "Creature/MOUNTEDDEATHKNIGHT/MountedDeathKnight_Mograine.mdx",
        [16063] = "Creature/MOUNTEDDEATHKNIGHT/MountedDeathKnight_Zeliek.mdx",
        [16064] = "Creature/MOUNTEDDEATHKNIGHT/MountedDeathKnight_Korthazz.mdx",
        [16065] = "Creature/MOUNTEDDEATHKNIGHT/MountedDeathKnight_Blaumeux.mdx",
        [23953] = "Creature/VampyrBloodPrince/VampyrBloodPrince.mdx",
        [24201] = "Creature/Necromancer/Necromancer.mdx",
        [26529] = "Creature/FleshGolem/FleshGolem.mdx",
        [26530] = "Creature/Necromancer/Necromancer.mdx",
        [26532] = "Creature/DragonFootSoldierDarkshade/DragonFootSoldierDarkshade.mdx",
        [26533] = "Creature/Dreadlord/DreadLord.mdx",
        [26630] = "Creature/TrollDire/TrollDire.mdx",
        [26631] = "Creature/Lich/Lich.mdx",
        [26632] = "Creature/SkeletalSerpent/SkeletalSerpent.mdx",
        [26668] = "Creature/ValkierDark/ValkierDark.mdx",
        [26723] = "Creature/Dragon/Lethon.mdx",
        [26763] = "Creature/ArcaneVoidwraith/ArcaneVoidWraith.mdx",
        [26794] = "Creature/MountainGiantCrystal/MountainGiantCrystal.mdx",
        [27447] = "Creature/NetherDrakonidBoss/NetherDrakonidBoss.mdx",
        [27483] = "Creature/TRex/trex.mdx",
        [27654] = "Creature/DragonSpawn/DragonSpawnOverlordNexus.mdx",
        [27656] = "Creature/Dragon/Dragon.mdx",
        [27975] = "Creature/TitanFemale/TitanFemale.mdx",
        [27977] = "Creature/MountainGiantCrystal/MountainGiantCrystal.mdx",
        [28587] = "Creature/NorthrendGiant/NorthrendGiant.mdx",
        [28859] = "Creature/Dragon/NorthrendDragon.mdx",
        [28860] = "Creature/Dragon/Dragon.mdx",
        [28921] = "Creature/BoneSpider/BoneSpider.mdx",
        [29307] = "Creature/ZuldrakGolem/ZuldrakGolem.mdx",
        [29312] = "Creature/FelBeast/FelBeast.mdx",
        [29316] = "Creature/Beholder/Beholder.mdx",
        [29932] = "Creature/Oracle/Oracle.mdx",
        [31125] = "Creature/NorthrendStoneGiant/NorthrendStoneGiant.mdx",
        [32273] = "Creature/DragonSpawnOverlordDarkshade/DragonSpawnOverlordDarkshade.mdx",
        [34797] = "Creature/Yeti/Yeti.mdx",
        [34799] = "Creature/JormungarLarva/JormungarLarva.mdx",
        [36597] = "Creature/Arthaslichking/arthaslichking.m2",
    }
    -- NPC entry -> CreatureDisplayInfo IDs from creature_template.sql.
    -- 3.3.5a uses SetCreature(creatureID, displayID), not SetDisplayInfo().

    -- v22: complete direct model-path map for Vanilla, TBC and WotLK NPCs.
    -- Resolved through CreatureDisplayInfo.dbc -> CreatureModelData.dbc and
    -- checked against the 3.3.5a client asset index.
    local function AddModelPath(path, npcIDs)
        for id in npcIDs:gmatch("%d+") do
            knownModelPaths[tonumber(id)] = path
        end
    end
AddModelPath("Character/Human/Male/HumanMale.m2", "639 1853 3872 3887 3974 3975 3976 3983 4275 4278 6487 6490 7604 8696 10438 10504 10558 10811 10812 10997 11032 11082 11120 11143 11261 15954 16061 16524 17533 17547 17848 17862 18672 20521 20535 27655 28132 28171 34705 35119 36497 36658 38112 38113")
AddModelPath("Creature/Goblin/GoblinShredder.m2", "642")
AddModelPath("Character/Goblin/Male/GoblinMale.m2", "643 647 1763 9543 13601 14338")
AddModelPath("Creature/Ogre/Ogre.m2", "644 14322")
AddModelPath("Creature/Murloc/Murloc.m2", "645 3654 6243")
AddModelPath("Character/Tauren/Male/TaurenMale.m2", "646 9024 16080 35571")
AddModelPath("Character/Dwarf/Male/DwarfMale.m2", "1666 1720 6228 6906 6907 6908 7291 8983 9019 9033 9035 9036 9037 9039 9040 9041 9056 9319 9437 9438 9439 9441 9442 9443 9476 9537 12944 16059 23872")
AddModelPath("Creature/StoneKeeper/StoneKeeper.m2", "2748")
AddModelPath("Creature/HumanMalePeasant/HumanMalePeasant.m2", "3586")
AddModelPath("Creature/SeaTurtle/SeaTurtle.m2", "3653 4887")
AddModelPath("Character/NightElf/Male/NightElfMale.m2", "3669 3670 3673 11486 11487 14371")
AddModelPath("Character/NightElf/Female/NightElfFemale.m2", "3671 11467 11488 16097 34657")
AddModelPath("Creature/ThunderLizard/ThunderLizard.m2", "3674")
AddModelPath("Creature/Horse/Horse.m2", "3864 3865")
AddModelPath("Creature/Worgen/Worgen.m2", "3886 3914 3927 4279 9029 17521")
AddModelPath("Character/Human/Female/HumanFemale.m2", "3977 9018 10502 10503 15953 17534 17535 34928")
AddModelPath("Creature/DireWolf/DireWolf.m2", "4274 10220 10268 17548")
AddModelPath("Creature/Quillboar/QuillBoarWarrior.m2", "4420 4428")
AddModelPath("Creature/Quillboar/QuillBoarCaster.m2", "4421 4842")
AddModelPath("Creature/Boar/Boar.m2", "4422")
AddModelPath("Creature/Quillboar/QuillBoar.m2", "4424 4438 7354 7356")
AddModelPath("Creature/FelBat/FelBat.m2", "4425 16180")
AddModelPath("Character/Scourge/Male/ScourgeMale.m2", "4542 6488 10433 15687 35451 35617 36296")
AddModelPath("Creature/SkeletonMage/SkeletonMage.m2", "4543 10393 10432")
AddModelPath("Creature/VoidWalker/VoidWalker.m2", "4627")
AddModelPath("Creature/Hydra/Hydra.m2", "4829 7273 15114")
AddModelPath("Creature/threshadon/Threshadon.m2", "4830")
AddModelPath("Creature/NagaFemale/Siren.m2", "4831 17797 20629")
AddModelPath("Character/Orc/Male/OrcMale.m2", "4832 9027 9596 9718 9736 10429 10509 10899 11518 16807 17301 18732 20568 20585 20653 22871 35572")
AddModelPath("Creature/Troglodyte/Troglodyte.m2", "4854 6910 7361")
AddModelPath("Creature/WindSerpent/WindSerpent.m2", "5708")
AddModelPath("Creature/Dragon/NorthrendDragon.m2", "5709 13020 14889 27656 28860")
AddModelPath("Character/Troll/Male/TrollMale.m2", "5710 5711 5712 5713 5714 5715 5716 5717 7267 7271 7272 7274 7275 7796 8127 10080 10081 10082 11380 11382 14507 14509 15083 15084 15085 35570")
AddModelPath("Creature/Drake/Drake.m2", "5719 5720 5721 5722 10339 11981 11983 14601")
AddModelPath("Creature/BogBeast/BogBeast.m2", "5775 12237")
AddModelPath("Creature/FaerieDragon/FaerieDragon.m2", "5912")
AddModelPath("Creature/Dragon/DragonAzurgoz.m2", "6109")
AddModelPath("Creature/GNOMESPIDERTANK/GnomeBot.m2", "6229 6231")
AddModelPath("Creature/GnomeSpidertank/GnomeSpiderTank.m2", "6235")
AddModelPath("Creature/Skeleton/Skeleton.m2", "6489 11121")
AddModelPath("Creature/GolemStone/GolemStone.m2", "7023 7206")
AddModelPath("Creature/WATERELEMENTAL/WaterElemental.m2", "7079 12876 13280 13282 21216")
AddModelPath("Creature/TitanFemale/TitanFemale.m2", "7228 16457 27975 33515")
AddModelPath("Creature/CryptFiend/CryptFiend.m2", "7355 9031 10437")
AddModelPath("Creature/SkeletonNaked/SkeletonNaked.m2", "7357 14695")
AddModelPath("Creature/Lich/Lich.m2", "7358 10508 14684 14693 17767 26631")
AddModelPath("Character/Troll/Female/TrollFemale.m2", "7795 9236 14510 14515 14517 18168")
AddModelPath("Creature/GnomeSpidertank/GnomePounder.m2", "7800 17796 20630")
AddModelPath("Creature/SkeletalSerpent/SkeletalSerpent.m2", "8443 26632")
AddModelPath("Creature/FleshGolem/FleshGolem.m2", "8567 10439 14682 16028 26529")
AddModelPath("Creature/TrollDire/TrollDire.m2", "8580 9028 15082 26630")
AddModelPath("Creature/GolemStone/GolemCannonStone.m2", "8923 9502")
AddModelPath("Character/Dwarf/Female/DwarfFemale.m2", "8929 9034 9038 34703")
AddModelPath("Creature/MountainGiant/MountainGiant.m2", "9016 9938 11988 12203")
AddModelPath("Creature/FireElemental/FireElemental.m2", "9017 9816 12056")
AddModelPath("Creature/ElementalEarth/ElementalEarth.m2", "9025 12057")
AddModelPath("Creature/Ogre/OgreMage.m2", "9030 9217 14324 16118")
AddModelPath("Creature/MineSpider/MineSpider.m2", "9032 10376 10596 16179")
AddModelPath("Creature/DarkHound/DarkHound.m2", "9042 16181")
AddModelPath("Creature/Salamander/SalamanderMale.m2", "9156 12018 12098 12118 12259 12264")
AddModelPath("Creature/Ogre/OgreWarlord.m2", "9196 9218 9219 10584 11501 14321 14323 14325 14326")
AddModelPath("CHARACTER/ForestTroll/Male/ForestTrollMale.m2", "9237 24239")
AddModelPath("Character/Gnome/Male/GnomeMale.m2", "9499 34702 36477")
AddModelPath("Creature/DragonSpawn/DragonSpawnArmored.m2", "9568 10264")
AddModelPath("Creature/Dragon/DragonOnyxia.m2", "10184")
AddModelPath("Creature/FelGuard/FelGuard.m2", "10263 11520")
AddModelPath("Creature/DragonSpawn/DragonSpawnOverlord.m2", "10363 12435")
AddModelPath("Creature/FelBeast/FelBeast.m2", "10430 11982 29312")
AddModelPath("Creature/Wight/Wight.m2", "10435 10507")
AddModelPath("Creature/Banshee/Banshee.m2", "10436 14686")
AddModelPath("Creature/MountedDeathKnight/MountedDeathKnight.m2", "10440 14516")
AddModelPath("Character/BloodElf/Female/BloodElfFemale.m2", "10505 14327 17976 18805 19221 21536 21551 22951 26731 31134 35569")
AddModelPath("Creature/Gargoyle/Gargoyle.m2", "10506 10809")
AddModelPath("Creature/Ghost/Ghost.m2", "10516 14690")
AddModelPath("Creature/Ghoul/Ghoul.m2", "10808")
AddModelPath("Creature/Dreadlord/DreadLord.m2", "10813 14506 17808 24892")
AddModelPath("Creature/Zombie/Zombie.m2", "10901")
AddModelPath("Creature/AncientOfWar/AncientofWar.m2", "11489")
AddModelPath("Creature/Satyr/Satyr.m2", "11490 11492 12236 15688 17978 21581")
AddModelPath("Creature/voidterror/VoidTerror.m2", "11496 22930")
AddModelPath("Creature/Ragnaros/Ragnaros.m2", "11502")
AddModelPath("Creature/Dragon/DragonNefarian.m2", "11583")
AddModelPath("Creature/BoneGolem/BoneGolem.m2", "11622")
AddModelPath("Creature/DragonFootSoldier/DragonFootSoldier.m2", "12017 16042")
AddModelPath("Creature/Tharazun/Tharazun.m2", "12201")
AddModelPath("Creature/KeeperOfTheGrove/KeeperOfTheGrove.m2", "12225")
AddModelPath("Creature/Lasher/Lasher.m2", "12258 17980 21559")
AddModelPath("Creature/Lord Kezzak/LordKezzak.m2", "12397 17888")
AddModelPath("Creature/Crocodile/Crocodile.m2", "13596")
AddModelPath("Creature/Centaur/Centaur.m2", "13718")
AddModelPath("Creature/Centaur/CentaurKhan.m2", "13738 13739 13740 13741 13742")
AddModelPath("Creature/Drakeadon/Drakeadon.m2", "14020")
AddModelPath("Creature/Imp/Imp.m2", "14354")
AddModelPath("Creature/Hakkar/Hakkar.m2", "14834")
AddModelPath("Creature/Succubus/Succubus.m2", "14861")
AddModelPath("Creature/Dragon/Lethon.m2", "14887 14888")
AddModelPath("Creature/Dragon/Taerar.m2", "14890 15689")
AddModelPath("Creature/QuirajProphet/QuirajProphet.m2", "15263 20912 21599")
AddModelPath("Creature/TwinEmperor/TwinEmperor.m2", "15275 15276")
AddModelPath("Creature/SlimeGiant/GiantSlime.m2", "15299")
AddModelPath("Creature/Horisath/Horisath.m2", "15339")
AddModelPath("Creature/ObsidianDestroyer/ObsidianDestroyer.m2", "15340")
AddModelPath("Creature/QuirajGladiator/QuirajGladiator.m2", "15341")
AddModelPath("Creature/SandReaver/SandReaver.m2", "15348 15510")
AddModelPath("Creature/SilithidWaspBoss/SilithidWaspBoss.m2", "15369 15509")
AddModelPath("Creature/SilithidTankBoss/SilithidTankBoss.m2", "15370 15511 15543 15544")
AddModelPath("Creature/QuirajBattleguard/BattleGuard.m2", "15516")
AddModelPath("Creature/SANDWORM/SandWorm.m2", "15517")
AddModelPath("Creature/EREDAR/Eredar.m2", "15690")
AddModelPath("Creature/ArcaneGolem/ArcaneGolem.m2", "15691")
AddModelPath("Creature/HalfBodyofKathune/HalfBodyofKathune.m2", "15727")
AddModelPath("Creature/FleshTitan/FleshTitan.m2", "15928")
AddModelPath("Creature/FleshGiant/FleshGiant.m2", "15931")
AddModelPath("Creature/UndeadBeast/UndeadBeast.m2", "15932")
AddModelPath("Creature/Necromancer/Necromancer.m2", "15936 16060 24201 26530")
AddModelPath("Creature/GiantSpider/GiantSpider.m2", "15952")
AddModelPath("Creature/CryptLord/CryptLord.m2", "15956 29120")
AddModelPath("Creature/FrostWurm/FrostWurm.m2", "15989")
AddModelPath("Creature/KelThuzad/KelThuzad.m2", "15990")
AddModelPath("Creature/FungalMonster/FungalMonster.m2", "16011 30258")
AddModelPath("Creature/MOUNTEDDEATHKNIGHT/MountedDeathKnight_Mograine.m2", "16062")
AddModelPath("Creature/MOUNTEDDEATHKNIGHT/MountedDeathKnight_Zeliek.m2", "16063")
AddModelPath("Creature/MOUNTEDDEATHKNIGHT/MountedDeathKnight_Korthazz.m2", "16064")
AddModelPath("Creature/MOUNTEDDEATHKNIGHT/MountedDeathKnight_Blaumeux.m2", "16065")
AddModelPath("Creature/MountedDemonKnight/MountedDemonKnight.m2", "16152")
AddModelPath("Creature/Kargath/Kargath.m2", "16808 20597")
AddModelPath("Creature/OgreMageLord/OgreMageLord.m2", "16809 18667 20596 20637")
AddModelPath("Creature/Nightbane/NightBane.m2", "17225")
AddModelPath("Creature/PitLord/Magtheridon.m2", "17257")
AddModelPath("Creature/FelOrcBoss/FelOrcWarriorBoss.m2", "17306 18436")
AddModelPath("Creature/DoomGuardOutland/DoomGuardOutland.m2", "17308 18433 18731 20636")
AddModelPath("Character/FelOrc/Male/FelOrcMale.m2", "17377 17537 18434 18607 20923")
AddModelPath("Creature/Beholder/Beholder.m2", "17380 18371 18601 20318 29316")
AddModelPath("Creature/Moarg/Moarg1.m2", "17381 18621")
AddModelPath("Creature/FelOrcNetherdrake/FelOrcNetherDrake.m2", "17536 18432")
AddModelPath("Creature/GolemHarvest/GolemHarvest.m2", "17543")
AddModelPath("Creature/tigon/TigonMale.m2", "17546")
AddModelPath("Creature/FelReaver/FelReaver.m2", "17711 19516")
AddModelPath("Creature/FungalGiant/FungalGiant.m2", "17770 17942 19894 20169")
AddModelPath("CHARACTER/Naga_/Male/Naga_Male.m2", "17798 20633 21214")
AddModelPath("CHARACTER/Broken/Male/BrokenMale.m2", "17826 17941 19893 20183")
AddModelPath("Creature/PITLORD/Pitlord.m2", "17842")
AddModelPath("Creature/DragonFootSoldierDarkshade/DragonFootSoldierDarkshade.m2", "17879 20738 26532")
AddModelPath("Creature/DrakeDarkshade/DrakeDarkshade.m2", "17880 18096 20531 20745")
AddModelPath("Creature/DragonDarkshade/DragonDarkShade.m2", "17881 20737")
AddModelPath("Creature/Tripod/Tripod.m2", "17882 20184")
AddModelPath("Creature/EREDAR/Archimonde.m2", "17968")
AddModelPath("Character/BloodElf/Male/BloodElfMale.m2", "17975 19220 21215 21537 21558 22949 22950 22952")
AddModelPath("Creature/Ancientofarcane/AncientofArcane.m2", "17977 21582")
AddModelPath("Creature/LobstrokOutland/LobstrokOutland.m2", "17991 19895")
AddModelPath("Creature/HydraOutland/HydraOutland.m2", "18105 20168")
AddModelPath("Creature/Voidlord/VoidLord.m2", "18341 20267 29314")
AddModelPath("Creature/MountainGiantCrystal/MountainGiantCrystal_Boss.m2", "18343 20268")
AddModelPath("Creature/Etherial/Etherial.m2", "18344 20266")
AddModelPath("Character/Draenei/Male/DraeneiMale.m2", "18373 18478 20306 34701")
AddModelPath("Creature/Arakkoa/Arakkoa_Sage.m2", "18472 18473 20690 20706 29315")
AddModelPath("Creature/HUMLMagicSmith/HUMLMagicSmith.m2", "18664")
AddModelPath("Creature/Murmur/Murmur.m2", "18708 20657")
AddModelPath("Creature/Lord Kezzak/LordKezzak_Armored.m2", "18728")
AddModelPath("Creature/OgreKing/OgreKing.m2", "18831")
AddModelPath("Creature/Gronn/Gronn.m2", "19044")
AddModelPath("Creature/Moarg/Moarg3.m2", "19218 21525")
AddModelPath("Creature/ARCANETITAN/ArcaneTitan.m2", "19219 21533")
AddModelPath("Creature/PHOENIX/Phoenix.m2", "19514")
AddModelPath("Creature/Kaelthas/Kaelthas.m2", "19622")
AddModelPath("Creature/Moarg/Moarg2.m2", "19710 21526")
AddModelPath("Creature/Voidwraith/VoidWraith.m2", "20870 21626")
AddModelPath("Creature/Shivan/Shivan.m2", "20885 21590 24560 25560")
AddModelPath("Creature/Wrathguard/Wrathguard.m2", "20886 21624")
AddModelPath("Creature/LadyVashj/LadyVashj.m2", "21212")
AddModelPath("Creature/SeaGiant/SeaGiant.m2", "21213")
AddModelPath("Creature/Krakken/Krakken.m2", "21217")
AddModelPath("Creature/Akama/Akama.m2", "22841")
AddModelPath("Creature/WellofSouls/WellofSouls.m2", "22856")
AddModelPath("Creature/NagaLordMale/NagaLordMale.m2", "22887")
AddModelPath("Creature/Manafiend/ManaFiend.m2", "22890 22892")
AddModelPath("Creature/AbyssalIllidan/Abyssal_Illidan.m2", "22898")
AddModelPath("Creature/Illidan/Illidan.m2", "22917")
AddModelPath("Creature/HaremMatron/HaremMatron.m2", "22947")
AddModelPath("Creature/FelOrcDire/FelOrcDire.m2", "22948")
AddModelPath("Creature/RavenGod/RavenGod.m2", "23035")
AddModelPath("Creature/Infernal/Infernal.m2", "23426 28234")
AddModelPath("Creature/EagleGod/EagleGod.m2", "23574")
AddModelPath("Creature/BearGod/beargod.m2", "23576")
AddModelPath("Creature/LynxGod/Lynxgod.m2", "23577")
AddModelPath("Creature/DragonhawkGod/DragonHawkGod.m2", "23578")
AddModelPath("Creature/HeadlessHorsemanMount/HeadlessHorsemanMount.m2", "23682")
AddModelPath("Creature/zuljin/Zuljin.m2", "23863")
AddModelPath("Creature/VampyrBloodPrince/VampyrBloodPrince.m2", "23953 28194 29308")
AddModelPath("Character/Vrykul/Male/VrykulMale.m2", "23954 24200")
AddModelPath("Creature/Kaelthas_broken/KaelThasBroken.m2", "24664 24857")
AddModelPath("Creature/FelElfWarriorMale/FelElfWarriorMale.m2", "24723 25562")
AddModelPath("Creature/ArcaneVoidwraith/ArcaneVoidWraith.m2", "24744 25573 26763")
AddModelPath("Creature/DragonKalecgos/DragonKalecgos.m2", "24850")
AddModelPath("Creature/Brutallus/Brutallus.m2", "24882")
AddModelPath("Creature/FrostWurmFellfire/FrostWurmFellfire.m2", "25038")
AddModelPath("Creature/EredarFemale/EredarFemale.m2", "25165 25166")
AddModelPath("Creature/Kiljaeden/Kiljaeden.m2", "25315")
AddModelPath("Creature/InvisibleStalker/InvisibleStalker.m2", "25740")
AddModelPath("Creature/Muru/Muru.m2", "25741")
AddModelPath("Creature/VoidGod/VoidGod.m2", "25840")
AddModelPath("Creature/MalGanis/MalGanis.m2", "26533")
AddModelPath("Creature/ValkierDark/ValkierDark.m2", "26668")
AddModelPath("Creature/Magnataur/magnataur.m2", "26687")
AddModelPath("Creature/FrostVrykulMale/FrostVrykulMale.m2", "26693")
AddModelPath("Creature/DragonRedCrystal/RedCrystalDragon.m2", "26723")
AddModelPath("Creature/MountainGiantCrystal/MountainGiantCrystal.m2", "26794 27977")
AddModelPath("Creature/KingYmiron/KingYmiron.m2", "26861")
AddModelPath("Creature/NetherDrakonidBoss/NetherDrakonidBoss.m2", "27447")
AddModelPath("Creature/TRex/trex.m2", "27483")
AddModelPath("Creature/DragonSpawn/DragonSpawnOverlordNexus.m2", "27654")
AddModelPath("Creature/IronVrykulMale/IronVrykulMale.m2", "27978 28586")
AddModelPath("Creature/RevenantAir/RevenantAir.m2", "28546")
AddModelPath("Creature/NorthrendFireGiant/NorthrendFireGiant.m2", "28587 33118 35013")
AddModelPath("Creature/NerubianPriest/NerubianPriest.m2", "28684 29309")
AddModelPath("Creature/Malygos/Malygos.m2", "28859")
AddModelPath("Creature/BoneSpider/BoneSpider.m2", "28921")
AddModelPath("Creature/TitanMale/TitanMale.m2", "28923")
AddModelPath("Creature/EtherialRobe/EtherialRobe.m2", "29266")
AddModelPath("Creature/slith/Slith.m2", "29304")
AddModelPath("Character/IceTroll/Male/IceTrollMale.m2", "29305 29306")
AddModelPath("Creature/ZuldrakGolem/ZuldrakGolem.m2", "29307")
AddModelPath("Character/Orc/Female/OrcFemale.m2", "29310")
AddModelPath("Creature/FacelessOne/FacelessOne.m2", "29311")
AddModelPath("Creature/RevenantWater/RevenantWater.m2", "29313")
AddModelPath("Creature/Oracle/Oracle.m2", "29932")
AddModelPath("Creature/NorthrendStoneGiant/NorthrendStoneGiant.m2", "31125")
AddModelPath("Creature/DragonSpawnOverlordDarkshade/DragonSpawnOverlordDarkshade.m2", "32273")
AddModelPath("CREATURE/Hodir/Hodir.m2", "32845")
AddModelPath("CREATURE/IronDwarf/IronDwarf.m2", "32857")
AddModelPath("CREATURE/Thorum/Thorum.m2", "32865")
AddModelPath("CREATURE/AlglontheObserver/AlgalontheObserver.m2", "32871")
AddModelPath("CREATURE/Freia/Freia.m2", "32906")
AddModelPath("CREATURE/KOLOGARN/Kologarn.m2", "32930")
AddModelPath("CREATURE/FlameLeviathan/FlameLeviathan.m2", "33113")
AddModelPath("CREATURE/ProtoDragon/ProtoDragon_Razorscale.m2", "33186")
AddModelPath("CREATURE/FacelessGeneral/FacelessGeneral.m2", "33271")
AddModelPath("CREATURE/ClockworkGiant/ClockworkGiant.m2", "33293")
AddModelPath("Creature/ClockworkGnome/ClockworkGnome_D.m2", "33350")
AddModelPath("Creature/NORTHRENDIRONGIANT/NorthrendIronGiant.m2", "33993")
AddModelPath("Creature/SuperZombie/superzombie.m2", "36476")
AddModelPath("Creature/NorthrendFleshGiant/NorthrendFleshGiant.m2", "36494")
AddModelPath("Creature/WellofSouls/WellofSoulsPain.m2", "36502")
AddModelPath("Creature/ArthasLichKing/ArthasLichKing_Unarmed.m2", "36954")
AddModelPath("Creature/NorthrendIceGiant/NorthrendIceGiant.m2", "38433")
    -- Preserve the exact Lich King path confirmed in the user's client.
    knownModelPaths[36597] = "Creature/Arthaslichking/arthaslichking.m2"

    local knownDisplayIDs = {
        [15928] = { 16137 },
        [15931] = { 16035 },
        [15932] = { 16064 },
        [15936] = { 16309 },
        [15952] = { 15928 },
        [15953] = { 15940 },
        [15954] = { 16590 },
        [15956] = { 15931 },
        [15989] = { 16033 },
        [15990] = { 15945 },
        [16011] = { 16110 },
        [16028] = { 16174 },
        [16060] = { 16279 },
        [16061] = { 16582 },
        [16062] = { 16139 },
        [16063] = { 16154 },
        [16064] = { 16155 },
        [16065] = { 16153 },
        [23953] = { 25338 },
        [23954] = { 21953 },
        [24200] = { 22194 },
        [24201] = { 26349 },
        [26529] = { 26579 },
        [26530] = { 26581 },
        [26532] = { 26580 },
        [26533] = { 26582 },
        [26630] = { 26352 },
        [26631] = { 26292 },
        [26632] = { 27072 },
        [26668] = { 26096 },
        [26687] = { 27419 },
        [26693] = { 27418 },
        [26723] = { 24307 },
        [26731] = { 24066 },
        [26763] = { 26259 },
        [26794] = { 26298 },
        [26861] = { 28019 },
        [27447] = { 27033 },
        [27483] = { 5240 },
        [27654] = { 27032 },
        [27655] = { 25010 },
        [27656] = { 27034 },
        [27975] = { 26657 },
        [27977] = { 20909 },
        [27978] = { 27483 },
        [28234] = { 169, 11686 },
        [28546] = { 27484 },
        [28586] = { 27301 },
        [28587] = { 27071 },
        [28684] = { 27394 },
        [28859] = { 26752 },
        [28860] = { 27035 },
        [28921] = { 26776 },
        [28923] = { 27485 },
        [29120] = { 27856 },
        [29266] = { 27486 },
        [29304] = { 27422 },
        [29305] = { 27059 },
        [29306] = { 27061 },
        [29307] = { 26588 },
        [29308] = { 27406 },
        [29309] = { 27407 },
        [29310] = { 26777 },
        [29311] = { 27408 },
        [29312] = { 10193 },
        [29313] = { 27487 },
        [29314] = { 27855 },
        [29315] = { 27488 },
        [29316] = { 20590 },
        [29932] = { 26644 },
        [30258] = { 28133 },
        [31125] = { 26967 },
        [31134] = { 27508 },
        [32273] = { 19326 },
        [32845] = { 28743 },
        [32857] = { 28324 },
        [32865] = { 28977 },
        [32871] = { 28641 },
        [32906] = { 28777 },
        [32930] = { 28638 },
        [33113] = { 28875 },
        [33118] = { 29185 },
        [33186] = { 28787 },
        [33271] = { 28548 },
        [33293] = { 28611 },
        [33350] = { 28578 },
        [33515] = { 28651 },
        [33993] = { 27108 },
        [34451] = { 29781 },
        [34458] = { 29782 },
        [34459] = { 29780 },
        [34460] = { 29764 },
        [34461] = { 29765 },
        [34463] = { 29768 },
        [34465] = { 29769 },
        [34466] = { 29767 },
        [34467] = { 29770 },
        [34468] = { 29772 },
        [34496] = { 29267 },
        [34497] = { 29240 },
        [34564] = { 29268 },
        [34657] = { 28735 },
        [34701] = { 28736 },
        [34702] = { 28586 },
        [34703] = { 28564 },
        [34705] = { 28560 },
        [34780] = { 29615 },
        [34796] = { 29614 },
        [34797] = { 21601 },
        [34799] = { 24564 },
        [34928] = { 29490 },
        [35013] = { 29524 },
        [35119] = { 29616 },
        [35144] = { 29815 },
        [35451] = { 29837 },
        [35569] = { 28637 },
        [35570] = { 28588 },
        [35571] = { 28597 },
        [35572] = { 28587 },
        [35617] = { 28589 },
        [36476] = { 30347 },
        [36477] = { 30331 },
        [36494] = { 30843 },
        [36497] = { 30226 },
        [36502] = { 30148 },
        [36597] = { 30721 },
        [36612] = { 31119 },
        [36626] = { 31006 },
        [36627] = { 31005 },
        [36658] = { 30277 },
        [36678] = { 30881 },
        [36789] = { 30318 },
        [36853] = { 30362 },
        [36855] = { 30893 },
        [36939] = { 30416 },
        [36954] = { 30721 },
        [37813] = { 30790 },
        [37955] = { 31165 },
        [37970] = { 30858 },
        [37972] = { 30857 },
        [37973] = { 30856 },
        [38112] = { 30972 },
        [38113] = { 30973 },
        [38433] = { 31089 },
    }
    -- Convert legacy DisplayIDs/NPC-ID lists into the resolved direct model paths too.
    -- Earlier builds only applied knownModelPaths when modelEntry.npcID existed, leaving
    -- many Vanilla/TBC/WotLK encounter records with an unusable raw numeric ID.
    if type(modelIDs) == "table" then
        for i = 1, #modelIDs do
            local row = modelIDs[i]
            if type(row) == "table" then
                local rawID = tonumber(row[1])
                if rawID and knownModelPaths[rawID] then
                    row[1] = knownModelPaths[rawID]
                elseif rawID and knownDisplayIDs[rawID] and modelEntry.npcID then
                    local npcID = tonumber(type(modelEntry.npcID) == "table" and modelEntry.npcID[1] or modelEntry.npcID)
                    if npcID then row[1] = { npcID, knownDisplayIDs[rawID][1], knownModelPaths[npcID] } end
                end
            end
        end
    end

    -- Per-creature labels for grouped encounters and raid councils.
    local encounterNPCNames = {
        [34796] = "Gormok the Impaler", [35144] = "Acidmaw",
        [34799] = "Dreadscale", [34797] = "Icehowl",
        [34497] = "Fjola Lightbane", [34496] = "Eydis Darkbane",
        [37970] = "Prince Valanar", [37972] = "Prince Keleseth", [37973] = "Prince Taldaram",
        [16064] = "Thane Korth'azz", [16065] = "Lady Blaumeux",
        [16062] = "Baron Rivendare", [16063] = "Sir Zeliek",
        [32857] = "Stormcaller Brundir", [32927] = "Runemaster Molgeim", [32867] = "Steelbreaker",
        [22949] = "Gathios the Shatterer", [22950] = "High Nethermancer Zerevor",
        [22951] = "Lady Malande", [22952] = "Veras Darkshadow",
        [25166] = "Grand Warlock Alythess", [25165] = "Lady Sacrolash",
        [15275] = "Emperor Vek'nilash", [15276] = "Emperor Vek'lor",
        [15543] = "Princess Yauj", [15544] = "Vem", [15511] = "Lord Kri",
        [36476] = "Ick", [36477] = "Krick",
        [18831] = "High King Maulgar", [18832] = "Krosh Firehand",
        [18834] = "Olm the Summoner", [18835] = "Kiggler the Crazed", [18836] = "Blindeye the Seer",
    }
    local encounterDisplayNames = {
        [21416] = "Gathios the Shatterer", [21417] = "High Nethermancer Zerevor",
        [21419] = "Lady Malande", [21418] = "Veras Darkshadow",
        [23334] = "Grand Warlock Alythess", [23177] = "Lady Sacrolash",
        [18649] = "High King Maulgar", [12472] = "Krosh Firehand",
        [11585] = "Olm the Summoner", [20195] = "Kiggler the Crazed", [20194] = "Blindeye the Seer",
        [28324] = "Stormcaller Brundir", [28381] = "Runemaster Molgeim", [28344] = "Steelbreaker",
        [16155] = "Thane Korth'azz", [16153] = "Lady Blaumeux",
        [16139] = "Baron Rivendare", [16154] = "Sir Zeliek",
        [15761] = "Emperor Vek'nilash", [15778] = "Emperor Vek'lor",
    }
    local isMultiBossEncounter = modelEntry.MultiBossModels == true

    local modelDisplayType
    local explicitModelPath = modelEntry.modelPath or modelEntry.ModelPath

    -- Prefer each NPC's actual DisplayID so SetCreature applies the right skin.
    -- The first field remains the NPC entry ID; the second is the SQL DisplayID.
    if modelEntry.npcID then
        local npcList = type(modelEntry.npcID) == "table" and modelEntry.npcID or { modelEntry.npcID }
        local npcModels = {}
        for npcIndex, entryID in ipairs(npcList) do
            local npcID = tonumber(entryID)
            if npcID and npcID > 0 then
                local exactDisplayIDs = AtlasLootBossDisplayDB and AtlasLootBossDisplayDB[npcID]
                local databaseModels = AtlasLootBossModelDB and AtlasLootBossModelDB[npcID]
                local displays = knownDisplayIDs[npcID]
                local path = knownModelPaths[npcID]
                local dataDisplayRow = type(modelEntry.DisplayIDs) == "table" and modelEntry.DisplayIDs[npcIndex] or nil
                local dataDisplayID = type(dataDisplayRow) == "table" and tonumber(dataDisplayRow[1]) or tonumber(dataDisplayRow)
                if exactDisplayIDs then
                    for _, displayID in ipairs(exactDisplayIDs) do
                        npcModels[#npcModels + 1] = { { npcID, displayID, nil }, encounterNPCNames[npcID] or encounterDisplayNames[displayID] or bossName, "" }
                    end
                elseif databaseModels then
                    -- Use the actual 3.3.5a DisplayID records for every NPC found in the SQL data.
                    -- This avoids depending on a locally populated CreatureCache.wdb.
                    for _, modelData in ipairs(databaseModels) do
                        npcModels[#npcModels + 1] = { { npcID, modelData[1], modelData[2] }, encounterNPCNames[npcID] or encounterDisplayNames[modelData[1]] or bossName, "" }
                    end
                elseif dataDisplayID then
                    local displayPath = AtlasLootBossDisplayPathDB and AtlasLootBossDisplayPathDB[dataDisplayID] or path
                    npcModels[#npcModels + 1] = { { npcID, dataDisplayID, displayPath }, encounterNPCNames[npcID] or encounterDisplayNames[dataDisplayID] or bossName, "" }
                elseif displays then
                    for _, displayID in ipairs(displays) do
                        npcModels[#npcModels + 1] = { { npcID, displayID, path }, encounterNPCNames[npcID] or encounterDisplayNames[displayID] or bossName, "" }
                    end
                elseif path then
                    npcModels[#npcModels + 1] = { path, encounterNPCNames[npcID] or bossName, "" }
                else
                    npcModels[#npcModels + 1] = { npcID, encounterNPCNames[npcID] or bossName, "" }
                end
            end
        end
        if #npcModels > 0 then
            modelIDs = npcModels
            modelCreatureID = nil
        end
    end

    if type(modelCreatureID) == "table" then
        local objectList = modelCreatureID
        local objectModels = {}
        for i = 1, #objectList do
            local npcID = tonumber(objectList[i])
            if npcID and npcID > 0 then
                local exactDisplayIDs = AtlasLootBossDisplayDB and AtlasLootBossDisplayDB[npcID]
                local databaseModels = AtlasLootBossModelDB and AtlasLootBossModelDB[npcID]
                if exactDisplayIDs then
                    for _, displayID in ipairs(exactDisplayIDs) do
                        objectModels[#objectModels + 1] = { { npcID, displayID, nil }, bossName, "" }
                    end
                elseif databaseModels then
                    for _, modelData in ipairs(databaseModels) do
                        objectModels[#objectModels + 1] = { { npcID, modelData[1], modelData[2] }, bossName, "" }
                    end
                else
                    objectModels[#objectModels + 1] = { npcID, bossName, "" }
                end
            end
        end
        if #objectModels > 0 then
            modelIDs = objectModels
            modelCreatureID = nil
        end
    end

    -- Journal encounter IDs map directly to the display IDs used by the 3.3.5
    -- client. Prefer these over SetCreature(entryID): SetCreature can return
    -- successfully while silently rendering nothing when CreatureCache is absent.
    -- This explicitly covers every Icecrown Citadel encounter, including both
    -- Gunship display variants and the Blood Prince Council.
    local encounterDisplayIDs = {
        [1597] = 26967, [1598] = 27108, [1599] = 29524, [1600] = 31089,
        [1601] = 15931, [1602] = 15940, [1603] = 15928,
        [1610] = 16174, [1611] = 16035, [1612] = 16064, [1613] = 16137,
        [1614] = 16033, [1615] = 15945, [1616] = 27035, [1617] = 26752,
        [1618] = 29614, [1619] = 29615, [1620] = 29770, [1621] = 29781,
        [1622] = 29240, [1623] = 29268,
        [1624] = 31119, -- Lord Marrowgar
        [1625] = 30893, -- Lady Deathwhisper
        [1626] = 30416, -- Gunship Battle (Alliance ship encounter model)
        [1627] = 30508, -- Gunship Battle (Horde ship encounter model)
        [1628] = 30790, -- Deathbringer Saurfang
        [1629] = 31006, -- Festergut
        [1630] = 31005, -- Rotface
        [1631] = 30881, -- Professor Putricide
        [1632] = 30858, -- Blood Prince Council
        [1633] = 31165, -- Blood-Queen Lana'thel
        [1634] = 30318, -- Valithria Dreamwalker
        [1635] = 30362, -- Sindragosa
        [1636] = 30721, -- The Lich King
    }
    local journalDisplayID = modelEntry.EncounterJournalID and encounterDisplayIDs[modelEntry.EncounterJournalID]
    if journalDisplayID then
        modelIDs = { { journalDisplayID, bossName, "" } }
        modelCreatureID = nil
        modelDisplayType = "display"
    end

    -- Some WotLK raid encounters are missing npcID in the original loot data.
    local encounterNPCs = {
        [1618] = {34796, 35144, 34799, 34797}, -- Northrend Beasts
        [1619] = {34780}, -- Lord Jaraxxus
        [1620] = {34458, 34451, 34459, 34460, 34461, 34463, 34465, 34466, 34467, 34468}, -- Faction Champions
        [1622] = {34497, 34496}, -- Twin Val'kyr
        [1623] = {34564}, -- Anub'arak
        [1624] = {36612}, -- Lord Marrowgar
        [1625] = {36855}, -- Lady Deathwhisper
        [1626] = {36939}, -- Gunship Battle
        [1628] = {37813}, -- Deathbringer Saurfang
        [1629] = {36626}, -- Festergut
        [1630] = {36627}, -- Rotface
        [1631] = {36678}, -- Professor Putricide
        [1632] = {37970, 37972, 37973}, -- Blood Prince Council
        [1633] = {37955}, -- Blood-Queen Lana'thel
        [1634] = {36789}, -- Valithria Dreamwalker
        [1635] = {36853}, -- Sindragosa
        [1636] = {36597}, -- The Lich King
    }
    -- Prefer the complete NPC roster for multi-boss encounters (TOGC Beasts,
    -- Faction Champions, Twin Val'kyr, ICC Blood Princes, etc.). The raw
    -- EncounterJournal DisplayID above is only a single representative model
    -- and used to replace these rosters, hiding the other bosses.
    if modelEntry.EncounterJournalID then
        local mapped = encounterNPCs[modelEntry.EncounterJournalID]
        if mapped then
            if #mapped > 1 then isMultiBossEncounter = true end
            modelIDs = {}
            modelCreatureID = nil
            modelDisplayType = "creature"
            for i = 1, #mapped do
                local npcID = tonumber(mapped[i])
                local exactDisplayIDs = AtlasLootBossDisplayDB and AtlasLootBossDisplayDB[npcID]
                local databaseModels = AtlasLootBossModelDB and AtlasLootBossModelDB[npcID]
                local path = knownModelPaths[npcID]
                if exactDisplayIDs then
                    for _, displayID in ipairs(exactDisplayIDs) do
                        local displayPath = AtlasLootBossDisplayPathDB and AtlasLootBossDisplayPathDB[displayID] or path
                        modelIDs[#modelIDs + 1] = { { npcID, displayID, displayPath }, encounterNPCNames[npcID] or bossName, "" }
                    end
                elseif databaseModels then
                    for _, modelData in ipairs(databaseModels) do
                        modelIDs[#modelIDs + 1] = { { npcID, modelData[1], modelData[2] }, encounterNPCNames[npcID] or bossName, "" }
                    end
                elseif path then
                    modelIDs[#modelIDs + 1] = { path, encounterNPCNames[npcID] or bossName, "" }
                else
                    modelIDs[#modelIDs + 1] = { npcID, encounterNPCNames[npcID] or bossName, "" }
                end
            end
        end
    end

    -- Force the verified model asset for the Lich King.
    if modelEntry.EncounterJournalID == 1636 then
        explicitModelPath = "Creature/Arthaslichking/arthaslichking.m2"
    elseif not explicitModelPath and tonumber(modelCreatureID) then
        explicitModelPath = knownModelPaths[tonumber(modelCreatureID)]
    end

    GUI.ModelFrame.ShowModelSelector = isMultiBossEncounter
    if explicitModelPath then
        GUI.ModelFrame.DisplayIDs = {{explicitModelPath, bossName, ""}}
        GUI.ModelFrame.DisplayType = "path"
        contentFrame.modelButton:Show()
    elseif modelIDs then
        for i = 1, #modelIDs do
            if modelIDs[i] and not modelIDs[i][2] then modelIDs[i][2] = bossName end
        end
        GUI.ModelFrame.DisplayIDs = modelIDs
        GUI.ModelFrame.DisplayType = modelDisplayType or (modelEntry.DisplayType == "display" and "display" or "creature")
        contentFrame.modelButton:Show()
    elseif modelCreatureID and tonumber(modelCreatureID) then
        GUI.ModelFrame.DisplayIDs = {{tonumber(modelCreatureID), bossName, ""}}
        GUI.ModelFrame.DisplayType = "creature"
        contentFrame.modelButton:Show()
    else
        GUI.ModelFrame.DisplayIDs = nil
        GUI.ModelFrame.DisplayType = nil
        contentFrame.modelButton:Hide()
    end

    -- SOUNDS

    -- SOUNDS
    local soundFrame = GUI.SoundFrame
    if soundFrame and moduleData[dataID].items[bossID].npcID and SoundData:GetNpcData(moduleData[dataID].items[bossID].npcID) then
        soundFrame.npcID = moduleData[dataID].items[bossID].npcID
        contentFrame.soundsButton:Show()
    else
        if soundFrame then
            soundFrame.npcID = nil
        end
        contentFrame.soundsButton:Hide()
        if soundFrame and contentFrame.shownFrame == soundFrame.frame then
            contentFrame.shownFrame = nil
            if soundFrame.frame then
                soundFrame.frame:Hide()
            end
        end
    end


    -- npcID
    local usedNpcID = moduleData[dataID].items[bossID].npcID
    if not usedNpcID then
        usedNpcID = moduleData[dataID].items[bossID].ObjectID
    end
    if usedNpcID then
        if type(moduleData[dataID].items[bossID].npcID) == "table" then
            GUI.ItemFrame.npcID = usedNpcID[1]
        else
            GUI.ItemFrame.npcID = usedNpcID
        end
    end

    -- Search
    if contentFrame.shownFrame and contentFrame.shownFrame.OnSearch then
        contentFrame.searchBox:Show()
    else
        contentFrame.searchBox:Hide()
    end

    -- BaseLvl for Items
    GUI.ItemFrame.ItemBaseLvl = moduleData[dataID].ItemBaseLvl

    if not noPageUpdate then
        -- Next/Prev
        if moduleData[dataID].items[bossID+1] then
            if moduleData[dataID].items[bossID].ExtraList and moduleData[dataID].items[bossID+1].ExtraList then
                contentFrame.nextPageButton.info = nil
                --contentFrame.nextPageButton.info = bossID + 1
            elseif not moduleData[dataID].items[bossID+1].ExtraList and not moduleData[dataID].items[bossID].ExtraList then
                contentFrame.nextPageButton.info = GUI.frame.boss:CheckIfNext()
            else
                contentFrame.nextPageButton.info = nil
            end
        else
            contentFrame.nextPageButton.info = nil
        end
        if contentFrame.shownFrame and contentFrame.shownFrame.prevPage and not moduleData[dataID].items[bossID].ExtraList then
            contentFrame.prevPageButton.info = tostring(contentFrame.shownFrame.prevPage)
        elseif moduleData[dataID].items[bossID-1] and not moduleData[dataID].items[bossID].ExtraList then
            contentFrame.prevPageButton.info = GUI.frame.boss:CheckIfPrev()
        else
            contentFrame.prevPageButton.info = nil
        end

        -- refresh current page
        if contentFrame.shownFrame and contentFrame.shownFrame.Refresh then
            contentFrame.shownFrame:Refresh(forceContentUpdate)
        elseif not contentFrame.shownFrame then
            GUI.ItemFrame:Show()
        end
    end
    GUI:RefreshNextPrevButtons()
    AtlasLoot.Button:CopyBox_Hide()
end

-- ################################
-- GUI frame recycling
-- ################################
local frameSave = {}

function GUI.GetFrameByType(typ)
    if not frameSave[typ] then frameSave[typ] = {} end
    local frame = next(frameSave[typ])
    if frame then
        frameSave[typ][frame] = nil
    end
    return frame
end

function GUI.FreeFrameByType(typ, frame)
    if not frameSave[typ] then frameSave[typ] = {} end
    frameSave[typ][frame] = true
end

local BackDropFrame = {"TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner", "TopEdge", "BottomEdge", "LeftEdge", "RightEdge", "Center"}
function GUI.SetBackDropLayer(frame, newLayer, count)
    for k, v in ipairs(BackDropFrame) do
        if frame[v] then
            frame.Center:SetDrawLayer(newLayer, count)
        end
    end
end

-- ################################
-- GUI scripts
-- ################################
local function FrameOnDragStart(self, arg1)
    if arg1 == "LeftButton" then
        if not db.DefaultFrameLocked then
            self:StartMoving()
        end
    end
end

local function FrameOnDragStop(self)
    self:StopMovingOrSizing()
    local a,b,c,d,e = self:GetPoint()
    db.point = { a, nil, c, d, e }
end

local function FrameOnShow(self)
    if FIRST_SHOW then
        self.moduleSelect:SetSelected(db.selected[1])
    end
    FIRST_SHOW = false
    if (AtlasLoot.db.enableAutoSelect) then
        local module, instance, boss = AtlasLoot.Data.AutoSelect:GetCurrrentPlayerData()
        local pass = false
        if module and module ~= db.selected[1] then
            self.moduleSelect:SetSelected(module)
            pass = true
        end
        if ( pass and instance ) or ( instance and instance ~= db.selected[2] ) then
            if instance ~= db.selected[2] then
                pass = true
            else
                pass = false
            end
            self.subCatSelect:SetSelected(instance)
        end
        if AtlasLoot.db.enableAutoSelectBoss and (pass or (boss and boss ~= db.selected[3])) then
            self.boss:SetSelected(boss or 1)
        elseif pass then
            self.boss:SetSelected(1)
        end
        UpdateFrames(false, true) -- force a update
    end
end

local function ItemButtonOnClick(self)
    GUI.ItemFrame:Show(true)
    UpdateFrames()
end

local function SoundButtonOnClick(self)
    if GUI.SoundFrame and GUI.SoundFrame.Show then
        GUI.SoundFrame:Show()
        UpdateFrames(true)
    end
end

local function ModelButtonOnClick(self)
    UpdateFrames(true)
    GUI.ModelFrame:Show()
end


-- Class Filter
local function ClassFilterButton_Refresh(self)
    -- insert class selection?
    self.texture:SetDesaturated(not db.classFilter)

    self.selectedClassName = self.selectedClassName or PLAYER_CLASS_FN

    self.texture:SetTexture(CLASS_ICON_PATH[self.selectedClassName])

    if self.selectionFrame and self.selectionFrame:IsShown() then self.selectionFrame:Hide() end

    if GUI.frame.contentFrame.shownFrame and GUI.frame.contentFrame.shownFrame.OnClassFilterUpdate then
        GUI.frame.contentFrame.shownFrame.OnClassFilterUpdate()
    end
end

local function ClassFilterButton_OnEnter(self, owner)
    local tooltip = GetAlTooltip()
    tooltip:ClearLines()
    if owner and type(owner) == "table" then
        tooltip:SetOwner(owner[1], owner[2], owner[3], owner[4])
    else
        tooltip:SetOwner(self, "ANCHOR_RIGHT", -(self:GetWidth() * 0.5), 5)
    end
    tooltip:AddLine(self.className)
    if self.mainButton then
        tooltip:AddLine(AL["|cff00ff00Right-Click:|r Change Class"])
    end
    tooltip:Show()
end

local function ClassFilterButton_OnLeave(self)
    GetAlTooltip():Hide()
end

local function ClassFilterButton_OnShow(self)
    ClassFilterButton_Refresh(self)
end

local function ClassFilterSpecButton_OnClick(self)
    self.obj:Hide()
    self.obj.obj.selectedClassName = self.className
    ClassFilterButton_Refresh(self.obj.obj)
end

local function ClassFilterButton_OnClick(self, mouseButton)
    if mouseButton == "LeftButton" then
        db.classFilter = not db.classFilter
        ClassFilterButton_Refresh(self)
    else
        -- show spec selection here
        if not self.selectionFrame then
            local frame = CreateFrame("FRAME", nil, self, _G.BackdropTemplateMixin and "BackdropTemplate" or nil)
            frame:SetBackdrop({bgFile = "Interface/Tooltips/UI-Tooltip-Background",
                        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
                        tile = true, tileSize = 16, edgeSize = 16,
                        insets = { left = 4, right = 4, top = 4, bottom = 4 }})
            frame:SetBackdropColor(0,0,0,1)
            frame:SetPoint("BOTTOMLEFT", self, "TOP", 0, 5)
            frame:SetSize(10,10)
            frame.obj = self
            frame.buttons = {}

            local width, newWidth, height = 10, 0, 10
            local button_height = 20
            local id, name, description, icon

            local seenClassTokens = {}
            local uniqueClassTokens = {}
            for _, token in ipairs(CLASS_SORT) do
                local canonical = string.upper(tostring(token))
                if not seenClassTokens[canonical] then
                    seenClassTokens[canonical] = true
                    uniqueClassTokens[#uniqueClassTokens + 1] = canonical
                end
            end
            for classSortID = 1, #uniqueClassTokens do
                local className = uniqueClassTokens[classSortID]

                local button = CreateFrame("BUTTON", nil, frame, _G.BackdropTemplateMixin and "BackdropTemplate" or nil)
                button:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
                if #frame.buttons == 0 then
                    button:SetPoint("TOPLEFT", frame, "TOPLEFT", 5, -5)
                else
                    button:SetPoint("TOPLEFT", frame.buttons[classSortID - 1], "BOTTOMLEFT", 0, -2)
                end
                button:SetBackdrop(ALPrivate.BOX_BACKDROP)
                button:SetBackdropColor(RAID_CLASS_COLORS[className].r, RAID_CLASS_COLORS[className].g, RAID_CLASS_COLORS[className].b, 1)
                button:SetScript("OnClick", ClassFilterSpecButton_OnClick)
                button.obj = frame
                button.className = className

                button.icon = button:CreateTexture(nil, "ARTWORK")
                button.icon:SetPoint("LEFT", button, "LEFT", 0, 0)
                button.icon:SetSize(button_height, button_height)
                button.icon:SetTexture(CLASS_ICON_PATH[className])

                button.text = button:CreateFontString(nil, "ARTWORK", "GameFontNormal")
                button.text:SetPoint("LEFT", button.icon, "RIGHT", 2, 0)
                button.text:SetJustifyH("LEFT")
                button.text:SetText(ALPrivate.LOC_CLASSES[className] or PLAYER_CLASS)
                button.text:SetSize(button.text:GetStringWidth(), button_height)


                newWidth = button_height + 2 + button.text:GetWidth()
                width = newWidth+10 > width and newWidth+10 or width
                height = height + button_height + 2

                frame.buttons[#frame.buttons + 1] = button
            end
            -- resize
            for i = 1, #frame.buttons do
                frame.buttons[i]:SetSize(width-10, button_height)
            end

            frame:SetSize(width, height - 2)
            frame:Hide()

            self.selectionFrame = frame
        end

        if self.selectionFrame:IsShown() then
            self.selectionFrame:Hide()
        else
            local button
            for i = 1, #self.selectionFrame.buttons do
                button = self.selectionFrame.buttons[i]
                if button.className == self.selectedClassName then
                    button:SetAlpha(1.0)
                else
                    button:SetAlpha(0.5)
                end
            end
            self.selectionFrame:Show()
        end
    end

end

-- GameVersion select
local GAME_VERSION_TEXTURES = AtlasLoot.GAME_VERSION_TEXTURES

local function GameVersionSelect_UpdateVersionTexture()
    -- check if the game version is even aviable
    if AtlasLoot:GameVersion_LT(db.selectedGameVersion) or not GAME_VERSION_TEXTURES[db.selectedGameVersion] then
        db.selectedGameVersion = nil
    end

    GUI.frame.gameVersionLogo:SetTexture(GAME_VERSION_TEXTURES[db.selectedGameVersion])

    if GUI.frame.gameVersionButton.selectionFrame then
        GUI.frame.gameVersionButton.selectionFrame:Hide()
    end
end

local function GameVersionSelect_Selection_OnClick(self, mouseButton)
    db.selectedGameVersion = self.gameVersion

    GameVersionSelect_UpdateVersionTexture()
    LoadAtlasLootModule(db.selectedGameVersion)
end

local function GameVersionSelect_OnClick(self, mouseButton)
    if AtlasLoot:GameVersion_EQ(AtlasLoot.CLASSIC_VERSION_NUM) then return end
    if not self.selectionFrame then
        local frame = CreateFrame("FRAME", nil, self, _G.BackdropTemplateMixin and "BackdropTemplate" or nil)
        frame:SetFrameStrata("TOOLTIP")
        frame:SetFrameLevel(100)
        frame:EnableMouse(true)
        frame:SetBackdrop(ALPrivate.BOX_BORDER_BACKDROP)
        frame:SetBackdropColor(0,0,0,1)
        frame:SetPoint("TOP", self, "BOTTOM", 0, -2)
        frame:SetSize(10,10)
        frame.obj = self
        frame.buttons = {}

        local width, height = 74, 10
        local buttonGap = 2

        local createGVButton = function(gameVersion, textureID)
            local button = CreateFrame("Button", nil, frame)
            button:SetSize(64,32)
            button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
            button:SetScript("OnClick", GameVersionSelect_Selection_OnClick)

            local texture = button:CreateTexture(nil, "ARTWORK")
            texture:SetAllPoints(button)
            texture:SetTexture(textureID)
            button.texture = texture

            button.gameVersion = gameVersion
            button.textureID = textureID
            frame.buttons[#frame.buttons+1] = button

            return button
        end

        -- Create game version buttons from newest xpac to oldest
        local gameVersions = {}
        if AtlasLoot:GameVersion_GE(AtlasLoot.WRATH_VERSION_NUM) then
            table.insert(gameVersions, AtlasLoot.WRATH_VERSION_NUM)
        end
        if AtlasLoot:GameVersion_GE(AtlasLoot.BC_VERSION_NUM) then
            table.insert(gameVersions, AtlasLoot.BC_VERSION_NUM)
        end
        table.insert(gameVersions, AtlasLoot.CLASSIC_VERSION_NUM)

        local GVButton = createGVButton(gameVersions[1], GAME_VERSION_TEXTURES[gameVersions[1]])
        GVButton:SetPoint("TOP", frame, "TOP", 0, -5)
        for i = 2, #gameVersions do
            GVButton = createGVButton(gameVersions[i], GAME_VERSION_TEXTURES[gameVersions[i]])
            GVButton:SetPoint("TOP", frame.buttons[#frame.buttons-1], "BOTTOM", 0, -buttonGap)
        end

        frame:SetSize(width, height + (#frame.buttons * 32) + ((#frame.buttons-1) * buttonGap))
        frame:Hide()

        self.selectionFrame = frame
    end

    if self.selectionFrame:IsShown() then
        self.selectionFrame:Hide()
    else
        local button
        for i = 1, #self.selectionFrame.buttons do
            button = self.selectionFrame.buttons[i]
            if button.gameVersion == db.selectedGameVersion then
                button:SetAlpha(1.0)
            else
                button:SetAlpha(0.5)
            end
        end
        self.selectionFrame:Show()
        self.selectionFrame:Raise()
    end

end

-- Next / Prev buttons
local function NextPrevButtonOnClick(self)
    if self.info then
        if type(self.info) == "string" then 	-- next item page
            AtlasLoot.db.GUI.selected[5] = tonumber(self.info)
            UpdateFrames()
        elseif type(self.info) == "table" then
            AtlasLoot.db.GUI.selected[5] = tonumber(self.info[2])
            GUI.frame.boss:SetSelected(self.info[1])
        elseif type(self.info) == "number" then
            GUI.frame.boss:SetSelected(self.info)
        else	-- next boss ;)
            if self.typ == "next" then
                GUI.frame.boss:SetNext()
            else
                GUI.frame.boss:SetPrev()
            end
        end
    end
end

local function SearchBoxOnEnter(self)
    self:ClearFocus()
    if GUI.frame.contentFrame.shownFrame and GUI.frame.contentFrame.shownFrame.OnSearch then
        GUI.frame.contentFrame.shownFrame.OnSearch(self:GetText())
    end
end

-- Search box
local function SearchBoxOnClear(self)
    if GUI.frame.contentFrame.shownFrame and GUI.frame.contentFrame.shownFrame.OnSearchClear then
        GUI.frame.contentFrame.shownFrame.OnSearchClear()
    end
end

local function SearchBoxOnTextChanged(self, pI)
    if pI and GUI.frame.contentFrame.shownFrame and GUI.frame.contentFrame.shownFrame.OnSearchTextChanged then
        GUI.frame.contentFrame.shownFrame.OnSearchTextChanged(self:GetText())
    end
end

-- Info Button
local function GUI_InfoOnEnter(self)
    local tooltip = GetAlTooltip()
    tooltip:SetOwner(self, "ANCHOR_LEFT", (self:GetWidth() * 0.5), 5)
    tooltip:AddLine("AtlasLootClassic", 0, 1, 0)
    tooltip:AddLine(format(TT_INFO_ENTRY, AL["Shift + Left Click"], AL["Add item into chat"]))
    tooltip:AddLine(format(TT_INFO_ENTRY, AL["Ctrl + Left Click"], AL["Shows the item in the Dressing room"]))
    tooltip:AddLine(format(TT_INFO_ENTRY, AL["Alt + Left Click"], AL["Set/Remove the item as favourite"]))
    if AtlasLoot.db.enableWoWHeadIntegration then
        tooltip:AddLine(format(TT_INFO_ENTRY, AL["Shift + Right Click"], AL["Shows a copyable link for WoWHead"]))
    end
    tooltip:Show()
end

local function GUI_InfoOnLeave(self)
    GetAlTooltip():Hide()
end

-- Transmog
local function TransmogButton_Refresh(self)
    self.texture:SetDesaturated(not AtlasLoot.db.GUI.transmogHighlighter)

    if GUI.frame.contentFrame.shownFrame and GUI.frame.contentFrame.shownFrame.OnTransMogUpdate then
        GUI.frame.contentFrame.shownFrame.OnTransMogUpdate()
    end
end

local function TransmogButton_OnClick(self, button)
    AtlasLoot.db.GUI.transmogHighlighter = not AtlasLoot.db.GUI.transmogHighlighter
    TransmogButton_Refresh(self)
end

local function TransmogButton_OnEnter(self, owner)
    local tooltip = GetAlTooltip()
    tooltip:ClearLines()
    if owner and type(owner) == "table" then
        tooltip:SetOwner(owner[1], owner[2], owner[3], owner[4])
    else
        tooltip:SetOwner(self, "ANCHOR_RIGHT", -(self:GetWidth() * 0.5), 5)
    end
    tooltip:AddLine(TRANSMOGRIFY)
    tooltip:Show()
end

local function TransmogButton_OnLeave(self)
    GetAlTooltip():Hide()
end

-- ################################
-- DropDowns/Select
-- ################################
-- Called when the module is loaded
local linkedContentLastBoss = nil
local function InferContentPhaseFromItems(content)
    if not content or type(content.items) ~= "table" or not ContentPhase then return nil end
    local counts, seen = {}, {}
    local function scan(value, depth)
        if type(value) ~= "table" or depth > 10 or seen[value] then return end
        seen[value] = true
        -- AtlasLoot item rows use {slot, itemID, ...}.
        if type(value[1]) == "number" and type(value[2]) == "number" and value[2] > 0 then
            local phase = ContentPhase:GetForItemID(value[2])
            if type(phase) == "number" and phase > 0 then
                counts[phase] = (counts[phase] or 0) + 1
            end
            return
        end
        for _, child in pairs(value) do
            if type(child) == "table" then scan(child, depth + 1) end
        end
    end
    scan(content.items, 0)
    local bestPhase, bestCount
    for phase, count in pairs(counts) do
        if not bestCount or count > bestCount or (count == bestCount and phase < bestPhase) then
            bestPhase, bestCount = phase, count
        end
    end
    return bestPhase
end

local function GetContentPhaseForMenu(content, gameVersion)
    if not content then return nil end
    local phase
    if gameVersion == AtlasLoot.WRATH_VERSION_NUM then
        phase = content.ContentPhaseWrath or content.ContentPhase
    elseif gameVersion == AtlasLoot.BC_VERSION_NUM then
        phase = content.ContentPhaseBC or content.ContentPhase
    else
        phase = content.ContentPhase
    end
    -- Older WotLK data files often omit phase metadata on the instance itself.
    -- Infer it from the release phases of its loot rows when possible.
    return phase or InferContentPhaseFromItems(content)
end

local function GetPhaseMenuName(phase)
    if type(phase) ~= "number" then return "Phase unknown" end
    if phase == 2.5 then return "Phase 2.5" end
    return "Phase " .. tostring(phase)
end

LoadAtlasLootModule = function(abc)
    local moduleList = AtlasLoot.ItemDB:GetModuleList(db.selected[1])
    local moduleData = AtlasLoot.ItemDB:Get(db.selected[1])
    local gameVersion = moduleData:GetAviableGameVersion(db.selectedGameVersion)
    local contentTypes = moduleData:GetContentTypes()
    local data = {}
    local loadedContent = {}
    local _, contentIndex
    local first
    local foundDbValue
    local content
    local linkedContent = AtlasLoot.ItemDB:GetCorrespondingField(db.selected[1], db.selected[2], db.selectedGameVersion)
    if linkedContent then
        db.selected[2] = linkedContent
        foundDbValue = true
        if GUI.frame.boss then
            linkedContentLastBoss = GUI.frame.boss:GetSelected()
        end
    end
    for i = 1, #moduleList do
        content = moduleList[i]
        if moduleData[content].gameVersion == gameVersion or moduleData[content].gameVersion == 0 then
            if not first then first = content end
            if content == db.selected[2] then foundDbValue = true end

            -- contentName, contentIndex, contentColor
            _, contentIndex = moduleData[content]:GetContentType()
            -- Crafting has no raid-style release phases: group it only by profession type.
            -- Other modules retain the existing phase + content-type grouping.
            local isCraftingModule = db.selected[1] == "AtlasLootClassic_Crafting"
            local phase
            if not isCraftingModule and db.selected[1] ~= "AtlasLootClassic_Collections" then
                phase = GetContentPhaseForMenu(moduleData[content], gameVersion)
            end
            local phaseKey = type(phase) == "number" and tostring(phase) or "unknown"
            local groupKey = isCraftingModule and ("crafting:" .. tostring(contentIndex)) or (phaseKey .. ":" .. tostring(contentIndex))
            if not loadedContent[groupKey] then
                local contentName = contentTypes[contentIndex][1]
                local icon
                if isCraftingModule then
                    -- The crafting content type is shared by every profession;
                    -- use a neutral group icon and assign profession icons to each row below.
                    icon = "Interface\\Icons\\INV_Misc_Book_09"
                else
                    local moduleIcons = {
                        AtlasLootClassic_DungeonsAndRaids = {
                            -- Dungeon rows use their own instance icon below; only raid groups get category icons.
                            [2] = "Interface\\Icons\\Achievement_Raid_10",
                            [3] = "Interface\\Icons\\Achievement_Raid_10",
                            [4] = "Interface\\Icons\\Achievement_Raid_25",
                        },
                        AtlasLootClassic_Collections = {
                            [1] = "Interface\\Icons\\INV_Misc_Coin_01",
                            [2] = "Interface\\Icons\\INV_Chest_Cloth_17",
                            [3] = "Interface\\Icons\\INV_Misc_Bag_10",
                            [4] = "Interface\\Icons\\INV_Misc_Food_62",
                        },
                        AtlasLootClassic_Factions = {
                            [1] = "Interface\\Icons\\INV_Misc_TabardPVP_01", -- Factions / reputation
                            [2] = "Interface\\Icons\\INV_Misc_Ticket_Tarot_Beasts_01", -- Secondary factions
                        },
                        AtlasLootClassic_PvP = {
                            [1] = "Interface\\Icons\\INV_Misc_Banner_01", -- Battlegrounds
                            [2] = "Interface\\Icons\\Achievement_Arena_2v2_7", -- General PvP
                        },
                    }
                    icon = moduleIcons[db.selected[1]] and moduleIcons[db.selected[1]][contentIndex]
                end
                if not icon then
                    local fallbackIcons = {
                        AtlasLootClassic_DungeonsAndRaids = "Interface\\Icons\\INV_Misc_Map_01",
                        AtlasLootClassic_Collections = "Interface\\Icons\\INV_Misc_Bag_10",
                        AtlasLootClassic_Factions = "Interface\\Icons\\INV_Misc_TabardPVP_01",
                        AtlasLootClassic_PvP = "Interface\\Icons\\INV_Misc_Banner_01",
                    }
                    icon = fallbackIcons[db.selected[1]] or "Interface\\Icons\\INV_Misc_Book_09"
                end
                loadedContent[groupKey] = {
                    _phase = phase,
                    _contentIndex = contentIndex,
                    _entryIcon = icon,
                    info = {
                        name = (isCraftingModule or db.selected[1] == "AtlasLootClassic_Collections") and contentName or (GetPhaseMenuName(phase) .. " - " .. contentName),
                        bgColor = contentTypes[contentIndex][2],
                        icon = isCraftingModule and icon or nil,
                    }
                }
            end
            -- add favourites
            local name = moduleData[content]:GetName()
            local tt_title = moduleData[content]:GetName()
            local tt_text = moduleData[content]:GetInfo()
            if Favourites then
                local favCounts = Favourites:CountFavouritesByList(db.selected[1], content)
                local favOverall = 0
                for listName, itemCount in pairs(favCounts) do
                    if tt_text ~= nil then
                        tt_text = tt_text.."\n"
                    end
                    tt_text = (tt_text or "")..Favourites:GetFavouriteListText(listName, itemCount)
                    favOverall = favOverall + itemCount
                end
                if favOverall > 0 then
                    name = name..Favourites:GetFavouriteCountText(favOverall)
                end
            end
            -- add ini
            local entryIcon = loadedContent[groupKey]._entryIcon
            if db.selected[1] == "AtlasLootClassic_DungeonsAndRaids" then
                local instanceKey = tostring(content):lower():gsub("[^%a]", ""):gsub("wrath$", ""):gsub("bcc$", ""):gsub("classic$", "")
                local displayKey = tostring(moduleData[content]:GetName(true) or ""):lower():gsub("[^%a]", "")
                local instanceIcons = {
                    theoculus = "Interface\\Icons\\Achievement_Dungeon_Nexus80_Heroic",
                    thenexus = "Interface\\Icons\\Achievement_Dungeon_Nexus80",
                    thecullingofstratholme = "Interface\\Icons\\Achievement_Dungeon_CoTStratholme_Heroic",
                    theviolethold = "Interface\\Icons\\Achievement_Dungeon_TheVioletHold_Heroic",
                    theforgeofsouls = "Interface\\Icons\\achievement_dungeon_icecrown_forgeofsouls",
                    thepitofsaron = "Interface\\Icons\\achievement_dungeon_icecrown_pitofsaron",
                    thehallsofreflection = "Interface\\Icons\\achievement_dungeon_icecrown_hallsofreflection",
                    ahnkahet = "Interface\\Icons\\Achievement_Dungeon_AzjolLowercity_Heroic",
                    azjolnerub = "Interface\\Icons\\Achievement_Dungeon_AzjolUppercity_Heroic",
                    draktharonkeep = "Interface\\Icons\\Achievement_Dungeon_Drak'Tharon_Heroic",
                    gundrak = "Interface\\Icons\\Achievement_Dungeon_Gundrak",
                    hallsoflightning = "Interface\\Icons\\Achievement_Dungeon_Ulduar80_Heroic",
                    hallsofstone = "Interface\\Icons\\Achievement_Dungeon_Ulduar77_Heroic",
                    nexus = "Interface\\Icons\\Achievement_Dungeon_Nexus80",
                    oculus = "Interface\\Icons\\Achievement_Dungeon_Nexus80_Heroic",
                    cullingofstratholme = "Interface\\Icons\\Achievement_Dungeon_CoTStratholme_Heroic",
                    utgardekeep = "Interface\\Icons\\Achievement_Dungeon_UtgardeKeep",
                    utgardepinnacle = "Interface\\Icons\\Achievement_Dungeon_UtgardePinnacle",
                    violethold = "Interface\\Icons\\Achievement_Dungeon_TheVioletHold_Heroic",
                    trialofthechampion = "Interface\\Icons\\INV_Misc_Token_ArgentDawn2",
                    forgeofsouls = "Interface\\Icons\\achievement_dungeon_icecrown_forgeofsouls",
                    pitofsaron = "Interface\\Icons\\achievement_dungeon_icecrown_pitofsaron",
                    hallsofreflection = "Interface\\Icons\\achievement_dungeon_icecrown_hallsofreflection",
                    naxxramas = "Interface\\Icons\\Achievement_Dungeon_Naxxramas",
                    obsidiansanctum = "Interface\\Icons\\Ability_Mount_Drake_Twilight",
                    vaultofarchavon = "Interface\\Icons\\INV_EssenceOfWintergrasp",
                    theeyeofeternity = "Interface\\Icons\\Achievement_Dungeon_NexusRaid",
                    eyeofeternity = "Interface\\Icons\\Achievement_Dungeon_NexusRaid",
                    ulduar = "Interface\\Icons\\INV_Helmet_122",
                    trialofthecrusader = "Interface\\Icons\\Achievement_Reputation_ArgentChampion",
                    onyxiaslair = "Interface\\Icons\\Achievement_Boss_Onyxia",
                    icecrowncitadel = "Interface\\Icons\\Achievement_Zone_IceCrown_01",
                    rubysanctum = "Interface\\Icons\\Spell_Shadow_Twilight",
                }
                entryIcon = instanceIcons[displayKey] or instanceIcons[instanceKey] or entryIcon
                if not entryIcon or entryIcon == "Interface\\Icons\\INV_Misc_Map_01" then
                    entryIcon = "Interface\\Icons\\INV_Misc_Map_01"
                end
            end
            if db.selected[1] == "AtlasLootClassic_Collections" then
                local collectionIcons = {
                    TierSets = "INV_Chest_Cloth_17", DungeonSets = "INV_Chest_Plate_01",
                    ZGSets = "INV_Misc_Head_Leopard_01", AQSets = "INV_Misc_QirajiCrystal_01",
                    MiscSets = "INV_Chest_Cloth_17", Glyphs = "INV_Inscription_Tradeskill01",
                    WorldEpics = "INV_Enchant_VoidCrystal", Mounts = "Ability_Mount_RidingHorse",
                    Companions = "INV_Pet_BabyBlizzardBear", Tabards = "INV_Shirt_GuildTabard_01",
                    Legendarys = "INV_Sword_39", Darkmoon = "INV_Misc_Ticket_Darkmoon_01",
                    GurubashiArena = "INV_Sword_27", FishingExtravaganza = "Trade_Fishing",
                    LunarFestival = "INV_Misc_ElvenCoins", ValentinesDay = "INV_ValentinesCandy",
                    Noblegarden = "INV_Egg_01", ChildrensWeek = "INV_Misc_Toy_10",
                    MidsummerFestival = "Inv_Misc_SummerFest_BrazierOrange", HarvestFestival = "INV_Misc_Food_62",
                    Halloween = "INV_Misc_Food_59", DayoftheDead = "inv_misc_bone_humanskull_02",
                    PilgrimsBounty = "inv_thanksgiving_turkey", Brewfest = "INV_Holiday_BrewfestBuff_01",
                    WinterVeil = "INV_Misc_Gift_01",
                    ElementalInvasions = "Spell_Nature_ElementalShields", SilithusAbyssal = "INV_Misc_Qirajicrystal_01",
                    AQOpening = "INV_Misc_Gong_01", ScourgeInvasion = "Spell_Shadow_DeathCoil",
                }
                local key = tostring(content):gsub("Wrath$", ""):gsub("BCC$", ""):gsub("Classic$", "")
                local texture = collectionIcons[key]
                if texture then entryIcon = "Interface\\Icons\\" .. texture end
            end
            if db.selected[1] == "AtlasLootClassic_Crafting" then
                -- Crafting module keys include client suffixes such as "Wrath"
                -- (for example AlchemyWrath), so normalize the key before lookup.
                local professionIcons = {
                    alchemy = "Interface\\Icons\\Trade_Alchemy",
                    blacksmithing = "Interface\\Icons\\Trade_BlackSmithing",
                    enchanting = "Interface\\Icons\\Trade_Engraving",
                    engineering = "Interface\\Icons\\Trade_Engineering",
                    tailoring = "Interface\\Icons\\Trade_Tailoring",
                    leatherworking = "Interface\\Icons\\Trade_Leatherworking",
                    mining = "Interface\\Icons\\Trade_Mining",
                    skinning = "Interface\\Icons\\INV_Misc_Pelt_Wolf_01",
                    herbalism = "Interface\\Icons\\Spell_Nature_NatureTouchGrow",
                    cooking = "Interface\\Icons\\INV_Misc_Food_15",
                    firstaid = "Interface\\Icons\\Spell_Holy_SealOfSacrifice",
                    fishing = "Interface\\Icons\\Trade_Fishing",
                    jewelcrafting = "Interface\\Icons\\INV_Misc_Gem_01",
                    inscription = "Interface\\Icons\\INV_Inscription_Tradeskill01",
                }
                local professionKey = tostring(content):lower()
                professionKey = professionKey:gsub("wrath$", ""):gsub("bcc$", ""):gsub("classic$", "")
                professionKey = professionKey:gsub("[^%a]", "")
                entryIcon = professionIcons[professionKey] or entryIcon
            elseif db.selected[1] == "AtlasLootClassic_Factions" then
                -- Use the database content key, not the localized display name.
                -- This guarantees that each Wrath faction receives its own supplied icon.
                local factionKey = tostring(content):lower():gsub("wrath$", ""):gsub("bcc$", ""):gsub("classic$", "")
                factionKey = factionKey:gsub("[^%a]", "")
                local factionIcons = {
                    argentcrusade = "Interface\\Icons\\INV_Jewelry_Talisman_08",
                    frenzyhearttribe = "Interface\\Icons\\Ability_Mount_WhiteDireWolf",
                    kirintor = "Interface\\Icons\\Achievement_Reputation_KirinTor",
                    knightsoftheebonblade = "Interface\\Icons\\INV_Sword_126",
                    theashenverdict = "Interface\\Icons\\INV_Jewelry_Talisman_08",
                    thekaluak = "Interface\\Icons\\Achievement_Reputation_Tuskarr",
                    theoracles = "Interface\\Icons\\achievement_reputation_murlocoracle",
                    thesonsofhodir = "Interface\\Icons\\Spell_Frost_IceShard",
                    thewyrmrestaccord = "Interface\\Icons\\Achievement_Reputation_WyrmrestTemple",
                    thesunreavers = "Interface\\Icons\\inv_misc_tabardpvp_02",
                }
                entryIcon = factionIcons[factionKey] or entryIcon
                local factionName = tostring(moduleData[content]:GetName() or ""):lower()
                if not factionIcons[factionKey] then
                    if factionName:find("horde", 1, true) then
                        entryIcon = "Interface\\Icons\\INV_BannerPVP_01"
                    elseif factionName:find("alliance", 1, true) then
                        entryIcon = "Interface\\Icons\\INV_BannerPVP_02"
                    end
                end
            elseif db.selected[1] == "AtlasLootClassic_PvP" then
                local pvpName = tostring(moduleData[content]:GetName() or ""):lower()
                if pvpName:find("arena", 1, true) then
                    entryIcon = "Interface\\Icons\\Achievement_Arena_2v2_7"
                elseif pvpName:find("battleground", 1, true) or pvpName:find("alterac", 1, true) or pvpName:find("arathi", 1, true) or pvpName:find("warsong", 1, true) then
                    entryIcon = "Interface\\Icons\\INV_Misc_Banner_01"
                end
            end
            loadedContent[groupKey][ #loadedContent[groupKey]+1 ] = {
                id			= content,
                name		= name,
                icon		= entryIcon,
                tt_title	= tt_title,
                tt_text		= tt_text,
            }
        end
    end

    local phaseOrder = {1, 2, 2.5, 3, 4, 5, 6}
    -- Put all dungeon categories first, then all raid categories. Within each
    -- content type, retain ascending phase order so later dungeons never split raids.
    local orderedTypes = {}
    for i = 1, #contentTypes do orderedTypes[#orderedTypes + 1] = i end
    local function typePriority(index)
        local label = tostring(contentTypes[index] and contentTypes[index][1] or ""):lower()
        if label:find("dungeon", 1, true) then return 1 end
        if label:find("raid", 1, true) then return 2 end
        return 3
    end
    table.sort(orderedTypes, function(a, b)
        local pa, pb = typePriority(a), typePriority(b)
        if pa ~= pb then return pa < pb end
        return a < b
    end)
    local isCraftingModule = db.selected[1] == "AtlasLootClassic_Crafting"
    for _, typeIndex in ipairs(orderedTypes) do
        if isCraftingModule then
            local group = loadedContent["crafting:" .. tostring(typeIndex)]
            if group then data[#data+1] = group end
        else
            for _, phaseValue in ipairs(phaseOrder) do
                local group = loadedContent[tostring(phaseValue) .. ":" .. tostring(typeIndex)]
                if group then data[#data+1] = group end
            end
            local unknownGroup = loadedContent["unknown:" .. tostring(typeIndex)]
            if unknownGroup then data[#data+1] = unknownGroup end
        end
    end
    loadedContent = nil

    if data[0] and #data[0] > 0 then
        data[#data+1] = data[0]
        data[0] = nil
    end
    if not foundDbValue then
        db.selected[2] = first
    end

    GUI.frame.subCatSelect:SetData(data, db.selected[2])
    if GUI.frame.contentFrame.loadingDataText and GUI.frame.contentFrame.loadingDataText:IsShown() then
        GUI.frame.contentFrame.loadingDataText:Hide()
    end

    if not GUI.frame.contentFrame.itemsButton:IsShown() then
        GUI.frame.contentFrame.itemsButton:Show()
    end
end

function GUI:ShowLoadingInfo(addonName, noWipe, displayType)
    if not GUI.frame.contentFrame.loadingDataText then
        local text = GUI.frame.contentFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
        text:SetAllPoints(GUI.frame.contentFrame)
        text:SetJustifyH("CENTER")
        text:SetJustifyV("MIDDLE")
        text:SetTextColor(1,1,1)
        GUI.frame.contentFrame.loadingDataText = text
    end
    if GUI.frame.contentFrame.shownFrame and GUI.frame.contentFrame.shownFrame.Clear then
        GUI.frame.contentFrame.shownFrame.Clear()
    end
    if not noWipe then
        GUI.frame.subCatSelect:SetData(nil)
        GUI.frame.difficulty:SetData(nil)
        GUI.frame.boss:SetData(nil)
        GUI.frame.extra:SetData(nil)
        GUI.frame.contentFrame.modelButton:Hide()
        GUI.frame.contentFrame.itemsButton:Hide()
        GUI.frame.contentFrame.nextPageButton.info = nil
        GUI.frame.contentFrame.prevPageButton.info = nil
        GUI:RefreshNextPrevButtons()
        GUI.frame.contentFrame.clasFilterButton:Hide()
    end

    if not displayType or displayType == "InCombat" then
        GUI.frame.contentFrame.loadingDataText:SetText(str_format(AL["%s will finish loading after combat."], addonName))
    elseif displayType == "DISABLED" then
        GUI.frame.contentFrame.loadingDataText:SetText(str_format(AL["Required module %s is currently disabled."], addonName))
    elseif displayType == "MISSING" then
        GUI.frame.contentFrame.loadingDataText:SetText(str_format(AL["Required module %s is not installed."], addonName))
    else
        GUI.frame.contentFrame.loadingDataText:SetText(addonName)
    end

    GUI.frame.contentFrame.loadingDataText:Show()
end

local ModuleSelectFunction_FirstCall = true
local function ModuleSelectFunction(self, id, arg)
    db.selected[1] = id
    if ModuleSelectFunction_FirstCall then
        ModuleSelectFunction_FirstCall = false
    else
        db.selected[4] = 1
    end
    local combat = AtlasLoot.Loader:LoadModule(id, LoadAtlasLootModule, LOADER_STRING)
    if combat == "InCombat" then
        GUI:ShowLoadingInfo(id)
    end
end

local SubCatSelectFunction_FirstCall = true
local function SubCatSelectFunction(self, id, arg)
    db.selected[2] = id
    db.selected[3] = 0
    local moduleData = AtlasLoot.ItemDB:Get(db.selected[1])
    local difficultys = moduleData:GetDifficultys()
    local data = {}
    local dataExtra
    local selectedBoss

    local tabVal
    for i = 1, #moduleData[id].items do
        tabVal = moduleData[id].items[i]
        if tabVal then
            -- fix scaling jumps of diff list and get max number of user diffs
            if not tabVal.__numDiffEntrys then
                local counter = 0
                for count = 1, #difficultys do
                    if tabVal[count] then
                        counter = counter + 1
                    end
                end

                moduleData[id].__numDiffEntrys = counter > (moduleData[id].__numDiffEntrys or 0) and counter or moduleData[id].__numDiffEntrys
                tabVal.__numDiffEntrys = counter
            end
            moduleData:CheckForLink(id, i)
            if tabVal.ExtraList then
                if not dataExtra then dataExtra = {} end
                local name = moduleData[id]:GetNameForItemTable(i)
                local tt_title = moduleData[id]:GetNameForItemTable(i)
                local tt_text = tabVal.info
                if Favourites then
                    local favouriteCounts = Favourites:CountFavouritesByList(db.selected[1], db.selected[2], i)
                    local favouriteOverall = 0
                    for listName, itemCount in pairs(favouriteCounts) do
                        if tt_text ~= nil then
                            tt_text = tt_text.."\n"
                        end
                        tt_text = (tt_text or "")..Favourites:GetFavouriteListText(listName, itemCount)
                        favouriteOverall = favouriteOverall + itemCount
                    end
                    if (favouriteOverall > 0) then
                        name = name..Favourites:GetFavouriteCountText(favouriteOverall)
                    end
                end
                dataExtra[#dataExtra+1] = {
                    id = i,
                    name = name,
                    name_org = name,
                    coinTexture = tabVal.CoinTexture,
                    tt_title = tt_title,
                    tt_text = tt_text,
                    tt_text_org = tt_text
                }
                if not dataExtra[#dataExtra].name then dataExtra[#dataExtra] = nil end
            else
                data[#data+1] = {
                    id = i,
                    name = moduleData[id]:GetNameForItemTable(i),
                    name_org = moduleData[id]:GetNameForItemTable(i),
                    coinTexture = tabVal.CoinTexture,
                    tt_title = moduleData[id]:GetNameForItemTable(i),
                    tt_text = tabVal.info,
                    tt_text_org = tabVal.info
                }
                if not data[#data].name then data[#data] = nil end
                if linkedContentLastBoss and data[#data] and data[#data].name  == linkedContentLastBoss.name then
                    selectedBoss = i
                    linkedContentLastBoss = nil
                end
            end
        end
    end
    -- change difficulty from some instances
    -- this prevents load from unused modules
    db.selected[4] = moduleData[id].LoadDifficulty or db.selected[4]
    --if dataExtra then
        GUI.frame.extra:SetData(dataExtra)
    --end
    linkedContentLastBoss = nil

    db.selected[3] = selectedBoss or (data[1] and data[1].id or 1)
    GUI.frame.boss:SetData(data, db.selected[3])
end

local function BossSelectFunction(self, id, arg)
    GUI.frame.extra:SetSelected(nil)
    db.selected[3] = id
    db.selected[5] = 0
    local moduleData = AtlasLoot.ItemDB:Get(db.selected[1])
    moduleData:CheckForLink(db.selected[2], db.selected[3], true)
    local difficultys = moduleData:GetDifficultys()
    local data = {}
    local diffCount = 0
    local bossData = moduleData[db.selected[2]].items[id]
    for count = 1, #difficultys do
        if bossData[count] then
            local name = bossData[count].diffName or difficultys[count].name
            local tt_title = bossData[count].diffName or difficultys[count].name
            local tt_text = nil
            if Favourites then
                local favouriteCounts = Favourites:CountFavouritesByList(db.selected[1], db.selected[2], nil, count)
                local favouriteOverall = 0
                for listName, itemCount in pairs(favouriteCounts) do
                    if tt_text ~= nil then
                        tt_text = tt_text.."\n"
                    end
                    tt_text = (tt_text or "")..Favourites:GetFavouriteListText(listName, itemCount)
                    favouriteOverall = favouriteOverall + itemCount
                end
                if (favouriteOverall > 0) then
                    name = name..Favourites:GetFavouriteCountText(favouriteOverall)
                end
            end
            data[#data+1] = {
                id = count,
                name = name,
                tt_title = tt_title,
                tt_text = tt_text
            }
            diffCount = diffCount + 1
        end
    end

    GUI:UpdateRightSelection(moduleData[db.selected[2]].__numDiffEntrys or diffCount)
    GUI.frame.difficulty:SetData(data, moduleData:GetDifficulty(db.selected[2], db.selected[3], db.selected[4]))
    --UpdateFrames()
end

local function ExtraSelectFunction(self, id, arg)
    GUI.frame.boss:SetSelected(nil)
    db.selected[3] = id
    db.selected[5] = 0
    local moduleData = AtlasLoot.ItemDB:Get(db.selected[1])
    moduleData:CheckForLink(db.selected[2], id, true)
    local difficultys = moduleData:GetDifficultys()
    local data = {}
    local diffCount = 0
    for count = 1, #difficultys do
        if moduleData[db.selected[2]].items[id][count] then
            local name = moduleData[db.selected[2]].items[id][count].diffName or difficultys[count].name
            if db.selected[1] == "AtlasLootClassic_Collections" and db.selected[2] == "TierSets" then
                local tierName = moduleData[db.selected[2]].items[id].name or ""
                if tierName:find("ICC", 1, true) then
                    local levels = { vendor = "251", T10_1 = "264", T10_2 = "277" }
                    name = levels[difficultys[count].uniqueName] or name
                end
            end
            local tt_title = name
            local tt_text = ""

            if Favourites then
                local favCount = Favourites:CountFavouritesByList(db.selected[1], db.selected[2], id, count)
                local favOverall = 0
                for favList, favItems in pairs(favCount) do
                    tt_text = tt_text.."\n"..Favourites:GetFavouriteListText(favList, favItems)
                    favOverall = favOverall + favItems
                end
                name = name..Favourites:GetFavouriteCountText(favOverall)
            end
            data[ #data+1 ] = {
                id = count,
                name = name,
                tt_title = tt_title,
                tt_text = tt_text
            }
            diffCount = diffCount + 1
        end
    end

    GUI:UpdateRightSelection(diffCount)
    GUI.frame.difficulty:SetData(data, moduleData:GetDifficulty(db.selected[2], db.selected[3], db.selected[4]))
    --UpdateFrames()
end

local function DifficultySelectFunction(self, id, arg, start)
    if not start then
        db.selected[4] = id
    end
    if Favourites then
        -- Update boss tooltips to contain the number of favourite items per list
        for i, boss in ipairs(GUI.frame.boss.data) do
            -- count favourite items and add to tooltip
            local favCount = Favourites:CountFavouritesByList(db.selected[1], db.selected[2], i, id)
            local favOverall = 0
            local favText = ""
            for favList, favItems in pairs(favCount) do
                favText = favText.."\n"..Favourites:GetFavouriteListText(favList, favItems)
                favOverall = favOverall + favItems
            end
            boss.tt_text = (boss.tt_text_org or "")..favText
            boss.name = boss.name_org..Favourites:GetFavouriteCountText(favOverall)
        end
        GUI.frame.boss:UpdateContent()
    end
    UpdateFrames()
end

-- ################################
-- GUI functions
-- ################################
function GUI.Init()
    db = AtlasLoot.db.GUI

    -- Upgrade the previous test-build default (58) to the new default (70).
    -- Values other than the old default are preserved if the user customized it.
    if db.expansionIconSize == nil or db.expansionIconSize == 58 then
        db.expansionIconSize = 78
    end

    -- Apply an opaque, dark default skin even to profiles created by older
    -- versions. Keep font settings/colors untouched (white text remains white).
    local function SetDarkOpaque(color, r, g, b)
        if type(color) ~= "table" then return end
        color.r, color.g, color.b, color.a = r, g, b, 1
    end
    db.mainFrame = db.mainFrame or {}
    db.itemFont = db.itemFont or { font = "Friz Quadrata TT", size = 15 }
    if db.itemFont.size == nil or db.itemFont.size == 12 then db.itemFont.size = 15 end
    db.mainFrame.scale = 1.0 -- restore AtlasLoot original window scale
    db.mainFrame.resizeScale = tonumber(db.mainFrame.resizeScale) or 1.0
    db.mainFrame.title = db.mainFrame.title or {}
    db.contentTopBar = db.contentTopBar or {}
    db.contentBottomBar = db.contentBottomBar or {}
    db.content = db.content or {}
    SetDarkOpaque(db.mainFrame.bgColor, 0.075, 0.075, 0.075)
    SetDarkOpaque(db.mainFrame.title.bgColor, 0.025, 0.025, 0.025)
    SetDarkOpaque(db.contentTopBar.bgColor, 0.035, 0.035, 0.035)
    SetDarkOpaque(db.contentBottomBar.bgColor, 0.035, 0.035, 0.035)
    SetDarkOpaque(db.content.bgColor, 0.018, 0.018, 0.018)
    db.contentTopBar.useContentColor = false
    db.contentBottomBar.useContentColor = false
    db.content.showBgImage = false
    -- Expansion logo uses its original fixed size; no size slider.

    GUI:Create()

    -- Get favourites addon if loaded
    AtlasLoot.Addons:GetAddon("Favourites", OnFavouritesAddonLoad)

    -- Class Info
    PLAYER_CLASS, PLAYER_CLASS_FN = UnitClass("player")
    if GUI.frame and GUI.frame.contentFrame and GUI.frame.contentFrame.clasFilterButton then
        GUI.frame.contentFrame.clasFilterButton.selectedClassName = PLAYER_CLASS_FN
        ClassFilterButton_Refresh(GUI.frame.contentFrame.clasFilterButton)
    end

    -- create module list
    local data = {}

    local tmp = AtlasLoot.Loader:GetLootModuleList()
    local index = 0
    local first, foundDbValue
    local v
    if #tmp.module > 0 then
        index = index + 1
        data[index] = {
            info = {
                name = AL["AtlasLoot Modules"],
                bgColor = {0, 0, 0, 1},		-- Background color
            }
        }
        for i = 1, #tmp.module do
            v = tmp.module[i]
            if not first then first = v.addonName end
            if v.addonName == db.selected[1] then foundDbValue = true end
            data[index][ #data[index]+1 ] = {
                id			= v.addonName,
                name		= v.name,
                tt_title	= v.tt_title,
                tt_text		= v.tt_text,
            }
        end
    end
    if #tmp.custom > 0 then
        index = index + 1
        data[index] = {
            info = {
                name = AL["Custom Modules"],
                bgColor = {0, 0.3, 0, 1},		-- Background color
            }
        }
        for i = 1, #tmp.custom do
            v = tmp.custom[i]
            if not first then first = v.addonName end
            if v.addonName == db.selected[1] then foundDbValue = true end
            data[index][ #data[index]+1 ] = {
                id			= v.addonName,
                name		= v.name,
                tt_title	= v.tt_title,
                tt_text		= v.tt_text,
            }
        end
    end
    if not foundDbValue then
        db.selected[1] = first
    end
    if index == 0 then
        GUI.frame.moduleSelect:SetText(AL["No module found."])
    else
        GUI.frame.moduleSelect:SetData(data)
    end

    AtlasLoot.SlashCommands:AddResetFunction(GUI.ResetFrames, "frames", "gui")
    AtlasLoot.SlashCommands:Add("togglebg", function() db.hideBGImage = not db.hideBGImage end, AL["/al togglebg - Toggle the background image on loottables."])
end
AtlasLoot:AddInitFunc(GUI.Init)

function GUI:Toggle()
    if not self.frame and self.Create then
        self:Create()
    end
    if not self.frame then return end

    if self.frame:IsShown() then
        self.frame:Hide()
    else
        self.frame:Show()
    end
end

function GUI:HideContentFrame()
    if self.frame.contentFrame.shownFrame then
        self.frame.contentFrame.shownFrame:Hide()
    end
end

function GUI:RefreshNextPrevButtons()
    if GUI.frame.contentFrame.nextPageButton.info then
        GUI.frame.contentFrame.nextPageButton:Show()
    else
        GUI.frame.contentFrame.nextPageButton:Hide()
    end
    if GUI.frame.contentFrame.prevPageButton.info then
        GUI.frame.contentFrame.prevPageButton:Show()
    else
        GUI.frame.contentFrame.prevPageButton:Hide()
    end
end

function GUI:Create()
    if GUI_CREATED then return end
    GUI_CREATED = true
    local frameName = "AtlasLoot_GUI-Frame"

    local frame = CreateFrame("Frame", frameName, nil, _G.BackdropTemplateMixin and "BackdropTemplate" or nil)
    frame:ClearAllPoints()
    frame:SetParent(UIParent)
    frame:SetPoint(db.point[1], db.point[2], db.point[3], db.point[4], db.point[5])
    frame:SetWidth(920)
    frame:SetHeight(600)
    frame:SetResizable(true)
    if frame.SetMinResize then frame:SetMinResize(700, 460) end
    if frame.SetMaxResize then frame:SetMaxResize(1500, 980) end
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton", "RightButton")
    frame:SetScript("OnMouseDown", FrameOnDragStart)
    frame:SetScript("OnMouseUp", FrameOnDragStop)
    frame:SetScript("OnShow", FrameOnShow)
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetBackdrop(ALPrivate.BOX_BACKDROP)
    --frame:SetBackdropColor(0.45,0.45,0.45,1)
    frame:Hide()
    tinsert(UISpecialFrames, frameName)	-- allow ESC close

    frame.CloseButton = CreateFrame("Button", frameName.."-CloseButton", frame, "UIPanelCloseButton")
    frame.CloseButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)

    -- Bottom-right resize grip. Resizing changes the scale of the entire
    -- AtlasLoot window, so every child and all visible content stay in sync.
    frame.resizeGrip = CreateFrame("Button", nil, frame)
    frame.resizeGrip:SetSize(18, 18)
    frame.resizeGrip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
    frame.resizeGrip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    frame.resizeGrip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    frame.resizeGrip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    frame.resizeGrip:SetFrameLevel(frame:GetFrameLevel() + 10)
    frame.resizeGrip:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then frame:StartSizing("BOTTOMRIGHT") end
    end)
    frame.resizeGrip:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        local w, h = frame:GetWidth(), frame:GetHeight()
        local scale = math.min(w / 920, h / 600)
        scale = math.max(0.76, math.min(1.6, scale))
        db.mainFrame.resizeScale = scale
        frame:SetScale(scale)
        frame:SetSize(920, 600)
    end)
    frame.resizeGrip:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Resize AtlasLoot")
        GameTooltip:Show()
    end)
    frame.resizeGrip:SetScript("OnLeave", function() GameTooltip:Hide() end)

    --frame.Title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    --frame.Title:SetPoint("TOP", frame, "TOP", 0, -10)
    --frame.Title:SetText(AL["AtlasLoot"])

    frame.titleFrame = AtlasLoot.GUI.CreateTextWithBg(frame, 0, 0)
    frame.titleFrame:SetPoint("TOPLEFT", frame, 10, -7)
    frame.titleFrame:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -30, -25)
    frame.titleFrame.text:SetText(AL["AtlasLoot"])

    frame.titleFrame.infoButton = CreateFrame("Button", nil, frame)
    frame.titleFrame.infoButton:SetSize(16, 16)
    frame.titleFrame.infoButton:SetNormalTexture("Interface\\Buttons\\UI-HelpButton")
    frame.titleFrame.infoButton:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    frame.titleFrame.infoButton:SetPoint("RIGHT", frame.CloseButton, "LEFT", -2, 0)
    frame.titleFrame.infoButton:SetFrameLevel(frame.CloseButton:GetFrameLevel() + 1)
    frame.titleFrame.infoButton:SetScript("OnEnter", GUI_InfoOnEnter)
    frame.titleFrame.infoButton:SetScript("OnLeave", GUI_InfoOnLeave)

    -- Compact gear shortcut in the upper-left corner.
    frame.titleFrame.settingsButton = CreateFrame("Button", nil, frame.titleFrame)
    frame.titleFrame.settingsButton:SetSize(20, 20)
    frame.titleFrame.settingsButton:SetPoint("LEFT", frame.titleFrame, "LEFT", 4, 0)
    local settingsIcon = frame.titleFrame.settingsButton:CreateTexture(nil, "ARTWORK")
    settingsIcon:SetAllPoints(frame.titleFrame.settingsButton)
    settingsIcon:SetTexture("Interface\\Icons\\INV_Misc_Gear_01")
    settingsIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.titleFrame.settingsButton.icon = settingsIcon
    frame.titleFrame.settingsButton:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    frame.titleFrame.settingsButton:SetScript("OnEnter", function(self)
        self.icon:ClearAllPoints()
        self.icon:SetSize(24, 24)
        self.icon:SetPoint("CENTER", self, "CENTER")
        self.icon:SetVertexColor(1, 0.88, 0.35, 1)
    end)
    frame.titleFrame.settingsButton:SetScript("OnLeave", function(self)
        self.icon:ClearAllPoints()
        self.icon:SetAllPoints(self)
        self.icon:SetVertexColor(1, 1, 1, 1)
    end)
    frame.titleFrame.settingsButton:SetScript("OnMouseDown", function(self)
        self.icon:ClearAllPoints()
        self.icon:SetSize(18, 18)
        self.icon:SetPoint("CENTER", self, "CENTER", 1, -1)
    end)
    frame.titleFrame.settingsButton:SetScript("OnMouseUp", function(self)
        self.icon:ClearAllPoints()
        if self:IsMouseOver() then
            self.icon:SetSize(24, 24)
            self.icon:SetPoint("CENTER", self, "CENTER")
            self.icon:SetVertexColor(1, 0.88, 0.35, 1)
        else
            self.icon:SetAllPoints(self)
            self.icon:SetVertexColor(1, 1, 1, 1)
        end
    end)
    frame.titleFrame.settingsButton:SetScript("OnClick", function()
        if not IsAddOnLoaded("AtlasLootClassic_Options") then
            local loaded = LoadAddOn("AtlasLootClassic_Options")
            if not loaded then return end
        end
        if AtlasLoot.Options and type(AtlasLoot.Options.Show) == "function" then
            AtlasLoot.Options:Show()
        end
    end)

    frame.titleFrame.version = frame.titleFrame:CreateFontString(nil, "ARTWORK")
    frame.titleFrame.version:SetPoint("BOTTOMRIGHT", frame.titleFrame, "BOTTOMRIGHT", -20, 1)
    frame.titleFrame.version:SetTextColor(1, 1, 1, 0.85)
    frame.titleFrame.version:SetSize(190, 14)
    frame.titleFrame.version:SetFont(_G["SystemFont_Tiny"]:GetFont(), 12)
    frame.titleFrame.version:SetJustifyH("RIGHT")
    frame.titleFrame.version:SetJustifyV("BOTTOM")
    frame.titleFrame.version:SetText("V6.1.3 forked by saramon")

    frame.titleFrame.newVersion = frame.titleFrame:CreateFontString(nil, "ARTWORK")
    frame.titleFrame.newVersion:SetPoint("LEFT", frame.titleFrame, "LEFT", 5, 1)
    frame.titleFrame.newVersion:SetTextColor(0, 1, 0, 1)
    frame.titleFrame.newVersion:SetFont(_G["SystemFont_Tiny"]:GetFont(), 10)
    frame.titleFrame.newVersion:SetJustifyH("LEFT")
    frame.titleFrame.newVersion:SetJustifyV("MIDDLE")
    frame.titleFrame.newVersion:SetText(AL["New version available!"])

    frame.gameVersionButton = CreateFrame("Button", frameName.."-gameVersionButton", frame)
    frame.gameVersionButton:SetPoint("TOPLEFT", frame, "TOPLEFT", 258, -33)
    -- Keep the button's layout footprint fixed; only the logo texture is resized.
    frame.gameVersionButton:SetSize(64, 32)
    frame.gameVersionButton:SetFrameLevel(frame:GetFrameLevel() + 2)
    frame.gameVersionButton:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    frame.gameVersionButton:SetScript("OnClick", GameVersionSelect_OnClick)

    frame.gameVersionButton.Box = {}

    local function CreateBorderTexture()
        local t = frame.gameVersionButton:CreateTexture(nil, "ARTWORK")
        return t
    end

    local lineGap = 1
    local thickness = 1

    local top = CreateBorderTexture()
    top:SetPoint("TOPLEFT", -lineGap, lineGap)
    top:SetPoint("TOPRIGHT", lineGap, lineGap)
    top:SetHeight(thickness)

    local bottom = CreateBorderTexture()
    bottom:SetPoint("BOTTOMLEFT", -lineGap, -lineGap)
    bottom:SetPoint("BOTTOMRIGHT", lineGap, -lineGap)
    bottom:SetHeight(thickness)

    local left = CreateBorderTexture()
    left:SetPoint("TOPLEFT", -lineGap, lineGap)
    left:SetPoint("BOTTOMLEFT", -lineGap, -lineGap)
    left:SetWidth(thickness)

    local right = CreateBorderTexture()
    right:SetPoint("TOPRIGHT", lineGap, lineGap)
    right:SetPoint("BOTTOMRIGHT", lineGap, -lineGap)
    right:SetWidth(thickness)

    frame.gameVersionLogo = frame:CreateTexture(frameName.."-gameVersionLogo", "ARTWORK")
    frame.gameVersionLogo:SetTexture(538639)
    frame.gameVersionLogo:SetPoint("CENTER", frame.gameVersionButton, "CENTER")
    frame.gameVersionButton.texture = frame.gameVersionLogo
    -- Keep the expansion logo size user-configurable from AtlasLoot settings.
    local initialExpansionIconSize = tonumber(db and db.expansionIconSize) or 78
    frame.gameVersionLogo:SetSize(initialExpansionIconSize, initialExpansionIconSize * 0.5)
    function GUI.RefreshExpansionIconSize()
        local size = tonumber(db and db.expansionIconSize) or 78
        size = math.max(24, math.min(90, size))
        if GUI.frame and GUI.frame.gameVersionButton and GUI.frame.gameVersionLogo then
            GUI.frame.gameVersionLogo:SetSize(size, size * 0.5)
            GUI.frame.gameVersionButton:SetSize(size + 6, size * 0.5 + 6)
        end
    end
    GUI.RefreshExpansionIconSize()

    frame.moduleSelect = GUI:CreateDropDown()
    frame.moduleSelect:SetParPoint("RIGHT", frame.gameVersionButton, "LEFT", -5, -4)
    frame.moduleSelect:SetWidth(245)
    frame.moduleSelect:SetTitle(AL["Select Module"])
    frame.moduleSelect:SetText("Select Module")
    frame.moduleSelect:SetButtonOnClick(ModuleSelectFunction)

    frame.subCatSelect = GUI:CreateDropDown()
    frame.subCatSelect:SetParPoint("LEFT", frame.gameVersionButton, "RIGHT", 5, -4)
    frame.subCatSelect:SetWidth(245)
    frame.subCatSelect:SetTitle(AL["Select Subcategory"])
    frame.subCatSelect:SetText("Select Subcategory")
    frame.subCatSelect:SetButtonOnClick(SubCatSelectFunction)

    frame.difficulty = GUI:CreateSelect()
    frame.difficulty:SetParPoint("TOPRIGHT", frame, "TOPRIGHT", -10, -40)
    frame.difficulty:SetWidth(320)
    frame.difficulty:SetNumEntrys(2)
    frame.difficulty:ShowSelectedCoin(true)
    frame.difficulty:SetButtonOnClick(DifficultySelectFunction)

    frame.boss = GUI:CreateSelect()
    frame.boss:SetParPoint("TOPLEFT", frame.difficulty.frame, "BOTTOMLEFT", 0, -10)
    frame.boss:SetWidth(320)
    frame.boss:SetNumEntrys(22)
    frame.boss:SetButtonOnClick(BossSelectFunction)

    frame.extra = GUI:CreateSelect()
    frame.extra:SetParPoint("TOPLEFT", frame.boss.frame, "BOTTOMLEFT", 0, -10)
    frame.extra:SetWidth(320)
    frame.extra:SetNumEntrys(5)
    frame.extra:SetButtonOnClick(ExtraSelectFunction)

    frameName =  "AtlasLoot_GUI-ItemFrame"

    frame.contentFrame = CreateFrame("Frame", frameName)
    frame.contentFrame:ClearAllPoints()
    frame.contentFrame:SetParent(frame)
    frame.contentFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, -70)
    frame.contentFrame:SetWidth(560)		-- Frame = 560, Abstand = 20, Button = 270
    frame.contentFrame:SetHeight(510)		-- Frame = 460, Abstand = 10, Button = 30
    frame.contentFrame.shownFrame = nil

    frame.contentFrame.title = frame.contentFrame:CreateFontString(frameName.."-title", "ARTWORK", "GameFontHighlightLarge")
    frame.contentFrame.title:SetPoint("TOP", frame.contentFrame, "TOP")
    frame.contentFrame.title:SetJustifyH("CENTER")
    frame.contentFrame.title:SetText("")
    frame.contentFrame.title:SetWidth(frame.contentFrame:GetWidth())
    frame.contentFrame.title:SetHeight(30)

    frame.contentFrame.topBG = frame.contentFrame:CreateTexture(frameName.."-topBG","BACKGROUND")
    frame.contentFrame.topBG:SetPoint("TOPLEFT", frame.contentFrame, "TOPLEFT")
    frame.contentFrame.topBG:SetWidth(560)
    frame.contentFrame.topBG:SetHeight(30)

    frame.contentFrame.downBG = frame.contentFrame:CreateTexture(frameName.."-downBG","BACKGROUND")
    frame.contentFrame.downBG:SetPoint("TOPLEFT", frame.contentFrame, "TOPLEFT", 0, -480)
    frame.contentFrame.downBG:SetWidth(560)
    frame.contentFrame.downBG:SetHeight(30)

    frame.contentFrame.itemBG = frame.contentFrame:CreateTexture(frameName.."-itemBG","BACKGROUND")
    frame.contentFrame.itemBG:SetPoint("TOPLEFT", frame.contentFrame, "TOPLEFT", 0, -30)
    frame.contentFrame.itemBG:SetWidth(560)
    frame.contentFrame.itemBG:SetHeight(450)
    frame.contentFrame.itemBG:SetTexCoord(0.1, 0.7, 0.1, 0.7)

    -- #####
    -- Right -> Left
    -- #####
    frame.contentFrame.nextPageButton = CreateFrame("Button", frameName.."-nextPageButton")
    frame.contentFrame.nextPageButton:SetParent(frame.contentFrame)
    frame.contentFrame.nextPageButton:SetWidth(30)
    frame.contentFrame.nextPageButton:SetHeight(30)
    frame.contentFrame.nextPageButton:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
    frame.contentFrame.nextPageButton:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")
    frame.contentFrame.nextPageButton:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Disabled")
    frame.contentFrame.nextPageButton:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    frame.contentFrame.nextPageButton:SetPoint("RIGHT", frame.contentFrame.downBG, "RIGHT", 0, 0)
    frame.contentFrame.nextPageButton:SetScript("OnClick", NextPrevButtonOnClick)
    frame.contentFrame.nextPageButton.typ = "next"

    -- Model
    frame.contentFrame.modelButton = GUI.CreateButton()
    frame.contentFrame.modelButton:SetPoint("RIGHT", frame.contentFrame.nextPageButton, "LEFT", 0, 0)
    frame.contentFrame.modelButton:SetText(AL["Model"])
    frame.contentFrame.modelButton:SetScript("OnClick", ModelButtonOnClick)
    frame.contentFrame.modelButton:Hide()

    -- Sound
    frame.contentFrame.soundsButton = GUI.CreateButton()
    frame.contentFrame.soundsButton:SetPoint("RIGHT", frame.contentFrame.modelButton, "LEFT", -5, 0)
    frame.contentFrame.soundsButton:SetText(AL["Sounds"])
    frame.contentFrame.soundsButton:SetScript("OnClick", SoundButtonOnClick)

    -- #####
    -- Center
    -- #####
    frame.contentFrame.searchBox = CreateFrame("EditBox", frameName.."-SearchBox", frame.contentFrame, "SearchBoxTemplate")
    frame.contentFrame.searchBox:SetWidth(200)
    frame.contentFrame.searchBox:SetHeight(35)
    frame.contentFrame.searchBox:SetPoint("CENTER", frame.contentFrame.downBG, "CENTER", 0, 0)
    frame.contentFrame.searchBox:SetAutoFocus(false)
    frame.contentFrame.searchBox:SetMaxLetters(50)
    frame.contentFrame.searchBox:SetScript("OnEnterPressed", SearchBoxOnEnter)
    frame.contentFrame.searchBox:HookScript("OnTextChanged", SearchBoxOnTextChanged)
    frame.contentFrame.searchBox.clearButton:HookScript("OnClick", SearchBoxOnClear)
    frame.contentFrame.searchBox:Show()

    -- #####
    -- Left -> Right
    -- #####
    frame.contentFrame.prevPageButton = CreateFrame("Button", frameName.."-prevPageButton")
    frame.contentFrame.prevPageButton:SetParent(frame.contentFrame)
    frame.contentFrame.prevPageButton:SetWidth(30)
    frame.contentFrame.prevPageButton:SetHeight(30)
    frame.contentFrame.prevPageButton:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
    frame.contentFrame.prevPageButton:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down")
    frame.contentFrame.prevPageButton:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Disabled")
    frame.contentFrame.prevPageButton:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    frame.contentFrame.prevPageButton:SetPoint("LEFT", frame.contentFrame.downBG, "LEFT", 5, 0)
    frame.contentFrame.prevPageButton:SetScript("OnClick", NextPrevButtonOnClick)
    frame.contentFrame.prevPageButton.typ = "prev"

    frame.contentFrame.itemsButton = GUI.CreateButton()
    frame.contentFrame.itemsButton:SetPoint("LEFT", frame.contentFrame.prevPageButton, "RIGHT", 5, 0)
    frame.contentFrame.itemsButton:SetText(AL["Items"])
    frame.contentFrame.itemsButton:SetScript("OnClick", ItemButtonOnClick)

    -- Class Filter
    frame.contentFrame.clasFilterButton = CreateFrame("Button", frameName.."-clasFilterButton")
    frame.contentFrame.clasFilterButton:SetParent(frame.contentFrame)
    frame.contentFrame.clasFilterButton:RegisterForClicks("LeftButtonUp", "RightButtonUp");
    frame.contentFrame.clasFilterButton:SetWidth(25)
    frame.contentFrame.clasFilterButton:SetHeight(25)
    frame.contentFrame.clasFilterButton:SetPoint("LEFT", frame.contentFrame.itemsButton, "RIGHT", 5, 0)
    frame.contentFrame.clasFilterButton:SetScript("OnClick", ClassFilterButton_OnClick)
    frame.contentFrame.clasFilterButton:SetScript("OnShow", ClassFilterButton_OnShow)
    frame.contentFrame.clasFilterButton:SetScript("OnEnter", ClassFilterButton_OnEnter)
    frame.contentFrame.clasFilterButton:SetScript("OnLeave", ClassFilterButton_OnLeave)
    frame.contentFrame.clasFilterButton.mainButton = true
    --frame.contentFrame.clasFilterButton:Hide()

    frame.contentFrame.clasFilterButton.texture = frame.contentFrame.clasFilterButton:CreateTexture(frameName.."-clasFilterButton-texture","ARTWORK")
    frame.contentFrame.clasFilterButton.texture:SetAllPoints(frame.contentFrame.clasFilterButton)
    --frame.contentFrame.clasFilterButton.texture:SetTexture(CLASS_ICON_PATH[PLAYER_CLASS_FN])

    -- Transmog
    frame.contentFrame.transmogButton = CreateFrame("Button", frameName.."-transmofButton")
    frame.contentFrame.transmogButton:SetParent(frame.contentFrame)
    frame.contentFrame.transmogButton:RegisterForClicks("LeftButtonUp", "RightButtonUp");
    frame.contentFrame.transmogButton:SetWidth(25)
    frame.contentFrame.transmogButton:SetHeight(25)
    frame.contentFrame.transmogButton:SetPoint("LEFT", frame.contentFrame.clasFilterButton, "RIGHT", 5, 0)
    frame.contentFrame.transmogButton:SetScript("OnClick", TransmogButton_OnClick)
    frame.contentFrame.transmogButton:SetScript("OnEnter", TransmogButton_OnEnter)
    frame.contentFrame.transmogButton:SetScript("OnLeave", TransmogButton_OnLeave)
    frame.contentFrame.transmogButton.texture = frame.contentFrame.transmogButton:CreateTexture(frameName.."-transmogButton-texture","ARTWORK")
    frame.contentFrame.transmogButton.texture:SetAllPoints(frame.contentFrame.transmogButton)
    frame.contentFrame.transmogButton.texture:SetTexture("Interface\\Icons\\INV_Arcane_Orb")
    frame.contentFrame.transmogButton.texture:SetDesaturated(not AtlasLoot.db.GUI.transmogHighlighter)


    self.frame = frame

    GUI.RefreshMainFrame()
    GUI:UpdateRightSelection()

    self.ItemFrame:Create()
    -- Set itemframe as start frame
    frame.contentFrame.shownFrame = GUI.ItemFrame.frame
    --self.SoundFrame:Create()

    GUI.RefreshVersionUpdate()
end

local RightSelectionLastDiffEntrys = true
function GUI:UpdateRightSelection(diffEntrys)
    if RightSelectionLastDiffEntrys == diffEntrys then return end
    local frame = GUI.frame
    if not frame then return end

    diffEntrys = diffEntrys or RIGHT_SELECTION_ENTRYS.DIFF_MIN
    if diffEntrys > RIGHT_SELECTION_ENTRYS.DIFF_MAX then
        diffEntrys = RIGHT_SELECTION_ENTRYS.DIFF_MAX
    elseif diffEntrys < RIGHT_SELECTION_ENTRYS.DIFF_MIN then
        diffEntrys = RIGHT_SELECTION_ENTRYS.DIFF_MIN
    end
    local bossEntrys = RIGHT_SELECTION_ENTRYS.BOSS_MAX - diffEntrys

    frame.boss:SetNumEntrys(bossEntrys)
    frame.difficulty:SetNumEntrys(diffEntrys)

    RightSelectionLastDiffEntrys = diffEntrys
end

function GUI:ForceUpdate()
    db = AtlasLoot.db.GUI
    FIRST_SHOW = true
    if self.frame:IsShown() then
        self.frame:Hide()
        self.frame:Show()
    end
    GUI.RefreshStyle()
    --UpdateFrames()
end

function GUI.RefreshStyle()
    GUI.RefreshContentBackGround()
    GUI.RefreshMainFrame()
    GUI.RefreshFonts()
end

function GUI.ResetFrames()
    db.point = { "CENTER" }
    if GUI.frame then
        GUI.frame:ClearAllPoints()
        GUI.frame:SetPoint(db.point[1])
    end
end

-- Function to set Parent and Point of a frame
function GUI.Temp_SetParPoint(self, ...)
    local frame = self.frame or self
    frame:ClearAllPoints()
    -- check for Parent
    local tmp
    local parent = frame:GetParent()
    for i=1, select('#', ...) do
        tmp = select(i,...)
        if type(tmp) == "string" then
            if _G[tmp] and _G[tmp].GetObjectType then
                parent = _G[tmp]
                break
            end
        elseif type(tmp) == "table" and tmp.GetObjectType then
            parent = tmp
            break
        end
    end

    frame:SetParent(parent:GetObjectType() == "Frame" and parent or parent:GetParent())
    -- check if we have a overridden SetPoint
    if frame.SetPoint == GUI.Temp_SetParPoint then
        if frame.SetPointOri then
            frame:SetPointOri(...)
        else
            error("No SetPoint found ( :SetPointOri() )")
        end
    else
        frame:SetPoint(...)
    end
end

function GUI.RefreshVersionUpdate()
    if not GUI.frame then return end
    if AtlasLoot.IsAddonUpdateAviable() then
        GUI.frame.titleFrame.newVersion:Show()
    else
        GUI.frame.titleFrame.newVersion:Hide()
    end
end

function GUI.RefreshButtons()
    -- The old bottom-right content phase toggle was removed; phase information
    -- is now represented directly in the Select Subcategory list.
end

-- ################################
-- Option functions
-- ################################
function GUI.RefreshContentBackGround()
    if not GUI.frame or not GUI.curBgInfo then return end
    local frame = GUI.frame.contentFrame

    -- top Bg
    if db.contentTopBar.useContentColor and ( frame.topBG.curAlpha ~= db.contentTopBar.bgColor.a or frame.topBG.curColor ~= GUI.curBgInfo[1]) then
        frame.topBG:SetColorTexture(GUI.curBgInfo[1][1], GUI.curBgInfo[1][2], GUI.curBgInfo[1][3], db.contentTopBar.bgColor.a)
        frame.topBG.curColor = GUI.curBgInfo[1]
        frame.topBG.curAlpha = db.contentTopBar.bgColor.a
    elseif not db.contentTopBar.useContentColor and frame.topBG.curColor ~= db.contentTopBar.bgColor then
        frame.topBG:SetColorTexture(db.contentTopBar.bgColor.r, db.contentTopBar.bgColor.g, db.contentTopBar.bgColor.b, db.contentTopBar.bgColor.a)
        frame.topBG.curColor = db.contentTopBar.bgColor
    end

    -- content Bg
    if db.content.showBgImage and GUI.curBgInfo and GUI.curBgInfo[2] ~= ( GUI.lastBgInfo and GUI.lastBgInfo[2] or nil) then
        GUI.frame.contentFrame.itemBG:SetTexture(GUI.curBgInfo[2])
        GUI.frame.contentFrame.itemBG:SetAlpha(db.content.bgColor.a)
    elseif not db.content.showBgImage or not GUI.curBgInfo[2] then
        GUI.frame.contentFrame.itemBG:SetAlpha(1)
        GUI.frame.contentFrame.itemBG:SetColorTexture(db.content.bgColor.r, db.content.bgColor.g, db.content.bgColor.b, db.content.bgColor.a)
    end

    -- bottom Bg
    if db.contentBottomBar.useContentColor and ( frame.downBG.curAlpha ~= db.contentBottomBar.bgColor.a or frame.downBG.curColor ~= GUI.curBgInfo[1]) then
        frame.downBG:SetColorTexture(GUI.curBgInfo[1][1], GUI.curBgInfo[1][2], GUI.curBgInfo[1][3], db.contentBottomBar.bgColor.a)
        frame.downBG.curColor = GUI.curBgInfo[1]
        frame.downBG.curAlpha = db.contentBottomBar.bgColor.a
    elseif not db.contentBottomBar.useContentColor and frame.downBG.curColor ~= db.contentBottomBar.bgColor then
        frame.downBG:SetColorTexture(db.contentBottomBar.bgColor.r, db.contentBottomBar.bgColor.g, db.contentBottomBar.bgColor.b, db.contentBottomBar.bgColor.a)
        frame.downBG.curColor = db.contentBottomBar.bgColor
    end
end

function GUI.RefreshMainFrame()
    if not GUI.frame then return end

    local frame = GUI.frame
    frame:SetBackdropColor(db.mainFrame.bgColor.r, db.mainFrame.bgColor.g, db.mainFrame.bgColor.b, db.mainFrame.bgColor.a)
    frame.titleFrame:SetBackdropColor(db.mainFrame.title.bgColor.r, db.mainFrame.title.bgColor.g, db.mainFrame.title.bgColor.b, db.mainFrame.title.bgColor.a)
    GUI.RefreshFonts("title")
    GameVersionSelect_UpdateVersionTexture()

    frame:SetScale(tonumber(db.mainFrame.resizeScale) or 1.0)
end

function GUI.RefreshFonts(obj)
    if not GUI.frame then return end
    local frame = GUI.frame

    if not obj or obj == "title" then
        frame.titleFrame:SetFont(LibSharedMedia:Fetch("font", db.mainFrame.title.font), db.mainFrame.title.size)
        frame.titleFrame.text:SetTextColor(db.mainFrame.title.textColor.r, db.mainFrame.title.textColor.g, db.mainFrame.title.textColor.b, db.mainFrame.title.textColor.a)
        if frame.titleFrame.version then
            frame.titleFrame.version:SetFont(LibSharedMedia:Fetch("font", db.mainFrame.title.font), db.mainFrame.title.size)
        end
    end
    if not obj or obj == "contentFrame" then
        frame.contentFrame.title:SetFont(LibSharedMedia:Fetch("font", db.contentTopBar.font.font), db.contentTopBar.font.size)
        frame.contentFrame.title:SetTextColor(db.contentTopBar.font.color.r, db.contentTopBar.font.color.g, db.contentTopBar.font.color.b, db.contentTopBar.font.color.a)
    end
    if not obj or obj == "items" then
        local itemFont = db.itemFont or { font = "Friz Quadrata TT", size = 12 }
        local fontPath = LibSharedMedia:Fetch("font", itemFont.font)
        if fontPath and GUI.ItemFrame and GUI.ItemFrame.frame and GUI.ItemFrame.frame.ItemButtons then
            for i = 1, #GUI.ItemFrame.frame.ItemButtons do
                local button = GUI.ItemFrame.frame.ItemButtons[i]
                if button.name then button.name:SetFont(fontPath, itemFont.size or 12) end
                local infoFont = db.itemInfoFont or { font = itemFont.font, size = 10 }
                local infoPath = LibSharedMedia:Fetch("font", infoFont.font or itemFont.font)
                if button.extra and infoPath then button.extra:SetFont(infoPath, infoFont.size or 10) end
            end
        end
    end
    if not obj or obj == "dropdowns" then
        if GUI.RefreshDropDownStyle then GUI.RefreshDropDownStyle() end
    end
end

function GUI.OnLevelRangeRefresh()
    ModuleSelectFunction(nil, db.selected[1])
end
