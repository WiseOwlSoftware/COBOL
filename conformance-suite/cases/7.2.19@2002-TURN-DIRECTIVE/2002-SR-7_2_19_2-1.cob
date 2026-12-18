      *>--- conformance-case
      *> id: 2002-SR-7_2_19_2-1
      *> rules: [2002-SR-7.2.19.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.19.2 SR1 (TURN directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       >>TURN EC-SIZE CHECKING ON
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "EC-SIZE RAISED"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           ADD 1 TO A
           DISPLAY "NOT RAISED"
           STOP RUN.
