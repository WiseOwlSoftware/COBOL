      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-1-legal
      *> rules: [2002-SR-13.16.58.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR1 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USAGE6688.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-CODE PIC 9 USAGE DISPLAY VALUE 3.
               88  CODE-OK VALUE 1 THRU 5.
           05  WS-NAME PIC X(3) USAGE DISPLAY VALUE "ABC".
       66  WS-ALIAS RENAMES WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF CODE-OK
               DISPLAY "OK"
           ELSE
               DISPLAY "NOT OK"
           END-IF
           MOVE 7 TO WS-CODE
           IF CODE-OK
               DISPLAY "OK"
           ELSE
               DISPLAY "NOT OK"
           END-IF
           DISPLAY WS-ALIAS
           STOP RUN.
