      *>--- conformance-case
      *> id: user_words_of_the_hangul_row
      *> rules: [2014-GR-B.3.1-T1.56]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Hangul:": AC00-D7A3.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold 52 letters taken at equal distances over
      *> the range, its first and its last among them; the range
      *> has 11172.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31HAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 가곛궶꺑꽬끇넢뇽님뎳뒎땩뙄뜟럺룕린몋뭦뱁봜뷷뻒뾭삈셣-01 PIC X(4) VALUE "H-01".
       01 숿쌚쏵쓐얫욆읡젼줗짲쫍쮨첃쵞츹켔쿯탊톥튀퍛퐶픑헬훇힣-02 PIC X(4) VALUE "H-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY 가곛궶꺑꽬끇넢뇽님뎳뒎땩뙄뜟럺룕린몋뭦뱁봜뷷뻒뾭삈셣-01
           DISPLAY 숿쌚쏵쓐얫욆읡젼줗짲쫍쮨첃쵞츹켔쿯탊톥튀퍛퐶픑헬훇힣-02
           STOP RUN.
