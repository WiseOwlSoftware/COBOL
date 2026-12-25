*>--- conformance-case
*> id: user_words_of_the_cjk_ideographs_row
*> rules: [2014-GR-B.3.1-T1.54]
*> accept: [2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:B.3.1 Table 1, the row of CJK Unified Ideographs (3400-4DB5, 4E00-9FA5
*> and twelve characters from FA0E to FA29). The row has more than 27000
*> characters: the words hold the first and the last character of each of the
*> two long ranges, every 64th character between them, and all twelve of the
*> others. A compiler that leaves one of the characters out refuses the word
*> that holds it.
IDENTIFICATION DIVISION.
PROGRAM-ID. B31CJK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 㐀㑀㒀㓀㔀㕀㖀㗀㘀㙀㚀㛀㜀㝀㞀㟀㠀㡀㢀㣀㤀㥀㦀㧀㨀㩀㪀-01 PIC X(4) VALUE "J-01".
01 㫀㬀㭀㮀㯀㰀㱀㲀㳀㴀㵀㶀㷀㸀㹀㺀㻀㼀㽀㾀㿀䀀䁀䂀䃀䄀䅀-02 PIC X(4) VALUE "J-02".
01 䆀䇀䈀䉀䊀䋀䌀䍀䎀䏀䐀䑀䒀䓀䔀䕀䖀䗀䘀䙀䚀䛀䜀䝀䞀䟀䠀-03 PIC X(4) VALUE "J-03".
01 䡀䢀䣀䤀䥀䦀䧀䨀䩀䪀䫀䬀䭀䮀䯀䰀䱀䲀䳀䴀䵀䶀䶵一乀亀什-04 PIC X(4) VALUE "J-04".
01 伀佀侀俀倀偀傀僀儀兀冀净刀剀劀勀匀區厀叀吀呀咀哀唀啀喀-05 PIC X(4) VALUE "J-05".
01 嗀嘀噀嚀囀圀址垀埀堀塀墀壀夀奀妀姀娀婀媀嫀嬀孀宀寀尀局-06 PIC X(4) VALUE "J-06".
01 岀峀崀嵀嶀巀帀幀庀廀开彀往忀怀恀悀惀愀慀憀懀戀所技拀挀-07 PIC X(4) VALUE "J-07".
01 捀掀揀搀摀撀擀攀敀斀旀昀晀暀曀最杀枀柀栀桀梀检椀楀榀槀-08 PIC X(4) VALUE "J-08".
01 樀橀檀櫀欀歀殀毀氀汀沀泀洀浀涀淀渀湀満滀漀潀澀激瀀灀炀-09 PIC X(4) VALUE "J-09".
01 烀焀煀熀燀爀牀犀狀猀獀玀珀琀瑀璀瓀甀畀疀痀瘀癀皀盀眀着-10 PIC X(4) VALUE "J-10".
01 瞀矀砀础碀磀礀祀禀秀稀穀窀竀笀筀简節簀籀粀糀紀絀綀緀縀-11 PIC X(4) VALUE "J-11".
01 繀纀绀缀罀羀翀耀聀肀胀脀腀膀臀舀艀芀苀茀荀莀菀萀葀蒀蓀-12 PIC X(4) VALUE "J-12".
01 蔀蕀薀藀蘀虀蚀蛀蜀蝀螀蟀蠀血袀裀褀襀覀觀言詀誀諀謀譀讀-13 PIC X(4) VALUE "J-13".
01 诀谀豀貀賀贀赀趀跀踀蹀躀軀輀轀辀迀退遀邀郀鄀酀醀釀鈀鉀-14 PIC X(4) VALUE "J-14".
01 銀鋀錀鍀鎀鏀鐀鑀钀铀销镀門闀阀陀隀雀需靀鞀韀頀顀颀飀餀-15 PIC X(4) VALUE "J-15".
01 饀馀駀騀驀骀髀鬀魀鮀鯀鰀鱀鲀鳀鴀鵀鶀鷀鸀鹀麀黀鼀齀龀龥-16 PIC X(4) VALUE "J-16".
01 﨎﨏﨑﨓﨔﨟﨡﨣﨤﨧﨨﨩-17 PIC X(4) VALUE "J-17".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY 㐀㑀㒀㓀㔀㕀㖀㗀㘀㙀㚀㛀㜀㝀㞀㟀㠀㡀㢀㣀㤀㥀㦀㧀㨀㩀㪀-01
    DISPLAY 㫀㬀㭀㮀㯀㰀㱀㲀㳀㴀㵀㶀㷀㸀㹀㺀㻀㼀㽀㾀㿀䀀䁀䂀䃀䄀䅀-02
    DISPLAY 䆀䇀䈀䉀䊀䋀䌀䍀䎀䏀䐀䑀䒀䓀䔀䕀䖀䗀䘀䙀䚀䛀䜀䝀䞀䟀䠀-03
    DISPLAY 䡀䢀䣀䤀䥀䦀䧀䨀䩀䪀䫀䬀䭀䮀䯀䰀䱀䲀䳀䴀䵀䶀䶵一乀亀什-04
    DISPLAY 伀佀侀俀倀偀傀僀儀兀冀净刀剀劀勀匀區厀叀吀呀咀哀唀啀喀-05
    DISPLAY 嗀嘀噀嚀囀圀址垀埀堀塀墀壀夀奀妀姀娀婀媀嫀嬀孀宀寀尀局-06
    DISPLAY 岀峀崀嵀嶀巀帀幀庀廀开彀往忀怀恀悀惀愀慀憀懀戀所技拀挀-07
    DISPLAY 捀掀揀搀摀撀擀攀敀斀旀昀晀暀曀最杀枀柀栀桀梀检椀楀榀槀-08
    DISPLAY 樀橀檀櫀欀歀殀毀氀汀沀泀洀浀涀淀渀湀満滀漀潀澀激瀀灀炀-09
    DISPLAY 烀焀煀熀燀爀牀犀狀猀獀玀珀琀瑀璀瓀甀畀疀痀瘀癀皀盀眀着-10
    DISPLAY 瞀矀砀础碀磀礀祀禀秀稀穀窀竀笀筀简節簀籀粀糀紀絀綀緀縀-11
    DISPLAY 繀纀绀缀罀羀翀耀聀肀胀脀腀膀臀舀艀芀苀茀荀莀菀萀葀蒀蓀-12
    DISPLAY 蔀蕀薀藀蘀虀蚀蛀蜀蝀螀蟀蠀血袀裀褀襀覀觀言詀誀諀謀譀讀-13
    DISPLAY 诀谀豀貀賀贀赀趀跀踀蹀躀軀輀轀辀迀退遀邀郀鄀酀醀釀鈀鉀-14
    DISPLAY 銀鋀錀鍀鎀鏀鐀鑀钀铀销镀門闀阀陀隀雀需靀鞀韀頀顀颀飀餀-15
    DISPLAY 饀馀駀騀驀骀髀鬀魀鮀鯀鰀鱀鲀鳀鴀鵀鶀鷀鸀鹀麀黀鼀齀龀龥-16
    DISPLAY 﨎﨏﨑﨓﨔﨟﨡﨣﨤﨧﨨﨩-17
    STOP RUN.
