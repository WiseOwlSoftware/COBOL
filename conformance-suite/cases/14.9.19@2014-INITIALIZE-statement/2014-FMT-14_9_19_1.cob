      *>--- conformance-case
      *> id: 2014-FMT-14_9_19_1
      *> rules: [2014-FMT-14.9.19.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.19.1 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFIVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 GX PIC X(3) VALUE "abc".
           05 GE PIC ZZ9 VALUE "  5".
           05 GN PIC 9 VALUE 1.
       01 L PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM SPOIL
           INITIALIZE G ALPHANUMERIC NUMERIC-EDITED TO VALUE
           PERFORM SHOW-G
           PERFORM SPOIL
           INITIALIZE G NUMERIC-EDITED NUMERIC VALUE
           PERFORM SHOW-G
           PERFORM SPOIL
           INITIALIZE G ALPHANUMERIC NUMERIC VALUE TO DEFAULT
           PERFORM SHOW-G
           PERFORM SPOIL
           INITIALIZE G REPLACING ALPHANUMERIC BY "zzz" TO DEFAULT
           PERFORM SHOW-G
           PERFORM SPOIL
           INITIALIZE G REPLACING ALPHANUMERIC DATA BY "QQQ"
               THEN TO DEFAULT
           PERFORM SHOW-G
           STOP RUN.
       SPOIL.
           MOVE "zzz" TO GX
           MOVE 777 TO GE
           MOVE 9 TO GN.
       SHOW-G.
           ADD 1 TO L
           DISPLAY L(1:1) " " GX " " GE " " GN(1:1).
