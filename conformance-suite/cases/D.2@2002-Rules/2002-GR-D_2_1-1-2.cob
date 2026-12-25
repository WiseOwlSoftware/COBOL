*>--- conformance-case
*> id: 2002-GR-D_2_1-1-2
*> rules: [2002-GR-D.2.1-1, 2002-GR-8.1.2.1-4, 2014-GR-B.3.1-T1.1]
*> accept: [2002, 2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2002:D.2.1 GR1, "Latin": the pairs of an uppercase letter and its
*> lowercase one. An uppercase letter in a user-defined word is treated as
*> its lowercase one in accordance with Annex D (§2002:8.1.2.1 GR4c), and
*> the list of §2014:C.2 has the same pairs.
*> Each data-name holds the uppercase letters of up to 25 pairs of the list,
*> and the MOVE statement that names the item writes their lowercase
*> letters. The names together have every extended pair, 00C0 to 1EF8, but
*> three: (0130,0069) maps to a basic letter, and GR4c folds to the
*> "corresponding lowercase extended letter"; the list has (0189,0256) and
*> (0256,0189) too, each letter mapped to the other. The basic letters are
*> in 2002-GR-D_2_1-1.
*> Each item holds its own number.
*> Fails if one pair is not folded: the lowercase word then names no item.
IDENTIFICATION DIVISION.
PROGRAM-ID. LATMAP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 wÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙ-w0 PIC X(3) VALUE "000".
01 wÚÛÜÝÞĀĂĄĆĈĊČĎĐĒĔĖĘĚĜĞĠĢĤĦ-w1 PIC X(3) VALUE "001".
01 wĨĪĬĮĲĴĶĹĻĽĿŁŃŅŇŊŌŎŐŒŔŖŘŚŜ-w2 PIC X(3) VALUE "002".
01 wŞŠŢŤŦŨŪŬŮŰŲŴŶŸŹŻŽƁƂƄƆƇƊƋƎ-w3 PIC X(3) VALUE "003".
01 wƏƐƑƓƔƖƗƘƜƝƟƠƢƤƦƧƩƬƮƯƱƲƳƵƷ-w4 PIC X(3) VALUE "004".
01 wƸƼǄǅǇǈǊǋǍǏǑǓǕǗǙǛǞǠǢǤǦǨǪǬǮ-w5 PIC X(3) VALUE "005".
01 wǱǲǴǺǼǾȀȂȄȆȈȊȌȎȐȒȔȖḀḂḄḆḈḊḌ-w6 PIC X(3) VALUE "006".
01 wḎḐḒḔḖḘḚḜḞḠḢḤḦḨḪḬḮḰḲḴḶḸḺḼḾ-w7 PIC X(3) VALUE "007".
01 wṀṂṄṆṈṊṌṎṐṒṔṖṘṚṜṞṠṢṤṦṨṪṬṮṰ-w8 PIC X(3) VALUE "008".
01 wṲṴṶṸṺṼṾẀẂẄẆẈẊẌẎẐẒẔẠẢẤẦẨẪẬ-w9 PIC X(3) VALUE "009".
01 wẮẰẲẴẶẸẺẼẾỀỂỄỆỈỊỌỎỐỒỔỖỘỚỜỞ-w10 PIC X(3) VALUE "010".
01 wỠỢỤỦỨỪỬỮỰỲỴỶỸἈἉ-w11 PIC X(3) VALUE "011".
01 RESULT-LINE PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE wàáâãäåæçèéêëìíîïðñòóôõöøù-w0 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wúûüýþāăąćĉċčďđēĕėęěĝğġģĥħ-w1 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wĩīĭįĳĵķĺļľŀłńņňŋōŏőœŕŗřśŝ-w2 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wşšţťŧũūŭůűųŵŷÿźżžɓƃƅɔƈɗƌǝ-w3 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wəɛƒɠɣɩɨƙɯɲɵơƣƥʀƨʃƭʈưʊʋƴƶʒ-w4 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wƹƽǆǆǉǉǌǌǎǐǒǔǖǘǚǜǟǡǣǥǧǩǫǭǯ-w5 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wǳǳǵǻǽǿȁȃȅȇȉȋȍȏȑȓȕȗḁḃḅḇḉḋḍ-w6 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wḏḑḓḕḗḙḛḝḟḡḣḥḧḩḫḭḯḱḳḵḷḹḻḽḿ-w7 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wṁṃṅṇṉṋṍṏṑṓṕṗṙṛṝṟṡṣṥṧṩṫṭṯṱ-w8 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wṳṵṷṹṻṽṿẁẃẅẇẉẋẍẏẑẓẕạảấầẩẫậ-w9 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờở-w10 TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE wỡợụủứừửữựỳỵỷỹἀἁ-w11 TO RESULT-LINE
    DISPLAY RESULT-LINE
    STOP RUN.
