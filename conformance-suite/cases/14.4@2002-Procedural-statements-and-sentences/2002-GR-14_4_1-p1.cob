      *>--- conformance-case
      *> id: 2002-GR-14_4_1-p1
      *> rules: [2002-GR-14.4.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4.1 p1 (Procedural statements and sentences). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDPH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 9.
       01 WS-B PIC 9 VALUE 5.
       01  WS-B-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-A
               ON SIZE ERROR
                   DISPLAY "SIZE ERROR TAKEN"
               NOT ON SIZE ERROR
                   DISPLAY "NO SIZE ERROR A"
           END-ADD
           ADD 1 TO WS-B
               ON SIZE ERROR
                   DISPLAY "SIZE ERROR B"
               NOT ON SIZE ERROR
                   DISPLAY "NOT SIZE ERROR TAKEN"
           END-ADD
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           STOP RUN.
