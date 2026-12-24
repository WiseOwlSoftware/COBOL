      *>--- conformance-case
      *> id: user_words_of_the_greek_row
      *> rules: [2014-GR-B.3.1-T1.2]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Greek:": 0386, 0388-038A, 038C,
      *> 038E-03A1, 03A3-03CE, 03D0-03D7, 03DA-03F3, 1F00-1F15,
      *> 1F18-1F1D, 1F20-1F45, 1F48-1F4D, 1F50-1F57, 1F59, 1F5B,
      *> 1F5D, 1F5F-1F7D, 1F80-1FB4, 1FB6-1FBC, 1FC2-1FC4,
      *> 1FC6-1FCC, 1FD0-1FD3, 1FD6-1FDB, 1FE0-1FEC, 1FF2-1FF4,
      *> 1FF6-1FFC.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 320 characters of the
      *> row, in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31GRK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ΆΈΉΊΌΎΏΐΑΒΓΔΕΖΗΘΙΚΛΜΝΞΟΠΡΣ-01 PIC X(4) VALUE "G-01".
       01 ΤΥΦΧΨΩΪΫάέήίΰαβγδεζηθικλμν-02 PIC X(4) VALUE "G-02".
       01 ξοπρςστυφχψωϊϋόύώϐϑϒϓϔϕϖϗϚ-03 PIC X(4) VALUE "G-03".
       01 ϛϜϝϞϟϠϡϢϣϤϥϦϧϨϩϪϫϬϭϮϯϰϱϲϳἀ-04 PIC X(4) VALUE "G-04".
       01 ἁἂἃἄἅἆἇἈἉἊἋἌἍἎἏἐἑἒἓἔἕἘἙἚἛἜ-05 PIC X(4) VALUE "G-05".
       01 ἝἠἡἢἣἤἥἦἧἨἩἪἫἬἭἮἯἰἱἲἳἴἵἶἷἸ-06 PIC X(4) VALUE "G-06".
       01 ἹἺἻἼἽἾἿὀὁὂὃὄὅὈὉὊὋὌὍὐὑὒὓὔὕὖ-07 PIC X(4) VALUE "G-07".
       01 ὗὙὛὝὟὠὡὢὣὤὥὦὧὨὩὪὫὬὭὮὯὰάὲέὴ-08 PIC X(4) VALUE "G-08".
       01 ήὶίὸόὺύὼώᾀᾁᾂᾃᾄᾅᾆᾇᾈᾉᾊᾋᾌᾍᾎᾏᾐ-09 PIC X(4) VALUE "G-09".
       01 ᾑᾒᾓᾔᾕᾖᾗᾘᾙᾚᾛᾜᾝᾞᾟᾠᾡᾢᾣᾤᾥᾦᾧᾨᾩᾪ-10 PIC X(4) VALUE "G-10".
       01 ᾫᾬᾭᾮᾯᾰᾱᾲᾳᾴᾶᾷᾸᾹᾺΆᾼῂῃῄῆῇῈΈῊΉ-11 PIC X(4) VALUE "G-11".
       01 ῌῐῑῒΐῖῗῘῙῚΊῠῡῢΰῤῥῦῧῨῩῪΎῬῲῳ-12 PIC X(4) VALUE "G-12".
       01 ῴῶῷῸΌῺΏῼ-13 PIC X(4) VALUE "G-13".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ΆΈΉΊΌΎΏΐΑΒΓΔΕΖΗΘΙΚΛΜΝΞΟΠΡΣ-01
           DISPLAY ΤΥΦΧΨΩΪΫάέήίΰαβγδεζηθικλμν-02
           DISPLAY ξοπρςστυφχψωϊϋόύώϐϑϒϓϔϕϖϗϚ-03
           DISPLAY ϛϜϝϞϟϠϡϢϣϤϥϦϧϨϩϪϫϬϭϮϯϰϱϲϳἀ-04
           DISPLAY ἁἂἃἄἅἆἇἈἉἊἋἌἍἎἏἐἑἒἓἔἕἘἙἚἛἜ-05
           DISPLAY ἝἠἡἢἣἤἥἦἧἨἩἪἫἬἭἮἯἰἱἲἳἴἵἶἷἸ-06
           DISPLAY ἹἺἻἼἽἾἿὀὁὂὃὄὅὈὉὊὋὌὍὐὑὒὓὔὕὖ-07
           DISPLAY ὗὙὛὝὟὠὡὢὣὤὥὦὧὨὩὪὫὬὭὮὯὰάὲέὴ-08
           DISPLAY ήὶίὸόὺύὼώᾀᾁᾂᾃᾄᾅᾆᾇᾈᾉᾊᾋᾌᾍᾎᾏᾐ-09
           DISPLAY ᾑᾒᾓᾔᾕᾖᾗᾘᾙᾚᾛᾜᾝᾞᾟᾠᾡᾢᾣᾤᾥᾦᾧᾨᾩᾪ-10
           DISPLAY ᾫᾬᾭᾮᾯᾰᾱᾲᾳᾴᾶᾷᾸᾹᾺΆᾼῂῃῄῆῇῈΈῊΉ-11
           DISPLAY ῌῐῑῒΐῖῗῘῙῚΊῠῡῢΰῤῥῦῧῨῩῪΎῬῲῳ-12
           DISPLAY ῴῶῷῸΌῺΏῼ-13
           STOP RUN.
