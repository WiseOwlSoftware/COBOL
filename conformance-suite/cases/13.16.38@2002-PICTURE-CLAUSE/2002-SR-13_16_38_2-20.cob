      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-20
      *> rules: [2002-SR-13.16.38.2-20, 2014-SR-13.18.40.2-21,
      *>    SR-13.18.40.3-24]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_16_38_2-20-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.2 SR20 (§2014:13.18.40.2 SR21; §2023:13.18.40.3
      *> SR24 for "fixed insertion with editing sign control symbols"):
      *> "only one currency symbol and only one editing sign control
      *> symbol may be used in character-string-1." The marked
      *> character-string has the symbol + twice, at its left and at its
      *> right end. No rule on symbols that exclude each other refuses
      *> it, since the two are the same symbol. A compiler that refuses
      *> only two different signs takes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTWOPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC +9(3)+.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -12 TO X.
           DISPLAY "[" X "]".
           STOP RUN.
