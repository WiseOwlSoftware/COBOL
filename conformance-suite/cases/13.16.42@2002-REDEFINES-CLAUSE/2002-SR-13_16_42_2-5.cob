      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-5
      *> rules: [2002-SR-13.16.42.2-5, 2014-SR-13.18.44.2-4,
      *>    SR-13.18.44.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_16_42_2-5-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.42.2 SR5: "No entry having a level-number
      *> numerically lower than the level-number of data-name-2 may
      *> occur between the data description entries of data-name-2 and
      *> the subject of the entry" (§2014:13.18.44.2 SR4 and
      *> §2023:13.18.44.3 SR4 likewise). C, level 05, stands between B
      *> and D, both of level 10. Fails if the program is accepted with
      *> no diagnostic at the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDLOWF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
          05 G.
             10 B PIC XX.
          05 C.
<<           10 D REDEFINES B PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
