      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-15
      *> rules: [2002-GR-14.8.35.3-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.3 GR15 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P2 USAGE POINTER.
       01 B  PIC X(5) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       PTR-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       PTR-ERR-PARA.
           DISPLAY "EC-DATA-PTR-NULL"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           SET P2 TO NULL
           DISPLAY "BEFORE"
           SET ADDRESS OF B TO P2
           DISPLAY "NOT RAISED"
           STOP RUN.
