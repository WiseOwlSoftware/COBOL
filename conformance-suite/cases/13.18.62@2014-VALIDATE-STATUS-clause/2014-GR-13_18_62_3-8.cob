      *>--- conformance-case
      *> id: 2014-GR-13_18_62_3-8
      *> rules: [2014-GR-13.18.62.3-8, 2002-GR-13.16.60.3-8,
      *>    GR-13.18.62.4-8, SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>    2002-SR-13.16.60.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.62.3 GR8 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "the processing defined in the above general rules applies to
      *> each occurrence of the subject of the entry and each
      *> corresponding occurrence of the data item referenced by
      *> identifier-2" (GR8), here under two OCCURS clauses. D holds
      *> 1 X 3 and X 5 6, so S holds K E K and E K K. The two rows
      *> differ, so a row taken for the other gives another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSNESTOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 R OCCURS 2.
             10 D PIC 9 OCCURS 3.
       01 ST.
          05 SR OCCURS 2.
             10 S PIC X OCCURS 3
<<                  VALIDATE-STATUS "E" WHEN ERROR FOR D
                    VALIDATE-STATUS "K" WHEN NO ERROR FOR D.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1X3X56" TO REC
           MOVE ALL "-" TO ST
           VALIDATE REC
           DISPLAY ST
           STOP RUN.
