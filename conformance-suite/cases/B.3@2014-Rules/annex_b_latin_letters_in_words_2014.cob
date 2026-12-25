*>--- conformance-case
*> id: annex_b_latin_letters_in_words_2014
*> rules: [2014-GR-B.3.1-T1.1]
*> accept: [2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:B.3.1 Table 1 row 1: "Latin:" with the ranges 00AA, 00BA, 00C0-00D6, 00D8-00F6, 00F8-01BA, 01BB, 01BC-01BF,
*> 01C0-01C3, 01C4-021F, 0222-0233, 0250-02AD, 1E00-1E9B, 1EA0-1EF9, 207F and the basic letters. The row lists the
*> letters of the Latin script that a user-defined word may have ("recommended for use in programming language
*> identifiers"). The data-names hold every character of the ranges other than the basic letters, the ends of each
*> range and what lies inside it, up to 25 of them in a word, some of them as the first and some as the last character
*> of the word. A range has words of its own, and each item holds the range and the number of the word in it. The
*> basic letters are in 2002-GR-C_2_1-T1_1. An extended letter is accepted "if it exists in the implementor-defined
*> compile-time coded character set" (§2014:8.1.2.1 GR4 a): the optional element of A.4.6, named in requires.
*> Fails if a character of a range is refused in a word: the program is refused at the line of the range.
IDENTIFICATION DIVISION.
PROGRAM-ID. LATINB14.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 w1-ª PIC X(12) VALUE "00AA 1".
01 w2-º PIC X(12) VALUE "00BA 1".
01 ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕ-w3-Ö PIC X(12) VALUE "00C0-00D6 1".
01 ØÙÚÛÜÝÞßàáâãäåæçèéêëìíîï-w4-ð PIC X(12) VALUE "00D8-00F6 1".
01 ñòóôõ-w5-ö PIC X(12) VALUE "00D8-00F6 2".
01 øùúûüýþÿĀāĂăĄąĆćĈĉĊċČčĎď-w6-Đ PIC X(12) VALUE "00F8-01BA 1".
01 đĒēĔĕĖėĘęĚěĜĝĞğĠġĢģĤĥĦħĨ-w7-ĩ PIC X(12) VALUE "00F8-01BA 2".
01 ĪīĬĭĮįİıĲĳĴĵĶķĸĹĺĻļĽľĿŀŁ-w8-ł PIC X(12) VALUE "00F8-01BA 3".
01 ŃńŅņŇňŉŊŋŌōŎŏŐőŒœŔŕŖŗŘřŚ-w9-ś PIC X(12) VALUE "00F8-01BA 4".
01 ŜŝŞşŠšŢţŤťŦŧŨũŪūŬŭŮůŰűŲų-w10-Ŵ PIC X(12) VALUE "00F8-01BA 5".
01 ŵŶŷŸŹźŻżŽžſƀƁƂƃƄƅƆƇƈƉƊƋƌ-w11-ƍ PIC X(12) VALUE "00F8-01BA 6".
01 ƎƏƐƑƒƓƔƕƖƗƘƙƚƛƜƝƞƟƠơƢƣƤƥ-w12-Ʀ PIC X(12) VALUE "00F8-01BA 7".
01 ƧƨƩƪƫƬƭƮƯưƱƲƳƴƵƶƷƸƹ-w13-ƺ PIC X(12) VALUE "00F8-01BA 8".
01 w14-ƻ PIC X(12) VALUE "01BB 1".
01 Ƽƽƾ-w15-ƿ PIC X(12) VALUE "01BC-01BF 1".
01 ǀǁǂ-w16-ǃ PIC X(12) VALUE "01C0-01C3 1".
01 ǄǅǆǇǈǉǊǋǌǍǎǏǐǑǒǓǔǕǖǗǘǙǚǛ-w17-ǜ PIC X(12) VALUE "01C4-021F 1".
01 ǝǞǟǠǡǢǣǤǥǦǧǨǩǪǫǬǭǮǯǰǱǲǳǴ-w18-ǵ PIC X(12) VALUE "01C4-021F 2".
01 ǶǷǸǹǺǻǼǽǾǿȀȁȂȃȄȅȆȇȈȉȊȋȌȍ-w19-Ȏ PIC X(12) VALUE "01C4-021F 3".
01 ȏȐȑȒȓȔȕȖȗȘșȚțȜȝȞ-w20-ȟ PIC X(12) VALUE "01C4-021F 4".
01 ȢȣȤȥȦȧȨȩȪȫȬȭȮȯȰȱȲ-w21-ȳ PIC X(12) VALUE "0222-0233 1".
01 ɐɑɒɓɔɕɖɗɘəɚɛɜɝɞɟɠɡɢɣɤɥɦɧ-w22-ɨ PIC X(12) VALUE "0250-02AD 1".
01 ɩɪɫɬɭɮɯɰɱɲɳɴɵɶɷɸɹɺɻɼɽɾɿʀ-w23-ʁ PIC X(12) VALUE "0250-02AD 2".
01 ʂʃʄʅʆʇʈʉʊʋʌʍʎʏʐʑʒʓʔʕʖʗʘʙ-w24-ʚ PIC X(12) VALUE "0250-02AD 3".
01 ʛʜʝʞʟʠʡʢʣʤʥʦʧʨʩʪʫʬ-w25-ʭ PIC X(12) VALUE "0250-02AD 4".
01 ḀḁḂḃḄḅḆḇḈḉḊḋḌḍḎḏḐḑḒḓḔḕḖḗ-w26-Ḙ PIC X(12) VALUE "1E00-1E9B 1".
01 ḙḚḛḜḝḞḟḠḡḢḣḤḥḦḧḨḩḪḫḬḭḮḯḰ-w27-ḱ PIC X(12) VALUE "1E00-1E9B 2".
01 ḲḳḴḵḶḷḸḹḺḻḼḽḾḿṀṁṂṃṄṅṆṇṈṉ-w28-Ṋ PIC X(12) VALUE "1E00-1E9B 3".
01 ṋṌṍṎṏṐṑṒṓṔṕṖṗṘṙṚṛṜṝṞṟṠṡṢ-w29-ṣ PIC X(12) VALUE "1E00-1E9B 4".
01 ṤṥṦṧṨṩṪṫṬṭṮṯṰṱṲṳṴṵṶṷṸṹṺṻ-w30-Ṽ PIC X(12) VALUE "1E00-1E9B 5".
01 ṽṾṿẀẁẂẃẄẅẆẇẈẉẊẋẌẍẎẏẐẑẒẓẔ-w31-ẕ PIC X(12) VALUE "1E00-1E9B 6".
01 ẖẗẘẙẚ-w32-ẛ PIC X(12) VALUE "1E00-1E9B 7".
01 ẠạẢảẤấẦầẨẩẪẫẬậẮắẰằẲẳẴẵẶặ-w33-Ẹ PIC X(12) VALUE "1EA0-1EF9 1".
01 ẹẺẻẼẽẾếỀềỂểỄễỆệỈỉỊịỌọỎỏỐ-w34-ố PIC X(12) VALUE "1EA0-1EF9 2".
01 ỒồỔổỖỗỘộỚớỜờỞởỠỡỢợỤụỦủỨứ-w35-Ừ PIC X(12) VALUE "1EA0-1EF9 3".
01 ừỬửỮữỰựỲỳỴỵỶỷỸ-w36-ỹ PIC X(12) VALUE "1EA0-1EF9 4".
01 w37-ⁿ PIC X(12) VALUE "207F 1".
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
    MOVE ƧƨƩƪƫƬƭƮƯưƱƲƳƴƵƶƷƸƹ-w13-ƺ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE w14-ƻ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE Ƽƽƾ-w15-ƿ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ǀǁǂ-w16-ǃ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ǄǅǆǇǈǉǊǋǌǍǎǏǐǑǒǓǔǕǖǗǘǙǚǛ-w17-ǜ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ǝǞǟǠǡǢǣǤǥǦǧǨǩǪǫǬǭǮǯǰǱǲǳǴ-w18-ǵ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ǶǷǸǹǺǻǼǽǾǿȀȁȂȃȄȅȆȇȈȉȊȋȌȍ-w19-Ȏ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ȏȐȑȒȓȔȕȖȗȘșȚțȜȝȞ-w20-ȟ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ȢȣȤȥȦȧȨȩȪȫȬȭȮȯȰȱȲ-w21-ȳ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ɐɑɒɓɔɕɖɗɘəɚɛɜɝɞɟɠɡɢɣɤɥɦɧ-w22-ɨ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ɩɪɫɬɭɮɯɰɱɲɳɴɵɶɷɸɹɺɻɼɽɾɿʀ-w23-ʁ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ʂʃʄʅʆʇʈʉʊʋʌʍʎʏʐʑʒʓʔʕʖʗʘʙ-w24-ʚ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ʛʜʝʞʟʠʡʢʣʤʥʦʧʨʩʪʫʬ-w25-ʭ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ḀḁḂḃḄḅḆḇḈḉḊḋḌḍḎḏḐḑḒḓḔḕḖḗ-w26-Ḙ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ḙḚḛḜḝḞḟḠḡḢḣḤḥḦḧḨḩḪḫḬḭḮḯḰ-w27-ḱ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ḲḳḴḵḶḷḸḹḺḻḼḽḾḿṀṁṂṃṄṅṆṇṈṉ-w28-Ṋ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ṋṌṍṎṏṐṑṒṓṔṕṖṗṘṙṚṛṜṝṞṟṠṡṢ-w29-ṣ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ṤṥṦṧṨṩṪṫṬṭṮṯṰṱṲṳṴṵṶṷṸṹṺṻ-w30-Ṽ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ṽṾṿẀẁẂẃẄẅẆẇẈẉẊẋẌẍẎẏẐẑẒẓẔ-w31-ẕ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ẖẗẘẙẚ-w32-ẛ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ẠạẢảẤấẦầẨẩẪẫẬậẮắẰằẲẳẴẵẶặ-w33-Ẹ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ẹẺẻẼẽẾếỀềỂểỄễỆệỈỉỊịỌọỎỏỐ-w34-ố TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ỒồỔổỖỗỘộỚớỜờỞởỠỡỢợỤụỦủỨứ-w35-Ừ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE ừỬửỮữỰựỲỳỴỵỶỷỸ-w36-ỹ TO RESULT-LINE
    DISPLAY RESULT-LINE
    MOVE w37-ⁿ TO RESULT-LINE
    DISPLAY RESULT-LINE
    STOP RUN.
