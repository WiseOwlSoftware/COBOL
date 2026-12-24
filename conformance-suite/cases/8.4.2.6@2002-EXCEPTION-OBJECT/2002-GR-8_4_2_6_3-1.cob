      *>--- conformance-case
      *> id: 2002-GR-8_4_2_6_3-1
      *> rules: [2002-GR-8.4.2.6.3-1, 2014-GR-8.4.2.6.3-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.6.3 GR1 (EXCEPTION-OBJECT). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           IF EXCEPTION-OBJECT = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           ADD 1 TO N
           STOP RUN.
