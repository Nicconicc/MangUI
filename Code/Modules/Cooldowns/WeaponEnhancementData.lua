local _,M=...
local W={items={},byItem={},classes={}};M.WeaponEnhancements=W
-- Only temporary enhancements belong here. Permanent enchants and runeforges
-- deliberately have no entries. IDs are SpellItemEnchantment IDs, not buff IDs.
local function Item(ids,zh,en,era,enchants,weapon)
    local d={items=ids,zh=zh,en=en,era=era,enchants=enchants or {},weapon=weapon}
    W.items[#W.items+1]=d;for _,id in ipairs(ids)do W.byItem[id]=d end
end
Item({2862},"劣质磨刀石","Rough Sharpening Stone",1,{40},"blade")
Item({2863},"粗制磨刀石","Coarse Sharpening Stone",1,{13},"blade")
Item({2871},"重磨刀石","Heavy Sharpening Stone",1,{14},"blade")
Item({7964},"坚固的磨刀石","Solid Sharpening Stone",1,{483},"blade")
Item({12404},"致密磨刀石","Dense Sharpening Stone",1,{1643},"blade")
Item({18262},"元素磨刀石","Elemental Sharpening Stone",1,{2506},"blade")
Item({3239},"劣质平衡石","Rough Weightstone",1,{19},"blunt")
Item({3240},"粗制平衡石","Coarse Weightstone",1,{20},"blunt")
Item({3241},"重平衡石","Heavy Weightstone",1,{21},"blunt")
Item({7965},"坚固的平衡石","Solid Weightstone",1,{484},"blunt")
Item({12643},"致密平衡石","Dense Weightstone",1,{1703},"blunt")
Item({3824},"暗影之油","Shadow Oil",1,{25})
Item({3829},"冰霜之油","Frost Oil",1,{26})
Item({20744},"初级巫师之油","Minor Wizard Oil",1,{2623})
Item({20746},"次级巫师之油","Lesser Wizard Oil",1,{2626})
Item({20750},"巫师之油","Wizard Oil",1,{2627})
Item({20749},"卓越巫师之油","Brilliant Wizard Oil",1,{2628})
Item({20745},"初级法力之油","Minor Mana Oil",1,{2624})
Item({20747},"次级法力之油","Lesser Mana Oil",1,{2625})
Item({20748},"卓越法力之油","Brilliant Mana Oil",1,{2629})
Item({23123},"神圣巫师之油","Blessed Wizard Oil",1,{3592})
Item({23122},"神圣磨刀石","Consecrated Sharpening Stone",1,{3593},"blade")
Item({22522},"超级巫师之油","Superior Wizard Oil",2,{2678})
Item({22521},"超级法力之油","Superior Mana Oil",2,{2677})
Item({23528},"魔能磨刀石","Fel Sharpening Stone",2,{2712},"blade")
Item({23529},"精金磨刀石","Adamantite Sharpening Stone",2,{2713},"blade")
Item({28420},"魔能平衡石","Fel Weightstone",2,{2954},"blunt")
Item({28421},"精金平衡石","Adamantite Weightstone",2,{2955},"blunt")
Item({34539},"正义武器涂层","Righteous Weapon Coating",2,{3266})
Item({34538},"神圣武器涂层","Blessed Weapon Coating",2,{3265})
Item({211848},"黑暗深渊法力之油","Blackfathom Mana Oil",1,{7099})
Item({211845},"黑暗深渊磨刀石","Blackfathom Sharpening Stone",1,{7098},"blade")
Item({171285},"影核之油","Shadowcore Oil",9,{6188})
Item({171286},"殓尸者之油","Embalmer's Oil",9,{6190})
Item({171436},"多孔磨刀石","Porous Sharpening Stone",9,{6198},"blade")
Item({171437},"暗纹磨刀石","Shaded Sharpening Stone",9,{6200},"blade")
Item({171438},"多孔平衡石","Porous Weightstone",9,{6199},"blunt")
Item({171439},"暗纹平衡石","Shaded Weightstone",9,{6201},"blunt")
Item({191933,191939,191940},"原始磨刀石","Primal Whetstone",10,{6379,6380,6381},"blade")
Item({191943,191944,191945},"原始平衡石","Primal Weightstone",10,{6696,6697,6698},"blunt")
Item({194817,194819,194820},"尖嚎符文","Howling Rune",10,{6516,6517,6518},"melee")
Item({194821,194822,194823},"嗡鸣符文","Buzzing Rune",10,{6512,6513,6514},"melee")
Item({194824,194825,194826},"啁啾符文","Chirping Rune",10,{6515,6694,6695},"melee")
Item({198160,198161,198162},"绝对安全的火箭","Completely Safe Rockets",10,{6529,6530,6531},"ranged")
Item({222502,222503,222504},"镔爪磨刀石","Ironclaw Whetstone",11,{7543,7544,7545},"blade")
Item({222508,222509,222510},"镔爪平衡石","Ironclaw Weightstone",11,{7549,7550,7551},"blunt")
Item({224105,224106,224107},"阿加法力之油","Algari Mana Oil",11,{7493,7494,7495})
Item({224108,224109,224110},"贝雷达尔圣恩之油","Oil of Beledar's Grace",11,{7500,7501,7502})
Item({224111,224112,224113},"渊毒之油","Oil of Deep Toxins",11,{7496,7497,7498})
Item({243733,243734},"萨拉斯凤凰之油","Thalassian Phoenix Oil",12,{8051,8052})
Item({243735,243736},"黎明之油","Oil of Dawn",12,{8053,8054})
Item({243737,243738},"私运者的附魔之锋","Smuggler's Enchanted Edge",12,{8055,8056})
Item({237370,237371},"辉耀磨刀石","Refulgent Whetstone",12,{7906,7905},"blade")
Item({237367,237369},"辉耀平衡石","Refulgent Weightstone",12,{7907,7908},"blunt")
Item({257749,257750},"浸毒弹丸","Laced Zoomshots",12,{8608,8609},"ranged")
Item({257751,257752},"配重轰击弹","Weighted Boomshots",12,{8610,8611},"ranged")
-- Rogue poison consumables are used by item buttons; missing-buff tracking uses the class entries below.
W.roguePoisonItems={}
for _,id in ipairs({
    6947,6949,6950,8926,8927,8928,21927,43230,43231, -- Instant Poison
    2892,2893,8984,8985,20844,22053,22054,43232,43233, -- Deadly Poison
    10918,10920,10921,10922,22055,43234,43235, -- Wound Poison
    3775,3776, -- Crippling Poison
    5237,6951,9186, -- Mind-numbing Poison
    21835,43237, -- Anesthetic Poison
}) do
    W.roguePoisonItems[id]=true
end
local function Class(key,class,zh,en,spells,enchants,icon,level)
    local d={key=key,class=class,zh=zh,en=en,spells=spells,enchants=enchants or {},icon=icon,level=level}
    W.classes[key]=d;return d
end
Class("instant","ROGUE","速效毒药","Instant Poison",{315584,8679,8686,8688,11338,11339,11340,26891,57964,57965},{42,323,324,325,623,624,625,2641,3768,3769},132273,20)
Class("deadly","ROGUE","致命毒药","Deadly Poison",{2823,2824,11355,11356,25351,26967,27187,57969,57970},{7,8,626,627,2630,2642,2643,3770,3771},132290,30)
Class("wound","ROGUE","致伤毒药","Wound Poison",{8679,13219,13225,13226,13227,27189,57974,57975},{703,704,705,706,2644,3772,3773},134197,32)
Class("crippling","ROGUE","致残毒药","Crippling Poison",{3408,3420,3421},{22,603},132274,20)
Class("numbing","ROGUE","麻痹毒药","Numbing Poison",{5761,5763,8694,11400},{23,35,643},136066,24)
Class("atrophic","ROGUE","萎缩毒药","Atrophic Poison",{381637},{},132274)
Class("amplifying","ROGUE","增效毒药","Amplifying Poison",{381664},{},132273)
Class("rockbiter","SHAMAN","石化武器","Rockbiter Weapon",{8017,8018,8019,10399,16314,16315,16316,25479,25485},{1,6,29,503,504,683,1663,1664,2632,2633},136086)
Class("flametongue","SHAMAN","火舌武器","Flametongue Weapon",{318038,8024,8027,8030,16339,16341,16342,25489,58785,58789,58790},{3,4,5,523,1665,1666,2634,3779,3780,3781,5400,5872},135814)
Class("frostbrand","SHAMAN","冰封武器","Frostbrand Weapon",{8033,8038,10456,16355,16356,25500,58794,58795,58796},{2,12,524,1667,1668,2635,3782,3783,3784,5399,5873},135847)
Class("windfury","SHAMAN","风怒武器","Windfury Weapon",{33757,8232,8235,10486,16362,25505,58801,58803,58804},{283,284,525,1669,2636,3785,3786,3787,5401,5875},136018)
Class("earthliving","SHAMAN","大地生命武器","Earthliving Weapon",{382021,51730,51988,51991,51992,51993,51994},{3345,3346,3347,3348,3349,3350,5398,5871,6498},237578)
Class("firestone","WARLOCK","火焰石","Firestone",{6366,17951,17952,17953,27250,60219,60220},{3609,3610,3611,3612,3613,3614},134085)
Class("spellstone","WARLOCK","法术石","Spellstone",{2362,17727,17728,28172,47886,47888},{3615,3616,3617,3618,3619,3620},134131)
Class("sanctification","PALADIN","圣化仪式","Rite of Sanctification",{433568},{7143},134918)
Class("adjuration","PALADIN","辩护仪式","Rite of Adjuration",{433583},{7144},134938)
