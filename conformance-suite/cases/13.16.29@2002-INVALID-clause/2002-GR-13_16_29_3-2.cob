      *>--- conformance-case
      *> id: 2002-GR-13_16_29_3-2
      *> rules: [2002-GR-13.16.29.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.29.3 GR2 (INVALID clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR3:
      *> if condition-1 is true, the item's internal indicator is set to
      *> invalid on relation. The test reads ERROR ON CONTENT, which an
      *> INVALID clause never sets; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 AMT PIC 99 INVALID WHEN AMT > 50.
          05 AMT-X REDEFINES AMT PIC XX.
       01 STAT.
          05 ST-REL PIC X VALIDATE-STATUS IS "R"
                WHEN ERROR ON RELATION FOR AMT.
          05 ST-FMT PIC X VALIDATE-STATUS IS "F"
                WHEN ERROR ON FORMAT FOR AMT.
       PROCEDURE DIVISION.
           MOVE 75 TO AMT
           MOVE "-" TO ST-REL ST-FMT
           VALIDATE REC
           DISPLAY ST-REL
           MOVE "AB" TO AMT-X
           MOVE "-" TO ST-REL ST-FMT
           VALIDATE REC
           DISPLAY ST-FMT
           STOP RUN.
