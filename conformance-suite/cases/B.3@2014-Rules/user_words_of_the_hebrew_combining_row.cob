      *>--- conformance-case
      *> id: user_words_of_the_hebrew_combining_row
      *> rules: [2014-GR-B.3.1-T1.6]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Hebrew (combining):": 05B0-05B9,
      *> 05BB-05BD, 05BF, 05C1-05C2.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The two words hold every one of the 16 characters of the
      *> row, between two basic letters and between two Hebrew
      *> letters: "Characters identified as combining characters
      *> in Annex B shall not be written as the first or last
      *> character of a user-defined word" (§2014:8.1.2.1 GR4b).
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31HBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XְֱֲֳִֵֶַָֹֻּֽֿׁׂX PIC X(4) VALUE "H-01".
       01 אְֱֲֳִֵֶַָֹֻּֽֿׁׂת PIC X(4) VALUE "H-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY XְֱֲֳִֵֶַָֹֻּֽֿׁׂX
           DISPLAY אְֱֲֳִֵֶַָֹֻּֽֿׁׂת
           STOP RUN.
