*>--- conformance-case
*> id: annex_c_latin_letters_in_words
*> rules: [2002-GR-C.2.1-T1.1, 2014-SR-B.1-p3]
*> accept: [2002, 2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2002:C.2.1 Table 1 row 1: "Latin:" with the ranges 00AA, 00BA, 00C0-00D6, 00D8-00F6, 00F8-01F5, 01FA-0217,
*> 0250-02A8, 1E00-1E9B, 1EA0-1EF9, 207F and the basic letters. The row lists the letters of the Latin script that a
*> user-defined word may have ("recommended for use in programming language identifiers"). The data-names hold every
*> character of the ranges other than the basic letters, the ends of each range and what lies inside it, up to 25 of
*> them in a word, some of them as the first and some as the last character of the word. A range has words of its own,
*> and each item holds the range and the number of the word in it. The basic letters are in 2002-GR-C_2_1-T1_1. An
*> extended letter is accepted "if it exists in the implementor-defined compile-time coded character set"
*> (§2002:8.1.2.1 GR4 a); 2014 names the element A.4.6, and so does requires. At 2014 the words show that the extended
*> letters "are permitted in user-defined words" (§2014:B.1); annex_b_latin_letters_in_words_2014 has the row of 2014.
*> Fails if a character of a range is refused in a word: the program is refused at the line of the range.
IDENTIFICATION DIVISION.
PROGRAM-ID. LATINC02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 w1-ª PIC X(12) VALUE "00AA 1".
01 w2-º PIC X(12) VALUE "00BA 1".
01 ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕ-w3-Ö PIC X(12) VALUE "00C0-00D6 1".
01 ØÙÚÛÜÝÞßàáâãäåæçèéêëìíîï-w4-ð PIC X(12) VALUE "00D8-00F6 1".
01 ñòóôõ-w5-ö PIC X(12) VALUE "00D8-00F6 2".
01 øùúûüýþÿĀāĂăĄąĆćĈĉĊċČčĎď-w6-Đ PIC X(12) VALUE "00F8-01F5 1".
01 đĒēĔĕĖėĘęĚěĜĝĞğĠġĢģĤĥĦħĨ-w7-ĩ PIC X(12) VALUE "00F8-01F5 2".
01 ĪīĬĭĮįİıĲĳĴĵĶķĸĹĺĻļĽľĿŀŁ-w8-ł PIC X(12) VALUE "00F8-01F5 3".
01 ŃńŅņŇňŉŊŋŌōŎŏŐőŒœŔŕŖŗŘřŚ-w9-ś PIC X(12) VALUE "00F8-01F5 4".
01 ŜŝŞşŠšŢţŤťŦŧŨũŪūŬŭŮůŰűŲų-w10-Ŵ PIC X(12) VALUE "00F8-01F5 5".
01 ŵŶŷŸŹźŻżŽžſƀƁƂƃƄƅƆƇƈƉƊƋƌ-w11-ƍ PIC X(12) VALUE "00F8-01F5 6".
01 ƎƏƐƑƒƓƔƕƖƗƘƙƚƛƜƝƞƟƠơƢƣƤƥ-w12-Ʀ PIC X(12) VALUE "00F8-01F5 7".
01 ƧƨƩƪƫƬƭƮƯưƱƲƳƴƵƶƷƸƹƺƻƼƽƾ-w13-ƿ PIC X(12) VALUE "00F8-01F5 8".
01 ǀǁǂǃǄǅǆǇǈǉǊǋǌǍǎǏǐǑǒǓǔǕǖǗ-w14-ǘ PIC X(12) VALUE "00F8-01F5 9".
01 ǙǚǛǜǝǞǟǠǡǢǣǤǥǦǧǨǩǪǫǬǭǮǯǰ-w15-Ǳ PIC X(12) VALUE "00F8-01F5 10".
01 ǲǳǴ-w16-ǵ PIC X(12) VALUE "00F8-01F5 11".
01 ǺǻǼǽǾǿȀȁȂȃȄȅȆȇȈȉȊȋȌȍȎȏȐȑ-w17-Ȓ PIC X(12) VALUE "01FA-0217 1".
01 ȓȔȕȖ-w18-ȗ PIC X(12) VALUE "01FA-0217 2".
01 ɐɑɒɓɔɕɖɗɘəɚɛɜɝɞɟɠɡɢɣɤɥɦɧ-w19-ɨ PIC X(12) VALUE "0250-02A8 1".
01 ɩɪɫɬɭɮɯɰɱɲɳɴɵɶɷɸɹɺɻɼɽɾɿʀ-w20-ʁ PIC X(12) VALUE "0250-02A8 2".
01 ʂʃʄʅʆʇʈʉʊʋʌʍʎʏʐʑʒʓʔʕʖʗʘʙ-w21-ʚ PIC X(12) VALUE "0250-02A8 3".
01 ʛʜʝʞʟʠʡʢʣʤʥʦʧ-w22-ʨ PIC X(12) VALUE "0250-02A8 4".
01 ḀḁḂḃḄḅḆḇḈḉḊḋḌḍḎḏḐḑḒḓḔḕḖḗ-w23-Ḙ PIC X(12) VALUE "1E00-1E9B 1".
01 ḙḚḛḜḝḞḟḠḡḢḣḤḥḦḧḨḩḪḫḬḭḮḯḰ-w24-ḱ PIC X(12) VALUE "1E00-1E9B 2".
01 ḲḳḴḵḶḷḸḹḺḻḼḽḾḿṀṁṂṃṄṅṆṇṈṉ-w25-Ṋ PIC X(12) VALUE "1E00-1E9B 3".
01 ṋṌṍṎṏṐṑṒṓṔṕṖṗṘṙṚṛṜṝṞṟṠṡṢ-w26-ṣ PIC X(12) VALUE "1E00-1E9B 4".
01 ṤṥṦṧṨṩṪṫṬṭṮṯṰṱṲṳṴṵṶṷṸṹṺṻ-w27-Ṽ PIC X(12) VALUE "1E00-1E9B 5".
01 ṽṾṿẀẁẂẃẄẅẆẇẈẉẊẋẌẍẎẏẐẑẒẓẔ-w28-ẕ PIC X(12) VALUE "1E00-1E9B 6".
01 ẖẗẘẙẚ-w29-ẛ PIC X(12) VALUE "1E00-1E9B 7".
01 ẠạẢảẤấẦầẨẩẪẫẬậẮắẰằẲẳẴẵẶặ-w30-Ẹ PIC X(12) VALUE "1EA0-1EF9 1".
01 ẹẺẻẼẽẾếỀềỂểỄễỆệỈỉỊịỌọỎỏỐ-w31-ố PIC X(12) VALUE "1EA0-1EF9 2".
01 ỒồỔổỖỗỘộỚớỜờỞởỠỡỢợỤụỦủỨứ-w32-Ừ PIC X(12) VALUE "1EA0-1EF9 3".
01 ừỬửỮữỰựỲỳỴỵỶỷỸ-w33-ỹ PIC X(12) VALUE "1EA0-1EF9 4".
01 w34-ⁿ PIC X(12) VALUE "207F 1".
01 RESULT-LINE PIC X(12).
PROCEDURE DIVISION.
MAIN-P.
    MOVE w1-ª TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE w2-º TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕ-w3-Ö TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ØÙÚÛÜÝÞßàáâãäåæçèéêëìíîï-w4-ð TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ñòóôõ-w5-ö TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE øùúûüýþÿĀāĂăĄąĆćĈĉĊċČčĎď-w6-Đ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE đĒēĔĕĖėĘęĚěĜĝĞğĠġĢģĤĥĦħĨ-w7-ĩ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ĪīĬĭĮįİıĲĳĴĵĶķĸĹĺĻļĽľĿŀŁ-w8-ł TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ŃńŅņŇňŉŊŋŌōŎŏŐőŒœŔŕŖŗŘřŚ-w9-ś TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ŜŝŞşŠšŢţŤťŦŧŨũŪūŬŭŮůŰűŲų-w10-Ŵ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ŵŶŷŸŹźŻżŽžſƀƁƂƃƄƅƆƇƈƉƊƋƌ-w11-ƍ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ƎƏƐƑƒƓƔƕƖƗƘƙƚƛƜƝƞƟƠơƢƣƤƥ-w12-Ʀ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ƧƨƩƪƫƬƭƮƯưƱƲƳƴƵƶƷƸƹƺƻƼƽƾ-w13-ƿ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ǀǁǂǃǄǅǆǇǈǉǊǋǌǍǎǏǐǑǒǓǔǕǖǗ-w14-ǘ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ǙǚǛǜǝǞǟǠǡǢǣǤǥǦǧǨǩǪǫǬǭǮǯǰ-w15-Ǳ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ǲǳǴ-w16-ǵ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ǺǻǼǽǾǿȀȁȂȃȄȅȆȇȈȉȊȋȌȍȎȏȐȑ-w17-Ȓ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ȓȔȕȖ-w18-ȗ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ɐɑɒɓɔɕɖɗɘəɚɛɜɝɞɟɠɡɢɣɤɥɦɧ-w19-ɨ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ɩɪɫɬɭɮɯɰɱɲɳɴɵɶɷɸɹɺɻɼɽɾɿʀ-w20-ʁ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ʂʃʄʅʆʇʈʉʊʋʌʍʎʏʐʑʒʓʔʕʖʗʘʙ-w21-ʚ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ʛʜʝʞʟʠʡʢʣʤʥʦʧ-w22-ʨ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ḀḁḂḃḄḅḆḇḈḉḊḋḌḍḎḏḐḑḒḓḔḕḖḗ-w23-Ḙ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ḙḚḛḜḝḞḟḠḡḢḣḤḥḦḧḨḩḪḫḬḭḮḯḰ-w24-ḱ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ḲḳḴḵḶḷḸḹḺḻḼḽḾḿṀṁṂṃṄṅṆṇṈṉ-w25-Ṋ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ṋṌṍṎṏṐṑṒṓṔṕṖṗṘṙṚṛṜṝṞṟṠṡṢ-w26-ṣ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ṤṥṦṧṨṩṪṫṬṭṮṯṰṱṲṳṴṵṶṷṸṹṺṻ-w27-Ṽ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ṽṾṿẀẁẂẃẄẅẆẇẈẉẊẋẌẍẎẏẐẑẒẓẔ-w28-ẕ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ẖẗẘẙẚ-w29-ẛ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ẠạẢảẤấẦầẨẩẪẫẬậẮắẰằẲẳẴẵẶặ-w30-Ẹ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ẹẺẻẼẽẾếỀềỂểỄễỆệỈỉỊịỌọỎỏỐ-w31-ố TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ỒồỔổỖỗỘộỚớỜờỞởỠỡỢợỤụỦủỨứ-w32-Ừ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ừỬửỮữỰựỲỳỴỵỶỷỸ-w33-ỹ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE w34-ⁿ TO RESULT-LINE
    DISPLAY RESULT-LINE
    STOP RUN.
