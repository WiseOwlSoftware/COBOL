      *>--- conformance-case
      *> id: 2002-SR-13_16_16_2-1
      *> rules: [2002-SR-13.16.16.2-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.16.2 SR1 (DEFAULT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR1:
      *> "The DEFAULT clause is ignored during the execution of any
      *> statement other than a VALIDATE statement." INITIALIZE TO
      *> DEFAULT gives spaces and zeros, not XXXXX/007; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IN.
           05  WS-A    PIC X(5) DEFAULT IS "XXXXX"
                       DESTINATION IS WS-OUT.
           05  WS-B    PIC X(3) VALUE "ABC".
       01  WS-OUT      PIC X(5) VALUE "-----".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO WS-A
           VALIDATE WS-IN
           DISPLAY WS-OUT
           IF WS-A = SPACES
               DISPLAY "UNCHANGED"
           ELSE
               DISPLAY "CHANGED"
           END-IF
           STOP RUN.
