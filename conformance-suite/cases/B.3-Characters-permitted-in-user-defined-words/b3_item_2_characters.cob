*>--- conformance-case
*> id: b3_item_2_characters
*> rules: [SR-B.3-2, SR-B.3-p155, SR-B.3-p156, SR-B.3-p157, SR-B.3-p158, SR-B.3-p159, SR-B.3-p160,
*>    SR-B.3-p161, SR-B.3-p162, SR-B.3-p163, SR-B.3-p164, SR-B.3-p165, SR-B.3-p166, SR-B.3-p167,
*>    SR-B.3-p168, SR-B.3-p169, SR-B.3-p170, SR-B.3-p171, SR-B.3-p172, SR-B.3-p173, SR-B.3-p174,
*>    SR-B.3-p175, SR-B.3-p176, SR-B.3-p177, SR-B.3-p178, SR-B.3-p179, SR-B.3-p180, SR-B.3-p181,
*>    SR-B.3-p182, SR-B.3-p183, SR-B.3-p184, SR-B.3-p185, SR-B.3-p186, SR-B.3-p187, SR-B.3-p188,
*>    SR-B.3-p189, SR-B.3-p190, SR-B.3-p191, SR-B.3-p192, SR-B.3-p193, SR-B.3-p194, SR-B.3-p195,
*>    SR-B.3-p196, SR-B.3-p197, SR-B.3-p198, SR-B.3-p199, SR-B.3-p200, SR-B.3-p201, SR-B.3-p202,
*>    SR-B.3-p203, SR-B.3-p204, SR-B.3-p205, SR-B.3-p206, SR-B.3-p207, SR-B.3-p208, SR-B.3-p209,
*>    SR-B.3-p210, SR-B.3-p211, SR-B.3-p212, SR-B.3-p213, SR-B.3-p214, SR-B.3-p215, SR-B.3-p216,
*>    SR-B.3-p217, SR-B.3-p218, SR-B.3-p219, SR-B.3-p220, SR-B.3-p221, SR-B.3-p222, SR-B.3-p223,
*>    SR-B.3-p224, SR-B.3-p225, SR-B.3-p226, SR-B.3-p227, SR-B.3-p228, SR-B.3-p229, SR-B.3-p230,
*>    SR-B.3-p231, SR-B.3-p232, SR-B.3-p233, SR-B.3-p234, SR-B.3-p235, SR-B.3-p236, SR-B.3-p237,
*>    SR-B.3-p238, SR-B.3-p239, SR-B.3-p240, SR-B.3-p241, SR-B.3-p242, SR-B.3-p243, SR-B.3-p244,
*>    SR-B.3-p245, SR-B.3-p246, SR-B.3-p247, SR-B.3-p248, SR-B.3-p249, SR-B.3-p250, SR-B.3-p251,
*>    SR-B.3-p252, SR-B.3-p253, SR-B.3-p254, SR-B.1-p1]
*> accept: {from: 2023}
*> requires: [A.4.6]
*> source-format: free
*>---
      *> A character of Annex B is an extended letter "if it exists in the implementor-defined compile-time
      *>   coded character set" (§2023:8.1.3.2 GR4a): the optional element of A.4.6, named in requires.
      *> §2023:B.3 item 2: its characters are permitted anywhere but first. Each line names one row of the
      *>   list. Its data-names hold every character of a row of at most 400, and the first two, the
      *>   middle and the last two of each range of a longer row, in the outermost places the item allows.
      *> Fails if a character shown is refused as an inner or the last character of a word: each row has
      *>   data-names of its own that end with one of its characters, so the program is refused at the
      *>   lines of that row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B3ITEM2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 a𞥊𞥄𞥅𞥆𞥇𞥈𞥉𞥐𞥑𞥒𞥓𞥔𞥕𞥖𞥗𞥘-w1-𞥙 PIC X VALUE "N".
       01 a𑜝𑜞𑜟𑜠𑜡𑜢𑜣𑜤𑜥𑜦𑜧𑜨𑜩𑜪𑜫𑜰𑜱𑜲𑜳𑜴𑜵𑜶𑜷𑜸-w2-𑜹 PIC X VALUE "N".
       01 aؘؙؚٖٜٟؐؑؒؓؔؕؖؗٗ٘ٙٚٛٝٞ٠١٢٣٤٥٦٧٨٩ۣ۪ۖۗۘۙۚۛۜ۟۠ۡۢۤۧۨ۫۬-w3-ۭ PIC X VALUE "N".
       01 a۰۱۲۳۴۵۶۷۸۹ࣰࣱࣲ࣓ࣣࣦࣩ࣭࣮࣯ࣶࣹࣺࣔࣕࣖࣗࣘࣙࣚࣛࣜࣝࣞࣟ࣠࣡ࣤࣥࣧࣨ࣪࣫࣬ࣳࣴࣵࣷࣸ-w4-ࣻ PIC X VALUE "N".
       01 aࣼࣽࣾ-w5-ࣿ PIC X VALUE "N".
       01 aᬀᬁᬂᬃᬄ᬴ᬵᬶᬷᬸᬹᬺᬻᬼᬽᬾᬿᭀᭁᭂᭃ᭄᭐᭑᭒᭓᭔᭕᭖᭗᭘᭙᭬᭫᭭᭮᭯᭰᭱᭲-w6-᭳ PIC X VALUE "N".
       01 a꛰-w7-꛱ PIC X VALUE "N".
       01 a𖫰𖫱𖫲𖫳-w8-𖫴 PIC X VALUE "N".
       01 a᯦ᯧᯨᯩᯪᯫᯬᯭᯮᯯᯰᯱ᯲-w9-᯳ PIC X VALUE "N".
       01 aঁংঃ়ািীুূৃৄেৈোৌ্ৗৢৣ০১২৩৪৫৬৭৮৯-w10-৾ PIC X VALUE "N".
       01 a𑰯𑰰𑰱𑰲𑰳𑰴𑰵𑰶𑰸𑰹𑰺𑰻𑰼𑰽𑰾𑰿𑱐𑱑𑱒𑱓𑱔𑱕𑱖𑱗𑱘-w11-𑱙 PIC X VALUE "N".
       01 a𑀀𑀁𑀂𑀸𑀹𑀺𑀻𑀼𑀽𑀾𑀿𑁀𑁁𑁂𑁃𑁄𑁅𑁆𑁦𑁧𑁨𑁩𑁪𑁫𑁬𑁭𑁮𑁯-w12-𑁿 PIC X VALUE "N".
       01 aᨘᨗᨙᨚ-w13-ᨛ PIC X VALUE "N".
       01 aᝒ-w14-ᝓ PIC X VALUE "N".
       01 a𑄀𑄁𑄂𑄧𑄨𑄩𑄪𑄫𑄬𑄭𑄮𑄯𑄰𑄱𑄲𑄳𑄴𑄶𑄷𑄸𑄹𑄺𑄻𑄼𑄽𑄾𑄿𑅅-w15-𑅆 PIC X VALUE "N".
       01 aꨩꨪꨫꨬꨭꨮꨯꨰꨱꨲꨳꨴꨵꨶꩃꩌꩍ꩐꩑꩒꩓꩔꩕꩖꩗꩘-w16-꩙ PIC X VALUE "N".
       01 a··᳡᳷‿⁀⁔︳︴﹍﹎﹏０１２３４５６７８９＿ﾞﾟ𝅥𝅦𝅮𝅯𝅰𝅱𝅲𝅭𝟎𝟏𝟐𝟑𝟒𝟓𝟔𝟕𝟖𝟗𝟘𝟙𝟚𝟛𝟜𝟝-w17-𝟞 PIC X VALUE "N".
       01 a𝟟𝟠𝟡𝟢𝟣𝟤𝟥𝟦𝟧𝟨𝟩𝟪𝟫𝟬𝟭𝟮𝟯𝟰𝟱𝟲𝟳𝟴𝟵𝟶𝟷𝟸𝟹𝟺𝟻𝟼𝟽𝟾𝟿🯰🯱🯲🯳🯴🯵🯶🯷🯸-w18-🯹 PIC X VALUE "N".
       01 a⳯⳰-w19-⳱ PIC X VALUE "N".
       01 a҃҄҇ⷠⷡⷢⷣⷤⷥⷦⷧⷨⷩⷪⷫⷬⷭⷮⷯⷰⷱⷲⷳⷴⷵⷶⷷⷸⷹⷺⷻⷼⷽⷾⷿ꙯ꙴꙵꙶꙷꙸꙹꙺꙻ꙼꙽ꚞꚟ︮-w20-︯ PIC X VALUE "N".
       01 aऀँंःऺऻ़ािीुूृॄॅॆेैॉॊोौ्ॎॏॕॖॗॢॣ०१२३४५६७८९꣠꣡꣢꣣꣤꣥꣦꣧꣨-w21-꣩ PIC X VALUE "N".
       01 a꣪꣫꣬꣭꣮꣯꣰꣱-w22-ꣿ PIC X VALUE "N".
       01 a𑤰𑤱𑤲𑤳𑤴𑤵𑤷𑤸𑤻𑤼𑤽𑤾𑥀𑥂𑥃𑥐𑥑𑥒𑥓𑥔𑥕𑥖𑥗𑥘-w23-𑥙 PIC X VALUE "N".
       01 a𑠬𑠭𑠮𑠯𑠰𑠱𑠲𑠳𑠴𑠵𑠶𑠷𑠸𑠹-w24-𑠺 PIC X VALUE "N".
       01 a𛲝-w25-𛲞 PIC X VALUE "N".
       01 a፝፞፟፩፪፫፬፭፮፯፰-w26-፱ PIC X VALUE "N".
       01 a𞀀𞀁𞀂𞀃𞀄𞀅𞀆𞀈𞀉𞀊𞀋𞀌𞀍𞀎𞀏𞀐𞀑𞀒𞀓𞀔𞀕𞀖𞀗𞀘𞀛𞀜𞀝𞀞𞀟𞀠𞀡𞀣𞀤𞀦𞀧𞀨𞀩-w27-𞀪 PIC X VALUE "N".
       01 a𑌀𑌁𑌂𑌃𑌼𑌾𑌿𑍀𑍁𑍂𑍃𑍄𑍇𑍈𑍋𑍌𑍍𑍗𑍢𑍣𑍦𑍧𑍨𑍩𑍪𑍫𑍬𑍰𑍱𑍲𑍳-w28-𑍴 PIC X VALUE "N".
       01 a𝉂𝉃-w29-𝉄 PIC X VALUE "N".
       01 aઁંઃ઼ાિીુૂૃૄૅેૈૉોૌ્ૢૣ૦૧૨૩૪૫૬૭૮૯ૺૻૼ૽૾-w30-૿ PIC X VALUE "N".
       01 a𑶊𑶋𑶌𑶍𑶎𑶐𑶑𑶓𑶔𑶕𑶖𑶗𑶠𑶡𑶢𑶣𑶤𑶥𑶦𑶧𑶨-w31-𑶩 PIC X VALUE "N".
       01 aਁਂਃ਼ਾਿੀੁੂੇੈੋੌ੍ੑ੦੧੨੩੪੫੬੭੮੯ੰੱ-w32-ੵ PIC X VALUE "N".
       01 a𖿰-w33-𖿱 PIC X VALUE "N".
       01 a〮-w34-〯 PIC X VALUE "N".
       01 a𐴤𐴥𐴦𐴧𐴰𐴱𐴲𐴳𐴴𐴵𐴶𐴷𐴸-w35-𐴹 PIC X VALUE "N".
       01 aᜲᜳ-w36-᜴ PIC X VALUE "N".
       01 aְֱֲֳִֵֶַָֹֺֻּֽֿׁׂ֑֖֛֢֣֤֥֦֧֪֚֭֮֒֓֔֕֗֘֙֜֝֞֟֠֡֨֩֫֬֯ׄ-w37-ׅ PIC X VALUE "N".
       01 aׇ-w38-ﬞ PIC X VALUE "N".
       01 à̷᳔᳢᳣᳥᳧᳨ًٌِٰٕ॒᪶᪽ᪿᫀ᳕᳟᳭᷹᷽᷸́ͮͯ҅҆ٔ॑॓॔᪰᪱᪼᳐᳑᳒᳚᳠᳴᳸᳹᷀᷁ᷜ᷻᷼-w39-᷾ PIC X VALUE "N".
       01 a⃥⃦⃪゙゚〪᷿⃯〭〫⃐⃑⃖⃛⃜⃡⃰〬︀︁︇︎️𝅧𝅨𝅩𑌻︬︭𐇽𐋠𝅻𝅼𝅾𝆁𝆂𝆊𝆋︠︡︦𝆅𝆆𝆈𝆪𝆫𝆬𝆭󠄀-w40-󠄁 PIC X VALUE "N".
       01 a󠅷󠇮-w41-󠇯 PIC X VALUE "N".
       01 aꦀꦁꦂꦃ꦳ꦴꦵꦶꦷꦸꦹꦺꦻꦼꦽꦾꦿ꧀꧐꧑꧒꧓꧔꧕꧖꧗꧘-w42-꧙ PIC X VALUE "N".
       01 a𑂀𑂁𑂂𑂰𑂱𑂲𑂳𑂴𑂵𑂶𑂷𑂸𑂹-w43-𑂺 PIC X VALUE "N".
       01 aಁಂಃ಼ಾಿೀುೂೃೄೆೇೈೊೋೌ್ೕೖೢೣ೦೧೨೩೪೫೬೭೮-w44-೯ PIC X VALUE "N".
       01 a꤀꤁꤂꤃꤄꤅꤆꤇꤈꤉ꤦꤧꤨꤩꤪ꤫꤬-w45-꤭ PIC X VALUE "N".
       01 a𐨁𐨂𐨃𐨅𐨆𐨌𐨍𐨎𐨹𐨺𐨏𐨸-w46-𐨿 PIC X VALUE "N".
       01 a-w47-𖿤 PIC X VALUE "N".
       01 a឴឵ាិីឹឺុូួើឿៀេែៃោៅំះៈ៉៊់៌៍៎៏័៑្៓៝០១២៣៤៥៦៧៨-w48-៩ PIC X VALUE "N".
       01 a𑈬𑈭𑈮𑈯𑈰𑈱𑈲𑈳𑈴𑈶𑈵𑈷-w49-𑈾 PIC X VALUE "N".
       01 a𑋟𑋠𑋡𑋢𑋣𑋤𑋥𑋦𑋧𑋨𑋩𑋪𑋰𑋱𑋲𑋳𑋴𑋵𑋶𑋷𑋸-w50-𑋹 PIC X VALUE "N".
       01 aັຳິີຶື຺ຸູົຼ່້໊໋໌ໍ໐໑໒໓໔໕໖໗໘-w51-໙ PIC X VALUE "N".
       01 aᰤᰥᰦᰧᰨᰩᰪᰫᰬᰭᰮᰯᰰᰱᰲᰳᰴᰵᰶ᰷᱀᱁᱂᱃᱄᱅᱆᱇᱈-w52-᱉ PIC X VALUE "N".
       01 aᤠᤡᤢᤣᤤᤥᤦᤧᤨᤩᤪᤫᤰᤱᤲᤳᤴᤵᤶᤷᤸ᤻᤹᤺᥆᥇᥈᥉᥊᥋᥌᥍᥎-w53-᥏ PIC X VALUE "N".
       01 a-w54-𑅳 PIC X VALUE "N".
       01 a𑻳𑻴𑻵-w55-𑻶 PIC X VALUE "N".
       01 aഀഁംഃ഻഼ാിീുൂൃൄെേൈൊോൌ്ൗൢൣ൦൧൨൩൪൫൬൭൮-w56-൯ PIC X VALUE "N".
       01 a࡙࡚-w57-࡛ PIC X VALUE "N".
       01 a𐫥-w58-𐫦 PIC X VALUE "N".
       01 a𑲒𑲓𑲔𑲕𑲖𑲗𑲘𑲙𑲚𑲛𑲜𑲝𑲞𑲟𑲠𑲡𑲢𑲣𑲤𑲥𑲦𑲧𑲩𑲪𑲫𑲬𑲭𑲮𑲯𑲰𑲱𑲲𑲳𑲴𑲵-w59-𑲶 PIC X VALUE "N".
       01 a𑴱𑴲𑴳𑴴𑴵𑴶𑴺𑴼𑴽𑴿𑵀𑵁𑵂𑵃𑵄𑵅𑵇𑵐𑵑𑵒𑵓𑵔𑵕𑵖𑵗𑵘-w60-𑵙 PIC X VALUE "N".
       01 aꫫꫬꫭꫮꫯꫵ꫶ꯣꯤꯥꯦꯧꯨꯩꯪ꯬꯭꯰꯱꯲꯳꯴꯵꯶꯷꯸-w61-꯹ PIC X VALUE "N".
       01 a𞣐𞣑𞣒𞣓𞣔𞣕-w62-𞣖 PIC X VALUE "N".
       01 a𖽏𖽑𖽒𖽓𖽔𖽕𖽖𖽗𖽘𖽙𖽚𖽛𖽜𖽝𖽞𖽟𖽠𖽡𖽢𖽣𖽤𖽥𖽦𖽧𖽨𖽩𖽪𖽫𖽬𖽭𖽮𖽯𖽰𖽱𖽲𖽳𖽴𖽵𖽶𖽷𖽸𖽹𖽺𖽻𖽼𖽽𖽾𖽿𖾀-w63-𖾁 PIC X VALUE "N".
       01 a𖾂𖾃𖾄𖾅𖾆𖾇𖾏𖾐𖾑-w64-𖾒 PIC X VALUE "N".
       01 a𑘰𑘱𑘲𑘳𑘴𑘵𑘶𑘷𑘸𑘹𑘺𑘻𑘼𑘽𑘾𑘿𑙀𑙐𑙑𑙒𑙓𑙔𑙕𑙖𑙗𑙘-w65-𑙙 PIC X VALUE "N".
       01 a᠋᠌᠍᠐᠑᠒᠓᠔᠕᠖᠗᠘᠙-w66-ᢩ PIC X VALUE "N".
       01 a𖩠𖩡𖩢𖩣𖩤𖩥𖩦𖩧𖩨-w67-𖩩 PIC X VALUE "N".
       01 aါာိီုူေဲဳဴဵံ့း္်ျြွှ၀၁၂၃၄၅၆၇၈၉ၖၗၘၙၞၟၠၢၣၤၧၨၩၪၫၬၭၱၲ-w68-ၳ PIC X VALUE "N".
       01 aၴႂႃႄႅႆႇႈႉႊႋႌႍႏ႐႑႒႓႔႕႖႗႘႙ႚႛႜႝꧥ꧰꧱꧲꧳꧴꧵꧶꧷꧸꧹ꩻꩼ-w69-ꩽ PIC X VALUE "N".
       01 a𑧑𑧒𑧓𑧔𑧕𑧖𑧗𑧚𑧛𑧜𑧝𑧞𑧟𑧠-w70-𑧤 PIC X VALUE "N".
       01 a᧐᧑᧒᧓᧔᧕᧖᧗᧘᧙-w71-᧚ PIC X VALUE "N".
       01 a𑐵𑐶𑐷𑐸𑐹𑐺𑐻𑐼𑐽𑐾𑐿𑑀𑑁𑑂𑑃𑑄𑑅𑑆𑑐𑑑𑑒𑑓𑑔𑑕𑑖𑑗𑑘𑑙-w72-𑑞 PIC X VALUE "N".
       01 a߀߁߂߃߄߅߆߇߈߉߲߫߬߭߮߯߰߱߳-w73-߽ PIC X VALUE "N".
       01 a𞄰𞄱𞄲𞄳𞄴𞄵𞄶𞅀𞅁𞅂𞅃𞅄𞅅𞅆𞅇𞅈-w74-𞅉 PIC X VALUE "N".
       01 a᱐᱑᱒᱓᱔᱕᱖᱗᱘-w75-᱙ PIC X VALUE "N".
       01 a𐍶𐍷𐍸𐍹-w76-𐍺 PIC X VALUE "N".
       01 aଁଂଃ଼ାିୀୁୂୃୄେୈୋୌ୍୕ୖୗୢୣ୦୧୨୩୪୫୬୭୮-w77-୯ PIC X VALUE "N".
       01 a𐒠𐒡𐒢𐒣𐒤𐒥𐒦𐒧𐒨-w78-𐒩 PIC X VALUE "N".
       01 a𖬰𖬱𖬲𖬳𖬴𖬵𖬶𖭐𖭑𖭒𖭓𖭔𖭕𖭖𖭗𖭘-w79-𖭙 PIC X VALUE "N".
       01 aꥇꥈꥉꥊꥋꥌꥍꥎꥏꥐꥑꥒ-w80-꥓ PIC X VALUE "N".
       01 aࠖࠗ࠘࠙ࠛࠜࠝࠞࠟࠠࠡࠢࠣࠥࠦࠧࠩࠪࠫࠬ-w81-࠭ PIC X VALUE "N".
       01 aꢀꢁꢴꢵꢶꢷꢸꢹꢺꢻꢼꢽꢾꢿꣀꣁꣂꣃ꣄ꣅ꣐꣑꣒꣓꣔꣕꣖꣗꣘-w82-꣙ PIC X VALUE "N".
       01 a𑆀𑆁𑆂𑆳𑆴𑆵𑆶𑆷𑆸𑆹𑆺𑆻𑆼𑆽𑆾𑆿𑇀𑇉𑇊𑇋𑇌𑇎𑇏𑇐𑇑𑇒𑇓𑇔𑇕𑇖𑇗𑇘-w83-𑇙 PIC X VALUE "N".
       01 a𑖯𑖰𑖱𑖲𑖳𑖴𑖵𑖸𑖹𑖺𑖻𑖼𑖽𑖾𑗀𑖿𑗜-w84-𑗝 PIC X VALUE "N".
       01 a𝨀𝨁𝨂𝨃𝨄𝨅𝨆𝨇𝨈𝨉𝨊𝨋𝨌𝨍𝨎𝨏𝨐𝨑𝨒𝨓𝨔𝨕𝨖𝨗𝨘𝨙𝨚𝨛𝨜𝨝𝨞𝨟𝨠𝨡𝨢𝨣𝨤𝨥𝨦𝨧𝨨𝨩𝨪𝨫𝨬𝨭𝨮𝨯𝨰-w85-𝨱 PIC X VALUE "N".
       01 a𝨲𝨳𝨴𝨵𝨶𝨻𝨼𝨽𝨾𝨿𝩀𝩁𝩂𝩃𝩄𝩅𝩆𝩇𝩈𝩉𝩊𝩋𝩌𝩍𝩎𝩏𝩐𝩑𝩒𝩓𝩔𝩕𝩖𝩗𝩘𝩙𝩚𝩛𝩜𝩝𝩞𝩟𝩠𝩡𝩢𝩣𝩤𝩥𝩦-w86-𝩧 PIC X VALUE "N".
       01 a𝩨𝩩𝩪𝩫𝩬𝩵𝪄𝪛𝪜𝪝𝪞𝪟𝪡𝪢𝪣𝪤𝪥𝪦𝪧𝪨𝪩𝪪𝪫𝪬𝪭𝪮-w87-𝪯 PIC X VALUE "N".
       01 aඁංඃ්ාැෑිීුූෘෙේෛොෝෞෟ෦෧෨෩෪෫෬෭෮෯ෲ-w88-ෳ PIC X VALUE "N".
       01 a𐽆𐽇𐽋𐽍𐽎𐽏𐽈𐽉𐽊𐽌-w89-𐽐 PIC X VALUE "N".
       01 a𑃰𑃱𑃲𑃳𑃴𑃵𑃶𑃷𑃸-w90-𑃹 PIC X VALUE "N".
       01 a𑩑𑩒𑩓𑩔𑩕𑩖𑩗𑩘𑩙𑩚𑩛𑪊𑪋𑪌𑪍𑪎𑪏𑪐𑪑𑪒𑪓𑪔𑪕𑪖𑪗𑪘-w91-𑪙 PIC X VALUE "N".
       01 aᮀᮁᮂᮡᮢᮣᮤᮥᮦᮧᮨᮩ᮪᮫ᮬᮭ᮰᮱᮲᮳᮴᮵᮶᮷᮸-w92-᮹ PIC X VALUE "N".
       01 aꠂ꠆ꠋꠣꠤꠥꠦꠧ-w93-꠬ PIC X VALUE "N".
       01 aܑܱܴܷܸܹܻܼܾ݂݄݆݈ܰܲܳܵܶܺܽܿ݀݁݃݅݇݉-w94-݊ PIC X VALUE "N".
       01 aᜒᜓ-w95-᜔ PIC X VALUE "N".
       01 aᝲ-w96-ᝳ PIC X VALUE "N".
       01 aᩕᩖᩗᩘᩙᩚᩛᩜᩝᩞ᩠ᩡᩢᩣᩤᩥᩦᩧᩨᩩᩪᩫᩬᩭᩮᩯᩰᩱᩲᩳᩴ᩿᩵᩶᩷᩸᩹᩺᩻᩼᪀᪁᪂᪃᪄᪅᪆᪇᪈-w97-᪉ PIC X VALUE "N".
       01 a᪐᪑᪒᪓᪔᪕᪖᪗᪘-w98-᪙ PIC X VALUE "N".
       01 aꪴꪰꪲꪳꪷꪸꪾ꪿-w99-꫁ PIC X VALUE "N".
       01 a𑚫𑚬𑚭𑚮𑚯𑚰𑚱𑚲𑚳𑚴𑚵𑚷𑚶𑛀𑛁𑛂𑛃𑛄𑛅𑛆𑛇𑛈-w100-𑛉 PIC X VALUE "N".
       01 aஂாிீுூெேைொோௌ்ௗ௦௧௨௩௪௫௬௭௮-w101-௯ PIC X VALUE "N".
       01 aఀఁంఃఄాిీుూృౄెేైొోౌ్ౕౖౢౣ౦౧౨౩౪౫౬౭౮-w102-౯ PIC X VALUE "N".
       01 aަާިީުޫެޭޮޯ-w103-ް PIC X VALUE "N".
       01 aัำิีึืฺุู็่้๊๋์ํ๎๐๑๒๓๔๕๖๗๘-w104-๙ PIC X VALUE "N".
       01 a༘༙༠༡༢༣༤༥༦༧༨༩༹༵༷༾༿ཱཱཱིིུུྲྀཷླྀཹེཻོཽཾཿ྄ཱྀྀྂྃ྆྇ྍྎྏྐྑྒྒྷྔྕྖ-w105-ྗ PIC X VALUE "N".
       01 aྙྚྛྜྜྷྞྟྠྡྡྷྣྤྥྦྦྷྨྩྪྫྫྷྭྮྯྰྱྲླྴྵྶྷྸྐྵྺྻྼ-w106-࿆ PIC X VALUE "N".
       01 a-w107-⵿ PIC X VALUE "N".
       01 a𑒰𑒱𑒲𑒳𑒴𑒵𑒶𑒷𑒸𑒻𑒻𑒼𑒽𑒾𑒿𑓀𑓁𑓃𑓂𑓐𑓑𑓒𑓓𑓔𑓕𑓖𑓗𑓘-w108-𑓙 PIC X VALUE "N".
       01 a꘠꘡꘢꘣꘤꘥꘦꘧꘨-w109-꘩ PIC X VALUE "N".
       01 a𞋬𞋭𞋮𞋯𞋰𞋱𞋲𞋳𞋴𞋵𞋶𞋷𞋸-w110-𞋹 PIC X VALUE "N".
       01 a𑣠𑣡𑣢𑣣𑣤𑣥𑣦𑣧𑣨-w111-𑣩 PIC X VALUE "N".
       01 a𐺫-w112-𐺬 PIC X VALUE "N".
       01 a𑨁𑨂𑨃𑨄𑨅𑨆𑨇𑨈𑨉𑨊𑨳𑨴𑨵𑨶𑨷𑨸𑨹𑨻𑨼𑨽𑨾-w113-𑩇 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE "Y" TO a𞥊𞥄𞥅𞥆𞥇𞥈𞥉𞥐𞥑𞥒𞥓𞥔𞥕𞥖𞥗𞥘-w1-𞥙.
           IF a𞥊𞥄𞥅𞥆𞥇𞥈𞥉𞥐𞥑𞥒𞥓𞥔𞥕𞥖𞥗𞥘-w1-𞥙 = "Y"
              DISPLAY "Adlam" END-IF.
           MOVE "Y" TO a𑜝𑜞𑜟𑜠𑜡𑜢𑜣𑜤𑜥𑜦𑜧𑜨𑜩𑜪𑜫𑜰𑜱𑜲𑜳𑜴𑜵𑜶𑜷𑜸-w2-𑜹.
           IF a𑜝𑜞𑜟𑜠𑜡𑜢𑜣𑜤𑜥𑜦𑜧𑜨𑜩𑜪𑜫𑜰𑜱𑜲𑜳𑜴𑜵𑜶𑜷𑜸-w2-𑜹 = "Y"
              DISPLAY "Ahom" END-IF.
           MOVE "Y" TO aؘؙؚٖٜٟؐؑؒؓؔؕؖؗٗ٘ٙٚٛٝٞ٠١٢٣٤٥٦٧٨٩ۣ۪ۖۗۘۙۚۛۜ۟۠ۡۢۤۧۨ۫۬-w3-ۭ.
           MOVE "Y" TO a۰۱۲۳۴۵۶۷۸۹ࣰࣱࣲ࣓ࣣࣦࣩ࣭࣮࣯ࣶࣹࣺࣔࣕࣖࣗࣘࣙࣚࣛࣜࣝࣞࣟ࣠࣡ࣤࣥࣧࣨ࣪࣫࣬ࣳࣴࣵࣷࣸ-w4-ࣻ.
           MOVE "Y" TO aࣼࣽࣾ-w5-ࣿ.
           IF aؘؙؚٖٜٟؐؑؒؓؔؕؖؗٗ٘ٙٚٛٝٞ٠١٢٣٤٥٦٧٨٩ۣ۪ۖۗۘۙۚۛۜ۟۠ۡۢۤۧۨ۫۬-w3-ۭ = "Y"
              AND a۰۱۲۳۴۵۶۷۸۹ࣰࣱࣲ࣓ࣣࣦࣩ࣭࣮࣯ࣶࣹࣺࣔࣕࣖࣗࣘࣙࣚࣛࣜࣝࣞࣟ࣠࣡ࣤࣥࣧࣨ࣪࣫࣬ࣳࣴࣵࣷࣸ-w4-ࣻ = "Y"
              AND aࣼࣽࣾ-w5-ࣿ = "Y"
              DISPLAY "Arabic" END-IF.
           MOVE "Y" TO aᬀᬁᬂᬃᬄ᬴ᬵᬶᬷᬸᬹᬺᬻᬼᬽᬾᬿᭀᭁᭂᭃ᭄᭐᭑᭒᭓᭔᭕᭖᭗᭘᭙᭬᭫᭭᭮᭯᭰᭱᭲-w6-᭳.
           IF aᬀᬁᬂᬃᬄ᬴ᬵᬶᬷᬸᬹᬺᬻᬼᬽᬾᬿᭀᭁᭂᭃ᭄᭐᭑᭒᭓᭔᭕᭖᭗᭘᭙᭬᭫᭭᭮᭯᭰᭱᭲-w6-᭳ = "Y"
              DISPLAY "Balinese" END-IF.
           MOVE "Y" TO a꛰-w7-꛱.
           IF a꛰-w7-꛱ = "Y"
              DISPLAY "Bamum" END-IF.
           MOVE "Y" TO a𖫰𖫱𖫲𖫳-w8-𖫴.
           IF a𖫰𖫱𖫲𖫳-w8-𖫴 = "Y"
              DISPLAY "Bassa_Vah" END-IF.
           MOVE "Y" TO a᯦ᯧᯨᯩᯪᯫᯬᯭᯮᯯᯰᯱ᯲-w9-᯳.
           IF a᯦ᯧᯨᯩᯪᯫᯬᯭᯮᯯᯰᯱ᯲-w9-᯳ = "Y"
              DISPLAY "Batak" END-IF.
           MOVE "Y" TO aঁংঃ়ািীুূৃৄেৈোৌ্ৗৢৣ০১২৩৪৫৬৭৮৯-w10-৾.
           IF aঁংঃ়ািীুূৃৄেৈোৌ্ৗৢৣ০১২৩৪৫৬৭৮৯-w10-৾ = "Y"
              DISPLAY "Bengali" END-IF.
           MOVE "Y" TO a𑰯𑰰𑰱𑰲𑰳𑰴𑰵𑰶𑰸𑰹𑰺𑰻𑰼𑰽𑰾𑰿𑱐𑱑𑱒𑱓𑱔𑱕𑱖𑱗𑱘-w11-𑱙.
           IF a𑰯𑰰𑰱𑰲𑰳𑰴𑰵𑰶𑰸𑰹𑰺𑰻𑰼𑰽𑰾𑰿𑱐𑱑𑱒𑱓𑱔𑱕𑱖𑱗𑱘-w11-𑱙 = "Y"
              DISPLAY "Bhaiksuki" END-IF.
           MOVE "Y" TO a𑀀𑀁𑀂𑀸𑀹𑀺𑀻𑀼𑀽𑀾𑀿𑁀𑁁𑁂𑁃𑁄𑁅𑁆𑁦𑁧𑁨𑁩𑁪𑁫𑁬𑁭𑁮𑁯-w12-𑁿.
           IF a𑀀𑀁𑀂𑀸𑀹𑀺𑀻𑀼𑀽𑀾𑀿𑁀𑁁𑁂𑁃𑁄𑁅𑁆𑁦𑁧𑁨𑁩𑁪𑁫𑁬𑁭𑁮𑁯-w12-𑁿 = "Y"
              DISPLAY "Brahmi" END-IF.
           MOVE "Y" TO aᨘᨗᨙᨚ-w13-ᨛ.
           IF aᨘᨗᨙᨚ-w13-ᨛ = "Y"
              DISPLAY "Buginese" END-IF.
           MOVE "Y" TO aᝒ-w14-ᝓ.
           IF aᝒ-w14-ᝓ = "Y"
              DISPLAY "Buhid" END-IF.
           MOVE "Y" TO a𑄀𑄁𑄂𑄧𑄨𑄩𑄪𑄫𑄬𑄭𑄮𑄯𑄰𑄱𑄲𑄳𑄴𑄶𑄷𑄸𑄹𑄺𑄻𑄼𑄽𑄾𑄿𑅅-w15-𑅆.
           IF a𑄀𑄁𑄂𑄧𑄨𑄩𑄪𑄫𑄬𑄭𑄮𑄯𑄰𑄱𑄲𑄳𑄴𑄶𑄷𑄸𑄹𑄺𑄻𑄼𑄽𑄾𑄿𑅅-w15-𑅆 = "Y"
              DISPLAY "Chakma" END-IF.
           MOVE "Y" TO aꨩꨪꨫꨬꨭꨮꨯꨰꨱꨲꨳꨴꨵꨶꩃꩌꩍ꩐꩑꩒꩓꩔꩕꩖꩗꩘-w16-꩙.
           IF aꨩꨪꨫꨬꨭꨮꨯꨰꨱꨲꨳꨴꨵꨶꩃꩌꩍ꩐꩑꩒꩓꩔꩕꩖꩗꩘-w16-꩙ = "Y"
              DISPLAY "Cham" END-IF.
           MOVE "Y" TO a··᳡᳷‿⁀⁔︳︴﹍﹎﹏０１２３４５６７８９＿ﾞﾟ𝅥𝅦𝅮𝅯𝅰𝅱𝅲𝅭𝟎𝟏𝟐𝟑𝟒𝟓𝟔𝟕𝟖𝟗𝟘𝟙𝟚𝟛𝟜𝟝-w17-𝟞.
           MOVE "Y" TO a𝟟𝟠𝟡𝟢𝟣𝟤𝟥𝟦𝟧𝟨𝟩𝟪𝟫𝟬𝟭𝟮𝟯𝟰𝟱𝟲𝟳𝟴𝟵𝟶𝟷𝟸𝟹𝟺𝟻𝟼𝟽𝟾𝟿🯰🯱🯲🯳🯴🯵🯶🯷🯸-w18-🯹.
           IF a··᳡᳷‿⁀⁔︳︴﹍﹎﹏０１２３４５６７８９＿ﾞﾟ𝅥𝅦𝅮𝅯𝅰𝅱𝅲𝅭𝟎𝟏𝟐𝟑𝟒𝟓𝟔𝟕𝟖𝟗𝟘𝟙𝟚𝟛𝟜𝟝-w17-𝟞 = "Y"
              AND a𝟟𝟠𝟡𝟢𝟣𝟤𝟥𝟦𝟧𝟨𝟩𝟪𝟫𝟬𝟭𝟮𝟯𝟰𝟱𝟲𝟳𝟴𝟵𝟶𝟷𝟸𝟹𝟺𝟻𝟼𝟽𝟾𝟿🯰🯱🯲🯳🯴🯵🯶🯷🯸-w18-🯹 = "Y"
              DISPLAY "Common" END-IF.
           MOVE "Y" TO a⳯⳰-w19-⳱.
           IF a⳯⳰-w19-⳱ = "Y"
              DISPLAY "Coptic" END-IF.
           MOVE "Y" TO a҃҄҇ⷠⷡⷢⷣⷤⷥⷦⷧⷨⷩⷪⷫⷬⷭⷮⷯⷰⷱⷲⷳⷴⷵⷶⷷⷸⷹⷺⷻⷼⷽⷾⷿ꙯ꙴꙵꙶꙷꙸꙹꙺꙻ꙼꙽ꚞꚟ︮-w20-︯.
           IF a҃҄҇ⷠⷡⷢⷣⷤⷥⷦⷧⷨⷩⷪⷫⷬⷭⷮⷯⷰⷱⷲⷳⷴⷵⷶⷷⷸⷹⷺⷻⷼⷽⷾⷿ꙯ꙴꙵꙶꙷꙸꙹꙺꙻ꙼꙽ꚞꚟ︮-w20-︯ = "Y"
              DISPLAY "Cyrillic" END-IF.
           MOVE "Y" TO aऀँंःऺऻ़ािीुूृॄॅॆेैॉॊोौ्ॎॏॕॖॗॢॣ०१२३४५६७८९꣠꣡꣢꣣꣤꣥꣦꣧꣨-w21-꣩.
           MOVE "Y" TO a꣪꣫꣬꣭꣮꣯꣰꣱-w22-ꣿ.
           IF aऀँंःऺऻ़ािीुूृॄॅॆेैॉॊोौ्ॎॏॕॖॗॢॣ०१२३४५६७८९꣠꣡꣢꣣꣤꣥꣦꣧꣨-w21-꣩ = "Y"
              AND a꣪꣫꣬꣭꣮꣯꣰꣱-w22-ꣿ = "Y"
              DISPLAY "Devanagari" END-IF.
           MOVE "Y" TO a𑤰𑤱𑤲𑤳𑤴𑤵𑤷𑤸𑤻𑤼𑤽𑤾𑥀𑥂𑥃𑥐𑥑𑥒𑥓𑥔𑥕𑥖𑥗𑥘-w23-𑥙.
           IF a𑤰𑤱𑤲𑤳𑤴𑤵𑤷𑤸𑤻𑤼𑤽𑤾𑥀𑥂𑥃𑥐𑥑𑥒𑥓𑥔𑥕𑥖𑥗𑥘-w23-𑥙 = "Y"
              DISPLAY "Dives_Akuru" END-IF.
           MOVE "Y" TO a𑠬𑠭𑠮𑠯𑠰𑠱𑠲𑠳𑠴𑠵𑠶𑠷𑠸𑠹-w24-𑠺.
           IF a𑠬𑠭𑠮𑠯𑠰𑠱𑠲𑠳𑠴𑠵𑠶𑠷𑠸𑠹-w24-𑠺 = "Y"
              DISPLAY "Dogra" END-IF.
           MOVE "Y" TO a𛲝-w25-𛲞.
           IF a𛲝-w25-𛲞 = "Y"
              DISPLAY "Duployan" END-IF.
           MOVE "Y" TO a፝፞፟፩፪፫፬፭፮፯፰-w26-፱.
           IF a፝፞፟፩፪፫፬፭፮፯፰-w26-፱ = "Y"
              DISPLAY "Ethiopic" END-IF.
           MOVE "Y" TO a𞀀𞀁𞀂𞀃𞀄𞀅𞀆𞀈𞀉𞀊𞀋𞀌𞀍𞀎𞀏𞀐𞀑𞀒𞀓𞀔𞀕𞀖𞀗𞀘𞀛𞀜𞀝𞀞𞀟𞀠𞀡𞀣𞀤𞀦𞀧𞀨𞀩-w27-𞀪.
           IF a𞀀𞀁𞀂𞀃𞀄𞀅𞀆𞀈𞀉𞀊𞀋𞀌𞀍𞀎𞀏𞀐𞀑𞀒𞀓𞀔𞀕𞀖𞀗𞀘𞀛𞀜𞀝𞀞𞀟𞀠𞀡𞀣𞀤𞀦𞀧𞀨𞀩-w27-𞀪 = "Y"
              DISPLAY "Glagolitic" END-IF.
           MOVE "Y" TO a𑌀𑌁𑌂𑌃𑌼𑌾𑌿𑍀𑍁𑍂𑍃𑍄𑍇𑍈𑍋𑍌𑍍𑍗𑍢𑍣𑍦𑍧𑍨𑍩𑍪𑍫𑍬𑍰𑍱𑍲𑍳-w28-𑍴.
           IF a𑌀𑌁𑌂𑌃𑌼𑌾𑌿𑍀𑍁𑍂𑍃𑍄𑍇𑍈𑍋𑍌𑍍𑍗𑍢𑍣𑍦𑍧𑍨𑍩𑍪𑍫𑍬𑍰𑍱𑍲𑍳-w28-𑍴 = "Y"
              DISPLAY "Grantha" END-IF.
           MOVE "Y" TO a𝉂𝉃-w29-𝉄.
           IF a𝉂𝉃-w29-𝉄 = "Y"
              DISPLAY "Greek" END-IF.
           MOVE "Y" TO aઁંઃ઼ાિીુૂૃૄૅેૈૉોૌ્ૢૣ૦૧૨૩૪૫૬૭૮૯ૺૻૼ૽૾-w30-૿.
           IF aઁંઃ઼ાિીુૂૃૄૅેૈૉોૌ્ૢૣ૦૧૨૩૪૫૬૭૮૯ૺૻૼ૽૾-w30-૿ = "Y"
              DISPLAY "Gujarati" END-IF.
           MOVE "Y" TO a𑶊𑶋𑶌𑶍𑶎𑶐𑶑𑶓𑶔𑶕𑶖𑶗𑶠𑶡𑶢𑶣𑶤𑶥𑶦𑶧𑶨-w31-𑶩.
           IF a𑶊𑶋𑶌𑶍𑶎𑶐𑶑𑶓𑶔𑶕𑶖𑶗𑶠𑶡𑶢𑶣𑶤𑶥𑶦𑶧𑶨-w31-𑶩 = "Y"
              DISPLAY "Gunjala_Gondi" END-IF.
           MOVE "Y" TO aਁਂਃ਼ਾਿੀੁੂੇੈੋੌ੍ੑ੦੧੨੩੪੫੬੭੮੯ੰੱ-w32-ੵ.
           IF aਁਂਃ਼ਾਿੀੁੂੇੈੋੌ੍ੑ੦੧੨੩੪੫੬੭੮੯ੰੱ-w32-ੵ = "Y"
              DISPLAY "Gurmukhi" END-IF.
           MOVE "Y" TO a𖿰-w33-𖿱.
           IF a𖿰-w33-𖿱 = "Y"
              DISPLAY "Han" END-IF.
           MOVE "Y" TO a〮-w34-〯.
           IF a〮-w34-〯 = "Y"
              DISPLAY "Hangul" END-IF.
           MOVE "Y" TO a𐴤𐴥𐴦𐴧𐴰𐴱𐴲𐴳𐴴𐴵𐴶𐴷𐴸-w35-𐴹.
           IF a𐴤𐴥𐴦𐴧𐴰𐴱𐴲𐴳𐴴𐴵𐴶𐴷𐴸-w35-𐴹 = "Y"
              DISPLAY "Hanifi_Rohingya" END-IF.
           MOVE "Y" TO aᜲᜳ-w36-᜴.
           IF aᜲᜳ-w36-᜴ = "Y"
              DISPLAY "Hanunoo" END-IF.
           MOVE "Y" TO aְֱֲֳִֵֶַָֹֺֻּֽֿׁׂ֑֖֛֢֣֤֥֦֧֪֚֭֮֒֓֔֕֗֘֙֜֝֞֟֠֡֨֩֫֬֯ׄ-w37-ׅ.
           MOVE "Y" TO aׇ-w38-ﬞ.
           IF aְֱֲֳִֵֶַָֹֺֻּֽֿׁׂ֑֖֛֢֣֤֥֦֧֪֚֭֮֒֓֔֕֗֘֙֜֝֞֟֠֡֨֩֫֬֯ׄ-w37-ׅ = "Y"
              AND aׇ-w38-ﬞ = "Y"
              DISPLAY "Hebrew" END-IF.
           MOVE "Y" TO à̷᳔᳢᳣᳥᳧᳨ًٌِٰٕ॒᪶᪽ᪿᫀ᳕᳟᳭᷹᷽᷸́ͮͯ҅҆ٔ॑॓॔᪰᪱᪼᳐᳑᳒᳚᳠᳴᳸᳹᷀᷁ᷜ᷻᷼-w39-᷾.
           MOVE "Y" TO a⃥⃦⃪゙゚〪᷿⃯〭〫⃐⃑⃖⃛⃜⃡⃰〬︀︁︇︎️𝅧𝅨𝅩𑌻︬︭𐇽𐋠𝅻𝅼𝅾𝆁𝆂𝆊𝆋︠︡︦𝆅𝆆𝆈𝆪𝆫𝆬𝆭󠄀-w40-󠄁.
           MOVE "Y" TO a󠅷󠇮-w41-󠇯.
           IF à̷᳔᳢᳣᳥᳧᳨ًٌِٰٕ॒᪶᪽ᪿᫀ᳕᳟᳭᷹᷽᷸́ͮͯ҅҆ٔ॑॓॔᪰᪱᪼᳐᳑᳒᳚᳠᳴᳸᳹᷀᷁ᷜ᷻᷼-w39-᷾ = "Y"
              AND a⃥⃦⃪゙゚〪᷿⃯〭〫⃐⃑⃖⃛⃜⃡⃰〬︀︁︇︎️𝅧𝅨𝅩𑌻︬︭𐇽𐋠𝅻𝅼𝅾𝆁𝆂𝆊𝆋︠︡︦𝆅𝆆𝆈𝆪𝆫𝆬𝆭󠄀-w40-󠄁 = "Y"
              AND a󠅷󠇮-w41-󠇯 = "Y"
              DISPLAY "Inherited" END-IF.
           MOVE "Y" TO aꦀꦁꦂꦃ꦳ꦴꦵꦶꦷꦸꦹꦺꦻꦼꦽꦾꦿ꧀꧐꧑꧒꧓꧔꧕꧖꧗꧘-w42-꧙.
           IF aꦀꦁꦂꦃ꦳ꦴꦵꦶꦷꦸꦹꦺꦻꦼꦽꦾꦿ꧀꧐꧑꧒꧓꧔꧕꧖꧗꧘-w42-꧙ = "Y"
              DISPLAY "Javanese" END-IF.
           MOVE "Y" TO a𑂀𑂁𑂂𑂰𑂱𑂲𑂳𑂴𑂵𑂶𑂷𑂸𑂹-w43-𑂺.
           IF a𑂀𑂁𑂂𑂰𑂱𑂲𑂳𑂴𑂵𑂶𑂷𑂸𑂹-w43-𑂺 = "Y"
              DISPLAY "Kaithi" END-IF.
           MOVE "Y" TO aಁಂಃ಼ಾಿೀುೂೃೄೆೇೈೊೋೌ್ೕೖೢೣ೦೧೨೩೪೫೬೭೮-w44-೯.
           IF aಁಂಃ಼ಾಿೀುೂೃೄೆೇೈೊೋೌ್ೕೖೢೣ೦೧೨೩೪೫೬೭೮-w44-೯ = "Y"
              DISPLAY "Kannada" END-IF.
           MOVE "Y" TO a꤀꤁꤂꤃꤄꤅꤆꤇꤈꤉ꤦꤧꤨꤩꤪ꤫꤬-w45-꤭.
           IF a꤀꤁꤂꤃꤄꤅꤆꤇꤈꤉ꤦꤧꤨꤩꤪ꤫꤬-w45-꤭ = "Y"
              DISPLAY "Kayah_Li" END-IF.
           MOVE "Y" TO a𐨁𐨂𐨃𐨅𐨆𐨌𐨍𐨎𐨹𐨺𐨏𐨸-w46-𐨿.
           IF a𐨁𐨂𐨃𐨅𐨆𐨌𐨍𐨎𐨹𐨺𐨏𐨸-w46-𐨿 = "Y"
              DISPLAY "Kharoshthi" END-IF.
           MOVE "Y" TO a-w47-𖿤.
           IF a-w47-𖿤 = "Y"
              DISPLAY "Khitan_Small_Script" END-IF.
           MOVE "Y" TO a឴឵ាិីឹឺុូួើឿៀេែៃោៅំះៈ៉៊់៌៍៎៏័៑្៓៝០១២៣៤៥៦៧៨-w48-៩.
           IF a឴឵ាិីឹឺុូួើឿៀេែៃោៅំះៈ៉៊់៌៍៎៏័៑្៓៝០១២៣៤៥៦៧៨-w48-៩ = "Y"
              DISPLAY "Khmer" END-IF.
           MOVE "Y" TO a𑈬𑈭𑈮𑈯𑈰𑈱𑈲𑈳𑈴𑈶𑈵𑈷-w49-𑈾.
           IF a𑈬𑈭𑈮𑈯𑈰𑈱𑈲𑈳𑈴𑈶𑈵𑈷-w49-𑈾 = "Y"
              DISPLAY "Khojki" END-IF.
           MOVE "Y" TO a𑋟𑋠𑋡𑋢𑋣𑋤𑋥𑋦𑋧𑋨𑋩𑋪𑋰𑋱𑋲𑋳𑋴𑋵𑋶𑋷𑋸-w50-𑋹.
           IF a𑋟𑋠𑋡𑋢𑋣𑋤𑋥𑋦𑋧𑋨𑋩𑋪𑋰𑋱𑋲𑋳𑋴𑋵𑋶𑋷𑋸-w50-𑋹 = "Y"
              DISPLAY "Khudawadi" END-IF.
           MOVE "Y" TO aັຳິີຶື຺ຸູົຼ່້໊໋໌ໍ໐໑໒໓໔໕໖໗໘-w51-໙.
           IF aັຳິີຶື຺ຸູົຼ່້໊໋໌ໍ໐໑໒໓໔໕໖໗໘-w51-໙ = "Y"
              DISPLAY "Lao" END-IF.
           MOVE "Y" TO aᰤᰥᰦᰧᰨᰩᰪᰫᰬᰭᰮᰯᰰᰱᰲᰳᰴᰵᰶ᰷᱀᱁᱂᱃᱄᱅᱆᱇᱈-w52-᱉.
           IF aᰤᰥᰦᰧᰨᰩᰪᰫᰬᰭᰮᰯᰰᰱᰲᰳᰴᰵᰶ᰷᱀᱁᱂᱃᱄᱅᱆᱇᱈-w52-᱉ = "Y"
              DISPLAY "Lepcha" END-IF.
           MOVE "Y" TO aᤠᤡᤢᤣᤤᤥᤦᤧᤨᤩᤪᤫᤰᤱᤲᤳᤴᤵᤶᤷᤸ᤻᤹᤺᥆᥇᥈᥉᥊᥋᥌᥍᥎-w53-᥏.
           IF aᤠᤡᤢᤣᤤᤥᤦᤧᤨᤩᤪᤫᤰᤱᤲᤳᤴᤵᤶᤷᤸ᤻᤹᤺᥆᥇᥈᥉᥊᥋᥌᥍᥎-w53-᥏ = "Y"
              DISPLAY "Limbu" END-IF.
           MOVE "Y" TO a-w54-𑅳.
           IF a-w54-𑅳 = "Y"
              DISPLAY "Mahajani" END-IF.
           MOVE "Y" TO a𑻳𑻴𑻵-w55-𑻶.
           IF a𑻳𑻴𑻵-w55-𑻶 = "Y"
              DISPLAY "Makasar" END-IF.
           MOVE "Y" TO aഀഁംഃ഻഼ാിീുൂൃൄെേൈൊോൌ്ൗൢൣ൦൧൨൩൪൫൬൭൮-w56-൯.
           IF aഀഁംഃ഻഼ാിീുൂൃൄെേൈൊോൌ്ൗൢൣ൦൧൨൩൪൫൬൭൮-w56-൯ = "Y"
              DISPLAY "Malayalam" END-IF.
           MOVE "Y" TO a࡙࡚-w57-࡛.
           IF a࡙࡚-w57-࡛ = "Y"
              DISPLAY "Mandaic" END-IF.
           MOVE "Y" TO a𐫥-w58-𐫦.
           IF a𐫥-w58-𐫦 = "Y"
              DISPLAY "Manichaean" END-IF.
           MOVE "Y" TO a𑲒𑲓𑲔𑲕𑲖𑲗𑲘𑲙𑲚𑲛𑲜𑲝𑲞𑲟𑲠𑲡𑲢𑲣𑲤𑲥𑲦𑲧𑲩𑲪𑲫𑲬𑲭𑲮𑲯𑲰𑲱𑲲𑲳𑲴𑲵-w59-𑲶.
           IF a𑲒𑲓𑲔𑲕𑲖𑲗𑲘𑲙𑲚𑲛𑲜𑲝𑲞𑲟𑲠𑲡𑲢𑲣𑲤𑲥𑲦𑲧𑲩𑲪𑲫𑲬𑲭𑲮𑲯𑲰𑲱𑲲𑲳𑲴𑲵-w59-𑲶 = "Y"
              DISPLAY "Marchen" END-IF.
           MOVE "Y" TO a𑴱𑴲𑴳𑴴𑴵𑴶𑴺𑴼𑴽𑴿𑵀𑵁𑵂𑵃𑵄𑵅𑵇𑵐𑵑𑵒𑵓𑵔𑵕𑵖𑵗𑵘-w60-𑵙.
           IF a𑴱𑴲𑴳𑴴𑴵𑴶𑴺𑴼𑴽𑴿𑵀𑵁𑵂𑵃𑵄𑵅𑵇𑵐𑵑𑵒𑵓𑵔𑵕𑵖𑵗𑵘-w60-𑵙 = "Y"
              DISPLAY "Masaram_Gondi" END-IF.
           MOVE "Y" TO aꫫꫬꫭꫮꫯꫵ꫶ꯣꯤꯥꯦꯧꯨꯩꯪ꯬꯭꯰꯱꯲꯳꯴꯵꯶꯷꯸-w61-꯹.
           IF aꫫꫬꫭꫮꫯꫵ꫶ꯣꯤꯥꯦꯧꯨꯩꯪ꯬꯭꯰꯱꯲꯳꯴꯵꯶꯷꯸-w61-꯹ = "Y"
              DISPLAY "Meetei_Mayek" END-IF.
           MOVE "Y" TO a𞣐𞣑𞣒𞣓𞣔𞣕-w62-𞣖.
           IF a𞣐𞣑𞣒𞣓𞣔𞣕-w62-𞣖 = "Y"
              DISPLAY "Mende_Kikakui" END-IF.
           MOVE "Y" TO a𖽏𖽑𖽒𖽓𖽔𖽕𖽖𖽗𖽘𖽙𖽚𖽛𖽜𖽝𖽞𖽟𖽠𖽡𖽢𖽣𖽤𖽥𖽦𖽧𖽨𖽩𖽪𖽫𖽬𖽭𖽮𖽯𖽰𖽱𖽲𖽳𖽴𖽵𖽶𖽷𖽸𖽹𖽺𖽻𖽼𖽽𖽾𖽿𖾀-w63-𖾁.
           MOVE "Y" TO a𖾂𖾃𖾄𖾅𖾆𖾇𖾏𖾐𖾑-w64-𖾒.
           IF a𖽏𖽑𖽒𖽓𖽔𖽕𖽖𖽗𖽘𖽙𖽚𖽛𖽜𖽝𖽞𖽟𖽠𖽡𖽢𖽣𖽤𖽥𖽦𖽧𖽨𖽩𖽪𖽫𖽬𖽭𖽮𖽯𖽰𖽱𖽲𖽳𖽴𖽵𖽶𖽷𖽸𖽹𖽺𖽻𖽼𖽽𖽾𖽿𖾀-w63-𖾁 = "Y"
              AND a𖾂𖾃𖾄𖾅𖾆𖾇𖾏𖾐𖾑-w64-𖾒 = "Y"
              DISPLAY "Miao" END-IF.
           MOVE "Y" TO a𑘰𑘱𑘲𑘳𑘴𑘵𑘶𑘷𑘸𑘹𑘺𑘻𑘼𑘽𑘾𑘿𑙀𑙐𑙑𑙒𑙓𑙔𑙕𑙖𑙗𑙘-w65-𑙙.
           IF a𑘰𑘱𑘲𑘳𑘴𑘵𑘶𑘷𑘸𑘹𑘺𑘻𑘼𑘽𑘾𑘿𑙀𑙐𑙑𑙒𑙓𑙔𑙕𑙖𑙗𑙘-w65-𑙙 = "Y"
              DISPLAY "Modi" END-IF.
           MOVE "Y" TO a᠋᠌᠍᠐᠑᠒᠓᠔᠕᠖᠗᠘᠙-w66-ᢩ.
           IF a᠋᠌᠍᠐᠑᠒᠓᠔᠕᠖᠗᠘᠙-w66-ᢩ = "Y"
              DISPLAY "Mongolian" END-IF.
           MOVE "Y" TO a𖩠𖩡𖩢𖩣𖩤𖩥𖩦𖩧𖩨-w67-𖩩.
           IF a𖩠𖩡𖩢𖩣𖩤𖩥𖩦𖩧𖩨-w67-𖩩 = "Y"
              DISPLAY "Mro" END-IF.
           MOVE "Y" TO aါာိီုူေဲဳဴဵံ့း္်ျြွှ၀၁၂၃၄၅၆၇၈၉ၖၗၘၙၞၟၠၢၣၤၧၨၩၪၫၬၭၱၲ-w68-ၳ.
           MOVE "Y" TO aၴႂႃႄႅႆႇႈႉႊႋႌႍႏ႐႑႒႓႔႕႖႗႘႙ႚႛႜႝꧥ꧰꧱꧲꧳꧴꧵꧶꧷꧸꧹ꩻꩼ-w69-ꩽ.
           IF aါာိီုူေဲဳဴဵံ့း္်ျြွှ၀၁၂၃၄၅၆၇၈၉ၖၗၘၙၞၟၠၢၣၤၧၨၩၪၫၬၭၱၲ-w68-ၳ = "Y"
              AND aၴႂႃႄႅႆႇႈႉႊႋႌႍႏ႐႑႒႓႔႕႖႗႘႙ႚႛႜႝꧥ꧰꧱꧲꧳꧴꧵꧶꧷꧸꧹ꩻꩼ-w69-ꩽ = "Y"
              DISPLAY "Myanmar" END-IF.
           MOVE "Y" TO a𑧑𑧒𑧓𑧔𑧕𑧖𑧗𑧚𑧛𑧜𑧝𑧞𑧟𑧠-w70-𑧤.
           IF a𑧑𑧒𑧓𑧔𑧕𑧖𑧗𑧚𑧛𑧜𑧝𑧞𑧟𑧠-w70-𑧤 = "Y"
              DISPLAY "Nandinagari" END-IF.
           MOVE "Y" TO a᧐᧑᧒᧓᧔᧕᧖᧗᧘᧙-w71-᧚.
           IF a᧐᧑᧒᧓᧔᧕᧖᧗᧘᧙-w71-᧚ = "Y"
              DISPLAY "New_Tai_Lue" END-IF.
           MOVE "Y" TO a𑐵𑐶𑐷𑐸𑐹𑐺𑐻𑐼𑐽𑐾𑐿𑑀𑑁𑑂𑑃𑑄𑑅𑑆𑑐𑑑𑑒𑑓𑑔𑑕𑑖𑑗𑑘𑑙-w72-𑑞.
           IF a𑐵𑐶𑐷𑐸𑐹𑐺𑐻𑐼𑐽𑐾𑐿𑑀𑑁𑑂𑑃𑑄𑑅𑑆𑑐𑑑𑑒𑑓𑑔𑑕𑑖𑑗𑑘𑑙-w72-𑑞 = "Y"
              DISPLAY "Newa" END-IF.
           MOVE "Y" TO a߀߁߂߃߄߅߆߇߈߉߲߫߬߭߮߯߰߱߳-w73-߽.
           IF a߀߁߂߃߄߅߆߇߈߉߲߫߬߭߮߯߰߱߳-w73-߽ = "Y"
              DISPLAY "Nko" END-IF.
           MOVE "Y" TO a𞄰𞄱𞄲𞄳𞄴𞄵𞄶𞅀𞅁𞅂𞅃𞅄𞅅𞅆𞅇𞅈-w74-𞅉.
           IF a𞄰𞄱𞄲𞄳𞄴𞄵𞄶𞅀𞅁𞅂𞅃𞅄𞅅𞅆𞅇𞅈-w74-𞅉 = "Y"
              DISPLAY "Nyiakeng_Puachue_Hmong" END-IF.
           MOVE "Y" TO a᱐᱑᱒᱓᱔᱕᱖᱗᱘-w75-᱙.
           IF a᱐᱑᱒᱓᱔᱕᱖᱗᱘-w75-᱙ = "Y"
              DISPLAY "Ol_Chiki" END-IF.
           MOVE "Y" TO a𐍶𐍷𐍸𐍹-w76-𐍺.
           IF a𐍶𐍷𐍸𐍹-w76-𐍺 = "Y"
              DISPLAY "Old_Permic" END-IF.
           MOVE "Y" TO aଁଂଃ଼ାିୀୁୂୃୄେୈୋୌ୍୕ୖୗୢୣ୦୧୨୩୪୫୬୭୮-w77-୯.
           IF aଁଂଃ଼ାିୀୁୂୃୄେୈୋୌ୍୕ୖୗୢୣ୦୧୨୩୪୫୬୭୮-w77-୯ = "Y"
              DISPLAY "Oriya" END-IF.
           MOVE "Y" TO a𐒠𐒡𐒢𐒣𐒤𐒥𐒦𐒧𐒨-w78-𐒩.
           IF a𐒠𐒡𐒢𐒣𐒤𐒥𐒦𐒧𐒨-w78-𐒩 = "Y"
              DISPLAY "Osmanya" END-IF.
           MOVE "Y" TO a𖬰𖬱𖬲𖬳𖬴𖬵𖬶𖭐𖭑𖭒𖭓𖭔𖭕𖭖𖭗𖭘-w79-𖭙.
           IF a𖬰𖬱𖬲𖬳𖬴𖬵𖬶𖭐𖭑𖭒𖭓𖭔𖭕𖭖𖭗𖭘-w79-𖭙 = "Y"
              DISPLAY "Pahawh_Hmong" END-IF.
           MOVE "Y" TO aꥇꥈꥉꥊꥋꥌꥍꥎꥏꥐꥑꥒ-w80-꥓.
           IF aꥇꥈꥉꥊꥋꥌꥍꥎꥏꥐꥑꥒ-w80-꥓ = "Y"
              DISPLAY "Rejang" END-IF.
           MOVE "Y" TO aࠖࠗ࠘࠙ࠛࠜࠝࠞࠟࠠࠡࠢࠣࠥࠦࠧࠩࠪࠫࠬ-w81-࠭.
           IF aࠖࠗ࠘࠙ࠛࠜࠝࠞࠟࠠࠡࠢࠣࠥࠦࠧࠩࠪࠫࠬ-w81-࠭ = "Y"
              DISPLAY "Samaritan" END-IF.
           MOVE "Y" TO aꢀꢁꢴꢵꢶꢷꢸꢹꢺꢻꢼꢽꢾꢿꣀꣁꣂꣃ꣄ꣅ꣐꣑꣒꣓꣔꣕꣖꣗꣘-w82-꣙.
           IF aꢀꢁꢴꢵꢶꢷꢸꢹꢺꢻꢼꢽꢾꢿꣀꣁꣂꣃ꣄ꣅ꣐꣑꣒꣓꣔꣕꣖꣗꣘-w82-꣙ = "Y"
              DISPLAY "Saurashtra" END-IF.
           MOVE "Y" TO a𑆀𑆁𑆂𑆳𑆴𑆵𑆶𑆷𑆸𑆹𑆺𑆻𑆼𑆽𑆾𑆿𑇀𑇉𑇊𑇋𑇌𑇎𑇏𑇐𑇑𑇒𑇓𑇔𑇕𑇖𑇗𑇘-w83-𑇙.
           IF a𑆀𑆁𑆂𑆳𑆴𑆵𑆶𑆷𑆸𑆹𑆺𑆻𑆼𑆽𑆾𑆿𑇀𑇉𑇊𑇋𑇌𑇎𑇏𑇐𑇑𑇒𑇓𑇔𑇕𑇖𑇗𑇘-w83-𑇙 = "Y"
              DISPLAY "Sharada" END-IF.
           MOVE "Y" TO a𑖯𑖰𑖱𑖲𑖳𑖴𑖵𑖸𑖹𑖺𑖻𑖼𑖽𑖾𑗀𑖿𑗜-w84-𑗝.
           IF a𑖯𑖰𑖱𑖲𑖳𑖴𑖵𑖸𑖹𑖺𑖻𑖼𑖽𑖾𑗀𑖿𑗜-w84-𑗝 = "Y"
              DISPLAY "Siddham" END-IF.
           MOVE "Y" TO a𝨀𝨁𝨂𝨃𝨄𝨅𝨆𝨇𝨈𝨉𝨊𝨋𝨌𝨍𝨎𝨏𝨐𝨑𝨒𝨓𝨔𝨕𝨖𝨗𝨘𝨙𝨚𝨛𝨜𝨝𝨞𝨟𝨠𝨡𝨢𝨣𝨤𝨥𝨦𝨧𝨨𝨩𝨪𝨫𝨬𝨭𝨮𝨯𝨰-w85-𝨱.
           MOVE "Y" TO a𝨲𝨳𝨴𝨵𝨶𝨻𝨼𝨽𝨾𝨿𝩀𝩁𝩂𝩃𝩄𝩅𝩆𝩇𝩈𝩉𝩊𝩋𝩌𝩍𝩎𝩏𝩐𝩑𝩒𝩓𝩔𝩕𝩖𝩗𝩘𝩙𝩚𝩛𝩜𝩝𝩞𝩟𝩠𝩡𝩢𝩣𝩤𝩥𝩦-w86-𝩧.
           MOVE "Y" TO a𝩨𝩩𝩪𝩫𝩬𝩵𝪄𝪛𝪜𝪝𝪞𝪟𝪡𝪢𝪣𝪤𝪥𝪦𝪧𝪨𝪩𝪪𝪫𝪬𝪭𝪮-w87-𝪯.
           IF a𝨀𝨁𝨂𝨃𝨄𝨅𝨆𝨇𝨈𝨉𝨊𝨋𝨌𝨍𝨎𝨏𝨐𝨑𝨒𝨓𝨔𝨕𝨖𝨗𝨘𝨙𝨚𝨛𝨜𝨝𝨞𝨟𝨠𝨡𝨢𝨣𝨤𝨥𝨦𝨧𝨨𝨩𝨪𝨫𝨬𝨭𝨮𝨯𝨰-w85-𝨱 = "Y"
              AND a𝨲𝨳𝨴𝨵𝨶𝨻𝨼𝨽𝨾𝨿𝩀𝩁𝩂𝩃𝩄𝩅𝩆𝩇𝩈𝩉𝩊𝩋𝩌𝩍𝩎𝩏𝩐𝩑𝩒𝩓𝩔𝩕𝩖𝩗𝩘𝩙𝩚𝩛𝩜𝩝𝩞𝩟𝩠𝩡𝩢𝩣𝩤𝩥𝩦-w86-𝩧 = "Y"
              AND a𝩨𝩩𝩪𝩫𝩬𝩵𝪄𝪛𝪜𝪝𝪞𝪟𝪡𝪢𝪣𝪤𝪥𝪦𝪧𝪨𝪩𝪪𝪫𝪬𝪭𝪮-w87-𝪯 = "Y"
              DISPLAY "SignWriting" END-IF.
           MOVE "Y" TO aඁංඃ්ාැෑිීුූෘෙේෛොෝෞෟ෦෧෨෩෪෫෬෭෮෯ෲ-w88-ෳ.
           IF aඁංඃ්ාැෑිීුූෘෙේෛොෝෞෟ෦෧෨෩෪෫෬෭෮෯ෲ-w88-ෳ = "Y"
              DISPLAY "Sinhala" END-IF.
           MOVE "Y" TO a𐽆𐽇𐽋𐽍𐽎𐽏𐽈𐽉𐽊𐽌-w89-𐽐.
           IF a𐽆𐽇𐽋𐽍𐽎𐽏𐽈𐽉𐽊𐽌-w89-𐽐 = "Y"
              DISPLAY "Sogdian" END-IF.
           MOVE "Y" TO a𑃰𑃱𑃲𑃳𑃴𑃵𑃶𑃷𑃸-w90-𑃹.
           IF a𑃰𑃱𑃲𑃳𑃴𑃵𑃶𑃷𑃸-w90-𑃹 = "Y"
              DISPLAY "Sora_Sompeng" END-IF.
           MOVE "Y" TO a𑩑𑩒𑩓𑩔𑩕𑩖𑩗𑩘𑩙𑩚𑩛𑪊𑪋𑪌𑪍𑪎𑪏𑪐𑪑𑪒𑪓𑪔𑪕𑪖𑪗𑪘-w91-𑪙.
           IF a𑩑𑩒𑩓𑩔𑩕𑩖𑩗𑩘𑩙𑩚𑩛𑪊𑪋𑪌𑪍𑪎𑪏𑪐𑪑𑪒𑪓𑪔𑪕𑪖𑪗𑪘-w91-𑪙 = "Y"
              DISPLAY "Soyombo" END-IF.
           MOVE "Y" TO aᮀᮁᮂᮡᮢᮣᮤᮥᮦᮧᮨᮩ᮪᮫ᮬᮭ᮰᮱᮲᮳᮴᮵᮶᮷᮸-w92-᮹.
           IF aᮀᮁᮂᮡᮢᮣᮤᮥᮦᮧᮨᮩ᮪᮫ᮬᮭ᮰᮱᮲᮳᮴᮵᮶᮷᮸-w92-᮹ = "Y"
              DISPLAY "Sundanese" END-IF.
           MOVE "Y" TO aꠂ꠆ꠋꠣꠤꠥꠦꠧ-w93-꠬.
           IF aꠂ꠆ꠋꠣꠤꠥꠦꠧ-w93-꠬ = "Y"
              DISPLAY "Syloti_Nagri" END-IF.
           MOVE "Y" TO aܑܱܴܷܸܹܻܼܾ݂݄݆݈ܰܲܳܵܶܺܽܿ݀݁݃݅݇݉-w94-݊.
           IF aܑܱܴܷܸܹܻܼܾ݂݄݆݈ܰܲܳܵܶܺܽܿ݀݁݃݅݇݉-w94-݊ = "Y"
              DISPLAY "Syriac" END-IF.
           MOVE "Y" TO aᜒᜓ-w95-᜔.
           IF aᜒᜓ-w95-᜔ = "Y"
              DISPLAY "Tagalog" END-IF.
           MOVE "Y" TO aᝲ-w96-ᝳ.
           IF aᝲ-w96-ᝳ = "Y"
              DISPLAY "Tagbanwa" END-IF.
           MOVE "Y" TO aᩕᩖᩗᩘᩙᩚᩛᩜᩝᩞ᩠ᩡᩢᩣᩤᩥᩦᩧᩨᩩᩪᩫᩬᩭᩮᩯᩰᩱᩲᩳᩴ᩿᩵᩶᩷᩸᩹᩺᩻᩼᪀᪁᪂᪃᪄᪅᪆᪇᪈-w97-᪉.
           MOVE "Y" TO a᪐᪑᪒᪓᪔᪕᪖᪗᪘-w98-᪙.
           IF aᩕᩖᩗᩘᩙᩚᩛᩜᩝᩞ᩠ᩡᩢᩣᩤᩥᩦᩧᩨᩩᩪᩫᩬᩭᩮᩯᩰᩱᩲᩳᩴ᩿᩵᩶᩷᩸᩹᩺᩻᩼᪀᪁᪂᪃᪄᪅᪆᪇᪈-w97-᪉ = "Y"
              AND a᪐᪑᪒᪓᪔᪕᪖᪗᪘-w98-᪙ = "Y"
              DISPLAY "Tai_Tham" END-IF.
           MOVE "Y" TO aꪴꪰꪲꪳꪷꪸꪾ꪿-w99-꫁.
           IF aꪴꪰꪲꪳꪷꪸꪾ꪿-w99-꫁ = "Y"
              DISPLAY "Tai_Viet" END-IF.
           MOVE "Y" TO a𑚫𑚬𑚭𑚮𑚯𑚰𑚱𑚲𑚳𑚴𑚵𑚷𑚶𑛀𑛁𑛂𑛃𑛄𑛅𑛆𑛇𑛈-w100-𑛉.
           IF a𑚫𑚬𑚭𑚮𑚯𑚰𑚱𑚲𑚳𑚴𑚵𑚷𑚶𑛀𑛁𑛂𑛃𑛄𑛅𑛆𑛇𑛈-w100-𑛉 = "Y"
              DISPLAY "Takri" END-IF.
           MOVE "Y" TO aஂாிீுூெேைொோௌ்ௗ௦௧௨௩௪௫௬௭௮-w101-௯.
           IF aஂாிீுூெேைொோௌ்ௗ௦௧௨௩௪௫௬௭௮-w101-௯ = "Y"
              DISPLAY "Tamil" END-IF.
           MOVE "Y" TO aఀఁంఃఄాిీుూృౄెేైొోౌ్ౕౖౢౣ౦౧౨౩౪౫౬౭౮-w102-౯.
           IF aఀఁంఃఄాిీుూృౄెేైొోౌ్ౕౖౢౣ౦౧౨౩౪౫౬౭౮-w102-౯ = "Y"
              DISPLAY "Telugu" END-IF.
           MOVE "Y" TO aަާިީުޫެޭޮޯ-w103-ް.
           IF aަާިީުޫެޭޮޯ-w103-ް = "Y"
              DISPLAY "Thaana" END-IF.
           MOVE "Y" TO aัำิีึืฺุู็่้๊๋์ํ๎๐๑๒๓๔๕๖๗๘-w104-๙.
           IF aัำิีึืฺุู็่้๊๋์ํ๎๐๑๒๓๔๕๖๗๘-w104-๙ = "Y"
              DISPLAY "Thai" END-IF.
           MOVE "Y" TO a༘༙༠༡༢༣༤༥༦༧༨༩༹༵༷༾༿ཱཱཱིིུུྲྀཷླྀཹེཻོཽཾཿ྄ཱྀྀྂྃ྆྇ྍྎྏྐྑྒྒྷྔྕྖ-w105-ྗ.
           MOVE "Y" TO aྙྚྛྜྜྷྞྟྠྡྡྷྣྤྥྦྦྷྨྩྪྫྫྷྭྮྯྰྱྲླྴྵྶྷྸྐྵྺྻྼ-w106-࿆.
           IF a༘༙༠༡༢༣༤༥༦༧༨༩༹༵༷༾༿ཱཱཱིིུུྲྀཷླྀཹེཻོཽཾཿ྄ཱྀྀྂྃ྆྇ྍྎྏྐྑྒྒྷྔྕྖ-w105-ྗ = "Y"
              AND aྙྚྛྜྜྷྞྟྠྡྡྷྣྤྥྦྦྷྨྩྪྫྫྷྭྮྯྰྱྲླྴྵྶྷྸྐྵྺྻྼ-w106-࿆ = "Y"
              DISPLAY "Tibetan" END-IF.
           MOVE "Y" TO a-w107-⵿.
           IF a-w107-⵿ = "Y"
              DISPLAY "Tifinagh" END-IF.
           MOVE "Y" TO a𑒰𑒱𑒲𑒳𑒴𑒵𑒶𑒷𑒸𑒻𑒻𑒼𑒽𑒾𑒿𑓀𑓁𑓃𑓂𑓐𑓑𑓒𑓓𑓔𑓕𑓖𑓗𑓘-w108-𑓙.
           IF a𑒰𑒱𑒲𑒳𑒴𑒵𑒶𑒷𑒸𑒻𑒻𑒼𑒽𑒾𑒿𑓀𑓁𑓃𑓂𑓐𑓑𑓒𑓓𑓔𑓕𑓖𑓗𑓘-w108-𑓙 = "Y"
              DISPLAY "Tirhuta" END-IF.
           MOVE "Y" TO a꘠꘡꘢꘣꘤꘥꘦꘧꘨-w109-꘩.
           IF a꘠꘡꘢꘣꘤꘥꘦꘧꘨-w109-꘩ = "Y"
              DISPLAY "Vai" END-IF.
           MOVE "Y" TO a𞋬𞋭𞋮𞋯𞋰𞋱𞋲𞋳𞋴𞋵𞋶𞋷𞋸-w110-𞋹.
           IF a𞋬𞋭𞋮𞋯𞋰𞋱𞋲𞋳𞋴𞋵𞋶𞋷𞋸-w110-𞋹 = "Y"
              DISPLAY "Wancho" END-IF.
           MOVE "Y" TO a𑣠𑣡𑣢𑣣𑣤𑣥𑣦𑣧𑣨-w111-𑣩.
           IF a𑣠𑣡𑣢𑣣𑣤𑣥𑣦𑣧𑣨-w111-𑣩 = "Y"
              DISPLAY "Warang_Citi" END-IF.
           MOVE "Y" TO a𐺫-w112-𐺬.
           IF a𐺫-w112-𐺬 = "Y"
              DISPLAY "Yezidi" END-IF.
           MOVE "Y" TO a𑨁𑨂𑨃𑨄𑨅𑨆𑨇𑨈𑨉𑨊𑨳𑨴𑨵𑨶𑨷𑨸𑨹𑨻𑨼𑨽𑨾-w113-𑩇.
           IF a𑨁𑨂𑨃𑨄𑨅𑨆𑨇𑨈𑨉𑨊𑨳𑨴𑨵𑨶𑨷𑨸𑨹𑨻𑨼𑨽𑨾-w113-𑩇 = "Y"
              DISPLAY "Zanabazar_Square" END-IF.
           STOP RUN.
