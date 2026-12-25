      *>--- conformance-case
      *> id: 2014-GR-13_18_11_3-4
      *> rules: [2014-GR-13.18.11.3-4, 2002-GR-13.16.11.3-4,
      *>    GR-13.18.11.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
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
           05  G GROUP-USAGE NATIONAL CLASS IS NUMERIC.
               10  A PIC N(2).
               10  B PIC N(2).
       01  STA PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR A.
       01  STB PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"12" TO A
           MOVE N"3X" TO B
           MOVE "-" TO STA STB
           VALIDATE REC
           DISPLAY "[" STA "][" STB "]"
           STOP RUN.
