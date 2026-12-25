      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-11
      *> rules: [2002-GR-13.16.38.3-11, 2002-SR-13.16.38.2-9,
      *>    2002-SR-13.16.38.2-6, 2014-GR-13.18.40.3-11,
      *>    GR-13.18.40.4-11]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the character-string
      *>    of the PICTURE clause has no symbol 9, which the source
      *>    text shows"}
      *> control: c13r-picture-strings-2002-legal
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR11, §2014:13.18.40.3 GR11 and
      *> §2023:13.18.40.4 GR11: to define an item as fixed-point
      *> numeric, the character-string "shall include at least one
      *> symbol '9'". SV has only the symbols that may stand beside
      *> it. Fails if a string of S and V is taken as numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  WS-NUM PIC SV.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
