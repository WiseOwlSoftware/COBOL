      *>--- conformance-case
      *> id: pb8148_hyphen_line_within_word
      *> rules: [SR-6.3.5-2, 2014-SR-6.3.5-p1]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The same line inside a continued word and a continued number,
      *> at the editions that continue a word in fixed form
      *> (§1985:IV.7.2.2; §2002:6.2.4). It appends nothing, so the next
      *> continuation line continues the same word: DIS and PLAY make
      *> DISPLAY, 12 and 34 make 1234. It displays WORD and 1234.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8148P.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DIS
      -
      -    PLAY "WORD".
           DISPLAY 12
      -
      -    34.
           STOP RUN.
