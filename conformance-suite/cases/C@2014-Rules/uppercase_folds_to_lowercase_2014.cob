*>--- conformance-case
*> id: uppercase_folds_to_lowercase_2014
*> rules: [2014-GR-C.2-p1, 2014-GR-8.1.2.1-4, 2014-GR-B.3.1-T1.3]
*> accept: [2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:C.2: "The mapping of uppercase letters to lowercase letters is
*> listed below." An uppercase letter in a user-defined word is treated as
*> its lowercase one "in accordance with the case mapping described in
*> Annex C" (§2014:8.1.2.1 GR4c).
*> Each data-name holds the uppercase letters of up to 25 pairs of the list,
*> and the MOVE statement that names the item writes their lowercase
*> letters, so the names together have every pair but two: (0130,0069) and
*> (212A,006B) map an extended letter to a basic one, and GR4c folds to the
*> "corresponding lowercase extended letter".
*> Each item holds its own number, 000 to 025.
*> The w stands first because 212B, a special character of Annex B, may not.
*> An extended letter is permitted where the compile-time character set has
*> it (GR4a), element A.4.6.
*> c2_uppercase_folds_to_lowercase has the longer list of 2023.
*> Fails if one pair is not folded: the lowercase word then names no item.
IDENTIFICATION DIVISION.
PROGRAM-ID. C2FOLD14.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 wABCDEFGHIJKLMNOPQRSTUVWXY-w0 PIC X(3) VALUE "000".
01 wZÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØ-w1 PIC X(3) VALUE "001".
01 wÙÚÛÜÝÞĀĂĄĆĈĊČĎĐĒĔĖĘĚĜĞĠĢĤ-w2 PIC X(3) VALUE "002".
01 wĦĨĪĬĮĲĴĶĹĻĽĿŁŃŅŇŊŌŎŐŒŔŖŘŚ-w3 PIC X(3) VALUE "003".
01 wŜŞŠŢŤŦŨŪŬŮŰŲŴŶŸŹŻŽƁƂƄƆƇƉƊ-w4 PIC X(3) VALUE "004".
01 wƋƎƏƐƑƓƔƖƗƘƜƝƟƠƢƤƦƧƩƬƮƯƱƲƳ-w5 PIC X(3) VALUE "005".
01 wƵƷƸƼǄǅǇǈǊǋǍǏǑǓǕǗǙǛǞǠǢǤǦǨǪ-w6 PIC X(3) VALUE "006".
01 wǬǮǱǲǴǶǷǸǺǼǾȀȂȄȆȈȊȌȎȐȒȔȖȘȚ-w7 PIC X(3) VALUE "007".
01 wȜȞȢȤȦȨȪȬȮȰȲΆΈΉΊΌΎΏΑΒΓΔΕΖΗ-w8 PIC X(3) VALUE "008".
01 wΘΙΚΛΜΝΞΟΠΡΣΤΥΦΧΨΩΪΫϚϜϞϠϢϤ-w9 PIC X(3) VALUE "009".
01 wϦϨϪϬϮЀЁЂЃЄЅІЇЈЉЊЋЌЍЎЏАБВГ-w10 PIC X(3) VALUE "010".
01 wДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬ-w11 PIC X(3) VALUE "011".
01 wЭЮЯѠѢѤѦѨѪѬѮѰѲѴѶѸѺѼѾҀҌҎҐҒҔ-w12 PIC X(3) VALUE "012".
01 wҖҘҚҜҞҠҢҤҦҨҪҬҮҰҲҴҶҸҺҼҾӁӃӇӋ-w13 PIC X(3) VALUE "013".
01 wӐӒӔӖӘӚӜӞӠӢӤӦӨӪӬӮӰӲӴӸԱԲԳԴԵ-w14 PIC X(3) VALUE "014".
01 wԶԷԸԹԺԻԼԽԾԿՀՁՂՃՄՅՆՇՈՉՊՋՌՍՎ-w15 PIC X(3) VALUE "015".
01 wՏՐՑՒՓՔՕՖḀḂḄḆḈḊḌḎḐḒḔḖḘḚḜḞḠ-w16 PIC X(3) VALUE "016".
01 wḢḤḦḨḪḬḮḰḲḴḶḸḺḼḾṀṂṄṆṈṊṌṎṐṒ-w17 PIC X(3) VALUE "017".
01 wṔṖṘṚṜṞṠṢṤṦṨṪṬṮṰṲṴṶṸṺṼṾẀẂẄ-w18 PIC X(3) VALUE "018".
01 wẆẈẊẌẎẐẒẔẠẢẤẦẨẪẬẮẰẲẴẶẸẺẼẾỀ-w19 PIC X(3) VALUE "019".
01 wỂỄỆỈỊỌỎỐỒỔỖỘỚỜỞỠỢỤỦỨỪỬỮỰỲ-w20 PIC X(3) VALUE "020".
01 wỴỶỸἈἉἊἋἌἍἎἏἘἙἚἛἜἝἨἩἪἫἬἭἮἯ-w21 PIC X(3) VALUE "021".
01 wἸἹἺἻἼἽἾἿὈὉὊὋὌὍὙὛὝὟὨὩὪὫὬὭὮ-w22 PIC X(3) VALUE "022".
01 wὯᾈᾉᾊᾋᾌᾍᾎᾏᾘᾙᾚᾛᾜᾝᾞᾟᾨᾩᾪᾫᾬᾭᾮᾯ-w23 PIC X(3) VALUE "023".
01 wᾸᾹᾺΆᾼῈΈῊΉῌῘῙῚΊῨῩῪΎῬῸΌῺΏῼΩ-w24 PIC X(3) VALUE "024".
01 wÅⅠⅡⅢⅣⅤⅥⅦⅧⅨⅩⅪⅫⅬⅭⅮⅯ-w25 PIC X(3) VALUE "025".
01 RESULT-LINE PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE wabcdefghijklmnopqrstuvwxy-w0 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wzàáâãäåæçèéêëìíîïðñòóôõöø-w1 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wùúûüýþāăąćĉċčďđēĕėęěĝğġģĥ-w2 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wħĩīĭįĳĵķĺļľŀłńņňŋōŏőœŕŗřś-w3 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wŝşšţťŧũūŭůűųŵŷÿźżžɓƃƅɔƈɖɗ-w4 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wƌǝəɛƒɠɣɩɨƙɯɲɵơƣƥʀƨʃƭʈưʊʋƴ-w5 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wƶʒƹƽǆǆǉǉǌǌǎǐǒǔǖǘǚǜǟǡǣǥǧǩǫ-w6 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wǭǯǳǳǵƕƿǹǻǽǿȁȃȅȇȉȋȍȏȑȓȕȗșț-w7 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wȝȟȣȥȧȩȫȭȯȱȳάέήίόύώαβγδεζη-w8 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wθικλμνξοπρστυφχψωϊϋϛϝϟϡϣϥ-w9 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wϧϩϫϭϯѐёђѓєѕіїјљњћќѝўџабвг-w10 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wдежзийклмнопрстуфхцчшщъыь-w11 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wэюяѡѣѥѧѩѫѭѯѱѳѵѷѹѻѽѿҁҍҏґғҕ-w12 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wҗҙқҝҟҡңҥҧҩҫҭүұҳҵҷҹһҽҿӂӄӈӌ-w13 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wӑӓӕӗәӛӝӟӡӣӥӧөӫӭӯӱӳӵӹաբգդե-w14 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wզէըթժիլխծկհձղճմյնշոչպջռսվ-w15 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wտրցւփքօֆḁḃḅḇḉḋḍḏḑḓḕḗḙḛḝḟḡ-w16 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wḣḥḧḩḫḭḯḱḳḵḷḹḻḽḿṁṃṅṇṉṋṍṏṑṓ-w17 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wṕṗṙṛṝṟṡṣṥṧṩṫṭṯṱṳṵṷṹṻṽṿẁẃẅ-w18 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wẇẉẋẍẏẑẓẕạảấầẩẫậắằẳẵặẹẻẽếề-w19 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳ-w20 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wỵỷỹἀἁἂἃἄἅἆἇἐἑἒἓἔἕἠἡἢἣἤἥἦἧ-w21 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wἰἱἲἳἴἵἶἷὀὁὂὃὄὅὑὓὕὗὠὡὢὣὤὥὦ-w22 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wὧᾀᾁᾂᾃᾄᾅᾆᾇᾐᾑᾒᾓᾔᾕᾖᾗᾠᾡᾢᾣᾤᾥᾦᾧ-w23 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wᾰᾱὰάᾳὲέὴήῃῐῑὶίῠῡὺύῥὸόὼώῳω-w24 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wåⅰⅱⅲⅳⅴⅵⅶⅷⅸⅹⅺⅻⅼⅽⅾⅿ-w25 TO RESULT-LINE
    DISPLAY RESULT-LINE
    STOP RUN.
