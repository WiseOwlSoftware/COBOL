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
      *>   list. The data-names of a row hold each of its characters after a letter.
      *> Fails if a character is refused where it stands, as an inner or the last character of a word: a row
      *>   has data-names of its own, so the program is refused at the lines of that row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B3ITEM2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 a𞥊𞥄𞥅𞥆𞥇𞥈𞥉𞥐𞥑𞥒𞥓𞥔𞥕𞥖𞥗𞥘-w1-𞥙 PIC X VALUE "N".
       01 a𑜝𑜞𑜟𑜠𑜡𑜢𑜣𑜤𑜥𑜦𑜧𑜨𑜩𑜪𑜫𑜰𑜱𑜲𑜳𑜴𑜵𑜶𑜷𑜸-w2-𑜹 PIC X VALUE "N".
       01 aؘؙؚٖٜٟؐؑؒؓؔؕؖؗٗ٘ٙٚٛٝٞ٠١٢٣٤٥٦٧٨٩ۣ۪ۭۖۗۘۙۚۛۜ۟۠ۡۢۤۧۨ۫۬۰۱۲۳۴۵-w3-۶ PIC X VALUE "N".
       01 a۷۸۹ࣰࣱࣲ࣓ࣣࣦࣩ࣭࣮࣯ࣶࣹࣺࣔࣕࣖࣗࣘࣙࣚࣛࣜࣝࣞࣟ࣠࣡ࣤࣥࣧࣨ࣪࣫࣬ࣳࣴࣵࣷࣸࣻࣼࣽࣾ-w4-ࣿ PIC X VALUE "N".
       01 aᬀᬁᬂᬃᬄ᬴ᬵᬶᬷᬸᬹᬺᬻᬼᬽᬾᬿᭀᭁᭂᭃ᭄᭐᭑᭒᭓᭔᭕᭖᭗᭘᭙᭬᭫᭭᭮᭯᭰᭱᭲-w5-᭳ PIC X VALUE "N".
       01 a꛰-w6-꛱ PIC X VALUE "N".
       01 a𖫰𖫱𖫲𖫳-w7-𖫴 PIC X VALUE "N".
       01 a᯦ᯧᯨᯩᯪᯫᯬᯭᯮᯯᯰᯱ᯲-w8-᯳ PIC X VALUE "N".
       01 aঁংঃ়ািীুূৃৄেৈোৌ্ৗৢৣ০১২৩৪৫৬৭৮৯-w9-৾ PIC X VALUE "N".
       01 a𑰯𑰰𑰱𑰲𑰳𑰴𑰵𑰶𑰸𑰹𑰺𑰻𑰼𑰽𑰾𑰿𑱐𑱑𑱒𑱓𑱔𑱕𑱖𑱗𑱘-w10-𑱙 PIC X VALUE "N".
       01 a𑀀𑀁𑀂𑀸𑀹𑀺𑀻𑀼𑀽𑀾𑀿𑁀𑁁𑁂𑁃𑁄𑁅𑁆𑁦𑁧𑁨𑁩𑁪𑁫𑁬𑁭𑁮-w11-𑁯 PIC X VALUE "N".
       01 a-w12-𑁿 PIC X VALUE "N".
       01 aᨘᨗᨙᨚ-w13-ᨛ PIC X VALUE "N".
       01 aᝒ-w14-ᝓ PIC X VALUE "N".
       01 a𑄀𑄁𑄂𑄧𑄨𑄩𑄪𑄫𑄬𑄭𑄮𑄯𑄰𑄱𑄲𑄳𑄴𑄶𑄷𑄸𑄹𑄺𑄻𑄼𑄽𑄾𑄿-w15-𑅅 PIC X VALUE "N".
       01 a-w16-𑅆 PIC X VALUE "N".
       01 aꨩꨪꨫꨬꨭꨮꨯꨰꨱꨲꨳꨴꨵꨶꩃꩌꩍ꩐꩑꩒꩓꩔꩕꩖꩗꩘-w17-꩙ PIC X VALUE "N".
       01 a··᳡᳷‿⁀⁔︳︴﹍﹎﹏０１２３４５６７８９＿ﾞﾟ𝅥𝅦𝅮𝅯𝅰𝅱𝅲𝅭𝟎𝟏𝟐𝟑𝟒𝟓𝟔-w18-𝟕 PIC X VALUE "N".
       01 a𝟖𝟗𝟘𝟙𝟚𝟛𝟜𝟝𝟞𝟟𝟠𝟡𝟢𝟣𝟤𝟥𝟦𝟧𝟨𝟩𝟪𝟫𝟬𝟭𝟮𝟯𝟰-w19-𝟱 PIC X VALUE "N".
       01 a𝟲𝟳𝟴𝟵𝟶𝟷𝟸𝟹𝟺𝟻𝟼𝟽𝟾𝟿🯰🯱🯲🯳🯴🯵🯶🯷🯸-w20-🯹 PIC X VALUE "N".
       01 a⳯⳰-w21-⳱ PIC X VALUE "N".
       01 a҃҄҇ⷠⷡⷢⷣⷤⷥⷦⷧⷨⷩⷪⷫⷬⷭⷮⷯⷰⷱⷲⷳⷴⷵⷶⷷⷸⷹⷺⷻⷼⷽⷾⷿ꙯ꙴꙵꙶꙷꙸꙹꙺꙻ꙼꙽ꚞꚟ︮-w22-︯ PIC X VALUE "N".
       01 aऀँंःऺऻ़ािीुूृॄॅॆेैॉॊोौ्ॎॏॕॖॗॢॣ०१२३४५६७८९꣠꣡꣢꣣꣤꣥꣦꣧꣨꣩꣪꣫꣬꣭꣮-w23-꣯ PIC X VALUE "N".
       01 a꣰꣱-w24-ꣿ PIC X VALUE "N".
       01 a𑤰𑤱𑤲𑤳𑤴𑤵𑤷𑤸𑤻𑤼𑤽𑤾𑥀𑥂𑥃𑥐𑥑𑥒𑥓𑥔𑥕𑥖𑥗𑥘-w25-𑥙 PIC X VALUE "N".
       01 a𑠬𑠭𑠮𑠯𑠰𑠱𑠲𑠳𑠴𑠵𑠶𑠷𑠸𑠹-w26-𑠺 PIC X VALUE "N".
       01 a𛲝-w27-𛲞 PIC X VALUE "N".
       01 a፝፞፟፩፪፫፬፭፮፯፰-w28-፱ PIC X VALUE "N".
       01 a𞀀𞀁𞀂𞀃𞀄𞀅𞀆𞀈𞀉𞀊𞀋𞀌𞀍𞀎𞀏𞀐𞀑𞀒𞀓𞀔𞀕𞀖𞀗𞀘𞀛𞀜𞀝-w29-𞀞 PIC X VALUE "N".
       01 a𞀟𞀠𞀡𞀣𞀤𞀦𞀧𞀨𞀩-w30-𞀪 PIC X VALUE "N".
       01 a𑌀𑌁𑌂𑌃𑌼𑌾𑌿𑍀𑍁𑍂𑍃𑍄𑍇𑍈𑍋𑍌𑍍𑍗𑍢𑍣𑍦𑍧𑍨𑍩𑍪𑍫𑍬-w31-𑍰 PIC X VALUE "N".
       01 a𑍱𑍲𑍳-w32-𑍴 PIC X VALUE "N".
       01 a𝉂𝉃-w33-𝉄 PIC X VALUE "N".
       01 aઁંઃ઼ાિીુૂૃૄૅેૈૉોૌ્ૢૣ૦૧૨૩૪૫૬૭૮૯ૺૻૼ૽૾-w34-૿ PIC X VALUE "N".
       01 a𑶊𑶋𑶌𑶍𑶎𑶐𑶑𑶓𑶔𑶕𑶖𑶗𑶠𑶡𑶢𑶣𑶤𑶥𑶦𑶧𑶨-w35-𑶩 PIC X VALUE "N".
       01 aਁਂਃ਼ਾਿੀੁੂੇੈੋੌ੍ੑ੦੧੨੩੪੫੬੭੮੯ੰੱ-w36-ੵ PIC X VALUE "N".
       01 a𖿰-w37-𖿱 PIC X VALUE "N".
       01 a〮-w38-〯 PIC X VALUE "N".
       01 a𐴤𐴥𐴦𐴧𐴰𐴱𐴲𐴳𐴴𐴵𐴶𐴷𐴸-w39-𐴹 PIC X VALUE "N".
       01 aᜲᜳ-w40-᜴ PIC X VALUE "N".
       01 aְֱֲֳִֵֶַָׇֹֺֻּֽֿׁׂ֑֖֛֢֣֤֥֦֧֪ׅ֚֭֮֒֓֔֕֗֘֙֜֝֞֟֠֡֨֩֫֬֯ׄ-w41-ﬞ PIC X VALUE "N".
       01 à̴̵̶̡̢̧̨̛̖̗̘̙̜̝̞̟̠̣̤̥̦̩̪̫̬̭̮̯̰̱̲̳́̂̃̄̅̆̇̈̉̊̋̌̍̎̏̐̑̒̓̔̕̚-w42-̷ PIC X VALUE "N".
       01 a̸̹̺̻̼͇͈͉͍͎̽̾̿̀́͂̓̈́͆͊͋͌ͅ͏͓͔͕͖͙͚͐͑͒͗͛ͣͤͥͦͧͨͩͪͫͬͭͮ͘͜͟͢͝͞͠͡-w43-ͯ PIC X VALUE "N".
       01 a᳔᳢᳣᳤᳥᳦ًٌٍَُِّْٰٕ॒᪵᪶᪷᪸᪹᪺᪽ᪿᫀ᳕᳖᳗᳘᳙᳜᳝᳞᳟҅҆ٓٔ॑॓॔᪰᪱᪲᪳᪴᪻᪼᳐᳑᳒᳚᳛᳠-w44-᳧ PIC X VALUE "N".
       01 a᳨᷐᷎᳭᷂᷊᷏᳴᳸᳹᷀᷁᷃᷄᷅᷆᷇᷈᷉᷋᷌᷑᷒ᷓᷔᷕᷖᷗᷘᷙᷚᷛᷜᷝᷞᷟᷠᷡᷢᷣᷤᷥᷦᷧᷨᷩᷪᷫᷬᷭᷮᷯᷰᷱ᷍-w45-ᷲ PIC X VALUE "N".
       01 a⃒⃓⃘⃙⃚⃥⃦⃪⃫゙゚〪᷹᷽᷿⃨⃬⃭⃮⃯〭᷷᷸〫ᷳᷴ᷵᷻᷾⃐⃑⃔⃕⃖⃗⃛⃜⃡⃧⃩⃰᷶〬᷼︀︁︂︃︄︅︆︇︈︉︊-w46-︋ PIC X VALUE "N".
       01 a︌︍︎️𝅧𝅨𝅩𑌻︧︨︩︪︫︬︭𐇽𐋠𝅻𝅼𝅽𝅾𝅿𝆀𝆁𝆂︠︡︢︣︤︥︦𝆅𝆆𝆇𝆈-w47-𝆉 PIC X VALUE "N".
       01 a𝆊𝆋𝆪𝆫𝆬𝆭󠄀󠄁󠄂󠄃󠄄󠄅󠄆󠄇󠄈󠄉󠄊󠄋󠄌󠄍󠄎󠄏󠄐󠄑󠄒󠄓󠄔-w48-󠄕 PIC X VALUE "N".
       01 a󠄖󠄗󠄘󠄙󠄚󠄛󠄜󠄝󠄞󠄟󠄠󠄡󠄢󠄣󠄤󠄥󠄦󠄧󠄨󠄩󠄪󠄫󠄬󠄭󠄮󠄯󠄰-w49-󠄱 PIC X VALUE "N".
       01 a󠄲󠄳󠄴󠄵󠄶󠄷󠄸󠄹󠄺󠄻󠄼󠄽󠄾󠄿󠅀󠅁󠅂󠅃󠅄󠅅󠅆󠅇󠅈󠅉󠅊󠅋󠅌-w50-󠅍 PIC X VALUE "N".
       01 a󠅎󠅏󠅐󠅑󠅒󠅓󠅔󠅕󠅖󠅗󠅘󠅙󠅚󠅛󠅜󠅝󠅞󠅟󠅠󠅡󠅢󠅣󠅤󠅥󠅦󠅧󠅨-w51-󠅩 PIC X VALUE "N".
       01 a󠅪󠅫󠅬󠅭󠅮󠅯󠅰󠅱󠅲󠅳󠅴󠅵󠅶󠅷󠅸󠅹󠅺󠅻󠅼󠅽󠅾󠅿󠆀󠆁󠆂󠆃󠆄-w52-󠆅 PIC X VALUE "N".
       01 a󠆆󠆇󠆈󠆉󠆊󠆋󠆌󠆍󠆎󠆏󠆐󠆑󠆒󠆓󠆔󠆕󠆖󠆗󠆘󠆙󠆚󠆛󠆜󠆝󠆞󠆟󠆠-w53-󠆡 PIC X VALUE "N".
       01 a󠆢󠆣󠆤󠆥󠆦󠆧󠆨󠆩󠆪󠆫󠆬󠆭󠆮󠆯󠆰󠆱󠆲󠆳󠆴󠆵󠆶󠆷󠆸󠆹󠆺󠆻󠆼-w54-󠆽 PIC X VALUE "N".
       01 a󠆾󠆿󠇀󠇁󠇂󠇃󠇄󠇅󠇆󠇇󠇈󠇉󠇊󠇋󠇌󠇍󠇎󠇏󠇐󠇑󠇒󠇓󠇔󠇕󠇖󠇗󠇘-w55-󠇙 PIC X VALUE "N".
       01 a󠇚󠇛󠇜󠇝󠇞󠇟󠇠󠇡󠇢󠇣󠇤󠇥󠇦󠇧󠇨󠇩󠇪󠇫󠇬󠇭󠇮-w56-󠇯 PIC X VALUE "N".
       01 aꦀꦁꦂꦃ꦳ꦴꦵꦶꦷꦸꦹꦺꦻꦼꦽꦾꦿ꧀꧐꧑꧒꧓꧔꧕꧖꧗꧘-w57-꧙ PIC X VALUE "N".
       01 a𑂀𑂁𑂂𑂰𑂱𑂲𑂳𑂴𑂵𑂶𑂷𑂸𑂹-w58-𑂺 PIC X VALUE "N".
       01 aಁಂಃ಼ಾಿೀುೂೃೄೆೇೈೊೋೌ್ೕೖೢೣ೦೧೨೩೪೫೬೭೮-w59-೯ PIC X VALUE "N".
       01 a꤀꤁꤂꤃꤄꤅꤆꤇꤈꤉ꤦꤧꤨꤩꤪ꤫꤬-w60-꤭ PIC X VALUE "N".
       01 a𐨁𐨂𐨃𐨅𐨆𐨌𐨍𐨎𐨹𐨺𐨏𐨸-w61-𐨿 PIC X VALUE "N".
       01 a-w62-𖿤 PIC X VALUE "N".
       01 a឴឵ាិីឹឺុូួើឿៀេែៃោៅំះៈ៉៊់៌៍៎៏័៑្៓៝០១២៣៤៥៦៧៨-w63-៩ PIC X VALUE "N".
       01 a𑈬𑈭𑈮𑈯𑈰𑈱𑈲𑈳𑈴𑈶𑈵𑈷-w64-𑈾 PIC X VALUE "N".
       01 a𑋟𑋠𑋡𑋢𑋣𑋤𑋥𑋦𑋧𑋨𑋩𑋪𑋰𑋱𑋲𑋳𑋴𑋵𑋶𑋷𑋸-w65-𑋹 PIC X VALUE "N".
       01 aັຳິີຶື຺ຸູົຼ່້໊໋໌ໍ໐໑໒໓໔໕໖໗໘-w66-໙ PIC X VALUE "N".
       01 aᰤᰥᰦᰧᰨᰩᰪᰫᰬᰭᰮᰯᰰᰱᰲᰳᰴᰵᰶ᰷᱀᱁᱂᱃᱄᱅᱆᱇᱈-w67-᱉ PIC X VALUE "N".
       01 aᤠᤡᤢᤣᤤᤥᤦᤧᤨᤩᤪᤫᤰᤱᤲᤳᤴᤵᤶᤷᤸ᤻᤹᤺᥆᥇᥈᥉᥊᥋᥌᥍᥎-w68-᥏ PIC X VALUE "N".
       01 a-w69-𑅳 PIC X VALUE "N".
       01 a𑻳𑻴𑻵-w70-𑻶 PIC X VALUE "N".
       01 aഀഁംഃ഻഼ാിീുൂൃൄെേൈൊോൌ്ൗൢൣ൦൧൨൩൪൫൬൭൮-w71-൯ PIC X VALUE "N".
       01 a࡙࡚-w72-࡛ PIC X VALUE "N".
       01 a𐫥-w73-𐫦 PIC X VALUE "N".
       01 a𑲒𑲓𑲔𑲕𑲖𑲗𑲘𑲙𑲚𑲛𑲜𑲝𑲞𑲟𑲠𑲡𑲢𑲣𑲤𑲥𑲦𑲧𑲩𑲪𑲫𑲬𑲭-w74-𑲮 PIC X VALUE "N".
       01 a𑲯𑲰𑲱𑲲𑲳𑲴𑲵-w75-𑲶 PIC X VALUE "N".
       01 a𑴱𑴲𑴳𑴴𑴵𑴶𑴺𑴼𑴽𑴿𑵀𑵁𑵂𑵃𑵄𑵅𑵇𑵐𑵑𑵒𑵓𑵔𑵕𑵖𑵗𑵘-w76-𑵙 PIC X VALUE "N".
       01 aꫫꫬꫭꫮꫯꫵ꫶ꯣꯤꯥꯦꯧꯨꯩꯪ꯬꯭꯰꯱꯲꯳꯴꯵꯶꯷꯸-w77-꯹ PIC X VALUE "N".
       01 a𞣐𞣑𞣒𞣓𞣔𞣕-w78-𞣖 PIC X VALUE "N".
       01 a𖽏𖽑𖽒𖽓𖽔𖽕𖽖𖽗𖽘𖽙𖽚𖽛𖽜𖽝𖽞𖽟𖽠𖽡𖽢𖽣𖽤𖽥𖽦𖽧𖽨𖽩𖽪-w79-𖽫 PIC X VALUE "N".
       01 a𖽬𖽭𖽮𖽯𖽰𖽱𖽲𖽳𖽴𖽵𖽶𖽷𖽸𖽹𖽺𖽻𖽼𖽽𖽾𖽿𖾀𖾁𖾂𖾃𖾄𖾅𖾆-w80-𖾇 PIC X VALUE "N".
       01 a𖾏𖾐𖾑-w81-𖾒 PIC X VALUE "N".
       01 a𑘰𑘱𑘲𑘳𑘴𑘵𑘶𑘷𑘸𑘹𑘺𑘻𑘼𑘽𑘾𑘿𑙀𑙐𑙑𑙒𑙓𑙔𑙕𑙖𑙗𑙘-w82-𑙙 PIC X VALUE "N".
       01 a᠋᠌᠍᠐᠑᠒᠓᠔᠕᠖᠗᠘᠙-w83-ᢩ PIC X VALUE "N".
       01 a𖩠𖩡𖩢𖩣𖩤𖩥𖩦𖩧𖩨-w84-𖩩 PIC X VALUE "N".
       01 aါာိီုူေဲဳဴဵံ့း္်ျြွှ၀၁၂၃၄၅၆၇၈၉ၖၗၘၙၞၟၠၢၣၤၧၨၩၪၫၬၭၱၲၳၴႂႃႄႅ-w85-ႆ PIC X VALUE "N".
       01 aႇႈႉႊႋႌႍႏ႐႑႒႓႔႕႖႗႘႙ႚႛႜႝꧥ꧰꧱꧲꧳꧴꧵꧶꧷꧸꧹ꩻꩼ-w86-ꩽ PIC X VALUE "N".
       01 a𑧑𑧒𑧓𑧔𑧕𑧖𑧗𑧚𑧛𑧜𑧝𑧞𑧟𑧠-w87-𑧤 PIC X VALUE "N".
       01 a᧐᧑᧒᧓᧔᧕᧖᧗᧘᧙-w88-᧚ PIC X VALUE "N".
       01 a𑐵𑐶𑐷𑐸𑐹𑐺𑐻𑐼𑐽𑐾𑐿𑑀𑑁𑑂𑑃𑑄𑑅𑑆𑑐𑑑𑑒𑑓𑑔𑑕𑑖𑑗𑑘-w89-𑑙 PIC X VALUE "N".
       01 a-w90-𑑞 PIC X VALUE "N".
       01 a߀߁߂߃߄߅߆߇߈߉߲߫߬߭߮߯߰߱߳-w91-߽ PIC X VALUE "N".
       01 a𞄰𞄱𞄲𞄳𞄴𞄵𞄶𞅀𞅁𞅂𞅃𞅄𞅅𞅆𞅇𞅈-w92-𞅉 PIC X VALUE "N".
       01 a᱐᱑᱒᱓᱔᱕᱖᱗᱘-w93-᱙ PIC X VALUE "N".
       01 a𐍶𐍷𐍸𐍹-w94-𐍺 PIC X VALUE "N".
       01 aଁଂଃ଼ାିୀୁୂୃୄେୈୋୌ୍୕ୖୗୢୣ୦୧୨୩୪୫୬୭୮-w95-୯ PIC X VALUE "N".
       01 a𐒠𐒡𐒢𐒣𐒤𐒥𐒦𐒧𐒨-w96-𐒩 PIC X VALUE "N".
       01 a𖬰𖬱𖬲𖬳𖬴𖬵𖬶𖭐𖭑𖭒𖭓𖭔𖭕𖭖𖭗𖭘-w97-𖭙 PIC X VALUE "N".
       01 aꥇꥈꥉꥊꥋꥌꥍꥎꥏꥐꥑꥒ-w98-꥓ PIC X VALUE "N".
       01 aࠖࠗ࠘࠙ࠛࠜࠝࠞࠟࠠࠡࠢࠣࠥࠦࠧࠩࠪࠫࠬ-w99-࠭ PIC X VALUE "N".
       01 aꢀꢁꢴꢵꢶꢷꢸꢹꢺꢻꢼꢽꢾꢿꣀꣁꣂꣃ꣄ꣅ꣐꣑꣒꣓꣔꣕꣖꣗꣘-w100-꣙ PIC X VALUE "N".
       01 a𑆀𑆁𑆂𑆳𑆴𑆵𑆶𑆷𑆸𑆹𑆺𑆻𑆼𑆽𑆾𑆿𑇀𑇉𑇊𑇋𑇌𑇎𑇏𑇐𑇑𑇒𑇓-w101-𑇔 PIC X VALUE "N".
       01 a𑇕𑇖𑇗𑇘-w102-𑇙 PIC X VALUE "N".
       01 a𑖯𑖰𑖱𑖲𑖳𑖴𑖵𑖸𑖹𑖺𑖻𑖼𑖽𑖾𑗀𑖿𑗜-w103-𑗝 PIC X VALUE "N".
       01 a𝨀𝨁𝨂𝨃𝨄𝨅𝨆𝨇𝨈𝨉𝨊𝨋𝨌𝨍𝨎𝨏𝨐𝨑𝨒𝨓𝨔𝨕𝨖𝨗𝨘𝨙𝨚-w104-𝨛 PIC X VALUE "N".
       01 a𝨜𝨝𝨞𝨟𝨠𝨡𝨢𝨣𝨤𝨥𝨦𝨧𝨨𝨩𝨪𝨫𝨬𝨭𝨮𝨯𝨰𝨱𝨲𝨳𝨴𝨵𝨶-w105-𝨻 PIC X VALUE "N".
       01 a𝨼𝨽𝨾𝨿𝩀𝩁𝩂𝩃𝩄𝩅𝩆𝩇𝩈𝩉𝩊𝩋𝩌𝩍𝩎𝩏𝩐𝩑𝩒𝩓𝩔𝩕𝩖-w106-𝩗 PIC X VALUE "N".
       01 a𝩘𝩙𝩚𝩛𝩜𝩝𝩞𝩟𝩠𝩡𝩢𝩣𝩤𝩥𝩦𝩧𝩨𝩩𝩪𝩫𝩬𝩵𝪄𝪛𝪜𝪝𝪞-w107-𝪟 PIC X VALUE "N".
       01 a𝪡𝪢𝪣𝪤𝪥𝪦𝪧𝪨𝪩𝪪𝪫𝪬𝪭𝪮-w108-𝪯 PIC X VALUE "N".
       01 aඁංඃ්ාැෑිීුූෘෙේෛොෝෞෟ෦෧෨෩෪෫෬෭෮෯ෲ-w109-ෳ PIC X VALUE "N".
       01 a𐽆𐽇𐽋𐽍𐽎𐽏𐽈𐽉𐽊𐽌-w110-𐽐 PIC X VALUE "N".
       01 a𑃰𑃱𑃲𑃳𑃴𑃵𑃶𑃷𑃸-w111-𑃹 PIC X VALUE "N".
       01 a𑩑𑩒𑩓𑩔𑩕𑩖𑩗𑩘𑩙𑩚𑩛𑪊𑪋𑪌𑪍𑪎𑪏𑪐𑪑𑪒𑪓𑪔𑪕𑪖𑪗𑪘-w112-𑪙 PIC X VALUE "N".
       01 aᮀᮁᮂᮡᮢᮣᮤᮥᮦᮧᮨᮩ᮪᮫ᮬᮭ᮰᮱᮲᮳᮴᮵᮶᮷᮸-w113-᮹ PIC X VALUE "N".
       01 aꠂ꠆ꠋꠣꠤꠥꠦꠧ-w114-꠬ PIC X VALUE "N".
       01 aܑܱܴܷܸܹܻܼܾ݂݄݆݈ܰܲܳܵܶܺܽܿ݀݁݃݅݇݉-w115-݊ PIC X VALUE "N".
       01 aᜒᜓ-w116-᜔ PIC X VALUE "N".
       01 aᝲ-w117-ᝳ PIC X VALUE "N".
       01 aᩕᩖᩗᩘᩙᩚᩛᩜᩝᩞ᩠ᩡᩢᩣᩤᩥᩦᩧᩨᩩᩪᩫᩬᩭᩮᩯᩰᩱᩲᩳᩴ᩿᩵᩶᩷᩸᩹᩺᩻᩼᪀᪁᪂᪃᪄᪅᪆᪇᪈᪉᪐᪑᪒᪓-w118-᪔ PIC X VALUE "N".
       01 a᪕᪖᪗᪘-w119-᪙ PIC X VALUE "N".
       01 aꪴꪰꪲꪳꪷꪸꪾ꪿-w120-꫁ PIC X VALUE "N".
       01 a𑚫𑚬𑚭𑚮𑚯𑚰𑚱𑚲𑚳𑚴𑚵𑚷𑚶𑛀𑛁𑛂𑛃𑛄𑛅𑛆𑛇𑛈-w121-𑛉 PIC X VALUE "N".
       01 aஂாிீுூெேைொோௌ்ௗ௦௧௨௩௪௫௬௭௮-w122-௯ PIC X VALUE "N".
       01 aఀఁంఃఄాిీుూృౄెేైొోౌ్ౕౖౢౣ౦౧౨౩౪౫౬౭౮-w123-౯ PIC X VALUE "N".
       01 aަާިީުޫެޭޮޯ-w124-ް PIC X VALUE "N".
       01 aัำิีึืฺุู็่้๊๋์ํ๎๐๑๒๓๔๕๖๗๘-w125-๙ PIC X VALUE "N".
       01 a༘༙༠༡༢༣༤༥༦༧༨༩༹༵༷༾༿ཱཱཱིིུུྲྀཷླྀཹེཻོཽཾཿ྄ཱྀྀྂྃ྆྇ྍྎྏྐྑྒྒྷྔྕྖྗྙྚྛྜ-w126-ྜྷ PIC X VALUE "N".
       01 aྞྟྠྡྡྷྣྤྥྦྦྷྨྩྪྫྫྷྭྮྯྰྱྲླྴྵྶྷྸྐྵྺྻྼ-w127-࿆ PIC X VALUE "N".
       01 a-w128-⵿ PIC X VALUE "N".
       01 a𑒰𑒱𑒲𑒳𑒴𑒵𑒶𑒷𑒸𑒻𑒻𑒼𑒽𑒾𑒿𑓀𑓁𑓃𑓂𑓐𑓑𑓒𑓓𑓔𑓕𑓖-w129-𑓗 PIC X VALUE "N".
       01 a𑓘-w130-𑓙 PIC X VALUE "N".
       01 a꘠꘡꘢꘣꘤꘥꘦꘧꘨-w131-꘩ PIC X VALUE "N".
       01 a𞋬𞋭𞋮𞋯𞋰𞋱𞋲𞋳𞋴𞋵𞋶𞋷𞋸-w132-𞋹 PIC X VALUE "N".
       01 a𑣠𑣡𑣢𑣣𑣤𑣥𑣦𑣧𑣨-w133-𑣩 PIC X VALUE "N".
       01 a𐺫-w134-𐺬 PIC X VALUE "N".
       01 a𑨁𑨂𑨃𑨄𑨅𑨆𑨇𑨈𑨉𑨊𑨳𑨴𑨵𑨶𑨷𑨸𑨹𑨻𑨼𑨽𑨾-w135-𑩇 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE "Y" TO a𞥊𞥄𞥅𞥆𞥇𞥈𞥉𞥐𞥑𞥒𞥓𞥔𞥕𞥖𞥗𞥘-w1-𞥙.
           IF a𞥊𞥄𞥅𞥆𞥇𞥈𞥉𞥐𞥑𞥒𞥓𞥔𞥕𞥖𞥗𞥘-w1-𞥙 = "Y"
              DISPLAY "Adlam" END-IF.
           MOVE "Y" TO a𑜝𑜞𑜟𑜠𑜡𑜢𑜣𑜤𑜥𑜦𑜧𑜨𑜩𑜪𑜫𑜰𑜱𑜲𑜳𑜴𑜵𑜶𑜷𑜸-w2-𑜹.
           IF a𑜝𑜞𑜟𑜠𑜡𑜢𑜣𑜤𑜥𑜦𑜧𑜨𑜩𑜪𑜫𑜰𑜱𑜲𑜳𑜴𑜵𑜶𑜷𑜸-w2-𑜹 = "Y"
              DISPLAY "Ahom" END-IF.
           MOVE "Y" TO aؘؙؚٖٜٟؐؑؒؓؔؕؖؗٗ٘ٙٚٛٝٞ٠١٢٣٤٥٦٧٨٩ۣ۪ۭۖۗۘۙۚۛۜ۟۠ۡۢۤۧۨ۫۬۰۱۲۳۴۵-w3-۶.
           MOVE "Y" TO a۷۸۹ࣰࣱࣲ࣓ࣣࣦࣩ࣭࣮࣯ࣶࣹࣺࣔࣕࣖࣗࣘࣙࣚࣛࣜࣝࣞࣟ࣠࣡ࣤࣥࣧࣨ࣪࣫࣬ࣳࣴࣵࣷࣸࣻࣼࣽࣾ-w4-ࣿ.
           IF aؘؙؚٖٜٟؐؑؒؓؔؕؖؗٗ٘ٙٚٛٝٞ٠١٢٣٤٥٦٧٨٩ۣ۪ۭۖۗۘۙۚۛۜ۟۠ۡۢۤۧۨ۫۬۰۱۲۳۴۵-w3-۶ = "Y"
              AND a۷۸۹ࣰࣱࣲ࣓ࣣࣦࣩ࣭࣮࣯ࣶࣹࣺࣔࣕࣖࣗࣘࣙࣚࣛࣜࣝࣞࣟ࣠࣡ࣤࣥࣧࣨ࣪࣫࣬ࣳࣴࣵࣷࣸࣻࣼࣽࣾ-w4-ࣿ = "Y"
              DISPLAY "Arabic" END-IF.
           MOVE "Y" TO aᬀᬁᬂᬃᬄ᬴ᬵᬶᬷᬸᬹᬺᬻᬼᬽᬾᬿᭀᭁᭂᭃ᭄᭐᭑᭒᭓᭔᭕᭖᭗᭘᭙᭬᭫᭭᭮᭯᭰᭱᭲-w5-᭳.
           IF aᬀᬁᬂᬃᬄ᬴ᬵᬶᬷᬸᬹᬺᬻᬼᬽᬾᬿᭀᭁᭂᭃ᭄᭐᭑᭒᭓᭔᭕᭖᭗᭘᭙᭬᭫᭭᭮᭯᭰᭱᭲-w5-᭳ = "Y"
              DISPLAY "Balinese" END-IF.
           MOVE "Y" TO a꛰-w6-꛱.
           IF a꛰-w6-꛱ = "Y"
              DISPLAY "Bamum" END-IF.
           MOVE "Y" TO a𖫰𖫱𖫲𖫳-w7-𖫴.
           IF a𖫰𖫱𖫲𖫳-w7-𖫴 = "Y"
              DISPLAY "Bassa_Vah" END-IF.
           MOVE "Y" TO a᯦ᯧᯨᯩᯪᯫᯬᯭᯮᯯᯰᯱ᯲-w8-᯳.
           IF a᯦ᯧᯨᯩᯪᯫᯬᯭᯮᯯᯰᯱ᯲-w8-᯳ = "Y"
              DISPLAY "Batak" END-IF.
           MOVE "Y" TO aঁংঃ়ািীুূৃৄেৈোৌ্ৗৢৣ০১২৩৪৫৬৭৮৯-w9-৾.
           IF aঁংঃ়ািীুূৃৄেৈোৌ্ৗৢৣ০১২৩৪৫৬৭৮৯-w9-৾ = "Y"
              DISPLAY "Bengali" END-IF.
           MOVE "Y" TO a𑰯𑰰𑰱𑰲𑰳𑰴𑰵𑰶𑰸𑰹𑰺𑰻𑰼𑰽𑰾𑰿𑱐𑱑𑱒𑱓𑱔𑱕𑱖𑱗𑱘-w10-𑱙.
           IF a𑰯𑰰𑰱𑰲𑰳𑰴𑰵𑰶𑰸𑰹𑰺𑰻𑰼𑰽𑰾𑰿𑱐𑱑𑱒𑱓𑱔𑱕𑱖𑱗𑱘-w10-𑱙 = "Y"
              DISPLAY "Bhaiksuki" END-IF.
           MOVE "Y" TO a𑀀𑀁𑀂𑀸𑀹𑀺𑀻𑀼𑀽𑀾𑀿𑁀𑁁𑁂𑁃𑁄𑁅𑁆𑁦𑁧𑁨𑁩𑁪𑁫𑁬𑁭𑁮-w11-𑁯.
           MOVE "Y" TO a-w12-𑁿.
           IF a𑀀𑀁𑀂𑀸𑀹𑀺𑀻𑀼𑀽𑀾𑀿𑁀𑁁𑁂𑁃𑁄𑁅𑁆𑁦𑁧𑁨𑁩𑁪𑁫𑁬𑁭𑁮-w11-𑁯 = "Y"
              AND a-w12-𑁿 = "Y"
              DISPLAY "Brahmi" END-IF.
           MOVE "Y" TO aᨘᨗᨙᨚ-w13-ᨛ.
           IF aᨘᨗᨙᨚ-w13-ᨛ = "Y"
              DISPLAY "Buginese" END-IF.
           MOVE "Y" TO aᝒ-w14-ᝓ.
           IF aᝒ-w14-ᝓ = "Y"
              DISPLAY "Buhid" END-IF.
           MOVE "Y" TO a𑄀𑄁𑄂𑄧𑄨𑄩𑄪𑄫𑄬𑄭𑄮𑄯𑄰𑄱𑄲𑄳𑄴𑄶𑄷𑄸𑄹𑄺𑄻𑄼𑄽𑄾𑄿-w15-𑅅.
           MOVE "Y" TO a-w16-𑅆.
           IF a𑄀𑄁𑄂𑄧𑄨𑄩𑄪𑄫𑄬𑄭𑄮𑄯𑄰𑄱𑄲𑄳𑄴𑄶𑄷𑄸𑄹𑄺𑄻𑄼𑄽𑄾𑄿-w15-𑅅 = "Y"
              AND a-w16-𑅆 = "Y"
              DISPLAY "Chakma" END-IF.
           MOVE "Y" TO aꨩꨪꨫꨬꨭꨮꨯꨰꨱꨲꨳꨴꨵꨶꩃꩌꩍ꩐꩑꩒꩓꩔꩕꩖꩗꩘-w17-꩙.
           IF aꨩꨪꨫꨬꨭꨮꨯꨰꨱꨲꨳꨴꨵꨶꩃꩌꩍ꩐꩑꩒꩓꩔꩕꩖꩗꩘-w17-꩙ = "Y"
              DISPLAY "Cham" END-IF.
           MOVE "Y" TO a··᳡᳷‿⁀⁔︳︴﹍﹎﹏０１２３４５６７８９＿ﾞﾟ𝅥𝅦𝅮𝅯𝅰𝅱𝅲𝅭𝟎𝟏𝟐𝟑𝟒𝟓𝟔-w18-𝟕.
           MOVE "Y" TO a𝟖𝟗𝟘𝟙𝟚𝟛𝟜𝟝𝟞𝟟𝟠𝟡𝟢𝟣𝟤𝟥𝟦𝟧𝟨𝟩𝟪𝟫𝟬𝟭𝟮𝟯𝟰-w19-𝟱.
           MOVE "Y" TO a𝟲𝟳𝟴𝟵𝟶𝟷𝟸𝟹𝟺𝟻𝟼𝟽𝟾𝟿🯰🯱🯲🯳🯴🯵🯶🯷🯸-w20-🯹.
           IF a··᳡᳷‿⁀⁔︳︴﹍﹎﹏０１２３４５６７８９＿ﾞﾟ𝅥𝅦𝅮𝅯𝅰𝅱𝅲𝅭𝟎𝟏𝟐𝟑𝟒𝟓𝟔-w18-𝟕 = "Y"
              AND a𝟖𝟗𝟘𝟙𝟚𝟛𝟜𝟝𝟞𝟟𝟠𝟡𝟢𝟣𝟤𝟥𝟦𝟧𝟨𝟩𝟪𝟫𝟬𝟭𝟮𝟯𝟰-w19-𝟱 = "Y"
              AND a𝟲𝟳𝟴𝟵𝟶𝟷𝟸𝟹𝟺𝟻𝟼𝟽𝟾𝟿🯰🯱🯲🯳🯴🯵🯶🯷🯸-w20-🯹 = "Y"
              DISPLAY "Common" END-IF.
           MOVE "Y" TO a⳯⳰-w21-⳱.
           IF a⳯⳰-w21-⳱ = "Y"
              DISPLAY "Coptic" END-IF.
           MOVE "Y" TO a҃҄҇ⷠⷡⷢⷣⷤⷥⷦⷧⷨⷩⷪⷫⷬⷭⷮⷯⷰⷱⷲⷳⷴⷵⷶⷷⷸⷹⷺⷻⷼⷽⷾⷿ꙯ꙴꙵꙶꙷꙸꙹꙺꙻ꙼꙽ꚞꚟ︮-w22-︯.
           IF a҃҄҇ⷠⷡⷢⷣⷤⷥⷦⷧⷨⷩⷪⷫⷬⷭⷮⷯⷰⷱⷲⷳⷴⷵⷶⷷⷸⷹⷺⷻⷼⷽⷾⷿ꙯ꙴꙵꙶꙷꙸꙹꙺꙻ꙼꙽ꚞꚟ︮-w22-︯ = "Y"
              DISPLAY "Cyrillic" END-IF.
           MOVE "Y" TO aऀँंःऺऻ़ािीुूृॄॅॆेैॉॊोौ्ॎॏॕॖॗॢॣ०१२३४५६७८९꣠꣡꣢꣣꣤꣥꣦꣧꣨꣩꣪꣫꣬꣭꣮-w23-꣯.
           MOVE "Y" TO a꣰꣱-w24-ꣿ.
           IF aऀँंःऺऻ़ािीुूृॄॅॆेैॉॊोौ्ॎॏॕॖॗॢॣ०१२३४५६७८९꣠꣡꣢꣣꣤꣥꣦꣧꣨꣩꣪꣫꣬꣭꣮-w23-꣯ = "Y"
              AND a꣰꣱-w24-ꣿ = "Y"
              DISPLAY "Devanagari" END-IF.
           MOVE "Y" TO a𑤰𑤱𑤲𑤳𑤴𑤵𑤷𑤸𑤻𑤼𑤽𑤾𑥀𑥂𑥃𑥐𑥑𑥒𑥓𑥔𑥕𑥖𑥗𑥘-w25-𑥙.
           IF a𑤰𑤱𑤲𑤳𑤴𑤵𑤷𑤸𑤻𑤼𑤽𑤾𑥀𑥂𑥃𑥐𑥑𑥒𑥓𑥔𑥕𑥖𑥗𑥘-w25-𑥙 = "Y"
              DISPLAY "Dives_Akuru" END-IF.
           MOVE "Y" TO a𑠬𑠭𑠮𑠯𑠰𑠱𑠲𑠳𑠴𑠵𑠶𑠷𑠸𑠹-w26-𑠺.
           IF a𑠬𑠭𑠮𑠯𑠰𑠱𑠲𑠳𑠴𑠵𑠶𑠷𑠸𑠹-w26-𑠺 = "Y"
              DISPLAY "Dogra" END-IF.
           MOVE "Y" TO a𛲝-w27-𛲞.
           IF a𛲝-w27-𛲞 = "Y"
              DISPLAY "Duployan" END-IF.
           MOVE "Y" TO a፝፞፟፩፪፫፬፭፮፯፰-w28-፱.
           IF a፝፞፟፩፪፫፬፭፮፯፰-w28-፱ = "Y"
              DISPLAY "Ethiopic" END-IF.
           MOVE "Y" TO a𞀀𞀁𞀂𞀃𞀄𞀅𞀆𞀈𞀉𞀊𞀋𞀌𞀍𞀎𞀏𞀐𞀑𞀒𞀓𞀔𞀕𞀖𞀗𞀘𞀛𞀜𞀝-w29-𞀞.
           MOVE "Y" TO a𞀟𞀠𞀡𞀣𞀤𞀦𞀧𞀨𞀩-w30-𞀪.
           IF a𞀀𞀁𞀂𞀃𞀄𞀅𞀆𞀈𞀉𞀊𞀋𞀌𞀍𞀎𞀏𞀐𞀑𞀒𞀓𞀔𞀕𞀖𞀗𞀘𞀛𞀜𞀝-w29-𞀞 = "Y"
              AND a𞀟𞀠𞀡𞀣𞀤𞀦𞀧𞀨𞀩-w30-𞀪 = "Y"
              DISPLAY "Glagolitic" END-IF.
           MOVE "Y" TO a𑌀𑌁𑌂𑌃𑌼𑌾𑌿𑍀𑍁𑍂𑍃𑍄𑍇𑍈𑍋𑍌𑍍𑍗𑍢𑍣𑍦𑍧𑍨𑍩𑍪𑍫𑍬-w31-𑍰.
           MOVE "Y" TO a𑍱𑍲𑍳-w32-𑍴.
           IF a𑌀𑌁𑌂𑌃𑌼𑌾𑌿𑍀𑍁𑍂𑍃𑍄𑍇𑍈𑍋𑍌𑍍𑍗𑍢𑍣𑍦𑍧𑍨𑍩𑍪𑍫𑍬-w31-𑍰 = "Y"
              AND a𑍱𑍲𑍳-w32-𑍴 = "Y"
              DISPLAY "Grantha" END-IF.
           MOVE "Y" TO a𝉂𝉃-w33-𝉄.
           IF a𝉂𝉃-w33-𝉄 = "Y"
              DISPLAY "Greek" END-IF.
           MOVE "Y" TO aઁંઃ઼ાિીુૂૃૄૅેૈૉોૌ્ૢૣ૦૧૨૩૪૫૬૭૮૯ૺૻૼ૽૾-w34-૿.
           IF aઁંઃ઼ાિીુૂૃૄૅેૈૉોૌ્ૢૣ૦૧૨૩૪૫૬૭૮૯ૺૻૼ૽૾-w34-૿ = "Y"
              DISPLAY "Gujarati" END-IF.
           MOVE "Y" TO a𑶊𑶋𑶌𑶍𑶎𑶐𑶑𑶓𑶔𑶕𑶖𑶗𑶠𑶡𑶢𑶣𑶤𑶥𑶦𑶧𑶨-w35-𑶩.
           IF a𑶊𑶋𑶌𑶍𑶎𑶐𑶑𑶓𑶔𑶕𑶖𑶗𑶠𑶡𑶢𑶣𑶤𑶥𑶦𑶧𑶨-w35-𑶩 = "Y"
              DISPLAY "Gunjala_Gondi" END-IF.
           MOVE "Y" TO aਁਂਃ਼ਾਿੀੁੂੇੈੋੌ੍ੑ੦੧੨੩੪੫੬੭੮੯ੰੱ-w36-ੵ.
           IF aਁਂਃ਼ਾਿੀੁੂੇੈੋੌ੍ੑ੦੧੨੩੪੫੬੭੮੯ੰੱ-w36-ੵ = "Y"
              DISPLAY "Gurmukhi" END-IF.
           MOVE "Y" TO a𖿰-w37-𖿱.
           IF a𖿰-w37-𖿱 = "Y"
              DISPLAY "Han" END-IF.
           MOVE "Y" TO a〮-w38-〯.
           IF a〮-w38-〯 = "Y"
              DISPLAY "Hangul" END-IF.
           MOVE "Y" TO a𐴤𐴥𐴦𐴧𐴰𐴱𐴲𐴳𐴴𐴵𐴶𐴷𐴸-w39-𐴹.
           IF a𐴤𐴥𐴦𐴧𐴰𐴱𐴲𐴳𐴴𐴵𐴶𐴷𐴸-w39-𐴹 = "Y"
              DISPLAY "Hanifi_Rohingya" END-IF.
           MOVE "Y" TO aᜲᜳ-w40-᜴.
           IF aᜲᜳ-w40-᜴ = "Y"
              DISPLAY "Hanunoo" END-IF.
           MOVE "Y" TO aְֱֲֳִֵֶַָׇֹֺֻּֽֿׁׂ֑֖֛֢֣֤֥֦֧֪ׅ֚֭֮֒֓֔֕֗֘֙֜֝֞֟֠֡֨֩֫֬֯ׄ-w41-ﬞ.
           IF aְֱֲֳִֵֶַָׇֹֺֻּֽֿׁׂ֑֖֛֢֣֤֥֦֧֪ׅ֚֭֮֒֓֔֕֗֘֙֜֝֞֟֠֡֨֩֫֬֯ׄ-w41-ﬞ = "Y"
              DISPLAY "Hebrew" END-IF.
           MOVE "Y" TO à̴̵̶̡̢̧̨̛̖̗̘̙̜̝̞̟̠̣̤̥̦̩̪̫̬̭̮̯̰̱̲̳́̂̃̄̅̆̇̈̉̊̋̌̍̎̏̐̑̒̓̔̕̚-w42-̷.
           MOVE "Y" TO a̸̹̺̻̼͇͈͉͍͎̽̾̿̀́͂̓̈́͆͊͋͌ͅ͏͓͔͕͖͙͚͐͑͒͗͛ͣͤͥͦͧͨͩͪͫͬͭͮ͘͜͟͢͝͞͠͡-w43-ͯ.
           MOVE "Y" TO a᳔᳢᳣᳤᳥᳦ًٌٍَُِّْٰٕ॒᪵᪶᪷᪸᪹᪺᪽ᪿᫀ᳕᳖᳗᳘᳙᳜᳝᳞᳟҅҆ٓٔ॑॓॔᪰᪱᪲᪳᪴᪻᪼᳐᳑᳒᳚᳛᳠-w44-᳧.
           MOVE "Y" TO a᳨᷐᷎᳭᷂᷊᷏᳴᳸᳹᷀᷁᷃᷄᷅᷆᷇᷈᷉᷋᷌᷑᷒ᷓᷔᷕᷖᷗᷘᷙᷚᷛᷜᷝᷞᷟᷠᷡᷢᷣᷤᷥᷦᷧᷨᷩᷪᷫᷬᷭᷮᷯᷰᷱ᷍-w45-ᷲ.
           MOVE "Y" TO a⃒⃓⃘⃙⃚⃥⃦⃪⃫゙゚〪᷹᷽᷿⃨⃬⃭⃮⃯〭᷷᷸〫ᷳᷴ᷵᷻᷾⃐⃑⃔⃕⃖⃗⃛⃜⃡⃧⃩⃰᷶〬᷼︀︁︂︃︄︅︆︇︈︉︊-w46-︋.
           MOVE "Y" TO a︌︍︎️𝅧𝅨𝅩𑌻︧︨︩︪︫︬︭𐇽𐋠𝅻𝅼𝅽𝅾𝅿𝆀𝆁𝆂︠︡︢︣︤︥︦𝆅𝆆𝆇𝆈-w47-𝆉.
           MOVE "Y" TO a𝆊𝆋𝆪𝆫𝆬𝆭󠄀󠄁󠄂󠄃󠄄󠄅󠄆󠄇󠄈󠄉󠄊󠄋󠄌󠄍󠄎󠄏󠄐󠄑󠄒󠄓󠄔-w48-󠄕.
           MOVE "Y" TO a󠄖󠄗󠄘󠄙󠄚󠄛󠄜󠄝󠄞󠄟󠄠󠄡󠄢󠄣󠄤󠄥󠄦󠄧󠄨󠄩󠄪󠄫󠄬󠄭󠄮󠄯󠄰-w49-󠄱.
           MOVE "Y" TO a󠄲󠄳󠄴󠄵󠄶󠄷󠄸󠄹󠄺󠄻󠄼󠄽󠄾󠄿󠅀󠅁󠅂󠅃󠅄󠅅󠅆󠅇󠅈󠅉󠅊󠅋󠅌-w50-󠅍.
           MOVE "Y" TO a󠅎󠅏󠅐󠅑󠅒󠅓󠅔󠅕󠅖󠅗󠅘󠅙󠅚󠅛󠅜󠅝󠅞󠅟󠅠󠅡󠅢󠅣󠅤󠅥󠅦󠅧󠅨-w51-󠅩.
           MOVE "Y" TO a󠅪󠅫󠅬󠅭󠅮󠅯󠅰󠅱󠅲󠅳󠅴󠅵󠅶󠅷󠅸󠅹󠅺󠅻󠅼󠅽󠅾󠅿󠆀󠆁󠆂󠆃󠆄-w52-󠆅.
           MOVE "Y" TO a󠆆󠆇󠆈󠆉󠆊󠆋󠆌󠆍󠆎󠆏󠆐󠆑󠆒󠆓󠆔󠆕󠆖󠆗󠆘󠆙󠆚󠆛󠆜󠆝󠆞󠆟󠆠-w53-󠆡.
           MOVE "Y" TO a󠆢󠆣󠆤󠆥󠆦󠆧󠆨󠆩󠆪󠆫󠆬󠆭󠆮󠆯󠆰󠆱󠆲󠆳󠆴󠆵󠆶󠆷󠆸󠆹󠆺󠆻󠆼-w54-󠆽.
           MOVE "Y" TO a󠆾󠆿󠇀󠇁󠇂󠇃󠇄󠇅󠇆󠇇󠇈󠇉󠇊󠇋󠇌󠇍󠇎󠇏󠇐󠇑󠇒󠇓󠇔󠇕󠇖󠇗󠇘-w55-󠇙.
           MOVE "Y" TO a󠇚󠇛󠇜󠇝󠇞󠇟󠇠󠇡󠇢󠇣󠇤󠇥󠇦󠇧󠇨󠇩󠇪󠇫󠇬󠇭󠇮-w56-󠇯.
           IF à̴̵̶̡̢̧̨̛̖̗̘̙̜̝̞̟̠̣̤̥̦̩̪̫̬̭̮̯̰̱̲̳́̂̃̄̅̆̇̈̉̊̋̌̍̎̏̐̑̒̓̔̕̚-w42-̷ = "Y"
              AND a̸̹̺̻̼͇͈͉͍͎̽̾̿̀́͂̓̈́͆͊͋͌ͅ͏͓͔͕͖͙͚͐͑͒͗͛ͣͤͥͦͧͨͩͪͫͬͭͮ͘͜͟͢͝͞͠͡-w43-ͯ = "Y"
              AND a᳔᳢᳣᳤᳥᳦ًٌٍَُِّْٰٕ॒᪵᪶᪷᪸᪹᪺᪽ᪿᫀ᳕᳖᳗᳘᳙᳜᳝᳞᳟҅҆ٓٔ॑॓॔᪰᪱᪲᪳᪴᪻᪼᳐᳑᳒᳚᳛᳠-w44-᳧ = "Y"
              AND a᳨᷐᷎᳭᷂᷊᷏᳴᳸᳹᷀᷁᷃᷄᷅᷆᷇᷈᷉᷋᷌᷑᷒ᷓᷔᷕᷖᷗᷘᷙᷚᷛᷜᷝᷞᷟᷠᷡᷢᷣᷤᷥᷦᷧᷨᷩᷪᷫᷬᷭᷮᷯᷰᷱ᷍-w45-ᷲ = "Y"
              AND a⃒⃓⃘⃙⃚⃥⃦⃪⃫゙゚〪᷹᷽᷿⃨⃬⃭⃮⃯〭᷷᷸〫ᷳᷴ᷵᷻᷾⃐⃑⃔⃕⃖⃗⃛⃜⃡⃧⃩⃰᷶〬᷼︀︁︂︃︄︅︆︇︈︉︊-w46-︋ = "Y"
              AND a︌︍︎️𝅧𝅨𝅩𑌻︧︨︩︪︫︬︭𐇽𐋠𝅻𝅼𝅽𝅾𝅿𝆀𝆁𝆂︠︡︢︣︤︥︦𝆅𝆆𝆇𝆈-w47-𝆉 = "Y"
              AND a𝆊𝆋𝆪𝆫𝆬𝆭󠄀󠄁󠄂󠄃󠄄󠄅󠄆󠄇󠄈󠄉󠄊󠄋󠄌󠄍󠄎󠄏󠄐󠄑󠄒󠄓󠄔-w48-󠄕 = "Y"
              AND a󠄖󠄗󠄘󠄙󠄚󠄛󠄜󠄝󠄞󠄟󠄠󠄡󠄢󠄣󠄤󠄥󠄦󠄧󠄨󠄩󠄪󠄫󠄬󠄭󠄮󠄯󠄰-w49-󠄱 = "Y"
              AND a󠄲󠄳󠄴󠄵󠄶󠄷󠄸󠄹󠄺󠄻󠄼󠄽󠄾󠄿󠅀󠅁󠅂󠅃󠅄󠅅󠅆󠅇󠅈󠅉󠅊󠅋󠅌-w50-󠅍 = "Y"
              AND a󠅎󠅏󠅐󠅑󠅒󠅓󠅔󠅕󠅖󠅗󠅘󠅙󠅚󠅛󠅜󠅝󠅞󠅟󠅠󠅡󠅢󠅣󠅤󠅥󠅦󠅧󠅨-w51-󠅩 = "Y"
              AND a󠅪󠅫󠅬󠅭󠅮󠅯󠅰󠅱󠅲󠅳󠅴󠅵󠅶󠅷󠅸󠅹󠅺󠅻󠅼󠅽󠅾󠅿󠆀󠆁󠆂󠆃󠆄-w52-󠆅 = "Y"
              AND a󠆆󠆇󠆈󠆉󠆊󠆋󠆌󠆍󠆎󠆏󠆐󠆑󠆒󠆓󠆔󠆕󠆖󠆗󠆘󠆙󠆚󠆛󠆜󠆝󠆞󠆟󠆠-w53-󠆡 = "Y"
              AND a󠆢󠆣󠆤󠆥󠆦󠆧󠆨󠆩󠆪󠆫󠆬󠆭󠆮󠆯󠆰󠆱󠆲󠆳󠆴󠆵󠆶󠆷󠆸󠆹󠆺󠆻󠆼-w54-󠆽 = "Y"
              AND a󠆾󠆿󠇀󠇁󠇂󠇃󠇄󠇅󠇆󠇇󠇈󠇉󠇊󠇋󠇌󠇍󠇎󠇏󠇐󠇑󠇒󠇓󠇔󠇕󠇖󠇗󠇘-w55-󠇙 = "Y"
              AND a󠇚󠇛󠇜󠇝󠇞󠇟󠇠󠇡󠇢󠇣󠇤󠇥󠇦󠇧󠇨󠇩󠇪󠇫󠇬󠇭󠇮-w56-󠇯 = "Y"
              DISPLAY "Inherited" END-IF.
           MOVE "Y" TO aꦀꦁꦂꦃ꦳ꦴꦵꦶꦷꦸꦹꦺꦻꦼꦽꦾꦿ꧀꧐꧑꧒꧓꧔꧕꧖꧗꧘-w57-꧙.
           IF aꦀꦁꦂꦃ꦳ꦴꦵꦶꦷꦸꦹꦺꦻꦼꦽꦾꦿ꧀꧐꧑꧒꧓꧔꧕꧖꧗꧘-w57-꧙ = "Y"
              DISPLAY "Javanese" END-IF.
           MOVE "Y" TO a𑂀𑂁𑂂𑂰𑂱𑂲𑂳𑂴𑂵𑂶𑂷𑂸𑂹-w58-𑂺.
           IF a𑂀𑂁𑂂𑂰𑂱𑂲𑂳𑂴𑂵𑂶𑂷𑂸𑂹-w58-𑂺 = "Y"
              DISPLAY "Kaithi" END-IF.
           MOVE "Y" TO aಁಂಃ಼ಾಿೀುೂೃೄೆೇೈೊೋೌ್ೕೖೢೣ೦೧೨೩೪೫೬೭೮-w59-೯.
           IF aಁಂಃ಼ಾಿೀುೂೃೄೆೇೈೊೋೌ್ೕೖೢೣ೦೧೨೩೪೫೬೭೮-w59-೯ = "Y"
              DISPLAY "Kannada" END-IF.
           MOVE "Y" TO a꤀꤁꤂꤃꤄꤅꤆꤇꤈꤉ꤦꤧꤨꤩꤪ꤫꤬-w60-꤭.
           IF a꤀꤁꤂꤃꤄꤅꤆꤇꤈꤉ꤦꤧꤨꤩꤪ꤫꤬-w60-꤭ = "Y"
              DISPLAY "Kayah_Li" END-IF.
           MOVE "Y" TO a𐨁𐨂𐨃𐨅𐨆𐨌𐨍𐨎𐨹𐨺𐨏𐨸-w61-𐨿.
           IF a𐨁𐨂𐨃𐨅𐨆𐨌𐨍𐨎𐨹𐨺𐨏𐨸-w61-𐨿 = "Y"
              DISPLAY "Kharoshthi" END-IF.
           MOVE "Y" TO a-w62-𖿤.
           IF a-w62-𖿤 = "Y"
              DISPLAY "Khitan_Small_Script" END-IF.
           MOVE "Y" TO a឴឵ាិីឹឺុូួើឿៀេែៃោៅំះៈ៉៊់៌៍៎៏័៑្៓៝០១២៣៤៥៦៧៨-w63-៩.
           IF a឴឵ាិីឹឺុូួើឿៀេែៃោៅំះៈ៉៊់៌៍៎៏័៑្៓៝០១២៣៤៥៦៧៨-w63-៩ = "Y"
              DISPLAY "Khmer" END-IF.
           MOVE "Y" TO a𑈬𑈭𑈮𑈯𑈰𑈱𑈲𑈳𑈴𑈶𑈵𑈷-w64-𑈾.
           IF a𑈬𑈭𑈮𑈯𑈰𑈱𑈲𑈳𑈴𑈶𑈵𑈷-w64-𑈾 = "Y"
              DISPLAY "Khojki" END-IF.
           MOVE "Y" TO a𑋟𑋠𑋡𑋢𑋣𑋤𑋥𑋦𑋧𑋨𑋩𑋪𑋰𑋱𑋲𑋳𑋴𑋵𑋶𑋷𑋸-w65-𑋹.
           IF a𑋟𑋠𑋡𑋢𑋣𑋤𑋥𑋦𑋧𑋨𑋩𑋪𑋰𑋱𑋲𑋳𑋴𑋵𑋶𑋷𑋸-w65-𑋹 = "Y"
              DISPLAY "Khudawadi" END-IF.
           MOVE "Y" TO aັຳິີຶື຺ຸູົຼ່້໊໋໌ໍ໐໑໒໓໔໕໖໗໘-w66-໙.
           IF aັຳິີຶື຺ຸູົຼ່້໊໋໌ໍ໐໑໒໓໔໕໖໗໘-w66-໙ = "Y"
              DISPLAY "Lao" END-IF.
           MOVE "Y" TO aᰤᰥᰦᰧᰨᰩᰪᰫᰬᰭᰮᰯᰰᰱᰲᰳᰴᰵᰶ᰷᱀᱁᱂᱃᱄᱅᱆᱇᱈-w67-᱉.
           IF aᰤᰥᰦᰧᰨᰩᰪᰫᰬᰭᰮᰯᰰᰱᰲᰳᰴᰵᰶ᰷᱀᱁᱂᱃᱄᱅᱆᱇᱈-w67-᱉ = "Y"
              DISPLAY "Lepcha" END-IF.
           MOVE "Y" TO aᤠᤡᤢᤣᤤᤥᤦᤧᤨᤩᤪᤫᤰᤱᤲᤳᤴᤵᤶᤷᤸ᤻᤹᤺᥆᥇᥈᥉᥊᥋᥌᥍᥎-w68-᥏.
           IF aᤠᤡᤢᤣᤤᤥᤦᤧᤨᤩᤪᤫᤰᤱᤲᤳᤴᤵᤶᤷᤸ᤻᤹᤺᥆᥇᥈᥉᥊᥋᥌᥍᥎-w68-᥏ = "Y"
              DISPLAY "Limbu" END-IF.
           MOVE "Y" TO a-w69-𑅳.
           IF a-w69-𑅳 = "Y"
              DISPLAY "Mahajani" END-IF.
           MOVE "Y" TO a𑻳𑻴𑻵-w70-𑻶.
           IF a𑻳𑻴𑻵-w70-𑻶 = "Y"
              DISPLAY "Makasar" END-IF.
           MOVE "Y" TO aഀഁംഃ഻഼ാിീുൂൃൄെേൈൊോൌ്ൗൢൣ൦൧൨൩൪൫൬൭൮-w71-൯.
           IF aഀഁംഃ഻഼ാിീുൂൃൄെേൈൊോൌ്ൗൢൣ൦൧൨൩൪൫൬൭൮-w71-൯ = "Y"
              DISPLAY "Malayalam" END-IF.
           MOVE "Y" TO a࡙࡚-w72-࡛.
           IF a࡙࡚-w72-࡛ = "Y"
              DISPLAY "Mandaic" END-IF.
           MOVE "Y" TO a𐫥-w73-𐫦.
           IF a𐫥-w73-𐫦 = "Y"
              DISPLAY "Manichaean" END-IF.
           MOVE "Y" TO a𑲒𑲓𑲔𑲕𑲖𑲗𑲘𑲙𑲚𑲛𑲜𑲝𑲞𑲟𑲠𑲡𑲢𑲣𑲤𑲥𑲦𑲧𑲩𑲪𑲫𑲬𑲭-w74-𑲮.
           MOVE "Y" TO a𑲯𑲰𑲱𑲲𑲳𑲴𑲵-w75-𑲶.
           IF a𑲒𑲓𑲔𑲕𑲖𑲗𑲘𑲙𑲚𑲛𑲜𑲝𑲞𑲟𑲠𑲡𑲢𑲣𑲤𑲥𑲦𑲧𑲩𑲪𑲫𑲬𑲭-w74-𑲮 = "Y"
              AND a𑲯𑲰𑲱𑲲𑲳𑲴𑲵-w75-𑲶 = "Y"
              DISPLAY "Marchen" END-IF.
           MOVE "Y" TO a𑴱𑴲𑴳𑴴𑴵𑴶𑴺𑴼𑴽𑴿𑵀𑵁𑵂𑵃𑵄𑵅𑵇𑵐𑵑𑵒𑵓𑵔𑵕𑵖𑵗𑵘-w76-𑵙.
           IF a𑴱𑴲𑴳𑴴𑴵𑴶𑴺𑴼𑴽𑴿𑵀𑵁𑵂𑵃𑵄𑵅𑵇𑵐𑵑𑵒𑵓𑵔𑵕𑵖𑵗𑵘-w76-𑵙 = "Y"
              DISPLAY "Masaram_Gondi" END-IF.
           MOVE "Y" TO aꫫꫬꫭꫮꫯꫵ꫶ꯣꯤꯥꯦꯧꯨꯩꯪ꯬꯭꯰꯱꯲꯳꯴꯵꯶꯷꯸-w77-꯹.
           IF aꫫꫬꫭꫮꫯꫵ꫶ꯣꯤꯥꯦꯧꯨꯩꯪ꯬꯭꯰꯱꯲꯳꯴꯵꯶꯷꯸-w77-꯹ = "Y"
              DISPLAY "Meetei_Mayek" END-IF.
           MOVE "Y" TO a𞣐𞣑𞣒𞣓𞣔𞣕-w78-𞣖.
           IF a𞣐𞣑𞣒𞣓𞣔𞣕-w78-𞣖 = "Y"
              DISPLAY "Mende_Kikakui" END-IF.
           MOVE "Y" TO a𖽏𖽑𖽒𖽓𖽔𖽕𖽖𖽗𖽘𖽙𖽚𖽛𖽜𖽝𖽞𖽟𖽠𖽡𖽢𖽣𖽤𖽥𖽦𖽧𖽨𖽩𖽪-w79-𖽫.
           MOVE "Y" TO a𖽬𖽭𖽮𖽯𖽰𖽱𖽲𖽳𖽴𖽵𖽶𖽷𖽸𖽹𖽺𖽻𖽼𖽽𖽾𖽿𖾀𖾁𖾂𖾃𖾄𖾅𖾆-w80-𖾇.
           MOVE "Y" TO a𖾏𖾐𖾑-w81-𖾒.
           IF a𖽏𖽑𖽒𖽓𖽔𖽕𖽖𖽗𖽘𖽙𖽚𖽛𖽜𖽝𖽞𖽟𖽠𖽡𖽢𖽣𖽤𖽥𖽦𖽧𖽨𖽩𖽪-w79-𖽫 = "Y"
              AND a𖽬𖽭𖽮𖽯𖽰𖽱𖽲𖽳𖽴𖽵𖽶𖽷𖽸𖽹𖽺𖽻𖽼𖽽𖽾𖽿𖾀𖾁𖾂𖾃𖾄𖾅𖾆-w80-𖾇 = "Y"
              AND a𖾏𖾐𖾑-w81-𖾒 = "Y"
              DISPLAY "Miao" END-IF.
           MOVE "Y" TO a𑘰𑘱𑘲𑘳𑘴𑘵𑘶𑘷𑘸𑘹𑘺𑘻𑘼𑘽𑘾𑘿𑙀𑙐𑙑𑙒𑙓𑙔𑙕𑙖𑙗𑙘-w82-𑙙.
           IF a𑘰𑘱𑘲𑘳𑘴𑘵𑘶𑘷𑘸𑘹𑘺𑘻𑘼𑘽𑘾𑘿𑙀𑙐𑙑𑙒𑙓𑙔𑙕𑙖𑙗𑙘-w82-𑙙 = "Y"
              DISPLAY "Modi" END-IF.
           MOVE "Y" TO a᠋᠌᠍᠐᠑᠒᠓᠔᠕᠖᠗᠘᠙-w83-ᢩ.
           IF a᠋᠌᠍᠐᠑᠒᠓᠔᠕᠖᠗᠘᠙-w83-ᢩ = "Y"
              DISPLAY "Mongolian" END-IF.
           MOVE "Y" TO a𖩠𖩡𖩢𖩣𖩤𖩥𖩦𖩧𖩨-w84-𖩩.
           IF a𖩠𖩡𖩢𖩣𖩤𖩥𖩦𖩧𖩨-w84-𖩩 = "Y"
              DISPLAY "Mro" END-IF.
           MOVE "Y" TO aါာိီုူေဲဳဴဵံ့း္်ျြွှ၀၁၂၃၄၅၆၇၈၉ၖၗၘၙၞၟၠၢၣၤၧၨၩၪၫၬၭၱၲၳၴႂႃႄႅ-w85-ႆ.
           MOVE "Y" TO aႇႈႉႊႋႌႍႏ႐႑႒႓႔႕႖႗႘႙ႚႛႜႝꧥ꧰꧱꧲꧳꧴꧵꧶꧷꧸꧹ꩻꩼ-w86-ꩽ.
           IF aါာိီုူေဲဳဴဵံ့း္်ျြွှ၀၁၂၃၄၅၆၇၈၉ၖၗၘၙၞၟၠၢၣၤၧၨၩၪၫၬၭၱၲၳၴႂႃႄႅ-w85-ႆ = "Y"
              AND aႇႈႉႊႋႌႍႏ႐႑႒႓႔႕႖႗႘႙ႚႛႜႝꧥ꧰꧱꧲꧳꧴꧵꧶꧷꧸꧹ꩻꩼ-w86-ꩽ = "Y"
              DISPLAY "Myanmar" END-IF.
           MOVE "Y" TO a𑧑𑧒𑧓𑧔𑧕𑧖𑧗𑧚𑧛𑧜𑧝𑧞𑧟𑧠-w87-𑧤.
           IF a𑧑𑧒𑧓𑧔𑧕𑧖𑧗𑧚𑧛𑧜𑧝𑧞𑧟𑧠-w87-𑧤 = "Y"
              DISPLAY "Nandinagari" END-IF.
           MOVE "Y" TO a᧐᧑᧒᧓᧔᧕᧖᧗᧘᧙-w88-᧚.
           IF a᧐᧑᧒᧓᧔᧕᧖᧗᧘᧙-w88-᧚ = "Y"
              DISPLAY "New_Tai_Lue" END-IF.
           MOVE "Y" TO a𑐵𑐶𑐷𑐸𑐹𑐺𑐻𑐼𑐽𑐾𑐿𑑀𑑁𑑂𑑃𑑄𑑅𑑆𑑐𑑑𑑒𑑓𑑔𑑕𑑖𑑗𑑘-w89-𑑙.
           MOVE "Y" TO a-w90-𑑞.
           IF a𑐵𑐶𑐷𑐸𑐹𑐺𑐻𑐼𑐽𑐾𑐿𑑀𑑁𑑂𑑃𑑄𑑅𑑆𑑐𑑑𑑒𑑓𑑔𑑕𑑖𑑗𑑘-w89-𑑙 = "Y"
              AND a-w90-𑑞 = "Y"
              DISPLAY "Newa" END-IF.
           MOVE "Y" TO a߀߁߂߃߄߅߆߇߈߉߲߫߬߭߮߯߰߱߳-w91-߽.
           IF a߀߁߂߃߄߅߆߇߈߉߲߫߬߭߮߯߰߱߳-w91-߽ = "Y"
              DISPLAY "Nko" END-IF.
           MOVE "Y" TO a𞄰𞄱𞄲𞄳𞄴𞄵𞄶𞅀𞅁𞅂𞅃𞅄𞅅𞅆𞅇𞅈-w92-𞅉.
           IF a𞄰𞄱𞄲𞄳𞄴𞄵𞄶𞅀𞅁𞅂𞅃𞅄𞅅𞅆𞅇𞅈-w92-𞅉 = "Y"
              DISPLAY "Nyiakeng_Puachue_Hmong" END-IF.
           MOVE "Y" TO a᱐᱑᱒᱓᱔᱕᱖᱗᱘-w93-᱙.
           IF a᱐᱑᱒᱓᱔᱕᱖᱗᱘-w93-᱙ = "Y"
              DISPLAY "Ol_Chiki" END-IF.
           MOVE "Y" TO a𐍶𐍷𐍸𐍹-w94-𐍺.
           IF a𐍶𐍷𐍸𐍹-w94-𐍺 = "Y"
              DISPLAY "Old_Permic" END-IF.
           MOVE "Y" TO aଁଂଃ଼ାିୀୁୂୃୄେୈୋୌ୍୕ୖୗୢୣ୦୧୨୩୪୫୬୭୮-w95-୯.
           IF aଁଂଃ଼ାିୀୁୂୃୄେୈୋୌ୍୕ୖୗୢୣ୦୧୨୩୪୫୬୭୮-w95-୯ = "Y"
              DISPLAY "Oriya" END-IF.
           MOVE "Y" TO a𐒠𐒡𐒢𐒣𐒤𐒥𐒦𐒧𐒨-w96-𐒩.
           IF a𐒠𐒡𐒢𐒣𐒤𐒥𐒦𐒧𐒨-w96-𐒩 = "Y"
              DISPLAY "Osmanya" END-IF.
           MOVE "Y" TO a𖬰𖬱𖬲𖬳𖬴𖬵𖬶𖭐𖭑𖭒𖭓𖭔𖭕𖭖𖭗𖭘-w97-𖭙.
           IF a𖬰𖬱𖬲𖬳𖬴𖬵𖬶𖭐𖭑𖭒𖭓𖭔𖭕𖭖𖭗𖭘-w97-𖭙 = "Y"
              DISPLAY "Pahawh_Hmong" END-IF.
           MOVE "Y" TO aꥇꥈꥉꥊꥋꥌꥍꥎꥏꥐꥑꥒ-w98-꥓.
           IF aꥇꥈꥉꥊꥋꥌꥍꥎꥏꥐꥑꥒ-w98-꥓ = "Y"
              DISPLAY "Rejang" END-IF.
           MOVE "Y" TO aࠖࠗ࠘࠙ࠛࠜࠝࠞࠟࠠࠡࠢࠣࠥࠦࠧࠩࠪࠫࠬ-w99-࠭.
           IF aࠖࠗ࠘࠙ࠛࠜࠝࠞࠟࠠࠡࠢࠣࠥࠦࠧࠩࠪࠫࠬ-w99-࠭ = "Y"
              DISPLAY "Samaritan" END-IF.
           MOVE "Y" TO aꢀꢁꢴꢵꢶꢷꢸꢹꢺꢻꢼꢽꢾꢿꣀꣁꣂꣃ꣄ꣅ꣐꣑꣒꣓꣔꣕꣖꣗꣘-w100-꣙.
           IF aꢀꢁꢴꢵꢶꢷꢸꢹꢺꢻꢼꢽꢾꢿꣀꣁꣂꣃ꣄ꣅ꣐꣑꣒꣓꣔꣕꣖꣗꣘-w100-꣙ = "Y"
              DISPLAY "Saurashtra" END-IF.
           MOVE "Y" TO a𑆀𑆁𑆂𑆳𑆴𑆵𑆶𑆷𑆸𑆹𑆺𑆻𑆼𑆽𑆾𑆿𑇀𑇉𑇊𑇋𑇌𑇎𑇏𑇐𑇑𑇒𑇓-w101-𑇔.
           MOVE "Y" TO a𑇕𑇖𑇗𑇘-w102-𑇙.
           IF a𑆀𑆁𑆂𑆳𑆴𑆵𑆶𑆷𑆸𑆹𑆺𑆻𑆼𑆽𑆾𑆿𑇀𑇉𑇊𑇋𑇌𑇎𑇏𑇐𑇑𑇒𑇓-w101-𑇔 = "Y"
              AND a𑇕𑇖𑇗𑇘-w102-𑇙 = "Y"
              DISPLAY "Sharada" END-IF.
           MOVE "Y" TO a𑖯𑖰𑖱𑖲𑖳𑖴𑖵𑖸𑖹𑖺𑖻𑖼𑖽𑖾𑗀𑖿𑗜-w103-𑗝.
           IF a𑖯𑖰𑖱𑖲𑖳𑖴𑖵𑖸𑖹𑖺𑖻𑖼𑖽𑖾𑗀𑖿𑗜-w103-𑗝 = "Y"
              DISPLAY "Siddham" END-IF.
           MOVE "Y" TO a𝨀𝨁𝨂𝨃𝨄𝨅𝨆𝨇𝨈𝨉𝨊𝨋𝨌𝨍𝨎𝨏𝨐𝨑𝨒𝨓𝨔𝨕𝨖𝨗𝨘𝨙𝨚-w104-𝨛.
           MOVE "Y" TO a𝨜𝨝𝨞𝨟𝨠𝨡𝨢𝨣𝨤𝨥𝨦𝨧𝨨𝨩𝨪𝨫𝨬𝨭𝨮𝨯𝨰𝨱𝨲𝨳𝨴𝨵𝨶-w105-𝨻.
           MOVE "Y" TO a𝨼𝨽𝨾𝨿𝩀𝩁𝩂𝩃𝩄𝩅𝩆𝩇𝩈𝩉𝩊𝩋𝩌𝩍𝩎𝩏𝩐𝩑𝩒𝩓𝩔𝩕𝩖-w106-𝩗.
           MOVE "Y" TO a𝩘𝩙𝩚𝩛𝩜𝩝𝩞𝩟𝩠𝩡𝩢𝩣𝩤𝩥𝩦𝩧𝩨𝩩𝩪𝩫𝩬𝩵𝪄𝪛𝪜𝪝𝪞-w107-𝪟.
           MOVE "Y" TO a𝪡𝪢𝪣𝪤𝪥𝪦𝪧𝪨𝪩𝪪𝪫𝪬𝪭𝪮-w108-𝪯.
           IF a𝨀𝨁𝨂𝨃𝨄𝨅𝨆𝨇𝨈𝨉𝨊𝨋𝨌𝨍𝨎𝨏𝨐𝨑𝨒𝨓𝨔𝨕𝨖𝨗𝨘𝨙𝨚-w104-𝨛 = "Y"
              AND a𝨜𝨝𝨞𝨟𝨠𝨡𝨢𝨣𝨤𝨥𝨦𝨧𝨨𝨩𝨪𝨫𝨬𝨭𝨮𝨯𝨰𝨱𝨲𝨳𝨴𝨵𝨶-w105-𝨻 = "Y"
              AND a𝨼𝨽𝨾𝨿𝩀𝩁𝩂𝩃𝩄𝩅𝩆𝩇𝩈𝩉𝩊𝩋𝩌𝩍𝩎𝩏𝩐𝩑𝩒𝩓𝩔𝩕𝩖-w106-𝩗 = "Y"
              AND a𝩘𝩙𝩚𝩛𝩜𝩝𝩞𝩟𝩠𝩡𝩢𝩣𝩤𝩥𝩦𝩧𝩨𝩩𝩪𝩫𝩬𝩵𝪄𝪛𝪜𝪝𝪞-w107-𝪟 = "Y"
              AND a𝪡𝪢𝪣𝪤𝪥𝪦𝪧𝪨𝪩𝪪𝪫𝪬𝪭𝪮-w108-𝪯 = "Y"
              DISPLAY "SignWriting" END-IF.
           MOVE "Y" TO aඁංඃ්ාැෑිීුූෘෙේෛොෝෞෟ෦෧෨෩෪෫෬෭෮෯ෲ-w109-ෳ.
           IF aඁංඃ්ාැෑිීුූෘෙේෛොෝෞෟ෦෧෨෩෪෫෬෭෮෯ෲ-w109-ෳ = "Y"
              DISPLAY "Sinhala" END-IF.
           MOVE "Y" TO a𐽆𐽇𐽋𐽍𐽎𐽏𐽈𐽉𐽊𐽌-w110-𐽐.
           IF a𐽆𐽇𐽋𐽍𐽎𐽏𐽈𐽉𐽊𐽌-w110-𐽐 = "Y"
              DISPLAY "Sogdian" END-IF.
           MOVE "Y" TO a𑃰𑃱𑃲𑃳𑃴𑃵𑃶𑃷𑃸-w111-𑃹.
           IF a𑃰𑃱𑃲𑃳𑃴𑃵𑃶𑃷𑃸-w111-𑃹 = "Y"
              DISPLAY "Sora_Sompeng" END-IF.
           MOVE "Y" TO a𑩑𑩒𑩓𑩔𑩕𑩖𑩗𑩘𑩙𑩚𑩛𑪊𑪋𑪌𑪍𑪎𑪏𑪐𑪑𑪒𑪓𑪔𑪕𑪖𑪗𑪘-w112-𑪙.
           IF a𑩑𑩒𑩓𑩔𑩕𑩖𑩗𑩘𑩙𑩚𑩛𑪊𑪋𑪌𑪍𑪎𑪏𑪐𑪑𑪒𑪓𑪔𑪕𑪖𑪗𑪘-w112-𑪙 = "Y"
              DISPLAY "Soyombo" END-IF.
           MOVE "Y" TO aᮀᮁᮂᮡᮢᮣᮤᮥᮦᮧᮨᮩ᮪᮫ᮬᮭ᮰᮱᮲᮳᮴᮵᮶᮷᮸-w113-᮹.
           IF aᮀᮁᮂᮡᮢᮣᮤᮥᮦᮧᮨᮩ᮪᮫ᮬᮭ᮰᮱᮲᮳᮴᮵᮶᮷᮸-w113-᮹ = "Y"
              DISPLAY "Sundanese" END-IF.
           MOVE "Y" TO aꠂ꠆ꠋꠣꠤꠥꠦꠧ-w114-꠬.
           IF aꠂ꠆ꠋꠣꠤꠥꠦꠧ-w114-꠬ = "Y"
              DISPLAY "Syloti_Nagri" END-IF.
           MOVE "Y" TO aܑܱܴܷܸܹܻܼܾ݂݄݆݈ܰܲܳܵܶܺܽܿ݀݁݃݅݇݉-w115-݊.
           IF aܑܱܴܷܸܹܻܼܾ݂݄݆݈ܰܲܳܵܶܺܽܿ݀݁݃݅݇݉-w115-݊ = "Y"
              DISPLAY "Syriac" END-IF.
           MOVE "Y" TO aᜒᜓ-w116-᜔.
           IF aᜒᜓ-w116-᜔ = "Y"
              DISPLAY "Tagalog" END-IF.
           MOVE "Y" TO aᝲ-w117-ᝳ.
           IF aᝲ-w117-ᝳ = "Y"
              DISPLAY "Tagbanwa" END-IF.
           MOVE "Y" TO aᩕᩖᩗᩘᩙᩚᩛᩜᩝᩞ᩠ᩡᩢᩣᩤᩥᩦᩧᩨᩩᩪᩫᩬᩭᩮᩯᩰᩱᩲᩳᩴ᩿᩵᩶᩷᩸᩹᩺᩻᩼᪀᪁᪂᪃᪄᪅᪆᪇᪈᪉᪐᪑᪒᪓-w118-᪔.
           MOVE "Y" TO a᪕᪖᪗᪘-w119-᪙.
           IF aᩕᩖᩗᩘᩙᩚᩛᩜᩝᩞ᩠ᩡᩢᩣᩤᩥᩦᩧᩨᩩᩪᩫᩬᩭᩮᩯᩰᩱᩲᩳᩴ᩿᩵᩶᩷᩸᩹᩺᩻᩼᪀᪁᪂᪃᪄᪅᪆᪇᪈᪉᪐᪑᪒᪓-w118-᪔ = "Y"
              AND a᪕᪖᪗᪘-w119-᪙ = "Y"
              DISPLAY "Tai_Tham" END-IF.
           MOVE "Y" TO aꪴꪰꪲꪳꪷꪸꪾ꪿-w120-꫁.
           IF aꪴꪰꪲꪳꪷꪸꪾ꪿-w120-꫁ = "Y"
              DISPLAY "Tai_Viet" END-IF.
           MOVE "Y" TO a𑚫𑚬𑚭𑚮𑚯𑚰𑚱𑚲𑚳𑚴𑚵𑚷𑚶𑛀𑛁𑛂𑛃𑛄𑛅𑛆𑛇𑛈-w121-𑛉.
           IF a𑚫𑚬𑚭𑚮𑚯𑚰𑚱𑚲𑚳𑚴𑚵𑚷𑚶𑛀𑛁𑛂𑛃𑛄𑛅𑛆𑛇𑛈-w121-𑛉 = "Y"
              DISPLAY "Takri" END-IF.
           MOVE "Y" TO aஂாிீுூெேைொோௌ்ௗ௦௧௨௩௪௫௬௭௮-w122-௯.
           IF aஂாிீுூெேைொோௌ்ௗ௦௧௨௩௪௫௬௭௮-w122-௯ = "Y"
              DISPLAY "Tamil" END-IF.
           MOVE "Y" TO aఀఁంఃఄాిీుూృౄెేైొోౌ్ౕౖౢౣ౦౧౨౩౪౫౬౭౮-w123-౯.
           IF aఀఁంఃఄాిీుూృౄెేైొోౌ్ౕౖౢౣ౦౧౨౩౪౫౬౭౮-w123-౯ = "Y"
              DISPLAY "Telugu" END-IF.
           MOVE "Y" TO aަާިީުޫެޭޮޯ-w124-ް.
           IF aަާިީުޫެޭޮޯ-w124-ް = "Y"
              DISPLAY "Thaana" END-IF.
           MOVE "Y" TO aัำิีึืฺุู็่้๊๋์ํ๎๐๑๒๓๔๕๖๗๘-w125-๙.
           IF aัำิีึืฺุู็่้๊๋์ํ๎๐๑๒๓๔๕๖๗๘-w125-๙ = "Y"
              DISPLAY "Thai" END-IF.
           MOVE "Y" TO a༘༙༠༡༢༣༤༥༦༧༨༩༹༵༷༾༿ཱཱཱིིུུྲྀཷླྀཹེཻོཽཾཿ྄ཱྀྀྂྃ྆྇ྍྎྏྐྑྒྒྷྔྕྖྗྙྚྛྜ-w126-ྜྷ.
           MOVE "Y" TO aྞྟྠྡྡྷྣྤྥྦྦྷྨྩྪྫྫྷྭྮྯྰྱྲླྴྵྶྷྸྐྵྺྻྼ-w127-࿆.
           IF a༘༙༠༡༢༣༤༥༦༧༨༩༹༵༷༾༿ཱཱཱིིུུྲྀཷླྀཹེཻོཽཾཿ྄ཱྀྀྂྃ྆྇ྍྎྏྐྑྒྒྷྔྕྖྗྙྚྛྜ-w126-ྜྷ = "Y"
              AND aྞྟྠྡྡྷྣྤྥྦྦྷྨྩྪྫྫྷྭྮྯྰྱྲླྴྵྶྷྸྐྵྺྻྼ-w127-࿆ = "Y"
              DISPLAY "Tibetan" END-IF.
           MOVE "Y" TO a-w128-⵿.
           IF a-w128-⵿ = "Y"
              DISPLAY "Tifinagh" END-IF.
           MOVE "Y" TO a𑒰𑒱𑒲𑒳𑒴𑒵𑒶𑒷𑒸𑒻𑒻𑒼𑒽𑒾𑒿𑓀𑓁𑓃𑓂𑓐𑓑𑓒𑓓𑓔𑓕𑓖-w129-𑓗.
           MOVE "Y" TO a𑓘-w130-𑓙.
           IF a𑒰𑒱𑒲𑒳𑒴𑒵𑒶𑒷𑒸𑒻𑒻𑒼𑒽𑒾𑒿𑓀𑓁𑓃𑓂𑓐𑓑𑓒𑓓𑓔𑓕𑓖-w129-𑓗 = "Y"
              AND a𑓘-w130-𑓙 = "Y"
              DISPLAY "Tirhuta" END-IF.
           MOVE "Y" TO a꘠꘡꘢꘣꘤꘥꘦꘧꘨-w131-꘩.
           IF a꘠꘡꘢꘣꘤꘥꘦꘧꘨-w131-꘩ = "Y"
              DISPLAY "Vai" END-IF.
           MOVE "Y" TO a𞋬𞋭𞋮𞋯𞋰𞋱𞋲𞋳𞋴𞋵𞋶𞋷𞋸-w132-𞋹.
           IF a𞋬𞋭𞋮𞋯𞋰𞋱𞋲𞋳𞋴𞋵𞋶𞋷𞋸-w132-𞋹 = "Y"
              DISPLAY "Wancho" END-IF.
           MOVE "Y" TO a𑣠𑣡𑣢𑣣𑣤𑣥𑣦𑣧𑣨-w133-𑣩.
           IF a𑣠𑣡𑣢𑣣𑣤𑣥𑣦𑣧𑣨-w133-𑣩 = "Y"
              DISPLAY "Warang_Citi" END-IF.
           MOVE "Y" TO a𐺫-w134-𐺬.
           IF a𐺫-w134-𐺬 = "Y"
              DISPLAY "Yezidi" END-IF.
           MOVE "Y" TO a𑨁𑨂𑨃𑨄𑨅𑨆𑨇𑨈𑨉𑨊𑨳𑨴𑨵𑨶𑨷𑨸𑨹𑨻𑨼𑨽𑨾-w135-𑩇.
           IF a𑨁𑨂𑨃𑨄𑨅𑨆𑨇𑨈𑨉𑨊𑨳𑨴𑨵𑨶𑨷𑨸𑨹𑨻𑨼𑨽𑨾-w135-𑩇 = "Y"
              DISPLAY "Zanabazar_Square" END-IF.
           STOP RUN.
