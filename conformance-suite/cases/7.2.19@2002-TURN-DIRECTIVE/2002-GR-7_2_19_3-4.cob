      *>--- conformance-case
      *> id: 2002-GR-7_2_19_3-4
      *> rules: [2002-GR-7.2.19.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.19.3 GR4 (TURN directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-ERR-PARA.
           DISPLAY "ENABLED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       >>TURN EC-SIZE CHECKING ON
       MAIN-SEC SECTION.
       MAIN-PARA.
           ADD 1 TO N
           DISPLAY "DONE"
           STOP RUN.
