      *>--- conformance-case
      *> id: 2014-GR-13_18_11_3-4-3
      *> rules: [2014-GR-13.18.11.3-4]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.11.3 GR4 (CLASS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  G CLASS IS NUMERIC.
               10  A PIC 9.
               10  B PIC X.
       01  STF PIC X VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR A.
       01  STA PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR A.
       01  STB PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QZ" TO REC
           MOVE "-" TO STF STA STB
           VALIDATE REC
           DISPLAY "[" STF "][" STA "][" STB "]"
           STOP RUN.
